"""Contrato comum. Os nomes e os exemplos também alimentam os SDKs e testes."""

from dataclasses import dataclass
from typing import Annotated, Literal
from pydantic import BaseModel, ConfigDict, Field, create_model


class Input(BaseModel):
    model_config = ConfigDict(
        extra="forbid",
        strict=True,
        str_strip_whitespace=True,
        str_min_length=1,
        str_max_length=255,
        allow_inf_nan=False,
    )


def text(pattern):
    return Annotated[str, Field(pattern=pattern)]


Id = text(r"^[a-zA-Z0-9_-]{1,128}$")
Ref = text(r"^[a-zA-Z0-9_-]{1,40}$")
Day = text(r"^\d{4}-\d{2}-\d{2}$")
Time = text(r"^\d{4}-\d\d-\d\dT\d\d:\d\d:\d\dZ$")
Money = Annotated[int, Field(gt=0, le=999999999999)]
Code = text(r"^(?:[0-9]{44}|[0-9]{47,48})$")
Doc = text(r"^([0-9]{11}|[A-Z0-9]{12}[0-9]{2})$")
Key = Annotated[str, Field(min_length=1, max_length=77)]
Desc = Annotated[str, Field(min_length=1, max_length=80)]
Nat = Annotated[int, Field(gt=0, le=2147483647)]
Tx = text(r"^[a-zA-Z0-9]{26,35}$")
E2E = text(r"^E[0-9A-Za-z]{31}$")
Send = text(r"^[0-9A-Za-z]{1,35}$")
Cursor = Annotated[str, Field(max_length=4096)]
QR = Annotated[str, Field(min_length=20, max_length=2048)]
Method = Literal["CREDIT_CARD", "DEBIT_CARD", "PIX", "BOLETO"]


class Address(Input):
    rua: str
    numero: str
    bairro: str
    cidade: str
    uf: text(r"^[A-Z]{2}$")
    cep: text(r"^\d{8}$")


class Payer(Input):
    nome: str
    documento: Doc
    email: text(r"^[^@\s]+@[^@\s]+\.[^@\s]+$")
    endereco: Address


class Debtor(Input):
    nome: str
    documento: Doc


class Account(Input):
    agencia: text(r"^\d{1,10}$")
    numero: text(r"^\d{1,25}$")
    tipo: Literal["CHECKING_ACCOUNT", "SAVINGS_ACCOUNT", "PAYMENT_ACCOUNT"]


@dataclass(frozen=True)
class Operation:
    adapter: str
    scope: str
    model: type
    example: dict


OPS = {}
# Para cada campo, tipo, exemplo e, se opcional, valor padrão.
uid = "00000000-0000-4000-8000-000000000001"
ident = (Id, uid)
value = (Money, 15990)
desc = (Desc, "Mensalidade escolar")
ref = (Ref, "FAT-2027-001")
debtor = {"nome": "Cliente Exemplo", "documento": "00000000000"}
payer = dict(
    debtor,
    email="cliente@example.invalid",
    endereco=dict(
        rua="Rua Exemplo", numero="10", bairro="Centro", cidade="Salvador", uf="BA", cep="40000000"
    ),
)
due = (Day, "2030-06-10")
page = (Nat, 1, 1)
cursor = (Cursor, "cursor", None)
tx = (Tx, "VENDA00000000000000000000001")
e2e = (E2E, "E12345678202612140000Abcdefg1234")
refund = (Send, "Devolucao001")
send = (Send, "Pagamento001")
code = (Code, "0" * 44)
confirm = (bool, True)
qr = (QR, "000201010212SIMULADO-NAO-PAGAVEL")


def add(name, adapter="pluggy", scope="ler", **fields):
    model = create_model(
        "".join(p.title() for p in name.split("_")),
        __base__=Input,
        **{k: (v[0], v[2] if len(v) > 2 else ...) for k, v in fields.items()}
    )
    OPS[name] = Operation(adapter, scope, model, {k: v[1] for k, v in fields.items() if len(v) == 2})


