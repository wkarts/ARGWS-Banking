"""Respostas fictícias sem tráfego externo. Não gera documentos pagáveis."""

from hashlib import sha256
from .catalog import uid


def simulate(op, d, req, key):
    i = (
        d.get("id")
        or d.get("txid")
        or d.get("envio_id")
        or "demo-" + sha256((key or op).encode()).hexdigest()[:12]
    )
    if op in ("asaas_cobrar","asaas_cobranca"):
        return dict(id=i, invoiceUrl="https://example.invalid/asaas/@demoid", status="PENDING")
    if op == "asaas_qr_pix":
        return dict(payload="SIMULADO-SEM-VALOR")
    if op == "asaas_linha_digitavel":
        return dict(identificationField="SIMULADO-SEM-VALOR")
    if op in ("mercado_pago_checkout","mercado_pago_preferencia"):
        return dict(id=i, init_point="https://example.invalid/mercadopago/@demoid")
    if op in ("inter_boleto","inter_consultar"):
        return dict(codigoSolicitacao=i)
    if op in ("cora_boleto","cora_consultar"):
        return dict(id=i,status="OPEN")
    if op == "bancos":
        return {
            "results": [
                {
                    "id": 601,
                    "name": "Banco Simulado A",
                    "isOpenFinance": True,
                    "supportsPaymentInitiation": True,
                    "supportsAutomaticPix": True,
                    "supportsScheduledPayments": True,
                    "products": ["ACCOUNTS", "CREDIT_CARDS", "TRANSACTIONS"],
                },
                {
                    "id": 602,
                    "name": "Banco Simulado B",
                    "isOpenFinance": True,
                    "products": ["ACCOUNTS"],
                },
            ]
        }
    if op == "conectar":
        return {"accessToken": "DEMO-SEM-VALIDADE", "itemId": uid}
    if op == "conexao":
        return {
            "id": d["item_id"],
            "status": "UPDATED",
            "connector": {"id": 601, "isOpenFinance": True},
        }
    if op in ("consentimento", "consentimentos"):
        record = {"id": i, "status": "AUTHORISED"}
        return {"results": [record]} if op.endswith("s") else record
    if op in ("contas", "conta", "cartoes", "saldo"):
        record = {
            "id": d.get("conta_id", uid),
            "balance": 520.10,
            "currencyCode": "BRL",
            "type": req.params.get("type", "BANK"),
        }
        if record["type"] == "CREDIT":
            record.update(subtype="CREDIT_CARD", creditData={"availableCreditLimit": 400})
        return {"results": [record]} if op in ("contas", "cartoes") else record
    if op in ("extrato", "faturas", "investimentos", "emprestimos", "movimentos_investimento"):
        return {
            "results": [{"id": uid, "amount": 159.9, "description": "Exemplo", "currencyCode": "BRL"}],
            "next": None,
        }
    if op in ("cobrar_credito", "cobrar_debito", "link_boleto", "checkout", "consultar_checkout"):
        return {
            "id": i,
            "status": "ACTIVE",
            "payment_methods": (req.body or {}).get("payment_methods", []),
            "links": [{"rel": "PAY", "href": "https://example.invalid/pagar/" + i}],
        }
    if op in ("emitir_boleto", "pedido"):
        return {
            "id": i,
            "charges": [
                {
                    "id": "CHAR_" + i,
                    "status": "WAITING",
                    "payment_method": {
                        "type": "BOLETO",
                        "boleto": {"barcode": "SIMULADO", "formatted_barcode": "SEM VALOR BANCARIO"},
                    },
                    "links": [
                        {"media": "application/pdf", "href": "https://example.invalid/" + i + ".pdf"}
                    ],
                }
            ],
        }
    if op in ("emitir_boleto_bancario", "boleto_bancario"):
        return {"id": i, "status": "OPEN", "digitableLine": "SIMULADO"}
    if op in ("cobrar_pix", "cobrar_pix_vencimento", "cobranca_pix", "qr_pix"):
        return {"txid": i, "status": "ATIVA", "pixCopiaECola": "SIMULADO-SEM-VALOR", "loc": {"id": 123}}
    if op == "consultar_codigo":
        return {
            "codBarras": d["codigo"],
            "beneficiario": {"nome": "Empresa Exemplo"},
            "valores": {"final": 15990},
        }
    if op in ("pagamento_boleto", "pagar_boleto"):
        return {"idPagamento": i, "status": "PROCESSANDO"}
    if op in (
        "cobrar_open_finance",
        "agendar_pix",
        "agendar_pix_unico",
        "autorizar_pix_automatico",
        "pagar_qr_open_finance",
        "solicitacao",
    ):
        return {"id": i, "paymentUrl": "https://example.invalid/of/" + i, "status": "CREATED"}
    if op in ("iniciar_pagamento", "intencao"):
        return {
            "id": i,
            "consentUrl": "https://example.invalid/consent/" + i,
            "status": "CONSENT_AWAITING_AUTHORIZATION",
        }
    return {"id": i, "status": "SIMULADO"}
