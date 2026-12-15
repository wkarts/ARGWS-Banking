<?php
declare(strict_types=1);
namespace Argws\Banking;

trait Operations
{

    public function capacidades(array $dados = []): array
    {
        return $this->call('capacidades', $dados);
    }

    public function bancos(array $dados = []): array
    {
        return $this->call('bancos', $dados);
    }

    public function conectar(array $dados, string $chave): array
    {
        return $this->call('conectar', $dados, $chave);
    }

    public function conexao(array $dados): array
    {
        return $this->call('conexao', $dados);
    }

    public function desconectar(array $dados, string $chave): array
    {
        return $this->call('desconectar', $dados, $chave);
    }

    public function consentimentos(array $dados): array
    {
        return $this->call('consentimentos', $dados);
    }

    public function consentimento(array $dados): array
    {
        return $this->call('consentimento', $dados);
    }

    public function contas(array $dados): array
    {
        return $this->call('contas', $dados);
    }

    public function cartoes(array $dados): array
    {
        return $this->call('cartoes', $dados);
    }

    public function conta(array $dados): array
    {
        return $this->call('conta', $dados);
    }

    public function saldo(array $dados): array
    {
        return $this->call('saldo', $dados);
    }

    public function extrato(array $dados): array
    {
        return $this->call('extrato', $dados);
    }

    public function transacao(array $dados): array
    {
        return $this->call('transacao', $dados);
    }

    public function faturas(array $dados): array
    {
        return $this->call('faturas', $dados);
    }

    public function fatura(array $dados): array
    {
        return $this->call('fatura', $dados);
    }

    public function investimentos(array $dados): array
    {
        return $this->call('investimentos', $dados);
    }

    public function movimentosInvestimento(array $dados): array
    {
        return $this->call('movimentos_investimento', $dados);
    }

    public function emprestimos(array $dados): array
    {
        return $this->call('emprestimos', $dados);
    }

    public function identidade(array $dados): array
    {
        return $this->call('identidade', $dados);
    }

    public function instituicoesRecebedoras(array $dados = []): array
    {
        return $this->call('instituicoes_recebedoras', $dados);
    }

    public function recebedores(array $dados = []): array
    {
        return $this->call('recebedores', $dados);
    }

    public function criarRecebedor(array $dados, string $chave): array
    {
        return $this->call('criar_recebedor', $dados, $chave);
    }

    public function cobrarOpenFinance(array $dados, string $chave): array
    {
        return $this->call('cobrar_open_finance', $dados, $chave);
    }

    public function pagarQrOpenFinance(array $dados, string $chave): array
    {
        return $this->call('pagar_qr_open_finance', $dados, $chave);
    }

    public function iniciarPagamento(array $dados, string $chave): array
    {
        return $this->call('iniciar_pagamento', $dados, $chave);
    }

    public function solicitacao(array $dados): array
    {
        return $this->call('solicitacao', $dados);
    }

    public function intencao(array $dados): array
    {
        return $this->call('intencao', $dados);
    }

    public function agendarPix(array $dados, string $chave): array
    {
        return $this->call('agendar_pix', $dados, $chave);
    }

    public function agendamentos(array $dados): array
    {
        return $this->call('agendamentos', $dados);
    }

    public function cancelarAgendamento(array $dados, string $chave): array
    {
        return $this->call('cancelar_agendamento', $dados, $chave);
    }

    public function autorizarPixAutomatico(array $dados, string $chave): array
    {
        return $this->call('autorizar_pix_automatico', $dados, $chave);
    }

    public function cobrarPixAutomatico(array $dados, string $chave): array
    {
        return $this->call('cobrar_pix_automatico', $dados, $chave);
    }

    public function parcelasPixAutomatico(array $dados): array
    {
        return $this->call('parcelas_pix_automatico', $dados);
    }

    public function parcelaPixAutomatico(array $dados): array
    {
        return $this->call('parcela_pix_automatico', $dados);
    }

    public function cancelarPixAutomatico(array $dados, string $chave): array
    {
        return $this->call('cancelar_pix_automatico', $dados, $chave);
    }

    public function cancelarParcelaPix(array $dados, string $chave): array
    {
        return $this->call('cancelar_parcela_pix', $dados, $chave);
    }

    public function conectarBoleto(array $dados, string $chave): array
    {
        return $this->call('conectar_boleto', $dados, $chave);
    }

    public function emitirBoletoBancario(array $dados, string $chave): array
    {
        return $this->call('emitir_boleto_bancario', $dados, $chave);
    }

    public function boletoBancario(array $dados): array
    {
        return $this->call('boleto_bancario', $dados);
    }

    public function cancelarBoletoBancario(array $dados, string $chave): array
    {
        return $this->call('cancelar_boleto_bancario', $dados, $chave);
    }

    public function cobrarPix(array $dados, string $chave): array
    {
        return $this->call('cobrar_pix', $dados, $chave);
    }

