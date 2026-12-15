import os, sys, unittest, json, re, tempfile, subprocess, hashlib
from pathlib import Path
from concurrent.futures import ThreadPoolExecutor
from unittest.mock import patch
from cryptography.fernet import Fernet

ROOT = Path(__file__).resolve().parents[1]
sys.path.append(str(ROOT / "python"))
from argws_banking import Banking, BankingError, CATALOG

SAMPLES = json.loads((ROOT / "examples/operacoes.json").read_text())
PHP = os.getenv("PHP_BIN")


def exercise(api):
    for name, s in SAMPLES.items():
        d = s["dados"].copy()
        if name == "pagar_boleto":
            d["comprovacao"] = api.consultar_codigo(codigo=d["codigo"])["resumo"]["comprovacao"]
        if s["escrita"]:
            d["chave"] = "paridade-00000000-" + name
        result = getattr(api, name)(**d)
        assert result["operacao"] == name


class Recording:
    calls = []

    def __init__(self, *args):
        pass

    def call(self, req, key):
        self.calls.append(dict(method=req.method, path=req.path, query=req.params or {}, body=req.body))
        if req.path == "/connectors":
            return {"results": [{"id": 601, "supportsPaymentInitiation": True}]}
        if req.path.startswith("/v1/codBarras/"):
            return {"valores": {"final": 15990}}
        return {"id": "sem_dados_reais"}


