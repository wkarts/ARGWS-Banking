function TArgwsBanking.Capacidades: string;
begin
  Result := CallAPI('capacidades', '{}', '');
end;

function TArgwsBanking.Bancos(const ADados: string): string;
begin
  Result := CallAPI('bancos', ADados, '');
end;

function TArgwsBanking.Conectar(const ADados, AChave: string): string;
begin
  Result := CallAPI('conectar', ADados, AChave);
end;

function TArgwsBanking.Conexao(const ADados: string): string;
begin
  Result := CallAPI('conexao', ADados, '');
end;

function TArgwsBanking.Desconectar(const ADados, AChave: string): string;
begin
  Result := CallAPI('desconectar', ADados, AChave);
end;

function TArgwsBanking.Consentimentos(const ADados: string): string;
begin
  Result := CallAPI('consentimentos', ADados, '');
end;

function TArgwsBanking.Consentimento(const ADados: string): string;
begin
  Result := CallAPI('consentimento', ADados, '');
end;

function TArgwsBanking.Contas(const ADados: string): string;
begin
  Result := CallAPI('contas', ADados, '');
end;

function TArgwsBanking.Cartoes(const ADados: string): string;
begin
  Result := CallAPI('cartoes', ADados, '');
end;

function TArgwsBanking.Conta(const ADados: string): string;
begin
  Result := CallAPI('conta', ADados, '');
end;

function TArgwsBanking.Saldo(const ADados: string): string;
begin
  Result := CallAPI('saldo', ADados, '');
end;

function TArgwsBanking.Extrato(const ADados: string): string;
begin
  Result := CallAPI('extrato', ADados, '');
end;

function TArgwsBanking.Transacao(const ADados: string): string;
begin
  Result := CallAPI('transacao', ADados, '');
end;

function TArgwsBanking.Faturas(const ADados: string): string;
begin
  Result := CallAPI('faturas', ADados, '');
end;

function TArgwsBanking.Fatura(const ADados: string): string;
begin
  Result := CallAPI('fatura', ADados, '');
end;

function TArgwsBanking.Investimentos(const ADados: string): string;
begin
  Result := CallAPI('investimentos', ADados, '');
end;

function TArgwsBanking.MovimentosInvestimento(const ADados: string): string;
begin
  Result := CallAPI('movimentos_investimento', ADados, '');
end;

function TArgwsBanking.Emprestimos(const ADados: string): string;
begin
  Result := CallAPI('emprestimos', ADados, '');
end;

function TArgwsBanking.Identidade(const ADados: string): string;
begin
  Result := CallAPI('identidade', ADados, '');
end;

function TArgwsBanking.InstituicoesRecebedoras: string;
begin
  Result := CallAPI('instituicoes_recebedoras', '{}', '');
end;

function TArgwsBanking.Recebedores: string;
begin
  Result := CallAPI('recebedores', '{}', '');
end;

function TArgwsBanking.CriarRecebedor(const ADados, AChave: string): string;
begin
  Result := CallAPI('criar_recebedor', ADados, AChave);
end;

function TArgwsBanking.CobrarOpenFinance(const ADados, AChave: string): string;
begin
  Result := CallAPI('cobrar_open_finance', ADados, AChave);
end;

function TArgwsBanking.PagarQrOpenFinance(const ADados, AChave: string): string;
begin
  Result := CallAPI('pagar_qr_open_finance', ADados, AChave);
end;

function TArgwsBanking.IniciarPagamento(const ADados, AChave: string): string;
begin
  Result := CallAPI('iniciar_pagamento', ADados, AChave);
end;

function TArgwsBanking.Solicitacao(const ADados: string): string;
begin
  Result := CallAPI('solicitacao', ADados, '');
end;

function TArgwsBanking.Intencao(const ADados: string): string;
begin
  Result := CallAPI('intencao', ADados, '');
end;

function TArgwsBanking.AgendarPix(const ADados, AChave: string): string;
begin
  Result := CallAPI('agendar_pix', ADados, AChave);
end;

function TArgwsBanking.Agendamentos(const ADados: string): string;
begin
  Result := CallAPI('agendamentos', ADados, '');
end;

