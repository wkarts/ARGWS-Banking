"""Reconstrói os métodos nativos e o contrato a partir do catálogo."""

import sys, json
from pathlib import Path

ROOT = Path(__file__).resolve().parent

from contract.catalog import OPS
from contract.build import build


def write(path, s):
    (ROOT / path).write_text(s, encoding="utf-8")


def pretty(obj):
    return json.dumps(obj, ensure_ascii=False, indent=2) + "\n"


py = ['"""Gerado por generate.py."""', "class Operations:"]
php = ["<?php", "declare(strict_types=1);", r"namespace Argws\Banking;", "", "trait Operations", "{"]
decl = []
impl = []
docs = [
    "# Operações por adaptador",
    "",
    "Os argumentos seguem o contrato em `contrato.json`. Campos opcionais terminam em ?. Para operações de escrita, passe a chave de idempotência separadamente.",
    "",
    "| Python | PHP | Delphi | Adaptador | Permissão | Campos |",
    "|---|---|---|---|---|---|",
]
catalog = build()
samples = {}
for name, spec in OPS.items():
    caps = "".join(i.title() for i in name.split("_"))
    camel = caps[0].lower() + caps[1:]
    fields = spec.model.model_fields
    mutation = spec.scope != "ler"
    args = ["self"]
    if fields or mutation:
        args.append("*")
    if mutation:
        args.append("chave: str")
    props = spec.model.model_json_schema()["properties"]
    for k, v in fields.items():
        tp = {"integer": "int", "string": "str", "boolean": "bool", "array": "list[str]"}.get(
            props[k].get("type"), "dict"
        )
        if not v.is_required() and v.default is None:
            tp += " | None"
        args.append(k + ": " + tp + ("" if v.is_required() else " = " + repr(v.default)))
    py += [
        "",
        f"    def {name}({', '.join(args)}) -> dict:",
        "        data = {" + ", ".join(repr(k) + ": " + k for k in fields) + "}",
    ]
    py.append(
        f"        return self._call('{name}', {{k: v for k, v in data.items() if v is not None}}"
        + (", chave" if mutation else "")
        + ")"
    )
    optional = all(not f.is_required() for f in fields.values())
    p_args = "array $dados" + (" = []" if optional else "") + (", string $chave" if mutation else "")
    php += [
        "",
        f"    public function {camel}({p_args}): array",
        "    {",
        f"        return $this->call('{name}', $dados" + (", $chave" if mutation else "") + ");",
        "    }",
    ]
    sig = (
        caps
        + (
            "(const ADados, AChave: string)"
            if mutation
            else ("(const ADados: string)" if fields else "")
        )
        + ": string;"
    )
    decl.append("    function " + sig)
    impl += [
        "function TArgwsBanking." + sig,
        "begin",
        f"  Result := CallAPI('{name}', "
        + ("ADados" if fields else "'{}'")
        + ", "
        + ("AChave" if mutation else "''")
        + ");",
        "end;",
        "",
    ]
    docs.append(
        "| "
        + " | ".join(
            [
                name,
                camel,
                caps,
                spec.adapter,
                spec.scope,
                ", ".join(k + ("" if v.is_required() else "?") for k, v in fields.items()) or "—",
            ]
        )
        + " |"
    )
    samples[name] = dict(php=camel, delphi=caps, escrita=mutation, dados=spec.example)
write("python/argws_banking/operations.py", "\n".join(py) + "\n")
write("php/src/Operations.php", "\n".join(php + ["}"]) + "\n")
write("delphi/Argws.Methods.inc", "\n".join(decl) + "\n")
write("delphi/Argws.Operations.inc", "\n".join(impl) + "\n")
write("docs/OPERACOES.md", "\n".join(docs) + "\n")
write("docs/contrato.json", pretty(catalog))
write("examples/operacoes.json", pretty(samples))
vcl = ["function ExamplesJSON: string;", "begin", "  Result := '';"]
examples = json.dumps({k: dict(v, adaptador=catalog[k]["adapter"]) for k,v in samples.items()}, ensure_ascii=True, separators=(",", ":"))
for i in range(0,len(examples),160):
    vcl.append("  Result := Result + '" + examples[i:i+160].replace("'", "''") + "';")
write("delphi/Argws.Examples.inc", "\n".join(vcl + ["end;", ""]))

compact = json.dumps(catalog, ensure_ascii=True, separators=(",", ":"))
write("php/src/contract.json", compact)
write("python/argws_banking/contract.json", compact)
lines = ["function CatalogJSON: string;", "begin", "  Result := '';"]
for i in range(0, len(compact), 160):
    lines.append("  Result := Result + '" + compact[i : i + 160].replace("'", "''") + "';")
write("delphi/Argws.Catalog.inc", "\n".join(lines + ["end;", ""]))
suite = [
    "program TestBanking;",
    "{$APPTYPE CONSOLE}",
    "uses SysUtils, ArgwsJson, ArgwsBanking;",
    "var Bank: TArgwsBanking; Proof: string; Count: Integer;",
    "procedure Verify(const Op, Response: string);",
    "var J: TBankNode;",
    "begin",
    "  J := ParseBankJSON(Response);",
    "  try",
    "    if (J.Get('operacao')<>Op) or (J.Get('ambiente')<>'demo') then",
    "      raise Exception.Create('Resposta invalida em '+Op);",
    "    if Op='consultar_codigo' then Proof := J.Get('resumo.comprovacao');",
    "    Inc(Count);",
    "  finally J.Free; end;",
    "end;",
    "begin",
    "  if BankHash('abc')<>'ba7816bf8f01cfea414140de5dae2223b00361a396177a9cb410ff61f20015ad' then raise Exception.Create('SHA256');",
    "  if BankBase64('client:secret')<>'Y2xpZW50OnNlY3JldA==' then raise Exception.Create('Base64');",
    "  Bank := TArgwsBanking.Create(nil);",
    "  try",
]
for op, s in samples.items():
    args = []
    if OPS[op].model.model_fields:
        raw = json.dumps(s["dados"], ensure_ascii=True, separators=(",", ":"))
        value = " +\n      ".join(
            "'" + raw[i : i + 120].replace("'", "''") + "'" for i in range(0, len(raw), 120)
        )
        if op == "pagar_boleto":
            value = "StringReplace(" + value + ",'" + "0" * 64 + "',Proof,[])"
        args.append(value)
    if s["escrita"]:
        args.append("'teste-00000000000-" + op + "'")
    suite.append(
        "    Verify('"
        + op
        + "', Bank."
        + s["delphi"]
        + ("(" + ", ".join(args) + ")" if args else "")
        + ");"
    )
suite += ["    Writeln(Count, ' operacoes OK');", "  finally Bank.Free; end;", "end."]
write("delphi/TestBanking.dpr", "\n".join(suite) + "\n")
