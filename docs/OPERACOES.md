# Operações por adaptador

Os argumentos seguem o contrato em `contrato.json`. Campos opcionais terminam em ?. Para operações de escrita, passe a chave de idempotência separadamente.

| Python | PHP | Delphi | Adaptador | Permissão | Campos |
|---|---|---|---|---|---|
| capacidades | capacidades | Capacidades | local | ler | — |
| bancos | bancos | Bancos | pluggy | ler | finalidade? |
| conectar | conectar | Conectar | pluggy | conectar | usuario, item_id? |
| conexao | conexao | Conexao | pluggy | ler | item_id |
| desconectar | desconectar | Desconectar | pluggy | gerir | item_id, confirmar |
| consentimentos | consentimentos | Consentimentos | pluggy | ler | item_id |
| consentimento | consentimento | Consentimento | pluggy | ler | id |
| contas | contas | Contas | pluggy | ler | item_id, tipo?, pagina? |
| cartoes | cartoes | Cartoes | pluggy | ler | item_id, pagina? |
| conta | conta | Conta | pluggy | ler | conta_id |
| saldo | saldo | Saldo | pluggy | ler | conta_id |
| extrato | extrato | Extrato | pluggy | ler | conta_id, inicio?, fim?, cursor? |
| transacao | transacao | Transacao | pluggy | ler | id |
| faturas | faturas | Faturas | pluggy | ler | conta_id, pagina? |
| fatura | fatura | Fatura | pluggy | ler | id |
| investimentos | investimentos | Investimentos | pluggy | ler | item_id, cursor? |
| movimentos_investimento | movimentosInvestimento | MovimentosInvestimento | pluggy | ler | id, cursor? |
| emprestimos | emprestimos | Emprestimos | pluggy | ler | item_id |
| identidade | identidade | Identidade | pluggy | ler | item_id |
| instituicoes_recebedoras | instituicoesRecebedoras | InstituicoesRecebedoras | pluggy | ler | — |
| recebedores | recebedores | Recebedores | pluggy | ler | — |
| criar_recebedor | criarRecebedor | CriarRecebedor | pluggy | gerir | nome, documento, instituicao_id, conta |
| cobrar_open_finance | cobrarOpenFinance | CobrarOpenFinance | pluggy | cobrar | recebedor_id, valor_centavos, descricao, referencia |
| pagar_qr_open_finance | pagarQrOpenFinance | PagarQrOpenFinance | pluggy | iniciar | copia_cola |
| iniciar_pagamento | iniciarPagamento | IniciarPagamento | pluggy | iniciar | solicitacao_id, banco_id, cpf, cnpj? |
| solicitacao | solicitacao | Solicitacao | pluggy | ler | id |
| intencao | intencao | Intencao | pluggy | ler | id |
| agendar_pix | agendarPix | AgendarPix | pluggy | cobrar | recebedor_id, valor_centavos, descricao, referencia, inicio, ocorrencias, frequencia |
| agendamentos | agendamentos | Agendamentos | pluggy | ler | id |
| cancelar_agendamento | cancelarAgendamento | CancelarAgendamento | pluggy | gerir | id, agenda_id, confirmar |
| autorizar_pix_automatico | autorizarPixAutomatico | AutorizarPixAutomatico | pluggy | cobrar | recebedor_id, valor_centavos, descricao, inicio, frequencia |
| cobrar_pix_automatico | cobrarPixAutomatico | CobrarPixAutomatico | pluggy | debitar | id, valor_centavos, descricao, data, referencia, confirmar |
| parcelas_pix_automatico | parcelasPixAutomatico | ParcelasPixAutomatico | pluggy | ler | id |
| parcela_pix_automatico | parcelaPixAutomatico | ParcelaPixAutomatico | pluggy | ler | id, agenda_id |
| cancelar_pix_automatico | cancelarPixAutomatico | CancelarPixAutomatico | pluggy | gerir | id, confirmar |
| cancelar_parcela_pix | cancelarParcelaPix | CancelarParcelaPix | pluggy | gerir | id, agenda_id, confirmar |
| conectar_boleto | conectarBoleto | ConectarBoleto | pluggy | gerir | item_id |
| emitir_boleto_bancario | emitirBoletoBancario | EmitirBoletoBancario | pluggy | cobrar | conexao_id, referencia, valor_centavos, vencimento, pagador |
| boleto_bancario | boletoBancario | BoletoBancario | pluggy | ler | id |
| cancelar_boleto_bancario | cancelarBoletoBancario | CancelarBoletoBancario | pluggy | gerir | id, confirmar |
| cobrar_pix | cobrarPix | CobrarPix | pix | cobrar | txid, valor_centavos, descricao, expiracao?, devedor? |
| cobrar_pix_vencimento | cobrarPixVencimento | CobrarPixVencimento | pix | cobrar | txid, valor_centavos, descricao, vencimento, devedor |
| cobranca_pix | cobrancaPix | CobrancaPix | pix | ler | txid, tipo? |
| cancelar_pix | cancelarPix | CancelarPix | pix | gerir | txid, tipo?, confirmar |
| pix_recebidos | pixRecebidos | PixRecebidos | pix | ler | inicio, fim, pagina?, txid? |
| pix_recebido | pixRecebido | PixRecebido | pix | ler | e2eid |
| devolver_pix | devolverPix | DevolverPix | pix | debitar | e2eid, devolucao_id, valor_centavos, confirmar |
| devolucao_pix | devolucaoPix | DevolucaoPix | pix | ler | e2eid, devolucao_id |
| configurar_webhook_pix | configurarWebhookPix | ConfigurarWebhookPix | pix | gerir | confirmar |
| webhook_pix | webhookPix | WebhookPix | pix | ler | — |
| qr_pix | qrPix | QrPix | efi_pix | ler | localizacao_id |
| enviar_pix | enviarPix | EnviarPix | efi_pix | debitar | envio_id, destino, valor_centavos, descricao, confirmar |
| pix_enviado | pixEnviado | PixEnviado | efi_pix | ler | envio_id |
| consultar_codigo | consultarCodigo | ConsultarCodigo | efi_contas | ler | codigo |
| pagar_boleto | pagarBoleto | PagarBoleto | efi_contas | debitar | codigo, valor_centavos, data, descricao, comprovacao, confirmar |
| pagamento_boleto | pagamentoBoleto | PagamentoBoleto | efi_contas | ler | id |
| agendar_pix_unico | agendarPixUnico | AgendarPixUnico | pluggy | cobrar | recebedor_id, valor_centavos, descricao, referencia, data |
| cobrar_credito | cobrarCredito | CobrarCredito | pagbank | cobrar | referencia, valor_centavos, descricao, parcelas? |
| cobrar_debito | cobrarDebito | CobrarDebito | pagbank | cobrar | referencia, valor_centavos, descricao |
| link_boleto | linkBoleto | LinkBoleto | pagbank | cobrar | referencia, valor_centavos, descricao |
| checkout | checkout | Checkout | pagbank | cobrar | referencia, valor_centavos, descricao, meios, parcelas? |
| consultar_checkout | consultarCheckout | ConsultarCheckout | pagbank | ler | id |
| inativar_checkout | inativarCheckout | InativarCheckout | pagbank | gerir | id, confirmar |
| ativar_checkout | ativarCheckout | AtivarCheckout | pagbank | gerir | id, confirmar |
| emitir_boleto | emitirBoleto | EmitirBoleto | pagbank | cobrar | referencia, valor_centavos, vencimento, pagador, descricao |
| pedido | pedido | Pedido | pagbank | ler | id |
| cobranca | cobranca | Cobranca | pagbank | ler | id |
| estornar | estornar | Estornar | pagbank | debitar | id, valor_centavos, confirmar |
| asaas_cliente | asaasCliente | AsaasCliente | asaas | gerir | nome, documento, referencia |
| asaas_cobrar | asaasCobrar | AsaasCobrar | asaas | cobrar | referencia, valor_centavos, descricao, cliente_id, vencimento, meio |
| asaas_cobranca | asaasCobranca | AsaasCobranca | asaas | ler | id |
| asaas_qr_pix | asaasQrPix | AsaasQrPix | asaas | ler | id |
| asaas_linha_digitavel | asaasLinhaDigitavel | AsaasLinhaDigitavel | asaas | ler | id |
| asaas_cancelar | asaasCancelar | AsaasCancelar | asaas | gerir | id, confirmar |
| mercado_pago_checkout | mercadoPagoCheckout | MercadoPagoCheckout | mercado_pago | cobrar | referencia, valor_centavos, descricao |
| mercado_pago_preferencia | mercadoPagoPreferencia | MercadoPagoPreferencia | mercado_pago | ler | id |
| mercado_pago_pagamento | mercadoPagoPagamento | MercadoPagoPagamento | mercado_pago | ler | id |
| cora_boleto | coraBoleto | CoraBoleto | cora | cobrar | referencia, valor_centavos, vencimento, pagador, descricao |
| cora_consultar | coraConsultar | CoraConsultar | cora | ler | id |
| inter_boleto | interBoleto | InterBoleto | inter_cobranca | cobrar | referencia, valor_centavos, vencimento, pagador |
| inter_consultar | interConsultar | InterConsultar | inter_cobranca | ler | id |