function TArgwsBanking.CancelarAgendamento(const ADados, AChave: string): string;
begin
  Result := CallAPI('cancelar_agendamento', ADados, AChave);
end;

function TArgwsBanking.AutorizarPixAutomatico(const ADados, AChave: string): string;
begin
  Result := CallAPI('autorizar_pix_automatico', ADados, AChave);
end;

function TArgwsBanking.CobrarPixAutomatico(const ADados, AChave: string): string;
begin
  Result := CallAPI('cobrar_pix_automatico', ADados, AChave);
end;

function TArgwsBanking.ParcelasPixAutomatico(const ADados: string): string;
begin
  Result := CallAPI('parcelas_pix_automatico', ADados, '');
end;

function TArgwsBanking.ParcelaPixAutomatico(const ADados: string): string;
begin
  Result := CallAPI('parcela_pix_automatico', ADados, '');
end;

function TArgwsBanking.CancelarPixAutomatico(const ADados, AChave: string): string;
begin
  Result := CallAPI('cancelar_pix_automatico', ADados, AChave);
end;

function TArgwsBanking.CancelarParcelaPix(const ADados, AChave: string): string;
begin
  Result := CallAPI('cancelar_parcela_pix', ADados, AChave);
end;

function TArgwsBanking.ConectarBoleto(const ADados, AChave: string): string;
begin
  Result := CallAPI('conectar_boleto', ADados, AChave);
end;

function TArgwsBanking.EmitirBoletoBancario(const ADados, AChave: string): string;
begin
  Result := CallAPI('emitir_boleto_bancario', ADados, AChave);
end;

function TArgwsBanking.BoletoBancario(const ADados: string): string;
begin
  Result := CallAPI('boleto_bancario', ADados, '');
end;

function TArgwsBanking.CancelarBoletoBancario(const ADados, AChave: string): string;
begin
  Result := CallAPI('cancelar_boleto_bancario', ADados, AChave);
end;

function TArgwsBanking.CobrarPix(const ADados, AChave: string): string;
begin
  Result := CallAPI('cobrar_pix', ADados, AChave);
end;

function TArgwsBanking.CobrarPixVencimento(const ADados, AChave: string): string;
begin
  Result := CallAPI('cobrar_pix_vencimento', ADados, AChave);
end;

function TArgwsBanking.CobrancaPix(const ADados: string): string;
begin
  Result := CallAPI('cobranca_pix', ADados, '');
end;

function TArgwsBanking.CancelarPix(const ADados, AChave: string): string;
begin
  Result := CallAPI('cancelar_pix', ADados, AChave);
end;

function TArgwsBanking.PixRecebidos(const ADados: string): string;
begin
  Result := CallAPI('pix_recebidos', ADados, '');
end;

function TArgwsBanking.PixRecebido(const ADados: string): string;
begin
  Result := CallAPI('pix_recebido', ADados, '');
end;

function TArgwsBanking.DevolverPix(const ADados, AChave: string): string;
begin
  Result := CallAPI('devolver_pix', ADados, AChave);
end;

function TArgwsBanking.DevolucaoPix(const ADados: string): string;
begin
  Result := CallAPI('devolucao_pix', ADados, '');
end;

function TArgwsBanking.ConfigurarWebhookPix(const ADados, AChave: string): string;
begin
  Result := CallAPI('configurar_webhook_pix', ADados, AChave);
end;

function TArgwsBanking.WebhookPix: string;
begin
  Result := CallAPI('webhook_pix', '{}', '');
end;

function TArgwsBanking.QrPix(const ADados: string): string;
begin
  Result := CallAPI('qr_pix', ADados, '');
end;

function TArgwsBanking.EnviarPix(const ADados, AChave: string): string;
begin
  Result := CallAPI('enviar_pix', ADados, AChave);
end;

function TArgwsBanking.PixEnviado(const ADados: string): string;
begin
  Result := CallAPI('pix_enviado', ADados, '');
end;

function TArgwsBanking.ConsultarCodigo(const ADados: string): string;
begin
  Result := CallAPI('consultar_codigo', ADados, '');
end;

function TArgwsBanking.PagarBoleto(const ADados, AChave: string): string;
begin
  Result := CallAPI('pagar_boleto', ADados, AChave);
