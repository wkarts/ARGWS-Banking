"""Gerado por generate.py."""
class Operations:

    def capacidades(self) -> dict:
        data = {}
        return self._call('capacidades', {k: v for k, v in data.items() if v is not None})

    def bancos(self, *, finalidade: str = 'dados') -> dict:
        data = {'finalidade': finalidade}
        return self._call('bancos', {k: v for k, v in data.items() if v is not None})

    def conectar(self, *, chave: str, usuario: str, item_id: str | None = None) -> dict:
        data = {'usuario': usuario, 'item_id': item_id}
        return self._call('conectar', {k: v for k, v in data.items() if v is not None}, chave)

    def conexao(self, *, item_id: str) -> dict:
        data = {'item_id': item_id}
        return self._call('conexao', {k: v for k, v in data.items() if v is not None})

    def desconectar(self, *, chave: str, item_id: str, confirmar: bool) -> dict:
        data = {'item_id': item_id, 'confirmar': confirmar}
        return self._call('desconectar', {k: v for k, v in data.items() if v is not None}, chave)

    def consentimentos(self, *, item_id: str) -> dict:
        data = {'item_id': item_id}
        return self._call('consentimentos', {k: v for k, v in data.items() if v is not None})

    def consentimento(self, *, id: str) -> dict:
        data = {'id': id}
        return self._call('consentimento', {k: v for k, v in data.items() if v is not None})

    def contas(self, *, item_id: str, tipo: str | None = None, pagina: int = 1) -> dict:
        data = {'item_id': item_id, 'tipo': tipo, 'pagina': pagina}
        return self._call('contas', {k: v for k, v in data.items() if v is not None})

    def cartoes(self, *, item_id: str, pagina: int = 1) -> dict:
        data = {'item_id': item_id, 'pagina': pagina}
        return self._call('cartoes', {k: v for k, v in data.items() if v is not None})

    def conta(self, *, conta_id: str) -> dict:
        data = {'conta_id': conta_id}
        return self._call('conta', {k: v for k, v in data.items() if v is not None})

    def saldo(self, *, conta_id: str) -> dict:
        data = {'conta_id': conta_id}
        return self._call('saldo', {k: v for k, v in data.items() if v is not None})

    def extrato(self, *, conta_id: str, inicio: str | None = None, fim: str | None = None, cursor: str | None = None) -> dict:
        data = {'conta_id': conta_id, 'inicio': inicio, 'fim': fim, 'cursor': cursor}
        return self._call('extrato', {k: v for k, v in data.items() if v is not None})

    def transacao(self, *, id: str) -> dict:
        data = {'id': id}
        return self._call('transacao', {k: v for k, v in data.items() if v is not None})

    def faturas(self, *, conta_id: str, pagina: int = 1) -> dict:
        data = {'conta_id': conta_id, 'pagina': pagina}
        return self._call('faturas', {k: v for k, v in data.items() if v is not None})

    def fatura(self, *, id: str) -> dict:
        data = {'id': id}
        return self._call('fatura', {k: v for k, v in data.items() if v is not None})

    def investimentos(self, *, item_id: str, cursor: str | None = None) -> dict:
        data = {'item_id': item_id, 'cursor': cursor}
        return self._call('investimentos', {k: v for k, v in data.items() if v is not None})

    def movimentos_investimento(self, *, id: str, cursor: str | None = None) -> dict:
        data = {'id': id, 'cursor': cursor}
        return self._call('movimentos_investimento', {k: v for k, v in data.items() if v is not None})

    def emprestimos(self, *, item_id: str) -> dict:
        data = {'item_id': item_id}
        return self._call('emprestimos', {k: v for k, v in data.items() if v is not None})

    def identidade(self, *, item_id: str) -> dict:
        data = {'item_id': item_id}
        return self._call('identidade', {k: v for k, v in data.items() if v is not None})

    def instituicoes_recebedoras(self) -> dict:
        data = {}
        return self._call('instituicoes_recebedoras', {k: v for k, v in data.items() if v is not None})

    def recebedores(self) -> dict:
        data = {}
        return self._call('recebedores', {k: v for k, v in data.items() if v is not None})

    def criar_recebedor(self, *, chave: str, nome: str, documento: str, instituicao_id: str, conta: dict) -> dict:
        data = {'nome': nome, 'documento': documento, 'instituicao_id': instituicao_id, 'conta': conta}
        return self._call('criar_recebedor', {k: v for k, v in data.items() if v is not None}, chave)

    def cobrar_open_finance(self, *, chave: str, recebedor_id: str, valor_centavos: int, descricao: str, referencia: str) -> dict:
        data = {'recebedor_id': recebedor_id, 'valor_centavos': valor_centavos, 'descricao': descricao, 'referencia': referencia}
        return self._call('cobrar_open_finance', {k: v for k, v in data.items() if v is not None}, chave)

    def pagar_qr_open_finance(self, *, chave: str, copia_cola: str) -> dict:
        data = {'copia_cola': copia_cola}
        return self._call('pagar_qr_open_finance', {k: v for k, v in data.items() if v is not None}, chave)

    def iniciar_pagamento(self, *, chave: str, solicitacao_id: str, banco_id: int, cpf: str, cnpj: str | None = None) -> dict:
        data = {'solicitacao_id': solicitacao_id, 'banco_id': banco_id, 'cpf': cpf, 'cnpj': cnpj}
        return self._call('iniciar_pagamento', {k: v for k, v in data.items() if v is not None}, chave)

    def solicitacao(self, *, id: str) -> dict:
        data = {'id': id}
        return self._call('solicitacao', {k: v for k, v in data.items() if v is not None})

    def intencao(self, *, id: str) -> dict:
        data = {'id': id}
        return self._call('intencao', {k: v for k, v in data.items() if v is not None})

    def agendar_pix(self, *, chave: str, recebedor_id: str, valor_centavos: int, descricao: str, referencia: str, inicio: str, ocorrencias: int, frequencia: str) -> dict:
        data = {'recebedor_id': recebedor_id, 'valor_centavos': valor_centavos, 'descricao': descricao, 'referencia': referencia, 'inicio': inicio, 'ocorrencias': ocorrencias, 'frequencia': frequencia}
        return self._call('agendar_pix', {k: v for k, v in data.items() if v is not None}, chave)

    def agendamentos(self, *, id: str) -> dict:
        data = {'id': id}
        return self._call('agendamentos', {k: v for k, v in data.items() if v is not None})

    def cancelar_agendamento(self, *, chave: str, id: str, agenda_id: str, confirmar: bool) -> dict:
        data = {'id': id, 'agenda_id': agenda_id, 'confirmar': confirmar}
        return self._call('cancelar_agendamento', {k: v for k, v in data.items() if v is not None}, chave)

    def autorizar_pix_automatico(self, *, chave: str, recebedor_id: str, valor_centavos: int, descricao: str, inicio: str, frequencia: str) -> dict:
        data = {'recebedor_id': recebedor_id, 'valor_centavos': valor_centavos, 'descricao': descricao, 'inicio': inicio, 'frequencia': frequencia}
        return self._call('autorizar_pix_automatico', {k: v for k, v in data.items() if v is not None}, chave)

    def cobrar_pix_automatico(self, *, chave: str, id: str, valor_centavos: int, descricao: str, data: str, referencia: str, confirmar: bool) -> dict:
        data = {'id': id, 'valor_centavos': valor_centavos, 'descricao': descricao, 'data': data, 'referencia': referencia, 'confirmar': confirmar}
        return self._call('cobrar_pix_automatico', {k: v for k, v in data.items() if v is not None}, chave)

    def parcelas_pix_automatico(self, *, id: str) -> dict:
        data = {'id': id}
        return self._call('parcelas_pix_automatico', {k: v for k, v in data.items() if v is not None})

    def parcela_pix_automatico(self, *, id: str, agenda_id: str) -> dict:
        data = {'id': id, 'agenda_id': agenda_id}
        return self._call('parcela_pix_automatico', {k: v for k, v in data.items() if v is not None})

    def cancelar_pix_automatico(self, *, chave: str, id: str, confirmar: bool) -> dict:
        data = {'id': id, 'confirmar': confirmar}
        return self._call('cancelar_pix_automatico', {k: v for k, v in data.items() if v is not None}, chave)

    def cancelar_parcela_pix(self, *, chave: str, id: str, agenda_id: str, confirmar: bool) -> dict:
        data = {'id': id, 'agenda_id': agenda_id, 'confirmar': confirmar}
        return self._call('cancelar_parcela_pix', {k: v for k, v in data.items() if v is not None}, chave)

    def conectar_boleto(self, *, chave: str, item_id: str) -> dict:
        data = {'item_id': item_id}
        return self._call('conectar_boleto', {k: v for k, v in data.items() if v is not None}, chave)

    def emitir_boleto_bancario(self, *, chave: str, conexao_id: str, referencia: str, valor_centavos: int, vencimento: str, pagador: dict) -> dict:
        data = {'conexao_id': conexao_id, 'referencia': referencia, 'valor_centavos': valor_centavos, 'vencimento': vencimento, 'pagador': pagador}
        return self._call('emitir_boleto_bancario', {k: v for k, v in data.items() if v is not None}, chave)

    def boleto_bancario(self, *, id: str) -> dict:
        data = {'id': id}
        return self._call('boleto_bancario', {k: v for k, v in data.items() if v is not None})

    def cancelar_boleto_bancario(self, *, chave: str, id: str, confirmar: bool) -> dict:
        data = {'id': id, 'confirmar': confirmar}
        return self._call('cancelar_boleto_bancario', {k: v for k, v in data.items() if v is not None}, chave)

    def cobrar_pix(self, *, chave: str, txid: str, valor_centavos: int, descricao: str, expiracao: int = 3600, devedor: dict | None = None) -> dict:
        data = {'txid': txid, 'valor_centavos': valor_centavos, 'descricao': descricao, 'expiracao': expiracao, 'devedor': devedor}
        return self._call('cobrar_pix', {k: v for k, v in data.items() if v is not None}, chave)

    def cobrar_pix_vencimento(self, *, chave: str, txid: str, valor_centavos: int, descricao: str, vencimento: str, devedor: dict) -> dict:
        data = {'txid': txid, 'valor_centavos': valor_centavos, 'descricao': descricao, 'vencimento': vencimento, 'devedor': devedor}
        return self._call('cobrar_pix_vencimento', {k: v for k, v in data.items() if v is not None}, chave)

    def cobranca_pix(self, *, txid: str, tipo: str = 'cob') -> dict:
        data = {'txid': txid, 'tipo': tipo}
        return self._call('cobranca_pix', {k: v for k, v in data.items() if v is not None})

    def cancelar_pix(self, *, chave: str, txid: str, tipo: str = 'cob', confirmar: bool) -> dict:
        data = {'txid': txid, 'tipo': tipo, 'confirmar': confirmar}
        return self._call('cancelar_pix', {k: v for k, v in data.items() if v is not None}, chave)

    def pix_recebidos(self, *, inicio: str, fim: str, pagina: int = 0, txid: str | None = None) -> dict:
        data = {'inicio': inicio, 'fim': fim, 'pagina': pagina, 'txid': txid}
        return self._call('pix_recebidos', {k: v for k, v in data.items() if v is not None})

    def pix_recebido(self, *, e2eid: str) -> dict:
        data = {'e2eid': e2eid}
        return self._call('pix_recebido', {k: v for k, v in data.items() if v is not None})

    def devolver_pix(self, *, chave: str, e2eid: str, devolucao_id: str, valor_centavos: int, confirmar: bool) -> dict:
        data = {'e2eid': e2eid, 'devolucao_id': devolucao_id, 'valor_centavos': valor_centavos, 'confirmar': confirmar}
        return self._call('devolver_pix', {k: v for k, v in data.items() if v is not None}, chave)

    def devolucao_pix(self, *, e2eid: str, devolucao_id: str) -> dict:
        data = {'e2eid': e2eid, 'devolucao_id': devolucao_id}
        return self._call('devolucao_pix', {k: v for k, v in data.items() if v is not None})

    def configurar_webhook_pix(self, *, chave: str, confirmar: bool) -> dict:
        data = {'confirmar': confirmar}
        return self._call('configurar_webhook_pix', {k: v for k, v in data.items() if v is not None}, chave)

    def webhook_pix(self) -> dict:
        data = {}
        return self._call('webhook_pix', {k: v for k, v in data.items() if v is not None})

    def qr_pix(self, *, localizacao_id: int) -> dict:
        data = {'localizacao_id': localizacao_id}
        return self._call('qr_pix', {k: v for k, v in data.items() if v is not None})

    def enviar_pix(self, *, chave: str, envio_id: str, destino: str, valor_centavos: int, descricao: str, confirmar: bool) -> dict:
        data = {'envio_id': envio_id, 'destino': destino, 'valor_centavos': valor_centavos, 'descricao': descricao, 'confirmar': confirmar}
        return self._call('enviar_pix', {k: v for k, v in data.items() if v is not None}, chave)

    def pix_enviado(self, *, envio_id: str) -> dict:
        data = {'envio_id': envio_id}
        return self._call('pix_enviado', {k: v for k, v in data.items() if v is not None})

    def consultar_codigo(self, *, codigo: str) -> dict:
        data = {'codigo': codigo}
        return self._call('consultar_codigo', {k: v for k, v in data.items() if v is not None})

    def pagar_boleto(self, *, chave: str, codigo: str, valor_centavos: int, data: str, descricao: str, comprovacao: str, confirmar: bool) -> dict:
        data = {'codigo': codigo, 'valor_centavos': valor_centavos, 'data': data, 'descricao': descricao, 'comprovacao': comprovacao, 'confirmar': confirmar}
        return self._call('pagar_boleto', {k: v for k, v in data.items() if v is not None}, chave)

    def pagamento_boleto(self, *, id: str) -> dict:
        data = {'id': id}
        return self._call('pagamento_boleto', {k: v for k, v in data.items() if v is not None})

    def agendar_pix_unico(self, *, chave: str, recebedor_id: str, valor_centavos: int, descricao: str, referencia: str, data: str) -> dict:
        data = {'recebedor_id': recebedor_id, 'valor_centavos': valor_centavos, 'descricao': descricao, 'referencia': referencia, 'data': data}
        return self._call('agendar_pix_unico', {k: v for k, v in data.items() if v is not None}, chave)

    def cobrar_credito(self, *, chave: str, referencia: str, valor_centavos: int, descricao: str, parcelas: int = 1) -> dict:
        data = {'referencia': referencia, 'valor_centavos': valor_centavos, 'descricao': descricao, 'parcelas': parcelas}
        return self._call('cobrar_credito', {k: v for k, v in data.items() if v is not None}, chave)

    def cobrar_debito(self, *, chave: str, referencia: str, valor_centavos: int, descricao: str) -> dict:
        data = {'referencia': referencia, 'valor_centavos': valor_centavos, 'descricao': descricao}
        return self._call('cobrar_debito', {k: v for k, v in data.items() if v is not None}, chave)

    def link_boleto(self, *, chave: str, referencia: str, valor_centavos: int, descricao: str) -> dict:
        data = {'referencia': referencia, 'valor_centavos': valor_centavos, 'descricao': descricao}
        return self._call('link_boleto', {k: v for k, v in data.items() if v is not None}, chave)

    def checkout(self, *, chave: str, referencia: str, valor_centavos: int, descricao: str, meios: list[str], parcelas: int = 1) -> dict:
        data = {'referencia': referencia, 'valor_centavos': valor_centavos, 'descricao': descricao, 'meios': meios, 'parcelas': parcelas}
        return self._call('checkout', {k: v for k, v in data.items() if v is not None}, chave)

    def consultar_checkout(self, *, id: str) -> dict:
        data = {'id': id}
        return self._call('consultar_checkout', {k: v for k, v in data.items() if v is not None})

    def inativar_checkout(self, *, chave: str, id: str, confirmar: bool) -> dict:
        data = {'id': id, 'confirmar': confirmar}
        return self._call('inativar_checkout', {k: v for k, v in data.items() if v is not None}, chave)

    def ativar_checkout(self, *, chave: str, id: str, confirmar: bool) -> dict:
        data = {'id': id, 'confirmar': confirmar}
        return self._call('ativar_checkout', {k: v for k, v in data.items() if v is not None}, chave)

    def emitir_boleto(self, *, chave: str, referencia: str, valor_centavos: int, vencimento: str, pagador: dict, descricao: str) -> dict:
        data = {'referencia': referencia, 'valor_centavos': valor_centavos, 'vencimento': vencimento, 'pagador': pagador, 'descricao': descricao}
        return self._call('emitir_boleto', {k: v for k, v in data.items() if v is not None}, chave)

    def pedido(self, *, id: str) -> dict:
        data = {'id': id}
        return self._call('pedido', {k: v for k, v in data.items() if v is not None})

    def cobranca(self, *, id: str) -> dict:
        data = {'id': id}
        return self._call('cobranca', {k: v for k, v in data.items() if v is not None})

    def estornar(self, *, chave: str, id: str, valor_centavos: int, confirmar: bool) -> dict:
        data = {'id': id, 'valor_centavos': valor_centavos, 'confirmar': confirmar}
        return self._call('estornar', {k: v for k, v in data.items() if v is not None}, chave)

    def asaas_cliente(self, *, chave: str, nome: str, documento: str, referencia: str) -> dict:
        data = {'nome': nome, 'documento': documento, 'referencia': referencia}
        return self._call('asaas_cliente', {k: v for k, v in data.items() if v is not None}, chave)

    def asaas_cobrar(self, *, chave: str, referencia: str, valor_centavos: int, descricao: str, cliente_id: str, vencimento: str, meio: str) -> dict:
        data = {'referencia': referencia, 'valor_centavos': valor_centavos, 'descricao': descricao, 'cliente_id': cliente_id, 'vencimento': vencimento, 'meio': meio}
        return self._call('asaas_cobrar', {k: v for k, v in data.items() if v is not None}, chave)

    def asaas_cobranca(self, *, id: str) -> dict:
        data = {'id': id}
        return self._call('asaas_cobranca', {k: v for k, v in data.items() if v is not None})

    def asaas_qr_pix(self, *, id: str) -> dict:
        data = {'id': id}
        return self._call('asaas_qr_pix', {k: v for k, v in data.items() if v is not None})

    def asaas_linha_digitavel(self, *, id: str) -> dict:
        data = {'id': id}
        return self._call('asaas_linha_digitavel', {k: v for k, v in data.items() if v is not None})

    def asaas_cancelar(self, *, chave: str, id: str, confirmar: bool) -> dict:
        data = {'id': id, 'confirmar': confirmar}
        return self._call('asaas_cancelar', {k: v for k, v in data.items() if v is not None}, chave)

    def mercado_pago_checkout(self, *, chave: str, referencia: str, valor_centavos: int, descricao: str) -> dict:
        data = {'referencia': referencia, 'valor_centavos': valor_centavos, 'descricao': descricao}
        return self._call('mercado_pago_checkout', {k: v for k, v in data.items() if v is not None}, chave)

    def mercado_pago_preferencia(self, *, id: str) -> dict:
        data = {'id': id}
        return self._call('mercado_pago_preferencia', {k: v for k, v in data.items() if v is not None})

    def mercado_pago_pagamento(self, *, id: str) -> dict:
        data = {'id': id}
        return self._call('mercado_pago_pagamento', {k: v for k, v in data.items() if v is not None})

    def cora_boleto(self, *, chave: str, referencia: str, valor_centavos: int, vencimento: str, pagador: dict, descricao: str) -> dict:
        data = {'referencia': referencia, 'valor_centavos': valor_centavos, 'vencimento': vencimento, 'pagador': pagador, 'descricao': descricao}
        return self._call('cora_boleto', {k: v for k, v in data.items() if v is not None}, chave)

    def cora_consultar(self, *, id: str) -> dict:
        data = {'id': id}
        return self._call('cora_consultar', {k: v for k, v in data.items() if v is not None})

    def inter_boleto(self, *, chave: str, referencia: str, valor_centavos: int, vencimento: str, pagador: dict) -> dict:
        data = {'referencia': referencia, 'valor_centavos': valor_centavos, 'vencimento': vencimento, 'pagador': pagador}
        return self._call('inter_boleto', {k: v for k, v in data.items() if v is not None}, chave)

    def inter_consultar(self, *, id: str) -> dict:
        data = {'id': id}
        return self._call('inter_consultar', {k: v for k, v in data.items() if v is not None})
