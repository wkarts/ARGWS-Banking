<?php
declare(strict_types=1);
require __DIR__.'/../examples/php/vendor/autoload.php';
use Argws\Banking\Banking;
$url='https://localhost:'.(int)$argv[1];
putenv('BANK_TEST_KEY='.base64_encode(random_bytes(32)));
$config=['profile'=>'psp','mode'=>'sandbox','directory'=>$argv[2],'ledger_key_env'=>'BANK_TEST_KEY',
    'scopes'=>['cobrar'],'providers'=>['pix'=>['provider'=>'custom','base'=>$url.'/v2','oauth'=>$url.'/oauth/token',
    'pix_key'=>'demo@example.invalid','cert_env'=>'CERT','key_env'=>'KEY','client_env'=>'CID','secret_env'=>'SEC','form'=>true]]];
$api=new Banking($config);
$result=$api->cobrarPix(['txid'=>'A0000000000000000000000000','descricao'=>'Exemplo','valor_centavos'=>100],'teste-https-000001');
if ($result['dados']['status']!=='ATIVA') throw new Exception('mTLS');
