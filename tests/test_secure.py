import datetime, sys, tempfile, threading, ssl, http.server, os, json, unittest, hashlib
from pathlib import Path
from unittest.mock import patch
from cryptography import x509
from cryptography.hazmat.primitives import hashes, serialization
from cryptography.hazmat.primitives.asymmetric import rsa
from cryptography.x509.oid import NameOID, ExtendedKeyUsageOID

sys.path.append(str(Path(__file__).resolve().parents[1] / "python"))
from argws_banking.notifications import pagbank_event, paid_charge
from argws_banking.adapters import Error, Request
from argws_banking.remote import Remote


class Secure(unittest.TestCase):
    def test_notification(self):
        raw = b'{"id":"CHAR_1"}'
        sign = hashlib.sha256(b"token-" + raw).hexdigest()
        self.assertEqual(pagbank_event(raw, sign, "token")["id"], "CHAR_1")
        with self.assertRaises(Error):
            pagbank_event(raw + b" ", sign, "token")
        charge = dict(
            id="CHAR_1",
            reference_id="ABC",
            status="PAID",
            payment_method=dict(type="CREDIT_CARD"),
            amount=dict(currency="BRL", value=100, summary=dict(paid=100, refunded=0)),
        )
        self.assertTrue(paid_charge(charge, "CHAR_1", "ABC", 100, "CREDIT_CARD"))
        charge["amount"]["summary"]["refunded"] = 10
        self.assertFalse(paid_charge(charge, "CHAR_1", "ABC", 100, "CREDIT_CARD"))

    def test_local_mtls(self):
        with tempfile.TemporaryDirectory() as tmp:

            def create(name, ca=None):
                key = rsa.generate_private_key(public_exponent=65537, key_size=2048)
                subject = x509.Name([x509.NameAttribute(NameOID.COMMON_NAME, name)])
                now = datetime.datetime.now(datetime.timezone.utc)
                builder = (
                    x509.CertificateBuilder()
                    .subject_name(subject)
                    .issuer_name(ca[0].subject if ca else subject)
                    .public_key(key.public_key())
                    .serial_number(x509.random_serial_number())
                    .not_valid_before(now - datetime.timedelta(minutes=1))
                    .not_valid_after(now + datetime.timedelta(hours=1))
                    .add_extension(x509.BasicConstraints(ca=not ca, path_length=None), True)
                    .add_extension(x509.SubjectKeyIdentifier.from_public_key(key.public_key()), False)
                )
                if ca:
                    usage = (
                        ExtendedKeyUsageOID.SERVER_AUTH
                        if name == "localhost"
                        else ExtendedKeyUsageOID.CLIENT_AUTH
                    )
                    builder = (
                        builder.add_extension(
                            x509.AuthorityKeyIdentifier.from_issuer_public_key(ca[1].public_key()),
                            False,
                        )
                        .add_extension(x509.ExtendedKeyUsage([usage]), False)
                        .add_extension(x509.SubjectAlternativeName([x509.DNSName(name)]), False)
                    )
                else:
                    builder = builder.add_extension(
                        x509.KeyUsage(True, False, False, False, False, True, True, False, False), True
                    )
                cert = builder.sign(ca[1] if ca else key, hashes.SHA256())
                path = Path(tmp) / name
                path.with_suffix(".crt").write_bytes(cert.public_bytes(serialization.Encoding.PEM))
                path.with_suffix(".key").write_bytes(
                    key.private_bytes(
                        serialization.Encoding.PEM,
                        serialization.PrivateFormat.PKCS8,
                        serialization.NoEncryption(),
                    )
                )
                return cert, key

            ca = create("ca")
            create("localhost", ca)
            create("client", ca)
            records = []

            class Bank(http.server.BaseHTTPRequestHandler):
                def log_message(self, *args):
                    pass

                def respond(self, body):
                    records.append(
                        (
                            self.path,
                            self.headers.get("Authorization"),
                            self.connection.getpeercert()["subject"],
                        )
                    )
                    self.send_response(200)
                    self.send_header("Content-Length", str(len(json.dumps(body).encode())))
                    self.end_headers()
                    self.wfile.write(json.dumps(body).encode())

                def do_POST(self):
                    self.rfile.read(int(self.headers["Content-Length"]))
                    self.respond({"access_token": "local", "expires_in": 3600})

                def do_PUT(self):
                    self.rfile.read(int(self.headers["Content-Length"]))
                    self.respond({"status": "ATIVA"})

            server = http.server.HTTPServer(("127.0.0.1", 0), Bank)
            ctx = ssl.SSLContext(ssl.PROTOCOL_TLS_SERVER)
            ctx.load_cert_chain(tmp + "/localhost.crt", tmp + "/localhost.key")
            ctx.load_verify_locations(tmp + "/ca.crt")
            ctx.verify_mode = ssl.CERT_REQUIRED
            server.socket = ctx.wrap_socket(server.socket, server_side=True)
            t = threading.Thread(target=server.serve_forever, daemon=True)
            t.start()
            try:
                with patch.dict(
                    os.environ,
                    dict(
                        SSL_CERT_FILE=tmp + "/ca.crt",
                        CERT=tmp + "/client.crt",
                        KEY=tmp + "/client.key",
                        CID="test",
                        SEC="secret",
                    ),
                ):
                    url = "https://localhost:" + str(server.server_port)
                    c = Remote(
                        "pix",
                        dict(
                            mode="live",
                            provider="custom",
                            base=url + "/v2",
                            oauth=url + "/oauth/token",
                            cert_env="CERT",
                            key_env="KEY",
                            client_env="CID",
                            secret_env="SEC",
                            form=True,
                        ),
                    )
                    for _ in range(2):
                        self.assertEqual(
                            c.call(Request("PUT", "/cob/demo", {"valor": {"original": "1.00"}}), "id")[
                                "status"
                            ],
                            "ATIVA",
                        )
                    c.client.close()
                    php = os.getenv("PHP_BIN")
                    if php:
                        import subprocess

                        subprocess.run(
                            [
                                php,
                                "-d",
                                "curl.cainfo=" + tmp + "/ca.crt",
                                str(Path(__file__).with_name("https.php")),
                                str(server.server_port),
                                tmp,
                            ],
                            check=True,
                        )
                        self.assertEqual(
                            records[-1][:2], ("/v2/cob/A0000000000000000000000000", "Bearer local")
                        )
                self.assertEqual(len(records), 5 if php else 3)
                self.assertEqual(records[1][:2], ("/v2/cob/demo", "Bearer local"))
                self.assertIn("client", str(records[1][2]))
            finally:
                server.shutdown()
                server.server_close()
                t.join()


if __name__ == "__main__":
    unittest.main()