class Native(unittest.TestCase):
    def setUp(self):
        tmp = tempfile.TemporaryDirectory()
        self.addCleanup(tmp.cleanup)
        self.cfg = dict(
            mode="live",
            profile="teste",
            live_confirm="AUTORIZAR_PRODUCAO",
            directory=tmp.name,
            scopes=["ler", "gerir", "conectar", "iniciar", "debitar", "cobrar"],
            ledger_key_env="BANK_TEST_KEY",
            max_debit_cents=200000,
            providers=dict(
                pluggy={},
                pix=dict(provider="efi", pix_key="test@example.invalid", webhook="https://example.invalid/h"),
                pagbank=dict(debit_enabled=True),
                efi_contas={}, asaas={}, mercado_pago={}, cora={}, inter_cobranca={},
            ),
        )
        env = patch.dict(os.environ, {"BANK_TEST_KEY": Fernet.generate_key().decode()})
        env.start()
        self.addCleanup(env.stop)
        Recording.calls = []

    def test_python_demo_catalog(self):
        with patch("socket.socket.connect", side_effect=AssertionError("rede em demo")), Banking() as b:
            exercise(b)
            self.assertEqual(len(b.capacidades()["dados"]["operacoes"]), len(SAMPLES))
            self.assertTrue(list(b.transacoes("abc")))

    @unittest.skipUnless(PHP, "Defina PHP_BIN")
    def test_php_demo_catalog(self):
        subprocess.run([PHP, "-d", "disable_functions=curl_exec", ROOT / "tests/sdk.php"], check=True)

    @unittest.skipUnless(PHP, "Defina PHP_BIN")
    def test_native_requests(self):
        with Banking(self.cfg, transport=Recording) as b:
            exercise(b)
        result = subprocess.run(
            [PHP, ROOT / "tests/transport.php"],
            input=json.dumps(self.cfg),
            text=True,
            capture_output=True,
            check=True,
        )
        php = json.loads(result.stdout)
        self.assertEqual(len(php), len(Recording.calls))
        for i, (p, q) in enumerate(zip(php, Recording.calls)):
            self.assertEqual(p, q, i)
        self.assertEqual({a["method"] for a in php}, {"GET", "PUT", "POST", "PATCH", "DELETE"})

    def test_contract_delphi(self):
        source = (ROOT / "delphi/ArgwsBanking.pas").read_text()
        for unit in (ROOT / "delphi").glob("*.pas"):
            self.assertNotRegex(unit.read_text(), r"(?i)\{\s*\$(?:I|INCLUDE)\s+[^}]*\.inc", unit.name)

        def block(name):
            return source.split(f"// <generated:{name}>")[1].split(f"// </generated:{name}>")[0]

        raw = block("Catalog")
        compact = "".join(
            x.split("Result := Result + '", 1)[1][:-2].replace("''", "'")
            for x in raw.splitlines()
            if "Result := Result +" in x
        )
        self.assertEqual(CATALOG, json.loads(compact))
        self.assertEqual(CATALOG, json.loads((ROOT / "php/src/contract.json").read_text()))
        decl = block("Methods")
        impl = block("Operations")
        for n, s in SAMPLES.items():
            self.assertIn("function " + s["delphi"], decl)
            self.assertIn("TArgwsBanking." + s["delphi"], impl)
            self.assertIn("CallAPI('" + n + "'", impl)

    def test_ledger(self):
        d = dict(SAMPLES["cobrar_debito"]["dados"], chave="teste-concorrencia")
        with Banking(self.cfg, transport=Recording) as b:

            def call(_):
                try:
                    return b.cobrar_debito(**d)
                except BankingError as e:
                    self.assertEqual(e.status, 409)

            with ThreadPoolExecutor(6) as pool:
                list(pool.map(call, range(10)))
            self.assertEqual(len(Recording.calls), 1)
        with Banking(self.cfg, transport=Recording) as b:
            self.assertTrue(b.cobrar_debito(**d)["repetida"])
            with self.assertRaisesRegex(BankingError, "CHAVE_REUTILIZADA"):
                b.cobrar_debito(**dict(d, valor_centavos=1))
        self.assertEqual(len(Recording.calls), 1)

    def test_failure(self):
        class Broken(Recording):
            def call(self, req, key):
                raise BankingError("timeout")

        d = dict(SAMPLES["enviar_pix"]["dados"], chave="test-key-timeout")
        with Banking(self.cfg, transport=Broken) as b:
            with self.assertRaisesRegex(BankingError, "timeout"):
                b.enviar_pix(**d)
            with self.assertRaisesRegex(BankingError, "RECONCILIAR"):
                b.enviar_pix(**d)

    def test_validation(self):
        with Banking() as b:
            for v in (True, 0, -100, "10.00", 10.01):
                with self.assertRaises(BankingError):
                    b.cobrar_credito(
                        **dict(
                            SAMPLES["cobrar_credito"]["dados"],
                            valor_centavos=v,
                            chave="test-key-invalid",
                        )
                    )
            with self.assertRaises(BankingError):
                b.conta(conta_id="../abc")
            with self.assertRaises(BankingError):
                b.extrato(conta_id="abc", inicio="2026-02-30")
            with self.assertRaises(BankingError):
                b.pagar_boleto(**SAMPLES["pagar_boleto"]["dados"], chave="teste-boleto-invalid")
            with self.assertRaises(BankingError):
                b.enviar_pix(
                    **dict(SAMPLES["enviar_pix"]["dados"], confirmar=False, chave="teste-pix-invalid")
                )

    def test_sandbox(self):
        with self.assertRaises(BankingError):
            Banking(dict(self.cfg, live_confirm=""))
        with Banking(dict(self.cfg, mode="sandbox"), transport=Recording) as b:
            self.assertNotIn("pagar_boleto", b.capacidades()["dados"]["operacoes"])
            b.cobrar_open_finance(**SAMPLES["cobrar_open_finance"]["dados"], chave="teste-sandbox-0001")
            self.assertTrue(Recording.calls[0]["body"]["isSandbox"])
            self.assertEqual(Recording.calls[0]["body"]["amount"], 159.9)

    def test_paths(self):
        with Banking(self.cfg, transport=Recording) as b:
            b.cobrar_pix(
                **dict(SAMPLES["cobrar_pix"]["dados"], valor_centavos=1, chave="teste-pix-000001")
            )
            self.assertEqual(Recording.calls[-1]["body"]["valor"]["original"], "0.01")
            b.cobrar_debito(**SAMPLES["cobrar_debito"]["dados"], chave="teste-debito-00001")
            self.assertEqual(Recording.calls[-1]["body"]["payment_methods"], [{"type": "DEBIT_CARD"}])
            b.cobrar_credito(
                **SAMPLES["cobrar_credito"]["dados"], parcelas=5, chave="teste-credito-00001"
            )
            self.assertEqual(
                Recording.calls[-1]["body"]["payment_methods_configs"][0]["config_options"][0]["value"],
                "5",
            )
            b.agendar_pix(
                **dict(
                    SAMPLES["agendar_pix"]["dados"], frequencia="MONTHLY", chave="teste-agenda-000001"
                )
            )
            self.assertEqual(Recording.calls[-1]["body"]["schedule"]["dayOfMonth"], 10)
            b.webhook_pix()
            self.assertEqual(Recording.calls[-1]["path"], "/webhook/test%40example.invalid")