add("capacidades", "local")
add("bancos", finalidade=(Literal["dados", "pix", "automatico", "agendado"], "dados", "dados"))
add("conectar", "pluggy", "conectar", usuario=ref, item_id=(Id, uid, None))
add("conexao", item_id=ident)
add("desconectar", "pluggy", "gerir", item_id=ident, confirmar=confirm)
add("consentimentos", item_id=ident)
add("consentimento", id=ident)
add("contas", item_id=ident, tipo=(Literal["BANK", "CREDIT"], "BANK", None), pagina=page)
add("cartoes", item_id=ident, pagina=page)
add("conta", conta_id=ident)
add("saldo", conta_id=ident)
add(
    "extrato",
    conta_id=ident,
    inicio=(Day, "2026-01-01", None),
    fim=(Day, "2026-01-31", None),
    cursor=cursor,
)
add("transacao", id=ident)
add("faturas", conta_id=ident, pagina=page)
add("fatura", id=ident)
add("investimentos", item_id=ident, cursor=cursor)
add("movimentos_investimento", id=ident, cursor=cursor)
add("emprestimos", item_id=ident)
add("identidade", item_id=ident)
add("instituicoes_recebedoras")
add("recebedores")
add(
    "criar_recebedor",
    "pluggy",
    "gerir",
    nome=(str, "Empresa Exemplo"),
    documento=(Doc, "00000000000000"),
    instituicao_id=ident,
    conta=(Account, dict(agencia="0001", numero="12345", tipo="CHECKING_ACCOUNT")),
)
request = dict(recebedor_id=ident, valor_centavos=value, descricao=desc, referencia=ref)
add("cobrar_open_finance", "pluggy", "cobrar", **request)
add("pagar_qr_open_finance", "pluggy", "iniciar", copia_cola=qr)
add(
    "iniciar_pagamento",
    "pluggy",
    "iniciar",
    solicitacao_id=ident,
    banco_id=(Nat, 601),
    cpf=(text(r"^\d{11}$"), "00000000000"),
    cnpj=(text(r"^\d{14}$"), "00000000000000", None),
)
add("solicitacao", id=ident)
add("intencao", id=ident)
add(
    "agendar_pix",
    "pluggy",
    "cobrar",
    **request,
    inicio=due,
    ocorrencias=(Annotated[int, Field(ge=2, le=60)], 3),
    frequencia=(Literal["DAILY", "MONTHLY", "WEEKLY"], "DAILY")
)
add("agendamentos", id=ident)
add("cancelar_agendamento", "pluggy", "gerir", id=ident, agenda_id=ident, confirmar=confirm)
add(
    "autorizar_pix_automatico",
    "pluggy",
    "cobrar",
    recebedor_id=ident,
    valor_centavos=value,
    descricao=desc,
    inicio=due,
    frequencia=(Literal["WEEKLY", "MONTHLY", "QUARTERLY", "SEMESTER", "YEARLY"], "MONTHLY"),
)
add(
    "cobrar_pix_automatico",
    "pluggy",
    "debitar",
    id=ident,
    valor_centavos=value,
    descricao=desc,
    data=due,
    referencia=ref,
    confirmar=confirm,
)
add("parcelas_pix_automatico", id=ident)
add("parcela_pix_automatico", id=ident, agenda_id=ident)
add("cancelar_pix_automatico", "pluggy", "gerir", id=ident, confirmar=confirm)
add("cancelar_parcela_pix", "pluggy", "gerir", id=ident, agenda_id=ident, confirmar=confirm)
add("conectar_boleto", "pluggy", "gerir", item_id=ident)
bill = dict(referencia=ref, valor_centavos=value, vencimento=due, pagador=(Payer, payer))
add("emitir_boleto_bancario", "pluggy", "cobrar", conexao_id=ident, **bill)
add("boleto_bancario", id=ident)
add("cancelar_boleto_bancario", "pluggy", "gerir", id=ident, confirmar=confirm)

