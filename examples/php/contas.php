<?php
declare(strict_types=1);
require __DIR__.'/vendor/autoload.php';
use Argws\Banking\BankingManager;

$model = json_decode(file_get_contents(__DIR__.'/../accounts.demo.json'),true,512,JSON_THROW_ON_ERROR);
$examples = json_decode(file_get_contents(__DIR__.'/../operacoes.json'),true,512,JSON_THROW_ON_ERROR);
$manager = new BankingManager();
foreach ($model['accounts'] as $a) {
    $manager->register($a['id'], $a['routes'], null, $a['enabled']);
}
foreach ($model['defaults'] as $channel=>$id) $manager->setDefault($channel, $id);
$manager->setEnabled('cora-01', true);
$data = $examples['asaas_cobrar']['dados'];
unset($data['meio']);
$results = [
    $manager->charge('pix', $data, 'empresa-pix-fatura-001'),
    $manager->charge('credito', $data, 'empresa-credito-fatura-002'),
    $manager->charge('boleto', $examples['inter_boleto']['dados'], 'empresa-boleto-fatura-003'),
    $manager->charge('boleto', $examples['cora_boleto']['dados'], 'empresa-boleto-fatura-004', 'cora-01'),
    $manager->charge('debito', $examples['cobrar_debito']['dados'], 'empresa-debito-fatura-005'),
    $manager->charge('checkout', $examples['mercado_pago_checkout']['dados'], 'empresa-link-fatura-006')
];
foreach ($results as $r) echo $r['conta'].' '.$r['meio'].' '.$r['operacao'].' '.$r['ambiente'].PHP_EOL;
