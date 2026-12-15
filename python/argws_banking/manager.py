"""Uma instância por empresa e ambiente. Não troca de conta após erro."""
import hashlib
import os
from pathlib import Path
import re
from threading import RLock

from . import Banking, CATALOG
from .adapters import ensure
from .pix_local import PixLocal


class BankingManager:
    def __init__(self, directory=None):
        self._directory = Path(directory).resolve() if directory else None
        self._accounts = {}
        self._defaults = {}
        self._pins = {}
        self._mode = None
        self._lock = RLock()

    def register(self, account, routes, config=None, *, enabled=True, **options):
        with self._lock:
            ensure(re.fullmatch("[a-zA-Z0-9_-]{1,64}", account), "CONTA_INVALIDA")
            ensure(account not in self._accounts, "CONTA_DUPLICADA", 409)
            mode = "demo" if config is None else config["mode"]
            ensure(self._mode in (None, mode), "AMBIENTES_DIFERENTES")
            if config is not None:
                ensure(config["profile"] == account, "PERFIL_DIFERENTE")
                ensure(self._directory and self._directory.is_dir(), "DIRETORIO_ROTEAMENTO")
            ensure(type(enabled) is bool and type(routes) is dict and routes, "ROTAS_INVALIDAS")
            client = Banking(config, **options)
            allowed = CATALOG["capacidades"]["channels"]
            try:
                for channel, op in routes.items():
                    ensure(op in allowed.get(channel, []) and client._enabled(op), "ROTA_INVALIDA")
            except Exception:
                client.close()
                raise
            self._accounts[account] = (client, dict(routes), enabled)
            self._mode = mode

    def register_pix(self, account, client: PixLocal, *, enabled=True):
        with self._lock:
            ensure(isinstance(account, str) and re.fullmatch("[a-zA-Z0-9_-]{1,64}", account), "CONTA_INVALIDA")
            ensure(isinstance(client, PixLocal) and type(enabled) is bool, "CONTA_INVALIDA")
            ensure(account not in self._accounts, "CONTA_DUPLICADA", 409)
            ensure(self._mode in (None, "live"), "AMBIENTES_DIFERENTES")
            ensure(self._directory is None or self._directory.is_dir(), "DIRETORIO_ROTEAMENTO")
            self._accounts[account] = (client, {"pix": "pix_copia_cola"}, enabled)
            self._mode = "live"

    def pix_copia_cola(self, valor_centavos, txid, account=None):
        with self._lock:
            client = self._accounts[self._select("pix", account)][0]
            ensure(isinstance(client, PixLocal), "CONTA_PIX_LOCAL_NECESSARIA")
            return client.copia_cola(valor_centavos, txid)

    def set_enabled(self, account, enabled):
        with self._lock:
            ensure(account in self._accounts and type(enabled) is bool, "CONTA_INVALIDA")
            client, routes, _ = self._accounts[account]
            self._accounts[account] = (client, routes, enabled)

    def accounts(self):
        with self._lock:
            return [{"id": a, "enabled": active, "routes": dict(r)}
                    for a, (_, r, active) in self._accounts.items()]

    def set_default(self, channel, account):
        with self._lock:
            self._select(channel, account)
            self._defaults[channel] = account

    def _select(self, channel, account):
        candidates = [a for a, (_, routes, active) in self._accounts.items() if active and channel in routes]
        if account is None:
            account = self._defaults.get(channel)
        if account is None:
            ensure(candidates, "SEM_CONTA_HABILITADA", 403)
            ensure(len(candidates) == 1, "INFORME_A_CONTA", 409)
            account = candidates[0]
        ensure(account in candidates, "CONTA_OU_MEIO_INDISPONIVEL", 403)
        return account

    def _pin(self, key, target):
        ensure(re.fullmatch("[a-zA-Z0-9_-]{16,64}", key), "CHAVE_IDEMPOTENCIA_INVALIDA")
        digest = hashlib.sha256((self._mode + ":" + key).encode()).hexdigest()
        if self._mode == "demo" or self._directory is None:
            previous = self._pins.setdefault(digest, target)
        else:
            path = self._directory / (digest + ".route")
            try:
                with path.open("x", encoding="ascii") as f:
                    f.write(target)
                    f.flush()
                    os.fsync(f.fileno())
                previous = target
            except FileExistsError:
                previous = path.read_text(encoding="ascii")
        ensure(previous == target, "CHAVE_VINCULADA_A_OUTRA_ROTA", 409)

    def charge(self, channel, data, key, account=None):
        with self._lock:
            account = self._select(channel, account)
            client, routes, _ = self._accounts[account]
            op = routes[channel]
            data = dict(data)
            if op == "pix_copia_cola":
                ensure(set(data) == {"valor_centavos", "txid"})
                code = self.pix_copia_cola(data["valor_centavos"], data["txid"], account)
                self._pin(key, f"{account}:{channel}:{op}:" + hashlib.sha256(code.encode("ascii")).hexdigest())
                return dict(conta=account, meio=channel, operacao=op, ambiente="local",
                            resumo=dict(copia_cola=code), dados=dict(data, status="AGUARDANDO_PAGAMENTO"))
            if op == "asaas_cobrar":
                method = {"pix":"PIX","boleto":"BOLETO","credito":"CREDIT_CARD"}[channel]
                ensure(data.get("meio", method) == method, "MEIO_DIVERGENTE")
                data["meio"] = method
            self._pin(key, f"{account}:{channel}:{op}")
        result = client._call(op, data, key)
        return dict(result, conta=account, meio=channel)

    def close(self):
        with self._lock:
            for client, _, _ in self._accounts.values():
                if not isinstance(client, PixLocal):
                    client.close()
            self._accounts.clear()
            self._defaults.clear()

    def __enter__(self):
        return self

    def __exit__(self, *args):
        self.close()