add(
    "cobrar_pix",
    "pix",
    "cobrar",
    txid=tx,
    valor_centavos=value,
    descricao=desc,
    expiracao=(Nat, 3600, 3600),
    devedor=(Debtor, debtor, None),
)
add(
    "cobrar_pix_vencimento",
    "pix",
    "cobrar",
    txid=tx,
    valor_centavos=value,
    descricao=desc,
    vencimento=due,
    devedor=(Debtor, debtor),
)
kind = (Literal["cob", "cobv"], "cob", "cob")
add("cobranca_pix", "pix", txid=tx, tipo=kind)
add("cancelar_pix", "pix", "gerir", txid=tx, tipo=kind, confirmar=confirm)
add(
    "pix_recebidos",
    "pix",
    inicio=(Time, "2026-01-01T00:00:00Z"),
    fim=(Time, "2026-01-02T00:00:00Z"),
    pagina=(Annotated[int, Field(ge=0)], 0, 0),
    txid=(text(r"^[0-9A-Za-z]{1,35}$"), "PEDIDO123", None),
)
add("pix_recebido", "pix", e2eid=e2e)
add(
    "devolver_pix",
    "pix",
    "debitar",
    e2eid=e2e,
    devolucao_id=refund,
    valor_centavos=value,
    confirmar=confirm,
)
add("devolucao_pix", "pix", e2eid=e2e, devolucao_id=refund)
add("configurar_webhook_pix", "pix", "gerir", confirmar=confirm)
add("webhook_pix", "pix")
add("qr_pix", "efi_pix", localizacao_id=(Nat, 123))
add(
    "enviar_pix",
    "efi_pix",
    "debitar",
    envio_id=send,
    destino=(Key, "destino@example.invalid"),
    valor_centavos=value,
    descricao=desc,
    confirmar=confirm,
)
add("pix_enviado", "efi_pix", envio_id=send)
add("consultar_codigo", "efi_contas", codigo=code)
add(
    "pagar_boleto",
    "efi_contas",
    "debitar",
    codigo=code,
    valor_centavos=value,
    data=due,
    descricao=desc,
    comprovacao=(text(r"^[0-9a-f]{64}$"), "0" * 64),
    confirmar=confirm,
)
add("pagamento_boleto", "efi_contas", id=ident)
add("agendar_pix_unico", "pluggy", "cobrar", **request, data=due)
charge = dict(referencia=ref, valor_centavos=value, descricao=desc)
inst = (Annotated[int, Field(ge=1, le=18)], 6, 1)
add("cobrar_credito", "pagbank", "cobrar", **charge, parcelas=inst)
add("cobrar_debito", "pagbank", "cobrar", **charge)
add("link_boleto", "pagbank", "cobrar", **charge)
add(
    "checkout",
    "pagbank",
    "cobrar",
    **charge,
    meios=(
        Annotated[list[Method], Field(min_length=1, max_length=4)],
        ["CREDIT_CARD", "DEBIT_CARD", "PIX", "BOLETO"],
    ),
    parcelas=inst
)
add("consultar_checkout", "pagbank", id=ident)
add("inativar_checkout", "pagbank", "gerir", id=ident, confirmar=confirm)
add("ativar_checkout", "pagbank", "gerir", id=ident, confirmar=confirm)
add("emitir_boleto", "pagbank", "cobrar", **bill, descricao=desc)
add("pedido", "pagbank", id=ident)
add("cobranca", "pagbank", id=ident)
add("estornar", "pagbank", "debitar", id=ident, valor_centavos=value, confirmar=confirm)

add("asaas_cliente", "asaas", "gerir", nome=(Desc, debtor["nome"]), documento=(Doc, debtor["documento"]), referencia=ref)
add("asaas_cobrar", "asaas", "cobrar", **charge, cliente_id=(Id,"cus_exemplo"), vencimento=due,
    meio=(Literal["PIX","BOLETO","CREDIT_CARD","UNDEFINED"],"PIX"))
add("asaas_cobranca", "asaas", id=ident)
add("asaas_qr_pix", "asaas", id=ident)
add("asaas_linha_digitavel", "asaas", id=ident)
add("asaas_cancelar", "asaas", "gerir", id=ident, confirmar=confirm)
add("mercado_pago_checkout","mercado_pago","cobrar",**charge)
add("mercado_pago_preferencia","mercado_pago",id=ident)
add("mercado_pago_pagamento","mercado_pago",id=ident)
add("cora_boleto","cora","cobrar",**bill,descricao=desc)
add("cora_consultar","cora",id=ident)
add("inter_boleto","inter_cobranca","cobrar",**bill)
add("inter_consultar","inter_cobranca",id=ident)
