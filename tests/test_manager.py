import json
import os
import subprocess
import sys
import tempfile
import unittest
from pathlib import Path
from unittest.mock import patch
from cryptography.fernet import Fernet
from argws_banking import BankingManager, BankingError


ROOT = Path(__file__).resolve().parents[1]
DATA = dict(referencia="ABC", valor_centavos=100, descricao="demo", cliente_id="cus_123", vencimento="2030-01-01")
KEY = "empresa1-fatura-teste-001"
ROUTES = {"pix":"asaas_cobrar","credito":"asaas_cobrar"}


class Multi(unittest.TestCase):
    def test_selection(self):
        with BankingManager() as m:
            m.register("filial1", ROUTES)
            m.register("filial2", ROUTES)
            with self.assertRaisesRegex(BankingError, "CONTA_DUPLICADA"):
                m.register("filial1", ROUTES)
            with self.assertRaisesRegex(BankingError, "INFORME_A_CONTA"):
                m.charge("pix", DATA, KEY)
            with self.assertRaisesRegex(BankingError, "MEIO_DIVERGENTE"):
                m.charge("pix", dict(DATA, meio="BOLETO"), KEY, "filial1")
            m.set_default("pix","filial1")
            self.assertEqual(m.charge("pix", DATA, KEY)["conta"], "filial1")
            m.set_enabled("filial1",False)
            with self.assertRaisesRegex(BankingError, "INDISPONIVEL"):
                m.charge("pix", DATA, KEY)
            m.set_default("pix","filial2")
            with self.assertRaisesRegex(BankingError, "OUTRA_ROTA"):
                m.charge("pix", DATA, KEY)
            m.set_enabled("filial1",True)
            self.assertTrue(m.charge("pix", DATA, KEY,"filial1")["repetida"])
            self.assertEqual(len(m.accounts()), 2)

    def test_persistent_routing(self):
        class Mock:
            calls=[]
            def __init__(self,*args): pass
            def call(self, req, key):
                self.calls.append(req.body)
                return {"id":"dummy"}
        with tempfile.TemporaryDirectory() as tmp, patch.dict(os.environ, BANK_KEY=Fernet.generate_key().decode()):
            for account in ["filial1","filial2"]:
                with BankingManager(tmp) as m:
                    config = dict(profile=account, mode="sandbox", directory=tmp,
                                  providers={"asaas":{}}, scopes=["cobrar"], ledger_key_env="BANK_KEY")
                    m.register(account, ROUTES, config, transport=Mock)
                    if account=="filial1":
                        self.assertEqual(m.charge("pix",DATA,KEY)["conta"],account)
                    else:
                        with self.assertRaisesRegex(BankingError,"OUTRA_ROTA"):
                            m.charge("pix",DATA,KEY)
            self.assertEqual([c["billingType"] for c in Mock.calls],["PIX"])

    @unittest.skipUnless(os.getenv("PHP_BIN"), "Defina PHP_BIN")
    def test_examples(self):
        php = os.environ["PHP_BIN"]
        subprocess.run([php, ROOT/"tests/manager.php"],check=True)
        first = subprocess.check_output([php,ROOT/"examples/php/contas.php"],text=True)
        second = subprocess.check_output([sys.executable,ROOT/"examples/contas.py"],text=True)
        self.assertEqual(first,second)
        self.assertEqual(len(first.splitlines()),6)
