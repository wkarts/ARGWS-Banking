import json
import os
from pathlib import Path
import subprocess
import unittest
from unittest.mock import patch

from argws_banking import Banking, BankingError, BankingManager, PixLocal

ROOT = Path(__file__).resolve().parents[1]
PHP = os.getenv("PHP_BIN")
EXPECTED = ("00020126380014br.gov.bcb.pix0116loja@example.com5204000053039865406159.905802BR"
            "5913LOJA SAO JOSE6009SAO PAULO62130509PEDIDO123630442AC")


class PixTests(unittest.TestCase):
    def test_static(self):
        with patch("socket.socket.connect", side_effect=AssertionError("rede")), BankingManager() as m:
            pix = PixLocal("loja@example.com", "Loja São José", "São Paulo")
            self.assertEqual(pix.copia_cola(15990, "PEDIDO123"), EXPECTED)
            m.register_pix("matriz", pix)
            m.register_pix("filial", PixLocal("+5511999999999", "Filial", "Salvador"))
            m.set_default("pix", "matriz")
            self.assertEqual(m.pix_copia_cola(15990, "PEDIDO123"), EXPECTED)
            key = "teste-pix-00000001"
            d = dict(valor_centavos=15990, txid="PEDIDO123")
            r = m.charge("pix", d, key)
            self.assertEqual(r["resumo"]["copia_cola"], EXPECTED)
            self.assertEqual(r["dados"]["status"], "AGUARDANDO_PAGAMENTO")
            with self.assertRaises(BankingError):
                m.charge("pix", dict(d,valor_centavos=1), key)
            m.set_enabled("matriz", False)
            with self.assertRaises(BankingError):
                m.pix_copia_cola(15990, "PEDIDO123")
            self.assertIn("+5511999999999", m.pix_copia_cola(1, "A", "filial"))

    def test_invalid_data(self):
        for key in ("", "chave", "+00", "a@-b", "a@a..b", "a@b.", "A@b", "a" * 75 + "@br"):
            with self.assertRaises(BankingError):
                PixLocal(key, "Teste", "Cidade")
        pix = PixLocal("teste@example.com","Teste","Cidade")
        for value, order in ((0, "A"),(-1, "A"), (True, "A"), (1.2, "A"), (10**12, "A"),
                             (1, "***"), (1, "C-2"), (1, "A"*26), (1, ""), (1, "ÇA")):
            with self.assertRaises(BankingError):
                pix.copia_cola(value, order)

    def test_query_vs_dynamic_billing(self):
        with Banking() as b:
            b.pix_recebidos(inicio="2026-01-01T00:00:00Z",fim="2026-01-02T00:00:00Z",txid="A")
            with self.assertRaises(BankingError):
                b.cobranca_pix(txid="A")

    @unittest.skipUnless(PHP, "Defina PHP_BIN")
    def test_php_parity(self):
        keys = ["123e4567-e12b-12d1-a456-426655440000", "loja@example.com", "+5511999999999",
                "12345678901", "00000000000000", "AB123456780001", "a"*74+"@br"]
        vectors = [[k, "Loja São José", "São Paulo", cents, txid] for k in keys
                   for cents, txid in [(1, "a"), (15990, "PEDIDO123"), (999999999999, "Z"*25)]]
        r = subprocess.run([PHP, "-d","disable_functions=curl_exec",ROOT / "tests/pix_local.php"],
                           input=json.dumps(vectors), capture_output=True, text=True, check=True)
        self.assertEqual(json.loads(r.stdout), [PixLocal(*v[:3]).copia_cola(*v[3:]) for v in vectors])

    def test_neutral_ui(self):
        for dfm in (ROOT / "delphi").glob("*.dfm"):
            for line in dfm.read_text().splitlines():
                if "Caption =" in line or "Hint =" in line:
                    self.assertNotIn("ARGWS", line.upper())
        for name in ["ArgwsAccountEditor.pas", "ArgwsDemoForm.pas", "ArgwsAccountsForm.pas", "DemoVCL.dpr"]:
            content = (ROOT / "delphi" / name).read_text()
            self.assertNotRegex(content, r"(?i)'[^'\n]*argws banking")
            self.assertNotRegex(content, r"(?i)(LabelAt|\.Hint|\.Caption).*AccountPath")
        self.assertNotIn("ARGWS", (ROOT/"examples/operacoes.json").read_text().upper())
