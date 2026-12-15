"""Fonte única das rotas e dos corpos HTTP. Referências $ leem os campos do pedido.
@ nomeia transformações locais implementadas em cada linguagem."""

R = {}


def route(name, method, path, body=None, **query):
    R[name] = dict(method=method, path=path, query=query, body=body)


def read(name, path, **query):
    route(name, "GET", path, None, **query)


def post(name, path, /, **body):
    route(name, "POST", path, body or None)


route("capacidades", "LOCAL", "")
read(
    "bancos",
    "/connectors",
    sandbox="@sandbox",
    isOpenFinance="@dados",
    supportsPaymentInitiation="@pix",
    supportsAutomaticPix="@automatico",
    supportsScheduledPayments="@agendado",
)
post(
    "conectar",
    "/connect_token",
    options=dict(clientUserId="$usuario", avoidDuplicates=True, webhookUrl="@webhook"),
    itemId="$item_id",
)
read("conexao", "/items/{item_id}")
route("desconectar", "DELETE", "/items/{item_id}")
read("consentimentos", "/consents", itemId="$item_id")
read("consentimento", "/consents/{id}")
read("contas", "/accounts", itemId="$item_id", type="$tipo", page="$pagina")
read("cartoes", "/accounts", itemId="$item_id", type="CREDIT", page="$pagina")
read("conta", "/accounts/{conta_id}")
read("saldo", "/accounts/{conta_id}/balance")
read(
    "extrato",
    "/v2/transactions",
    accountId="$conta_id",
    dateFrom="$inicio",
    dateTo="$fim",
    after="$cursor",
)
read("transacao", "/transactions/{id}")
read("faturas", "/bills", accountId="$conta_id", page="$pagina")
read("fatura", "/bills/{id}")
read("investimentos", "/v2/investments", itemId="$item_id", after="$cursor")
read("movimentos_investimento", "/v2/investments/{id}/transactions", after="$cursor")
read("emprestimos", "/loans", itemId="$item_id")
read("identidade", "/identity", itemId="$item_id")
rec = "/payments/recipients"
read("instituicoes_recebedoras", rec + "/institutions")
read("recebedores", rec)
post(
    "criar_recebedor",
    rec,
    name="$nome",
    taxNumber="$documento",
    paymentInstitutionId="$instituicao_id",
    account=dict(branch="$conta.agencia", number="$conta.numero", type="$conta.tipo"),
)
pr = "/payments/requests"
pi = "/payments/intents"
auto = pr + "/{id}/automatic-pix"
bill = dict(
    amount="@amount",
    recipientId="$recebedor_id",
    clientPaymentId="$referencia",
    description="$descricao",
    isSandbox="@sandbox",
    callbackUrls="@callbacks",
)
post("cobrar_open_finance", pr, **bill)
post("pagar_qr_open_finance", pr + "/pix-qr", pixQrCode="$copia_cola", isSandbox="@sandbox")
post(
    "iniciar_pagamento",
    pi,
    paymentRequestId="$solicitacao_id",
    connectorId="$banco_id",
    parameters=dict(cpf="$cpf", cnpj="$cnpj"),
    isSandbox="@sandbox",
)
read("solicitacao", pr + "/{id}")
read("intencao", pi + "/{id}")
post(
    "agendar_pix",
    pr,
    **bill,
    schedule=dict(
        type="$frequencia",
        startDate="$inicio",
        occurrences="$ocorrencias",
        dayOfWeek="@weekday",
        dayOfMonth="@monthday",
    ),
)
post("agendar_pix_unico", pr, **bill, schedule=dict(type="SINGLE", date="$data"))
read("agendamentos", pr + "/{id}/schedules")
post("cancelar_agendamento", pr + "/{id}/schedules/{agenda_id}/cancel")
post(
    "autorizar_pix_automatico",
    pr + "/automatic-pix",
    recipientId="$recebedor_id",
    fixedAmount="@amount",
    startDate="$inicio",
    interval="$frequencia",
    description="$descricao",
    isSandbox="@sandbox",
)
post(
    "cobrar_pix_automatico",
    auto + "/schedule",
    amount="@amount",
    date="$data",
    clientPaymentId="$referencia",
    description="$descricao",
)
read("parcelas_pix_automatico", auto + "/schedules")
read("parcela_pix_automatico", auto + "/schedules/{agenda_id}")
post("cancelar_pix_automatico", auto + "/cancel")
post("cancelar_parcela_pix", auto + "/schedules/{agenda_id}/cancel")
post("conectar_boleto", "/boleto-connections/from-item", itemId="$item_id")
post(
    "emitir_boleto_bancario",
    "/boletos",
    boletoConnectionId="$conexao_id",
    boleto=dict(
        seuNumero="$referencia",
        amount="@amount",
        dueDate="$vencimento",
        payer=dict(
            taxNumber="$pagador.documento",
            name="$pagador.nome",
            addressState="$pagador.endereco.uf",
            addressZipCode="$pagador.endereco.cep",
            addressCity="$pagador.endereco.cidade",
            addressStreet="@street",
        ),
    ),
)
read("boleto_bancario", "/boletos/{id}")
post("cancelar_boleto_bancario", "/boletos/{id}/cancel")
pix = dict(
    valor=dict(original="@brl"), chave="@pixkey", solicitacaoPagador="$descricao", devedor="@debtor"
)
route("cobrar_pix", "PUT", "/cob/{txid}", dict(pix, calendario={"expiracao": "$expiracao"}))
route(
    "cobrar_pix_vencimento",
    "PUT",
    "/cobv/{txid}",
    dict(pix, calendario={"dataDeVencimento": "$vencimento"}),
)
read("cobranca_pix", "/{tipo}/{txid}")
route("cancelar_pix", "PATCH", "/{tipo}/{txid}", dict(status="REMOVIDA_PELO_USUARIO_RECEBEDOR"))
read(
    "pix_recebidos",
    "/pix",
    inicio="$inicio",
    fim="$fim",
    txid="$txid",
    **{"paginacao.paginaAtual": "$pagina"},
)
read("pix_recebido", "/pix/{e2eid}")
refund = "/pix/{e2eid}/devolucao/{devolucao_id}"
route("devolver_pix", "PUT", refund, dict(valor="@brl"))
read("devolucao_pix", refund)
route("configurar_webhook_pix", "PUT", "/webhook/{pixkey}", dict(webhookUrl="@webhook"))
read("webhook_pix", "/webhook/{pixkey}")
read("qr_pix", "/loc/{localizacao_id}/qrcode")
route(
    "enviar_pix",
    "PUT",
    "/v3/gn/pix/{envio_id}",
    dict(
        valor="@brl",
        pagador=dict(chave="@pixkey", infoPagador="$descricao"),
        favorecido=dict(chave="$destino"),
    ),
)
read("pix_enviado", "/v2/gn/pix/enviados/id-envio/{envio_id}")
read("consultar_codigo", "/v1/codBarras/{codigo}")
post(
    "pagar_boleto",
    "/v1/codBarras/{codigo}",
    valor="$valor_centavos",
    dataPagamento="$data",
    descricao="$descricao",
)
read("pagamento_boleto", "/v1/{id}")
order = dict(
    reference_id="$referencia",
    items=[
        dict(reference_id="$referencia", name="$descricao", quantity=1, unit_amount="$valor_centavos")
    ],
)
for n, method in [
    ("cobrar_credito", "CREDIT_CARD"),
    ("cobrar_debito", "DEBIT_CARD"),
    ("link_boleto", "BOLETO"),
    ("checkout", None),
]:
    post(
        n,
        "/checkouts",
        **order,
        payment_methods="@methods",
        payment_methods_configs="@installments",
        payment_notification_urls="@hooks",
        redirect_url="@redirect",
    )
    if method:
        R[n]["payment_method"] = method