    public function cobrarPixVencimento(array $dados, string $chave): array
    {
        return $this->call('cobrar_pix_vencimento', $dados, $chave);
    }

    public function cobrancaPix(array $dados): array
    {
        return $this->call('cobranca_pix', $dados);
    }

    public function cancelarPix(array $dados, string $chave): array
    {
        return $this->call('cancelar_pix', $dados, $chave);
    }

    public function pixRecebidos(array $dados): array
    {
        return $this->call('pix_recebidos', $dados);
    }

    public function pixRecebido(array $dados): array
    {
        return $this->call('pix_recebido', $dados);
    }

    public function devolverPix(array $dados, string $chave): array
    {
        return $this->call('devolver_pix', $dados, $chave);
    }

    public function devolucaoPix(array $dados): array
    {
        return $this->call('devolucao_pix', $dados);
    }

    public function configurarWebhookPix(array $dados, string $chave): array
    {
        return $this->call('configurar_webhook_pix', $dados, $chave);
    }

    public function webhookPix(array $dados = []): array
    {
        return $this->call('webhook_pix', $dados);
    }

    public function qrPix(array $dados): array
    {
        return $this->call('qr_pix', $dados);
    }

    public function enviarPix(array $dados, string $chave): array
    {
        return $this->call('enviar_pix', $dados, $chave);
    }

    public function pixEnviado(array $dados): array
    {
        return $this->call('pix_enviado', $dados);
    }

    public function consultarCodigo(array $dados): array
    {
        return $this->call('consultar_codigo', $dados);
    }

    public function pagarBoleto(array $dados, string $chave): array
    {
        return $this->call('pagar_boleto', $dados, $chave);
    }

    public function pagamentoBoleto(array $dados): array
    {
        return $this->call('pagamento_boleto', $dados);
    }

    public function agendarPixUnico(array $dados, string $chave): array
    {
        return $this->call('agendar_pix_unico', $dados, $chave);
    }

    public function cobrarCredito(array $dados, string $chave): array
    {
        return $this->call('cobrar_credito', $dados, $chave);
    }

    public function cobrarDebito(array $dados, string $chave): array
    {
        return $this->call('cobrar_debito', $dados, $chave);
    }

    public function linkBoleto(array $dados, string $chave): array
    {
        return $this->call('link_boleto', $dados, $chave);
    }

    public function checkout(array $dados, string $chave): array
    {
        return $this->call('checkout', $dados, $chave);
    }

    public function consultarCheckout(array $dados): array
    {
        return $this->call('consultar_checkout', $dados);
    }

    public function inativarCheckout(array $dados, string $chave): array
    {
        return $this->call('inativar_checkout', $dados, $chave);
    }

    public function ativarCheckout(array $dados, string $chave): array
    {
        return $this->call('ativar_checkout', $dados, $chave);
    }

    public function emitirBoleto(array $dados, string $chave): array
    {
        return $this->call('emitir_boleto', $dados, $chave);
    }

    public function pedido(array $dados): array
    {
        return $this->call('pedido', $dados);
    }

    public function cobranca(array $dados): array
    {
        return $this->call('cobranca', $dados);
    }

    public function estornar(array $dados, string $chave): array
    {
        return $this->call('estornar', $dados, $chave);
    }

    public function asaasCliente(array $dados, string $chave): array
    {
        return $this->call('asaas_cliente', $dados, $chave);
    }

    public function asaasCobrar(array $dados, string $chave): array
    {
        return $this->call('asaas_cobrar', $dados, $chave);
    }

    public function asaasCobranca(array $dados): array
    {
        return $this->call('asaas_cobranca', $dados);
    }

    public function asaasQrPix(array $dados): array
    {
        return $this->call('asaas_qr_pix', $dados);
    }

    public function asaasLinhaDigitavel(array $dados): array
    {
        return $this->call('asaas_linha_digitavel', $dados);
    }

    public function asaasCancelar(array $dados, string $chave): array
    {
        return $this->call('asaas_cancelar', $dados, $chave);
    }

    public function mercadoPagoCheckout(array $dados, string $chave): array
    {
        return $this->call('mercado_pago_checkout', $dados, $chave);
    }

    public function mercadoPagoPreferencia(array $dados): array
    {
        return $this->call('mercado_pago_preferencia', $dados);
    }

    public function mercadoPagoPagamento(array $dados): array
    {
        return $this->call('mercado_pago_pagamento', $dados);
    }

    public function coraBoleto(array $dados, string $chave): array
    {
        return $this->call('cora_boleto', $dados, $chave);
    }

    public function coraConsultar(array $dados): array
    {
        return $this->call('cora_consultar', $dados);
    }

    public function interBoleto(array $dados, string $chave): array
    {
        return $this->call('inter_boleto', $dados, $chave);
    }

    public function interConsultar(array $dados): array
    {
        return $this->call('inter_consultar', $dados);
    }
}
