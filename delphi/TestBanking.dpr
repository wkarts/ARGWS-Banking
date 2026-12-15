program TestBanking;
{$APPTYPE CONSOLE}
uses SysUtils, ArgwsJson, ArgwsBanking;
var Bank: TArgwsBanking; Proof: string; Count: Integer;
procedure Verify(const Op, Response: string);
var J: TBankNode;
begin
  J := ParseBankJSON(Response);
  try
    if (J.Get('operacao')<>Op) or (J.Get('ambiente')<>'demo') then
      raise Exception.Create('Resposta invalida em '+Op);
    if Op='consultar_codigo' then Proof := J.Get('resumo.comprovacao');
    Inc(Count);
  finally J.Free; end;
end;
begin
  if BankHash('abc')<>'ba7816bf8f01cfea414140de5dae2223b00361a396177a9cb410ff61f20015ad' then raise Exception.Create('SHA256');
  if BankBase64('client:secret')<>'Y2xpZW50OnNlY3JldA==' then raise Exception.Create('Base64');
  Bank := TArgwsBanking.Create(nil);
  try
    Verify('capacidades', Bank.Capacidades);
    Verify('bancos', Bank.Bancos('{}'));
    Verify('conectar', Bank.Conectar('{"usuario":"FAT-2027-001"}', 'teste-00000000000-conectar'));
    Verify('conexao', Bank.Conexao('{"item_id":"00000000-0000-4000-8000-000000000001"}'));
    Verify('desconectar', Bank.Desconectar('{"item_id":"00000000-0000-4000-8000-000000000001","confirmar":true}', 'teste-00000000000-desconectar'));
    Verify('consentimentos', Bank.Consentimentos('{"item_id":"00000000-0000-4000-8000-000000000001"}'));
    Verify('consentimento', Bank.Consentimento('{"id":"00000000-0000-4000-8000-000000000001"}'));
    Verify('contas', Bank.Contas('{"item_id":"00000000-0000-4000-8000-000000000001"}'));
    Verify('cartoes', Bank.Cartoes('{"item_id":"00000000-0000-4000-8000-000000000001"}'));
    Verify('conta', Bank.Conta('{"conta_id":"00000000-0000-4000-8000-000000000001"}'));
    Verify('saldo', Bank.Saldo('{"conta_id":"00000000-0000-4000-8000-000000000001"}'));
    Verify('extrato', Bank.Extrato('{"conta_id":"00000000-0000-4000-8000-000000000001"}'));
    Verify('transacao', Bank.Transacao('{"id":"00000000-0000-4000-8000-000000000001"}'));
    Verify('faturas', Bank.Faturas('{"conta_id":"00000000-0000-4000-8000-000000000001"}'));
    Verify('fatura', Bank.Fatura('{"id":"00000000-0000-4000-8000-000000000001"}'));
    Verify('investimentos', Bank.Investimentos('{"item_id":"00000000-0000-4000-8000-000000000001"}'));
    Verify('movimentos_investimento', Bank.MovimentosInvestimento('{"id":"00000000-0000-4000-8000-000000000001"}'));
    Verify('emprestimos', Bank.Emprestimos('{"item_id":"00000000-0000-4000-8000-000000000001"}'));
    Verify('identidade', Bank.Identidade('{"item_id":"00000000-0000-4000-8000-000000000001"}'));
    Verify('instituicoes_recebedoras', Bank.InstituicoesRecebedoras);
    Verify('recebedores', Bank.Recebedores);
    Verify('criar_recebedor', Bank.CriarRecebedor('{"nome":"Empresa Exemplo","documento":"00000000000000","instituicao_id":"00000000-0000-4000-8000-000000000001","conta":{' +
      '"agencia":"0001","numero":"12345","tipo":"CHECKING_ACCOUNT"}}', 'teste-00000000000-criar_recebedor'));
    Verify('cobrar_open_finance', Bank.CobrarOpenFinance('{"recebedor_id":"00000000-0000-4000-8000-000000000001","valor_centavos":15990,"descricao":"Mensalidade escolar","referen' +
      'cia":"FAT-2027-001"}', 'teste-00000000000-cobrar_open_finance'));
    Verify('pagar_qr_open_finance', Bank.PagarQrOpenFinance('{"copia_cola":"000201010212SIMULADO-NAO-PAGAVEL"}', 'teste-00000000000-pagar_qr_open_finance'));
    Verify('iniciar_pagamento', Bank.IniciarPagamento('{"solicitacao_id":"00000000-0000-4000-8000-000000000001","banco_id":601,"cpf":"00000000000"}', 'teste-00000000000-iniciar_pagamento'));
    Verify('solicitacao', Bank.Solicitacao('{"id":"00000000-0000-4000-8000-000000000001"}'));
    Verify('intencao', Bank.Intencao('{"id":"00000000-0000-4000-8000-000000000001"}'));
    Verify('agendar_pix', Bank.AgendarPix('{"recebedor_id":"00000000-0000-4000-8000-000000000001","valor_centavos":15990,"descricao":"Mensalidade escolar","referen' +
      'cia":"FAT-2027-001","inicio":"2030-06-10","ocorrencias":3,"frequencia":"DAILY"}', 'teste-00000000000-agendar_pix'));
    Verify('agendamentos', Bank.Agendamentos('{"id":"00000000-0000-4000-8000-000000000001"}'));
    Verify('cancelar_agendamento', Bank.CancelarAgendamento('{"id":"00000000-0000-4000-8000-000000000001","agenda_id":"00000000-0000-4000-8000-000000000001","confirmar":true}', 'teste-00000000000-cancelar_agendamento'));
    Verify('autorizar_pix_automatico', Bank.AutorizarPixAutomatico('{"recebedor_id":"00000000-0000-4000-8000-000000000001","valor_centavos":15990,"descricao":"Mensalidade escolar","inicio"' +
      ':"2030-06-10","frequencia":"MONTHLY"}', 'teste-00000000000-autorizar_pix_automatico'));
    Verify('cobrar_pix_automatico', Bank.CobrarPixAutomatico('{"id":"00000000-0000-4000-8000-000000000001","valor_centavos":15990,"descricao":"Mensalidade escolar","data":"2030-06-10' +
      '","referencia":"FAT-2027-001","confirmar":true}', 'teste-00000000000-cobrar_pix_automatico'));
    Verify('parcelas_pix_automatico', Bank.ParcelasPixAutomatico('{"id":"00000000-0000-4000-8000-000000000001"}'));
    Verify('parcela_pix_automatico', Bank.ParcelaPixAutomatico('{"id":"00000000-0000-4000-8000-000000000001","agenda_id":"00000000-0000-4000-8000-000000000001"}'));
    Verify('cancelar_pix_automatico', Bank.CancelarPixAutomatico('{"id":"00000000-0000-4000-8000-000000000001","confirmar":true}', 'teste-00000000000-cancelar_pix_automatico'));
    Verify('cancelar_parcela_pix', Bank.CancelarParcelaPix('{"id":"00000000-0000-4000-8000-000000000001","agenda_id":"00000000-0000-4000-8000-000000000001","confirmar":true}', 'teste-00000000000-cancelar_parcela_pix'));
    Verify('conectar_boleto', Bank.ConectarBoleto('{"item_id":"00000000-0000-4000-8000-000000000001"}', 'teste-00000000000-conectar_boleto'));
    Verify('emitir_boleto_bancario', Bank.EmitirBoletoBancario('{"conexao_id":"00000000-0000-4000-8000-000000000001","referencia":"FAT-2027-001","valor_centavos":15990,"vencimento":"20' +
      '30-06-10","pagador":{"nome":"Cliente Exemplo","documento":"00000000000","email":"cliente@example.invalid","endereco":{"r' +
      'ua":"Rua Exemplo","numero":"10","bairro":"Centro","cidade":"Salvador","uf":"BA","cep":"40000000"}}}', 'teste-00000000000-emitir_boleto_bancario'));
    Verify('boleto_bancario', Bank.BoletoBancario('{"id":"00000000-0000-4000-8000-000000000001"}'));
    Verify('cancelar_boleto_bancario', Bank.CancelarBoletoBancario('{"id":"00000000-0000-4000-8000-000000000001","confirmar":true}', 'teste-00000000000-cancelar_boleto_bancario'));
    Verify('cobrar_pix', Bank.CobrarPix('{"txid":"ARGWS00000000000000000000001","valor_centavos":15990,"descricao":"Mensalidade escolar"}', 'teste-00000000000-cobrar_pix'));
    Verify('cobrar_pix_vencimento', Bank.CobrarPixVencimento('{"txid":"ARGWS00000000000000000000001","valor_centavos":15990,"descricao":"Mensalidade escolar","vencimento":"2030-06-10' +
      '","devedor":{"nome":"Cliente Exemplo","documento":"00000000000"}}', 'teste-00000000000-cobrar_pix_vencimento'));
    Verify('cobranca_pix', Bank.CobrancaPix('{"txid":"ARGWS00000000000000000000001"}'));
    Verify('cancelar_pix', Bank.CancelarPix('{"txid":"ARGWS00000000000000000000001","confirmar":true}', 'teste-00000000000-cancelar_pix'));
    Verify('pix_recebidos', Bank.PixRecebidos('{"inicio":"2026-01-01T00:00:00Z","fim":"2026-01-02T00:00:00Z"}'));
    Verify('pix_recebido', Bank.PixRecebido('{"e2eid":"E12345678202612140000Abcdefg1234"}'));
    Verify('devolver_pix', Bank.DevolverPix('{"e2eid":"E12345678202612140000Abcdefg1234","devolucao_id":"Devolucao001","valor_centavos":15990,"confirmar":true}', 'teste-00000000000-devolver_pix'));
    Verify('devolucao_pix', Bank.DevolucaoPix('{"e2eid":"E12345678202612140000Abcdefg1234","devolucao_id":"Devolucao001"}'));
    Verify('configurar_webhook_pix', Bank.ConfigurarWebhookPix('{"confirmar":true}', 'teste-00000000000-configurar_webhook_pix'));
    Verify('webhook_pix', Bank.WebhookPix);
    Verify('qr_pix', Bank.QrPix('{"localizacao_id":123}'));
    Verify('enviar_pix', Bank.EnviarPix('{"envio_id":"Pagamento001","destino":"destino@example.invalid","valor_centavos":15990,"descricao":"Mensalidade escolar",' +
      '"confirmar":true}', 'teste-00000000000-enviar_pix'));
    Verify('pix_enviado', Bank.PixEnviado('{"envio_id":"Pagamento001"}'));
    Verify('consultar_codigo', Bank.ConsultarCodigo('{"codigo":"00000000000000000000000000000000000000000000"}'));
    Verify('pagar_boleto', Bank.PagarBoleto(StringReplace('{"codigo":"00000000000000000000000000000000000000000000","valor_centavos":15990,"data":"2030-06-10","descricao":"Mensali' +
      'dade escolar","comprovacao":"0000000000000000000000000000000000000000000000000000000000000000","confirmar":true}','0000000000000000000000000000000000000000000000000000000000000000',Proof,[]), 'teste-00000000000-pagar_boleto'));
    Verify('pagamento_boleto', Bank.PagamentoBoleto('{"id":"00000000-0000-4000-8000-000000000001"}'));
    Verify('agendar_pix_unico', Bank.AgendarPixUnico('{"recebedor_id":"00000000-0000-4000-8000-000000000001","valor_centavos":15990,"descricao":"Mensalidade escolar","referen' +
      'cia":"FAT-2027-001","data":"2030-06-10"}', 'teste-00000000000-agendar_pix_unico'));
    Verify('cobrar_credito', Bank.CobrarCredito('{"referencia":"FAT-2027-001","valor_centavos":15990,"descricao":"Mensalidade escolar"}', 'teste-00000000000-cobrar_credito'));
    Verify('cobrar_debito', Bank.CobrarDebito('{"referencia":"FAT-2027-001","valor_centavos":15990,"descricao":"Mensalidade escolar"}', 'teste-00000000000-cobrar_debito'));
    Verify('link_boleto', Bank.LinkBoleto('{"referencia":"FAT-2027-001","valor_centavos":15990,"descricao":"Mensalidade escolar"}', 'teste-00000000000-link_boleto'));
    Verify('checkout', Bank.Checkout('{"referencia":"FAT-2027-001","valor_centavos":15990,"descricao":"Mensalidade escolar","meios":["CREDIT_CARD","DEBIT_CARD' +
      '","PIX","BOLETO"]}', 'teste-00000000000-checkout'));
    Verify('consultar_checkout', Bank.ConsultarCheckout('{"id":"00000000-0000-4000-8000-000000000001"}'));
    Verify('inativar_checkout', Bank.InativarCheckout('{"id":"00000000-0000-4000-8000-000000000001","confirmar":true}', 'teste-00000000000-inativar_checkout'));
    Verify('ativar_checkout', Bank.AtivarCheckout('{"id":"00000000-0000-4000-8000-000000000001","confirmar":true}', 'teste-00000000000-ativar_checkout'));
    Verify('emitir_boleto', Bank.EmitirBoleto('{"referencia":"FAT-2027-001","valor_centavos":15990,"vencimento":"2030-06-10","pagador":{"nome":"Cliente Exemplo","docum' +
      'ento":"00000000000","email":"cliente@example.invalid","endereco":{"rua":"Rua Exemplo","numero":"10","bairro":"Centro","c' +
      'idade":"Salvador","uf":"BA","cep":"40000000"}},"descricao":"Mensalidade escolar"}', 'teste-00000000000-emitir_boleto'));
    Verify('pedido', Bank.Pedido('{"id":"00000000-0000-4000-8000-000000000001"}'));
    Verify('cobranca', Bank.Cobranca('{"id":"00000000-0000-4000-8000-000000000001"}'));
    Verify('estornar', Bank.Estornar('{"id":"00000000-0000-4000-8000-000000000001","valor_centavos":15990,"confirmar":true}', 'teste-00000000000-estornar'));
    Verify('asaas_cliente', Bank.AsaasCliente('{"nome":"Cliente Exemplo","documento":"00000000000","referencia":"FAT-2027-001"}', 'teste-00000000000-asaas_cliente'));
    Verify('asaas_cobrar', Bank.AsaasCobrar('{"referencia":"FAT-2027-001","valor_centavos":15990,"descricao":"Mensalidade escolar","cliente_id":"cus_exemplo","vencim' +
      'ento":"2030-06-10","meio":"PIX"}', 'teste-00000000000-asaas_cobrar'));
    Verify('asaas_cobranca', Bank.AsaasCobranca('{"id":"00000000-0000-4000-8000-000000000001"}'));
    Verify('asaas_qr_pix', Bank.AsaasQrPix('{"id":"00000000-0000-4000-8000-000000000001"}'));
    Verify('asaas_linha_digitavel', Bank.AsaasLinhaDigitavel('{"id":"00000000-0000-4000-8000-000000000001"}'));
    Verify('asaas_cancelar', Bank.AsaasCancelar('{"id":"00000000-0000-4000-8000-000000000001","confirmar":true}', 'teste-00000000000-asaas_cancelar'));
    Verify('mercado_pago_checkout', Bank.MercadoPagoCheckout('{"referencia":"FAT-2027-001","valor_centavos":15990,"descricao":"Mensalidade escolar"}', 'teste-00000000000-mercado_pago_checkout'));
    Verify('mercado_pago_preferencia', Bank.MercadoPagoPreferencia('{"id":"00000000-0000-4000-8000-000000000001"}'));
    Verify('mercado_pago_pagamento', Bank.MercadoPagoPagamento('{"id":"00000000-0000-4000-8000-000000000001"}'));
    Verify('cora_boleto', Bank.CoraBoleto('{"referencia":"FAT-2027-001","valor_centavos":15990,"vencimento":"2030-06-10","pagador":{"nome":"Cliente Exemplo","docum' +
      'ento":"00000000000","email":"cliente@example.invalid","endereco":{"rua":"Rua Exemplo","numero":"10","bairro":"Centro","c' +
      'idade":"Salvador","uf":"BA","cep":"40000000"}},"descricao":"Mensalidade escolar"}', 'teste-00000000000-cora_boleto'));
    Verify('cora_consultar', Bank.CoraConsultar('{"id":"00000000-0000-4000-8000-000000000001"}'));
    Verify('inter_boleto', Bank.InterBoleto('{"referencia":"FAT-2027-001","valor_centavos":15990,"vencimento":"2030-06-10","pagador":{"nome":"Cliente Exemplo","docum' +
      'ento":"00000000000","email":"cliente@example.invalid","endereco":{"rua":"Rua Exemplo","numero":"10","bairro":"Centro","c' +
      'idade":"Salvador","uf":"BA","cep":"40000000"}}}', 'teste-00000000000-inter_boleto'));
    Verify('inter_consultar', Bank.InterConsultar('{"id":"00000000-0000-4000-8000-000000000001"}'));
    Writeln(Count, ' operacoes OK');
  finally Bank.Free; end;
end.
