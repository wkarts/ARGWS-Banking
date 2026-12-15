<?php
declare(strict_types=1);
require __DIR__.'/../examples/php/vendor/autoload.php';
use Argws\Banking\{Banking,BankingManager,BankingException,PixLocal};

$m = new BankingManager();
$results = [];
foreach (json_decode(stream_get_contents(STDIN),true,512,JSON_THROW_ON_ERROR) as $i=>$v) {
    [$key,$nome,$cidade,$cents,$txid]=$v;
    $pix=new PixLocal($key,$nome,$cidade);
    $m->registerPix("loja$i",$pix);
    $m->setDefault('pix',"loja$i");
    $results[]=$m->pixCopiaCola($cents,$txid);
    $r=$m->charge('pix',['txid'=>$txid,'valor_centavos'=>$cents],"pedido-pix-unico-$i");
    if ($r['resumo']['copia_cola']!==$results[$i] || $r['dados']['status']!=='AGUARDANDO_PAGAMENTO') {
        throw new Exception('Resposta local');
    }
}
$m->setEnabled("loja$i",false);
try { $m->pixCopiaCola(10,'A'); throw new Exception('Conta desativada'); } catch (BankingException $e) {}
foreach ([[0,'A'],[1.25,'A'],[1,'###'],[1,''],[1,str_repeat('X',26)]] as [$n,$t]) {
    try { $pix->copiaCola($n,$t); throw new Exception('Deveria recusar'); } catch (BankingException $e) {}
}
(new Banking())->pixRecebidos(['inicio'=>'2026-01-01T00:00:00Z','fim'=>'2026-01-02T00:00:00Z','txid'=>'A']);
echo json_encode($results,JSON_THROW_ON_ERROR);
