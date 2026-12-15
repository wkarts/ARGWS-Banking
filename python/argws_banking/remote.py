import os
import ssl
import time
import threading
from urllib.parse import urlsplit

import httpx
from .adapters import Error, ensure


class Remote:
    """Um transporte por perfil e provedor. Sem proxy de ambiente e sem redirects."""

    def __init__(self, kind, c):
        self.kind, self.c = kind, c
        self.lock = threading.Lock()
        self.token = None
        self.until = 0
        sandbox = c["mode"] == "sandbox"
        cert = ssl.create_default_context()
        cert.minimum_version = ssl.TLSVersion.TLSv1_2
        if kind == "pagbank":
            self.base = "https://" + ("sandbox." if sandbox else "") + "api.pagseguro.com"
        elif kind == "pluggy":
            self.base = "https://api.pluggy.ai"
        else:
            if kind == "efi_contas":
                ensure(not sandbox, "EFI_CONTAS_SEM_SANDBOX", 403)
                self.base = "https://pagarcontas.api.efipay.com.br"
                self.auth = self.base + "/v1/oauth/token"
            elif c.get("provider", "efi") == "efi":
                self.base = "https://pix" + ("-h" if sandbox else "") + ".api.efipay.com.br"
                self.auth = self.base + "/oauth/token"
            else:
                ensure(c.get("provider") == "custom", "PROVEDOR_DESCONHECIDO")
                self.base = c["base"].rstrip("/")
                self.auth = c["oauth"]
                for url in (self.base, self.auth):
                    u = urlsplit(url)
                    ensure(
                        u.scheme == "https"
                        and u.hostname
                        and not (u.username or u.password or u.fragment),
                        "URL_INVALIDA",
                    )
            cert.load_cert_chain(
                os.environ[c["cert_env"]],
                os.environ[c["key_env"]],
                password=os.environ.get(c.get("password_env", ""), ""),
            )
        self.client = httpx.Client(
            verify=cert, timeout=httpx.Timeout(25, connect=6), trust_env=False, follow_redirects=False
        )

    def _request(self, method, url, **options):
        try:
            with self.client.stream(method, url, **options) as r:
                if not 200 <= r.status_code < 300:
                    raise Error(
                        "PROVEDOR_RECUSOU" if 400 <= r.status_code < 500 else "RESPOSTA_INDETERMINADA",
                        429 if r.status_code == 429 else 502,
                        r.status_code,
                    )
                buf = bytearray()
                for chunk in r.iter_bytes():
                    buf.extend(chunk)
                    ensure(len(buf) <= 16 * 1024 * 1024, "RESPOSTA_MUITO_GRANDE", 502)
                if not buf:
                    return {}
                import json

                return json.loads(buf)
        except (httpx.HTTPError, ValueError, OSError):
            raise Error("RESPOSTA_INDETERMINADA", 502) from None

    def authorization(self):
        c = self.c
        if self.kind == "pagbank":
            return {"Authorization": "Bearer " + os.environ[c["token_env"]]}
        with self.lock:
            if time.monotonic() >= self.until:
                user, secret = os.environ[c["client_env"]], os.environ[c["secret_env"]]
                if self.kind == "pluggy":
                    info = self._request(
                        "POST", self.base + "/auth", json=dict(clientId=user, clientSecret=secret)
                    )
                    self.token = {"X-API-KEY": info["apiKey"]}
                else:
                    data = {"grant_type": "client_credentials"}
                    if c.get("scope"):
                        data["scope"] = c["scope"]
                    opt = {"data" if c.get("form") else "json": data}
                    info = self._request("POST", self.auth, auth=(user, secret), **opt)
                    self.token = {"Authorization": "Bearer " + info["access_token"]}
                self.until = time.monotonic() + max(
                    0, min(3600, int(info.get("expires_in", 3600))) - 90
                )
            return self.token.copy()

    def call(self, req, key):
        headers = self.authorization()
        if self.kind == "pagbank" and key:
            headers["x-idempotency-key"] = key
        base = self.base
        if self.kind == "pix" and self.c.get("provider", "efi") == "efi":
            base += "/v2"
        options = {"headers": headers, "params": req.params}
        if req.body is not None:
            options["json"] = req.body
        try:
            return self._request(req.method, base + req.path, **options)
        except Error as e:
            if e.upstream == 401:
                self.until = 0
            raise
