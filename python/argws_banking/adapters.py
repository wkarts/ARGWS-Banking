"""Conversão do contrato público para requisições dos provedores."""

import hashlib
import json
from datetime import date, datetime
from urllib.parse import quote
from dataclasses import dataclass


class Error(Exception):
    def __init__(self, code, http=422, upstream=None):
        self.code, self.http, self.upstream = code, http, upstream
        self.status = http
        super().__init__(code)


def ensure(condition, code="PARAMETRO_INVALIDO", http=422):
    if not condition:
        raise Error(code, http)


def canonical(obj):
    return json.dumps(
        obj, sort_keys=True, ensure_ascii=False, separators=(",", ":"), allow_nan=False
    ).encode()


def brl(n):
    return f"{n//100}.{n%100:02}"


@dataclass
class Request:
    method: str
    path: str
    body: dict | None = None
    params: dict | None = None


def get(path, **params):
    return Request("GET", path, params={k: v for k, v in params.items() if v is not None})


def post(path, **body):
    return Request("POST", path, body or None)


def proof(data):
    return hashlib.sha256(canonical(data)).hexdigest()


def normalize(op, result):
    meta = {}
    if not isinstance(result, dict):
        return meta
    for field, target in (("invoiceUrl","url_pagamento"),("init_point","url_pagamento"),("identificationField","linha_digitavel"),("bankSlipUrl","pdf")):
        if result.get(field):
            meta[target] = result[field]
    if op == "asaas_qr_pix" and result.get("payload"):
        meta["copia_cola"] = result["payload"]
    if op == "consultar_codigo":
        meta["comprovacao"] = proof(result)
    if result.get("paymentUrl"):
        meta["url_pagamento"] = result["paymentUrl"]
    if result.get("consentUrl"):
        meta["url_consentimento"] = result["consentUrl"]
    if "pixCopiaECola" in result or "qrcode" in result:
        meta["copia_cola"] = result.get("pixCopiaECola") or result.get("qrcode")
    if op in ("checkout", "link_boleto", "cobrar_credito", "cobrar_debito", "consultar_checkout"):
        for link in result.get("links") or []:
            if link.get("rel") == "PAY":
                meta["url_pagamento"] = link["href"]
    if op in ("pedido", "emitir_boleto", "cobranca"):
        for charge in result.get("charges") or [result]:
            boleto = (charge.get("payment_method") or {}).get("boleto")
            if boleto:
                meta["linha_digitavel"] = boleto.get("formatted_barcode")
                meta["codigo_barras"] = boleto.get("barcode")
                for link in charge.get("links") or []:
                    if link.get("media") == "application/pdf" or link.get("href", "").lower().endswith(
                        ".pdf"
                    ):
                        meta["pdf"] = link["href"]
    if op in ("extrato", "investimentos", "movimentos_investimento") and result.get("next"):
        from urllib.parse import parse_qs, urlsplit

        meta["cursor"] = parse_qs(urlsplit(result["next"]).query).get("after", [None])[0]
    return meta


import re


def validate(spec, v):
    t = spec["type"]
    if t == "object":
        props = spec["properties"]
        ensure(
            type(v) == dict
            and not v.keys() - props.keys()
            and set(spec.get("required", [])) <= v.keys(),
            "CAMPOS_INVALIDOS",
        )
        out = {}
        for k, rule in props.items():
            val = v[k] if k in v else rule.get("default")
            if val is not None:
                out[k] = validate(rule, val)
            else:
                ensure(k not in v, "VALOR_NULO")
        return out
    if t == "array":
        ensure(type(v) == list and spec["minItems"] <= len(v) <= spec["maxItems"])
        return [validate(spec["items"], x) for x in v]
    if t == "integer":
        ensure(
            type(v) == int
            and v >= spec.get("minimum", spec.get("exclusiveMinimum", -1) + 1)
            and v <= spec.get("maximum", 2**63 - 1)
        )
    if t == "boolean":
        ensure(type(v) == bool)
    if t == "string":
        ensure(
            type(v) == str
            and spec.get("minLength", 1) <= len(v) <= spec.get("maxLength", 255)
            and v == v.strip()
            and not re.search(r"[\x00-\x1f]", v)
            and ("pattern" not in spec or re.fullmatch(spec["pattern"], v, flags=re.ASCII))
            and ("enum" not in spec or v in spec["enum"])
        )
    return v