end;

function TArgwsBanking.PagamentoBoleto(const ADados: string): string;
begin
  Result := CallAPI('pagamento_boleto', ADados, '');
end;

function TArgwsBanking.AgendarPixUnico(const ADados, AChave: string): string;
begin
  Result := CallAPI('agendar_pix_unico', ADados, AChave);
end;

function TArgwsBanking.CobrarCredito(const ADados, AChave: string): string;
begin
  Result := CallAPI('cobrar_credito', ADados, AChave);
end;

function TArgwsBanking.CobrarDebito(const ADados, AChave: string): string;
begin
  Result := CallAPI('cobrar_debito', ADados, AChave);
end;

function TArgwsBanking.LinkBoleto(const ADados, AChave: string): string;
begin
  Result := CallAPI('link_boleto', ADados, AChave);
end;

function TArgwsBanking.Checkout(const ADados, AChave: string): string;
begin
  Result := CallAPI('checkout', ADados, AChave);
end;

function TArgwsBanking.ConsultarCheckout(const ADados: string): string;
begin
  Result := CallAPI('consultar_checkout', ADados, '');
end;

function TArgwsBanking.InativarCheckout(const ADados, AChave: string): string;
begin
  Result := CallAPI('inativar_checkout', ADados, AChave);
end;

function TArgwsBanking.AtivarCheckout(const ADados, AChave: string): string;
begin
  Result := CallAPI('ativar_checkout', ADados, AChave);
end;

function TArgwsBanking.EmitirBoleto(const ADados, AChave: string): string;
begin
  Result := CallAPI('emitir_boleto', ADados, AChave);
end;

function TArgwsBanking.Pedido(const ADados: string): string;
begin
  Result := CallAPI('pedido', ADados, '');
end;

function TArgwsBanking.Cobranca(const ADados: string): string;
begin
  Result := CallAPI('cobranca', ADados, '');
end;

function TArgwsBanking.Estornar(const ADados, AChave: string): string;
begin
  Result := CallAPI('estornar', ADados, AChave);
end;

function TArgwsBanking.AsaasCliente(const ADados, AChave: string): string;
begin
  Result := CallAPI('asaas_cliente', ADados, AChave);
end;

function TArgwsBanking.AsaasCobrar(const ADados, AChave: string): string;
begin
  Result := CallAPI('asaas_cobrar', ADados, AChave);
end;

function TArgwsBanking.AsaasCobranca(const ADados: string): string;
begin
  Result := CallAPI('asaas_cobranca', ADados, '');
end;

function TArgwsBanking.AsaasQrPix(const ADados: string): string;
begin
  Result := CallAPI('asaas_qr_pix', ADados, '');
end;

function TArgwsBanking.AsaasLinhaDigitavel(const ADados: string): string;
begin
  Result := CallAPI('asaas_linha_digitavel', ADados, '');
end;

function TArgwsBanking.AsaasCancelar(const ADados, AChave: string): string;
begin
  Result := CallAPI('asaas_cancelar', ADados, AChave);
end;

function TArgwsBanking.MercadoPagoCheckout(const ADados, AChave: string): string;
begin
  Result := CallAPI('mercado_pago_checkout', ADados, AChave);
end;

function TArgwsBanking.MercadoPagoPreferencia(const ADados: string): string;
begin
  Result := CallAPI('mercado_pago_preferencia', ADados, '');
end;

function TArgwsBanking.MercadoPagoPagamento(const ADados: string): string;
begin
  Result := CallAPI('mercado_pago_pagamento', ADados, '');
end;

function TArgwsBanking.CoraBoleto(const ADados, AChave: string): string;
begin
  Result := CallAPI('cora_boleto', ADados, AChave);
end;

function TArgwsBanking.CoraConsultar(const ADados: string): string;
begin
  Result := CallAPI('cora_consultar', ADados, '');
end;

function TArgwsBanking.InterBoleto(const ADados, AChave: string): string;
begin
  Result := CallAPI('inter_boleto', ADados, AChave);
end;

function TArgwsBanking.InterConsultar(const ADados: string): string;
begin
  Result := CallAPI('inter_consultar', ADados, '');
end;

