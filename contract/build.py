from .routes import R, NO_SANDBOX
from .catalog import OPS
from .demo import simulate
from types import SimpleNamespace
import json, re


def shape(schema, defs):
    if "$ref" in schema:
        return shape(defs[schema["$ref"].split("/")[-1]], defs)
    out = {k: v for k, v in schema.items() if k not in ("title", "$defs", "additionalProperties")}
    if out["type"] == "object":
        out["properties"] = {k: shape(v, defs) for k, v in out["properties"].items()}
    if out["type"] == "string":
        out.setdefault("maxLength", 255)
        out.setdefault("minLength", 1)
    return out


def build():
    assert set(R) == set(OPS)
    result = {}
    for name, spec in OPS.items():
        rule = R[name].copy()
        schema = spec.model.model_json_schema()
        rule.update(
            input=shape(schema, schema.get("$defs", {})),
            scope=spec.scope,
            adapter=spec.adapter,
            sandbox=spec.adapter != "efi_contas" and name not in NO_SANDBOX,
        )
        d = dict(spec.example, id="@demoid")
        if "txid" in d:
            d["txid"] = "@demoid"
        if "conta_id" in d:
            d["conta_id"] = "$conta_id"
        if "item_id" in d:
            d["item_id"] = "$item_id"
        if "codigo" in d:
            d["codigo"] = "$codigo"
        mock = simulate(
            name,
            d,
            SimpleNamespace(params={"type": "CREDIT"} if name == "cartoes" else {}, body={}),
            None,
        )
        if "payment_methods" in mock:
            mock["payment_methods"] = "@methods"
        if name == "contas":
            mock["results"][0]["type"] = "@accttype"

        def convert(o):
            if isinstance(o, dict):
                return {k: convert(v) for k, v in o.items()}
            if isinstance(o, list):
                return [convert(v) for v in o]
            if isinstance(o, str) and "@demoid" in o and o != "@demoid":
                return "#" + o
            return o

        rule["demo"] = convert(mock)
        result[name] = rule
    from pathlib import Path
    result["capacidades"]["providers"] = json.loads(Path(__file__).with_name("providers.json").read_text())
    channels = {
        "pix": ["cobrar_pix", "cobrar_pix_vencimento", "asaas_cobrar"],
        "boleto": ["emitir_boleto", "link_boleto", "emitir_boleto_bancario", "asaas_cobrar", "inter_boleto", "cora_boleto"],
        "credito": ["cobrar_credito", "asaas_cobrar"],
        "debito": ["cobrar_debito"],
        "checkout": ["checkout", "mercado_pago_checkout"],
    }
    assert all(result[op]["scope"] == "cobrar" for ops in channels.values() for op in ops)
    result["capacidades"]["channels"] = channels
    return result