def prepare(name, s, d, c):
    ensure(d.get("confirmar", True) is True, "CONFIRMACAO_NECESSARIA")
    for k in ("inicio", "fim", "data", "vencimento"):
        if k in d:
            try:
                datetime.fromisoformat(d[k].replace("Z", "+00:00"))
            except ValueError:
                raise Error("DATA_INVALIDA") from None
    if "inicio" in d and "fim" in d:
        ensure(d["inicio"] <= d["fim"], "PERIODO_INVALIDO")
    if name == "emitir_boleto":
        ensure(d["valor_centavos"] >= 20)
    if name in (
        "cobrar_pix",
        "cobrar_pix_vencimento",
        "enviar_pix",
        "configurar_webhook_pix",
        "webhook_pix",
    ):
        ensure(c.get("pix_key"), "CHAVE_PIX_AUSENTE")
    if name == "configurar_webhook_pix":
        ensure(c.get("webhook"), "WEBHOOK_AUSENTE")
    if name == "iniciar_pagamento" and c["mode"] == "sandbox":
        ensure(d["banco_id"] == 600)
    n = d.get("valor_centavos", 0)
    ctx = dict(
        sandbox=c["mode"] == "sandbox",
        amount=n / 100,
        brl=brl(n),
        pixkey=c.get("pix_key"),
        webhook=c.get("webhook"),
        redirect=c.get("redirect"),
        callbacks=c.get("callbacks"),
        instruction="Referente a " + d.get("referencia", ""),
        accttype=d.get("tipo", "BANK"),
    )
    if c.get("webhook"):
        ctx["hooks"] = [c["webhook"]]
    if "finalidade" in d:
        ctx[d["finalidade"]] = True
    if "pagador" in d:
        cpf = len(d["pagador"]["documento"]) == 11
        ctx.update(doc_type="CPF" if cpf else "CNPJ", person_type="FISICA" if cpf else "JURIDICA")
        a = d["pagador"]["endereco"]
        ctx["street"] = a["rua"] + ", " + a["numero"]
    if "devedor" in d:
        x = d["devedor"]
        doc = x["documento"]
        ctx["debtor"] = {"nome": x["nome"], "cpf" if len(doc) == 11 else "cnpj": doc}
    if name == "agendar_pix":
        day = date.fromisoformat(d["inicio"])
        if d["frequencia"] == "WEEKLY":
            ctx["weekday"] = "MONDAY TUESDAY WEDNESDAY THURSDAY FRIDAY SATURDAY SUNDAY".split()[
                day.weekday()
            ]
        if d["frequencia"] == "MONTHLY":
            ctx["monthday"] = day.day
    if s["path"] == "/checkouts":
        methods = d.get("meios") or [s["payment_method"]]
        ensure(len(methods) == len(set(methods)))
        ensure(
            "DEBIT_CARD" not in methods or c.get("debit_enabled") is True, "DEBITO_NAO_HABILITADO", 403
        )
        ctx["methods"] = [dict(type=m) for m in methods]
        if "CREDIT_CARD" in methods:
            ctx["installments"] = [
                dict(
                    type="CREDIT_CARD",
                    config_options=[dict(option="INSTALLMENTS_LIMIT", value=str(d["parcelas"]))],
                )
            ]
        else:
            ensure(d.get("parcelas", 1) == 1)

    def expand(obj):
        if isinstance(obj, dict):
            return {k: w for k, v in obj.items() if (w := expand(v)) is not None}
        if isinstance(obj, list):
            return [expand(i) for i in obj]
        if isinstance(obj, str):
            if obj.startswith("$"):
                cur = d
                for k in obj[1:].split("."):
                    cur = cur.get(k)
                return cur
            if obj.startswith("@"):
                return ctx.get(obj[1:])
            if obj.startswith("#"):
                return obj[1:].replace("@demoid", ctx["demoid"])
        return obj

    path = re.sub(
        r"\{(\w+)\}",
        lambda m: quote(str(ctx["pixkey"] if m[1] == "pixkey" else d[m[1]]), safe=""),
        s["path"],
    )

    def demo(id):
        ctx["demoid"] = id
        return expand(s["demo"])

    return Request(s["method"], path, expand(s["body"]), expand(s["query"])), demo
