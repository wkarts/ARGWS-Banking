<?php
declare(strict_types=1);
require __DIR__.'/../examples/php/vendor/autoload.php';
use Argws\Banking\Banking;
use Argws\Banking\BankingException;
$api = new Banking();
$samples = json_decode(file_get_contents(__DIR__.'/../examples/operacoes.json'),true,512,JSON_THROW_ON_ERROR);
foreach ($samples as $op=>$s) {
    $args=$s['dados'];
    if ($op==='pagar_boleto') {
        $args['comprovacao']=$api->consultarCodigo(['codigo'=>$args['codigo']])['resumo']['comprovacao'];
    }
    $method=$s['php'];
    $r=$s['escrita'] ? $api->$method($args,'teste-php-000000-'.$op) : $api->$method($args);
    if ($r['operacao']!==$op || $r['ambiente']!=='demo') throw new Exception($op);
}
if (!iterator_to_array($api->transacoes('abc'))) throw new Exception('extrato');
try {
    $api->cobrarDebito(['valor_centavos'=>0],'teste-php-invalido');
    throw new Exception('esperava erro');
} catch (BankingException $e) {
    if ($e->getCode()!==422) throw $e;
}
echo count($samples)." operações PHP OK".PHP_EOL;
