<?php
declare(strict_types=1);
require __DIR__.'/vendor/autoload.php';
use Argws\Banking\Banking;

$sdk = new Banking();  // Simulador em memória
$pedido = ['referencia'=>'FAT-001', 'valor_centavos'=>15990, 'descricao'=>'Mensalidade'];
$credito = $sdk->cobrarCredito($pedido+['parcelas'=>3], 'empresa-001-credito');
echo $credito['ambiente'].' '.$credito['resumo']['url_pagamento'].PHP_EOL;
echo $sdk->cobrarPix(['txid'=>'VENDA00000000000000000000001','descricao'=>'Teste','valor_centavos'=>15990],
    'empresa-001-teste-pix')['resumo']['copia_cola'].PHP_EOL;
echo count($sdk->capacidades()['dados']['operacoes'])." operações disponíveis".PHP_EOL;
