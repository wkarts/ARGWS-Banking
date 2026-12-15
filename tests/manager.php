<?php
declare(strict_types=1);
require __DIR__.'/../examples/php/vendor/autoload.php';
use Argws\Banking\{BankingManager,BankingException};

function reject(callable $run, string $error): void
{
    try { $run(); }
    catch (BankingException $e) { if ($e->getMessage()===$error) return; throw $e; }
    throw new RuntimeException($error);
}
$m = new BankingManager();
$data = ['referencia'=>'ABC','valor_centavos'=>100,'descricao'=>'demo','cliente_id'=>'cus_123','vencimento'=>'2030-01-01'];
$routes=['pix'=>'asaas_cobrar','credito'=>'asaas_cobrar'];
$key='empresa1-fatura-teste-001';
$m->register('filial1',$routes);
$m->register('filial2',$routes);
reject(fn()=>$m->register('filial1',$routes),'CONTA_DUPLICADA');
reject(fn()=>$m->charge('pix',$data,$key),'INFORME_A_CONTA');
reject(fn()=>$m->charge('pix',$data+['meio'=>'BOLETO'],$key,'filial1'),'MEIO_DIVERGENTE');
$m->setDefault('pix','filial1');
if ($m->charge('pix',$data,$key)['conta']!=='filial1') throw new Exception('padrao');
$m->setEnabled('filial1',false);
reject(fn()=>$m->charge('pix',$data,$key),'CONTA_OU_MEIO_INDISPONIVEL');
$m->setDefault('pix','filial2');
reject(fn()=>$m->charge('pix',$data,$key),'CHAVE_VINCULADA_A_OUTRA_ROTA');
$m->setEnabled('filial1',true);
if (!$m->charge('pix',$data,$key,'filial1')['repetida']) throw new Exception('duplicidade');
