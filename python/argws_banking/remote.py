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
        if kind == "asaas":
            self.base = "https://api-sandbox.asaas.com/v3" if sandbox else "https://api.asaas.com/v3"
        elif kind == "mercado_pago":
            self.base = "https://api.mercadopago.com"
        elif kind == "pagbank":
            self.base = "https://" + ("sandbox." if sandbox else "") + "api.pagseguro.com"
        elif kind == "pluggy":
            self.base = "https://api.pluggy.ai"
        else:
            if kind == "efi_contas":
                ensure(not sandbox, "EFI_CONTAS_SEM_SANDBOX", 403)
                self.base = "https://pagarcontas.api.efipay.com.br"
                self.auth = self.base + "/v1/oauth/token"
            elif kind in ("pix","efi_pix") and c.get("provider") == "efi":
                self.base = "https://pix" + ("-h" if sandbox else "") + ".api.efipay.com.br"
                self.auth = self.base + "/oauth/token"
            else:
                ensure(kind in ("pix","inter_cobranca","cora"), "PROVEDOR_DESCONHECIDO")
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
        if self.kind == "asaas":
            return {"access_token": os.environ[c["token_env"]], "User-Agent":"ARGWS-Banking"}
        if self.kind == "mercado_pago":
            token = os.environ[c["token_env"]]
            ensure(c["mode"] != "sandbox" or token.startswith("TEST-"), "TOKEN_DE_TESTE_OBRIGATORIO")
            return {"Authorization":"Bearer " + token}
        if self.kind == "pagbank":
            return {"Authorization": "Bearer " + os.environ[c["token_env"]]}
        with self.lock:
            if time.monotonic() >= self.until:
                style = c.get("auth_style","basic") if self.kind != "pluggy" else "basic"
                user = os.environ[c["client_env"]]
                secret = os.environ[c["secret_env"]] if style != "client" else None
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
                    if style in ("body","client"):
                        data["client_id"] = user
                        if style == "body":
                            data["client_secret"] = secret
                    else:
                        opt["auth"] = (user, secret)
                    info = self._request("POST", self.auth, **opt)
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
        params = dict(req.params or {})
        bank = self.c.get("provider") if self.kind == "pix" else self.kind
        if bank == "bb":
            params["gw-dev-app-key"] = os.environ[self.c["app_key_env"]]
        if bank == "sicoob":
            headers["client_id"] = os.environ[self.c["client_env"]]
        if bank in ("inter","inter_cobranca") and self.c.get("account"):
            headers["x-conta-corrente"] = self.c["account"]
        if bank == "cora" and key:
            headers["Idempotency-Key"] = key
        options = {"headers": headers, "params": params}
        if req.body is not None:
            options["json"] = req.body
        try:
            return self._request(req.method, base + req.path, **options)
        except Error as e:
            if e.upstream == 401:
                self.until = 0
            raise
