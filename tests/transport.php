<?php
declare(strict_types=1);
require __DIR__.'/../examples/php/vendor/autoload.php';
use Argws\Banking\{Banking,BankingException,Transport};
final class Recording implements Transport
{
    public array $calls=[];
    public function send(string $provider,array $options,array $request,?string $key): array
    {
        $request['query']=(object)$request['query'];
        $this->calls[]=$request;
        if ($request['path']==='/connectors') return ['results'=>[['id'=>601,'supportsPaymentInitiation'=>true]]];
        if (str_starts_with($request['path'],'/v1/codBarras/')) return ['valores'=>['final'=>15990]];
        return ['id'=>'sem_dados_reais'];
    }
}
$rec=new Recording();
$cfg=json_decode(stream_get_contents(STDIN),true,512,JSON_THROW_ON_ERROR);
$api=new Banking($cfg,$rec);
$samples=json_decode(file_get_contents(__DIR__.'/../examples/operacoes.json'),true,512,JSON_THROW_ON_ERROR);
foreach ($samples as $op=>$s) {
    $args=$s['dados'];
    if ($op==='pagar_boleto') $args['comprovacao']=$api->consultarCodigo(['codigo'=>$args['codigo']])['resumo']['comprovacao'];
    $method=$s['php'];
    $r=$s['escrita'] ? $api->$method($args,'paridade-00000000-'.$op) : $api->$method($args);
}
$r=(new Banking($cfg,$rec))->cobrarCredito($samples['cobrar_credito']['dados'],'paridade-00000000-cobrar_credito');
if (!$r['repetida']) throw new Exception('falha de idempotência');
echo json_encode($rec->calls,JSON_THROW_ON_ERROR);
