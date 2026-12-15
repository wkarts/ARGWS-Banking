"""SDK nativo. As chamadas HTTP saem deste processo para os provedores."""

import os, json, tempfile, threading, hmac, re, hashlib
from pathlib import Path
from cryptography.fernet import Fernet
from .operations import Operations
from .adapters import prepare, normalize, ensure, validate, proof, get, Error as BankingError
from .ledger import Ledger
from .remote import Remote
from .pix_local import PixLocal

CATALOG = json.loads(Path(__file__).with_name("contract.json").read_text(encoding="utf-8"))


class Banking(Operations):
    def __init__(self, config=None, *, transport=Remote):
        self._clients = {}
        self._lock = threading.Lock()
        self._transport = transport
        self._temp = None
        if config is None:
            self._temp = tempfile.TemporaryDirectory()
            config = dict(
                mode="demo",
                profile="demo",
                scopes=list({s["scope"] for s in CATALOG.values()}),
                max_debit_cents=99999999,
                directory=self._temp.name,
                providers=dict(
                    pluggy={},
                    pix=dict(provider="efi", pix_key="demo@example.invalid", webhook="https://example.invalid/pix"),
                    pagbank=dict(debit_enabled=True),
                    efi_contas={}, asaas={}, mercado_pago={}, cora={}, inter_cobranca={},
                ),
            )
            secret = Fernet.generate_key()
        else:
            config = json.loads(json.dumps(config))
            ensure(config["mode"] in ("sandbox", "live"), "AMBIENTE_INVALIDO")
            ensure(
                config["mode"] != "live" or config.get("live_confirm") == "AUTORIZAR_PRODUCAO",
                "PRODUCAO_BLOQUEADA",
            )
            secret = os.environ[config["ledger_key_env"]].encode()
        rules = CATALOG["capacidades"]["providers"]
        for kind in ("pix","cora","inter_cobranca"):
            c = config["providers"].get(kind)
            if c is None:
                continue
            bank = c.get("provider") if kind == "pix" else kind
            ensure(bank in rules and (kind != "pix" or bank not in ("cora","inter_cobranca")), "PROVEDOR_INVALIDO")
            spec = rules[bank]
            c.update({k:v for k,v in spec.items() if k not in ("live","sandbox")})
            c.update(spec.get(config["mode"], {}))
            if bank not in ("efi","custom") and config["mode"] != "demo":
                ensure(c.get("base") and c.get("oauth"), "ENDPOINT_DO_CONVENIO_AUSENTE")
                ensure(c.get("auth_style") in ("client","basic","body"), "OAUTH_INVALIDO")
        self._config = config
        self.mode = config["mode"]
        self.profile = config["profile"]
        ensure(re.fullmatch("[a-zA-Z0-9_-]{1,64}", self.profile), "PERFIL_INVALIDO")
        base = Path(config["directory"])
        ensure(base.is_absolute() and base.is_dir(), "DIRETORIO_INVALIDO")
        self._ledger = Ledger(str(base / "argws-python.sqlite3"), secret)
        for provider in config["providers"].values():
            for url in [
                provider.get("webhook"),
                provider.get("redirect"),
                *provider.get("callbacks", {}).values(),
            ]:
                if url:
                    ensure(url.startswith("https://"), "URL_INVALIDA")

    def close(self):
        for client in self._clients.values():
            if hasattr(client, "client"):
                client.client.close()
        self._clients.clear()
        if self._temp:
            self._temp.cleanup()

    def __enter__(self):
        return self

    def __exit__(self, *args):
        self.close()

    def _enabled(self, op):
        s = CATALOG[op]
        kind = s["adapter"]
        if kind == "local":
            return True
        p = self._config
        c = p["providers"].get("pix" if kind == "efi_pix" else kind)
        return (
            c is not None
            and s["scope"] in p["scopes"]
            and (s["scope"] != "debitar" or p.get("max_debit_cents", 0) > 0)
            and (self.mode != "sandbox" or s["sandbox"])
            and (op != "cobrar_debito" or c.get("debit_enabled") is True)
            and (kind != "efi_pix" or c.get("provider", "efi") == "efi")
        )

    def _call(self, op, data, key=None):
        s = CATALOG[op]
        kind = s["adapter"]
        ensure(self._enabled(op), "OPERACAO_NAO_HABILITADA", 403)
        info = dict(
            perfil=self.profile, ambiente=self.mode, operacao=op, adaptador=kind, repetida=False
        )
        d = validate(s["input"], data)
        if kind == "local":
            return dict(info, dados=dict(operacoes=[k for k in CATALOG if self._enabled(k)]), resumo={})
        cfg = dict(self._config["providers"]["pix" if kind == "efi_pix" else kind], mode=self.mode)
        req, demo = prepare(op, s, d, cfg)
        if s["scope"] == "debitar":
            ensure(d["valor_centavos"] <= self._config["max_debit_cents"], "LIMITE_DEBITO", 403)

        def perform():
            if self.mode != "demo":
                with self._lock:
                    if kind not in self._clients:
                        self._clients[kind] = self._transport(kind, cfg)
                client = self._clients[kind]
            if op == "iniciar_pagamento" and self.mode == "live":
                banks = client.call(
                    get("/connectors", sandbox=False, supportsPaymentInitiation=True), None
                )
                ensure(
                    any(
                        b["id"] == d["banco_id"]
                        and b.get("supportsPaymentInitiation")
                        and not b.get("isSandbox")
                        for b in banks["results"]
                    ),
                    "BANCO_NAO_HABILITADO",
                    403,
                )
            if op == "pagar_boleto":
                cur = (
                    self.consultar_codigo(codigo=d["codigo"])["dados"]
                    if self.mode == "demo"
                    else client.call(get(req.path), None)
                )
                ensure(
                    hmac.compare_digest(proof(cur), d["comprovacao"])
                    and cur.get("valores", {}).get("final") == d["valor_centavos"],
                    "REVISE_BOLETO_E_VALOR",
                    409,
                )
            ident = (
                d.get("id")
                or d.get("txid")
                or d.get("envio_id")
                or "demo-" + hashlib.sha256((key or op).encode()).hexdigest()[:12]
            )
            result = demo(ident) if self.mode == "demo" else client.call(req, key)
            return dict(info, dados=result, resumo=normalize(op, result))

        if s["scope"] == "ler":
            return perform()
        ensure(re.fullmatch(r"[a-zA-Z0-9_-]{16,64}", key or ""), "CHAVE_IDEMPOTENCIA_INVALIDA")
        return self._ledger.execute(self.mode + ":" + self.profile, key, op, d, perform)

    def transacoes(self, conta_id: str, inicio=None, fim=None, max_paginas=1000):
        params = {"conta_id": conta_id}
        if inicio:
            params["inicio"] = inicio
        if fim:
            params["fim"] = fim
        seen = set()
        for _ in range(max_paginas):
            page = self.extrato(**params)
            yield from page["dados"]["results"]
            cursor = page["resumo"].get("cursor")
            if not cursor:
                if page["dados"].get("next"):
                    raise BankingError("CURSOR_INVALIDO")
                return
            if cursor in seen:
                raise BankingError("CURSOR_REPETIDO")
            seen.add(cursor)
            params["cursor"] = cursor
        raise BankingError("LIMITE_DE_PAGINAS")

from .manager import BankingManager