read("consultar_checkout", "/checkouts/{id}")
post("inativar_checkout", "/checkouts/{id}/inactivate")
post("ativar_checkout", "/checkouts/{id}/activate")
customer = dict(name="$pagador.nome", tax_id="$pagador.documento", email="$pagador.email")
address = dict(
    street="$pagador.endereco.rua",
    number="$pagador.endereco.numero",
    locality="$pagador.endereco.bairro",
    city="$pagador.endereco.cidade",
    region_code="$pagador.endereco.uf",
    country="BRA",
    postal_code="$pagador.endereco.cep",
)
slip = dict(
    due_date="$vencimento",
    holder=dict(customer, address=address),
    template="COBRANCA",
    days_until_expiration="1",
    instruction_lines=dict(line_1="@instruction", line_2="Pague ate o vencimento"),
)
post(
    "emitir_boleto",
    "/orders",
    **order,
    customer=customer,
    notification_urls="@hooks",
    charges=[
        dict(
            reference_id="$referencia",
            description="$descricao",
            amount=dict(value="$valor_centavos", currency="BRL"),
            payment_method=dict(type="BOLETO", boleto=slip),
        )
    ],
)
read("pedido", "/orders/{id}")
read("cobranca", "/charges/{id}")
post("estornar", "/charges/{id}/cancel", amount={"value": "$valor_centavos"})

