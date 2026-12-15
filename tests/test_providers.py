import os
import unittest
from unittest.mock import patch
from argws_banking import Banking, BankingError, CATALOG
from argws_banking.remote import Remote
from argws_banking.adapters import Request


class Providers(unittest.TestCase):
    def test_profiles(self):
        spec = CATALOG['capacidades']['providers']
        for bank, style in [('bb','basic'), ('bradesco','basic'), ('sicoob','client'),
                            ('inter','body'), ('cora','client'), ('inter_cobranca','body')]:
            with self.subTest(bank=bank):
                rule = spec[bank]
                kind = bank if bank in ('cora','inter_cobranca') else 'pix'
                cfg = dict(rule['live'], mode='live', form=True, provider=bank, auth_style=rule['auth_style'],
                           client_env='USER_TEST', app_key_env='KEY_TEST', secret_env='SECRET_TEST',
                           cert_env='PEM_TEST', key_env='PEM_TEST', account='123')
                with patch.dict(os.environ, USER_TEST='client', KEY_TEST='key', SECRET_TEST='secret', PEM_TEST='local'), \
                     patch('ssl.SSLContext.load_cert_chain'), patch.object(Remote, '_request') as send:
                    send.side_effect = [{'access_token':'token','expires_in':3600}, {}, {}]
                    api = Remote(kind, cfg)
                    try:
                        for _ in range(2):
                            api.call(Request('GET','/check'), None)
                        self.assertEqual(send.call_count,3)
                        oauth, req, _ = send.call_args_list
                        self.assertEqual(oauth.args, ('POST',rule['live']['oauth']))
                        self.assertEqual(req.args, ('GET',rule['live']['base']+'/check'))
                        self.assertEqual(req.kwargs['headers']['Authorization'],'Bearer token')
                        self.assertEqual('auth' in oauth.kwargs,style=='basic')
                        self.assertEqual('client_id' in oauth.kwargs['data'],style!='basic')
                        self.assertEqual('client_secret' in oauth.kwargs['data'],style=='body')
                        if bank=='sicoob': self.assertEqual(req.kwargs['headers']['client_id'],'client')
                        if bank=='bb': self.assertEqual(req.kwargs['params']['gw-dev-app-key'],'key')
                        if bank.startswith('inter'): self.assertEqual(req.kwargs['headers']['x-conta-corrente'],'123')
                    finally:
                        api.client.close()

    def test_sandbox_tokens(self):
        for kind in ('asaas','mercado_pago'):
            api=Remote(kind,dict(mode='sandbox', token_env='FAKE_TOKEN'))
            try:
                with patch.dict(os.environ, FAKE_TOKEN='TEST-code'):
                    headers=api.authorization()
                    if kind=='asaas':
                        self.assertEqual(headers['access_token'],'TEST-code')
                        self.assertEqual(api.base,'https://api-sandbox.asaas.com/v3')
                    else:
                        self.assertEqual(headers['Authorization'],'Bearer TEST-code')
                if kind=='mercado_pago':
                    with patch.dict(os.environ, FAKE_TOKEN='production'):
                        with self.assertRaises(BankingError):
                            api.authorization()
            finally:
                api.client.close()

    def test_unsupported_bank_fails_closed(self):
        import tempfile
        from cryptography.fernet import Fernet
        with tempfile.TemporaryDirectory() as tmp, patch.dict(os.environ, LEDGER=Fernet.generate_key().decode()):
            for bank in ('desconhecido','caixa','sicoob','bb',None):
                with self.assertRaises(BankingError):
                    Banking(dict(mode='sandbox',profile='homolog',ledger_key_env='LEDGER',directory=tmp,
                                 providers={'pix':{'provider':bank}},scopes=['ler']))
