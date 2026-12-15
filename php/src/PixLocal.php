<?php
declare(strict_types=1);
namespace Argws\Banking;

/** Pix estático. Gera o texto BR Code sem acessar o banco ou o DICT. */
final class PixLocal
{
    private readonly string $nome;
    private readonly string $cidade;

    public function __construct(private readonly string $chavePix, string $nome, string $cidade)
    {
        $domain = '[a-z0-9](?:[a-z0-9-]{0,61}[a-z0-9])?';
        $pattern = '/^(?:[0-9]{11}|[A-Z0-9]{12}[0-9]{2}|\+[1-9][0-9]{1,14}|'
            .'[0-9a-f]{8}(?:-[0-9a-f]{4}){3}-[0-9a-f]{12}|'
            .'[a-z0-9.!#$\x27*+\/=?^_\x60{|}~-]+@'.$domain.'(?:\.'.$domain.')*)$/D';
        if (strlen($chavePix)>77 || !preg_match($pattern,$chavePix)) {
            throw new BankingException('CHAVE_PIX_INVALIDA',422);
        }
        $this->nome=self::label($nome,25,'NOME_PIX_INVALIDO');
        $this->cidade=self::label($cidade,15,'CIDADE_PIX_INVALIDA');
    }

    private static function label(string $text, int $limit, string $error): string
    {
        $letters = ['A'=>'ÀÁÂÃÄàáâãä','E'=>'ÈÉÊËèéêë','I'=>'ÌÍÎÏìíîï','O'=>'ÒÓÔÕÖòóôõö',
            'U'=>'ÙÚÛÜùúûü','C'=>'Çç','N'=>'Ññ','Y'=>'Ýý'];
        $text=trim($text,' ');
        foreach ($letters as $base=>$set) {
            $text=str_replace(preg_split('//u',$set,-1,PREG_SPLIT_NO_EMPTY),$base,$text);
        }
        if (strlen($text)>$limit || !preg_match("~^[a-zA-Z0-9 .&'/()-]+$~D",$text)) {
            throw new BankingException($error,422);
        }
        return strtoupper($text);
    }

    private static function field(string $tag, string $text): string
    {
        return $tag.sprintf('%02d',strlen($text)).$text;
    }

    public function copiaCola(mixed $valorCentavos, mixed $txid): string
    {
        if (!is_int($valorCentavos) || $valorCentavos<1 || $valorCentavos>999999999999) {
            throw new BankingException('VALOR_PIX_INVALIDO',422);
        }
        if (!is_string($txid) || !preg_match('/^[a-zA-Z0-9]{1,25}$/D',$txid)) {
            throw new BankingException('TXID_PIX_INVALIDO',422);
        }
        $brl=intdiv($valorCentavos,100).sprintf('.%02d',$valorCentavos%100);
        $text='000201'.self::field('26','0014br.gov.bcb.pix'.self::field('01',$this->chavePix))
            .'520400005303986'.self::field('54',$brl).'5802BR'
            .self::field('59',$this->nome).self::field('60',$this->cidade)
            .self::field('62',self::field('05',$txid)).'6304';
        $crc=0xffff;
        for ($i=0;$i<strlen($text);$i++) {
            $crc ^= ord($text[$i])<<8;
            for ($bit=0;$bit<8;$bit++) {
                $crc=(($crc<<1) ^ (($crc & 0x8000) ? 0x1021 : 0)) & 0xffff;
            }
        }
        return $text.sprintf('%04X',$crc);
    }

    public function __debugInfo(): array { return []; }
}