NO_SANDBOX = {
    "conectar_boleto",
    "emitir_boleto_bancario",
    "cancelar_boleto_bancario",
    "desconectar",
    "criar_recebedor",
    "cancelar_pix_automatico",
    "cancelar_parcela_pix",
    "cancelar_agendamento",
    "cobrar_pix_automatico",
}

post("asaas_cliente","/customers",name="$nome",cpfCnpj="$documento",externalReference="$referencia")
post("asaas_cobrar","/payments",customer="$cliente_id",billingType="$meio",value="@amount",
     dueDate="$vencimento",description="$descricao",externalReference="$referencia")
read("asaas_cobranca","/payments/{id}")
read("asaas_qr_pix","/payments/{id}/pixQrCode")
read("asaas_linha_digitavel","/payments/{id}/identificationField")
route("asaas_cancelar","DELETE","/payments/{id}")
post("mercado_pago_checkout","/checkout/preferences",external_reference="$referencia",
     items=[dict(id="$referencia", title="$descricao", quantity=1,currency_id="BRL",unit_price="@amount")],
     notification_url="@webhook")
read("mercado_pago_preferencia","/checkout/preferences/{id}")
read("mercado_pago_pagamento","/v1/payments/{id}")
post("cora_boleto","/v2/invoices",code="$referencia",
     customer=dict(name="$pagador.nome",email="$pagador.email",
                   document=dict(identity="$pagador.documento", type="@doc_type"),
                   address=dict(street="$pagador.endereco.rua",number="$pagador.endereco.numero",
                                district="$pagador.endereco.bairro",city="$pagador.endereco.cidade",
                                state="$pagador.endereco.uf",zip_code="$pagador.endereco.cep")),
     services=[dict(name="$descricao",description="$descricao", amount="$valor_centavos")],
     payment_terms=dict(due_date="$vencimento"))
read("cora_consultar","/v2/invoices/{id}")
post("inter_boleto","/cobrancas",seuNumero="$referencia",valorNominal="@amount",dataVencimento="$vencimento",
     numDiasAgenda=0,formasRecebimento=["BOLETO","PIX"],
     pagador=dict(cpfCnpj="$pagador.documento",tipoPessoa="@person_type",nome="$pagador.nome",
                  endereco="$pagador.endereco.rua",numero="$pagador.endereco.numero",bairro="$pagador.endereco.bairro",
                  cidade="$pagador.endereco.cidade",uf="$pagador.endereco.uf",cep="$pagador.endereco.cep",
                  email="$pagador.email"))
read("inter_consultar","/cobrancas/{id}")
