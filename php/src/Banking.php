<?php
declare(strict_types=1);
namespace Argws\Banking;

final class Banking
{
    use Operations;

    private array $catalog;
    private array $config;
    private array $memory=[];
    private Transport $transport;
    private ?string $secret=null;

    public function __construct(?array $config=null, ?Transport $transport=null)
    {
        $this->catalog=json_decode(file_get_contents(__DIR__.'/contract.json'),true,512,JSON_THROW_ON_ERROR);
        $this->transport=$transport??new CurlTransport();
        if ($config===null) {
            $config=['profile'=>'demo','mode'=>'demo','scopes'=>array_unique(array_column($this->catalog,'scope')),
                'max_debit_cents'=>99999999,'providers'=>['pix'=>['provider'=>'efi','pix_key'=>'demo@example.invalid','webhook'=>'https://example.invalid/pix'],
                'pagbank'=>['debit_enabled'=>true],'pluggy'=>[],'efi_contas'=>[],'asaas'=>[],'mercado_pago'=>[],'cora'=>[],'inter_cobranca'=>[]]];
        } else {
            self::check(in_array($config['mode']??null,['sandbox','live'],true),'AMBIENTE_INVALIDO');
            self::check($config['mode']!=='live'||($config['live_confirm']??'')==='AUTORIZAR_PRODUCAO','PRODUCAO_BLOQUEADA');
            self::check((bool)preg_match('/^[a-zA-Z0-9_-]{1,64}$/D',$config['profile']??''),'PERFIL_INVALIDO');
            self::check(!empty($config['directory']) && is_dir($config['directory']) && is_writable($config['directory']),'DIRETORIO_INVALIDO');
            $config['directory']=realpath($config['directory']);
            $secret=base64_decode(strtr((string)getenv($config['ledger_key_env']),'-_','+/'),true);
            self::check($secret!==false && strlen($secret)===32,'CHAVE_LOCAL_INVALIDA');
            $this->secret=$secret;
            foreach ($config['providers'] as $c) {
                foreach ([$c['redirect']??null,$c['webhook']??null,...array_values($c['callbacks']??[])] as $url) {
                    self::check(!$url || str_starts_with($url,'https://'),'URL_INVALIDA');
                }
            }
        }
        $rules=$this->catalog['capacidades']['providers'];
        foreach (['pix','cora','inter_cobranca'] as $kind) {
            if (!isset($config['providers'][$kind])) continue;
            $c=$config['providers'][$kind];
            $bank=$kind==='pix'?($c['provider']??''):$kind;
            self::check(isset($rules[$bank]) && ($kind!=='pix'||!in_array($bank,['cora','inter_cobranca'],true)),'PROVEDOR_INVALIDO');
            $spec=$rules[$bank];
            $c=($spec[$config['mode']]??[])+array_diff_key($spec,['live'=>1,'sandbox'=>1])+$c;
            if (!in_array($bank,['efi','custom'],true) && $config['mode']!=='demo') {
                self::check(!empty($c['base']) && !empty($c['oauth']),'ENDPOINT_DO_CONVENIO_AUSENTE');
                self::check(in_array($c['auth_style']??'',['client','basic','body'],true),'OAUTH_INVALIDO');
            }
            $config['providers'][$kind]=$c;
        }
        $this->config=$config;
    }

    private static function check(bool $ok,string $code='PARAMETRO_INVALIDO',int $status=422): void
    {
        if (!$ok) throw new BankingException($code,$status);
    }

    private function validate(array $s,mixed $v): mixed
    {
        switch ($s['type']) {
            case 'object':
                self::check(is_array($v) && !array_diff_key($v,$s['properties']) && !array_diff($s['required']??[],array_keys($v)),'CAMPOS_INVALIDOS');
                $obj=[];
                foreach ($s['properties'] as $k=>$prop) {
                    if (array_key_exists($k,$v)) $obj[$k]=$this->validate($prop,$v[$k]);
                    elseif (isset($prop['default'])) $obj[$k]=$prop['default'];
                }
                return $obj;
            case 'string':
                self::check(is_string($v) && trim($v)===$v && !preg_match('/[\x00-\x1f]/',$v));
                $len=preg_match_all('/./us',$v);
                self::check($len>=($s['minLength']??1) && $len<=($s['maxLength']??255));
                if (isset($s['pattern'])) self::check(preg_match('~'.$s['pattern'].'~D',$v)===1);
                if (isset($s['enum'])) self::check(in_array($v,$s['enum'],true));
                break;
            case 'array':
                self::check(is_array($v) && array_is_list($v) && count($v)>=$s['minItems'] && count($v)<=$s['maxItems']);
                foreach ($v as $i) $this->validate($s['items'],$i);
                break;
            case 'boolean': self::check(is_bool($v)); break;
            case 'integer':
                self::check(is_int($v) && $v>=($s['minimum']??(($s['exclusiveMinimum']??-1)+1)) && $v<=($s['maximum']??PHP_INT_MAX));
                break;
            default: throw new BankingException('CONTRATO_INVALIDO');
        }
        return $v;
    }

    private function enabled(string $op): bool
    {
        $s=$this->catalog[$op];
        $kind=$s['adapter'];
        if ($kind==='local') return true;
        $p=$this->config;
        $c=$p['providers'][$kind==='efi_pix'?'pix':$kind]??null;
        return $c!==null && in_array($s['scope'],$p['scopes'],true)
            && ($s['scope']!=='debitar'||($p['max_debit_cents']??0)>0)
            && ($p['mode']!=='sandbox'||$s['sandbox'])
            && ($op!=='cobrar_debito'||($c['debit_enabled']??false)===true)
            && ($kind!=='efi_pix'||($c['provider']??'efi')==='efi');
    }

    private function expand(mixed $v,array $d,array $ctx): mixed
    {
        if (is_array($v)) {
            $out=[];
            foreach ($v as $k=>$el) {
                $x=$this->expand($el,$d,$ctx);
                if ($x!==null) $out[$k]=$x;
            }
            return $out;
        }
        if (!is_string($v)) return $v;
        if ($v[0]==='$') {
            foreach (explode('.',substr($v,1)) as $k) $d=$d[$k]??null;
            return $d;
        }
        if ($v[0]==='@') return $ctx[substr($v,1)]??null;
        if ($v[0]==='#') return str_replace('@demoid',$ctx['demoid'],substr($v,1));
        return $v;
    }

    private function context(string $op,array $s,array $d,array $c): array
    {
        self::check(($d['confirmar']??true)===true,'CONFIRMACAO_NECESSARIA');
        foreach (['inicio','fim','data','vencimento'] as $k) if (isset($d[$k])) {
            $format=strlen($d[$k])===10?'Y-m-d':'Y-m-d\TH:i:s\Z';
            $dt=\DateTimeImmutable::createFromFormat('!'.$format,$d[$k],new \DateTimeZone('UTC'));
            self::check($dt && $dt->format($format)===$d[$k],'DATA_INVALIDA');
        }
        self::check(!isset($d['inicio'],$d['fim']) || $d['inicio']<=$d['fim'],'PERIODO_INVALIDO');
        $n=$d['valor_centavos']??0;
        if ($s['scope']==='debitar') self::check($n<=$this->config['max_debit_cents'],'LIMITE_DEBITO',403);
        if ($op==='emitir_boleto') self::check($n>=20);
        if (in_array($op,['cobrar_pix','cobrar_pix_vencimento','enviar_pix','configurar_webhook_pix','webhook_pix'],true)) {
            self::check(!empty($c['pix_key']),'CHAVE_PIX_AUSENTE');
        }
        if ($op==='configurar_webhook_pix') self::check(!empty($c['webhook']),'WEBHOOK_AUSENTE');
        if ($op==='iniciar_pagamento' && $c['mode']==='sandbox') self::check($d['banco_id']===600);
        $ctx=['sandbox'=>$c['mode']==='sandbox','brl'=>sprintf('%d.%02d',intdiv($n,100),$n%100),'amount'=>$n/100,
            'pixkey'=>$c['pix_key']??null,'instruction'=>'Referente a '.($d['referencia']??''),'accttype'=>$d['tipo']??'BANK',
            'webhook'=>$c['webhook']??null,'redirect'=>$c['redirect']??null,'callbacks'=>$c['callbacks']??null];
        if (!empty($c['webhook'])) $ctx['hooks']=[$c['webhook']];
        if (isset($d['finalidade'])) $ctx[$d['finalidade']]=true;
        if (isset($d['pagador'])) {
            $cpf=strlen($d['pagador']['documento'])===11;
            $ctx['doc_type']=$cpf?'CPF':'CNPJ';
            $ctx['person_type']=$cpf?'FISICA':'JURIDICA';
            $a=$d['pagador']['endereco'];
            $ctx['street']=$a['rua'].', '.$a['numero'];
        }
        if (isset($d['devedor'])) {
            $doc=$d['devedor']['documento'];
            $ctx['debtor']=['nome'=>$d['devedor']['nome'],(strlen($doc)===11?'cpf':'cnpj')=>$doc];
        }
        if ($op==='agendar_pix') {
            $date=new \DateTimeImmutable($d['inicio']);
            if ($d['frequencia']==='WEEKLY') $ctx['weekday']=strtoupper($date->format('l'));
            if ($d['frequencia']==='MONTHLY') $ctx['monthday']=(int)$date->format('j');
        }
        if ($s['path']==='/checkouts') {
            $methods=$d['meios']??[$s['payment_method']];
            self::check(count($methods)===count(array_unique($methods)));
            self::check(!in_array('DEBIT_CARD',$methods,true)||($c['debit_enabled']??false)===true,'DEBITO_NAO_HABILITADO',403);
            $ctx['methods']=array_map(fn($m)=>['type'=>$m],$methods);
            if (in_array('CREDIT_CARD',$methods,true)) {
                $ctx['installments']=[['type'=>'CREDIT_CARD','config_options'=>[['option'=>'INSTALLMENTS_LIMIT','value'=>(string)$d['parcelas']]]]];
            } else self::check(($d['parcelas']??1)===1);
        }
        return $ctx;
    }

    private function once(string $key,string $op,array $data,callable $fn): array
    {
        self::check(preg_match('/^[a-zA-Z0-9_-]{16,64}$/D',$key)===1,'CHAVE_IDEMPOTENCIA_INVALIDA');
        $p=$this->config;
        $name=hash('sha256',$p['mode'].':'.$p['profile'].':'.$key);
        $digest=hash_hmac('sha256',json_encode([$name,$op,$data],JSON_THROW_ON_ERROR),$this->secret??'demo');
        if ($this->secret===null) {
            if (isset($this->memory[$name])) {
                self::check($digest===$this->memory[$name][0],'CHAVE_REUTILIZADA',409);
                return ['repetida'=>true]+$this->memory[$name][1];
            }
            $answer=$fn();
            $this->memory[$name]=[$digest,$answer];
            return $answer;
        }
        $path=$p['directory'].DIRECTORY_SEPARATOR.$name.'.argws';
        $file=@fopen($path,'xb');
        if (!$file) {
            $stored=@file_get_contents($path);
            self::check(is_string($stored) && strlen($stored)>40,'RECONCILIAR_ANTES_DE_REPETIR',409);
            $text=sodium_crypto_secretbox_open(substr($stored,24),substr($stored,0,24),$this->secret);
            self::check(is_string($text),'RECONCILIAR_ANTES_DE_REPETIR',409);
            [$saved,$time,$answer]=json_decode($text,true,512,JSON_THROW_ON_ERROR);
            self::check(hash_equals($saved,$digest),'CHAVE_REUTILIZADA',409);
            self::check(time()-$time<86400,'RESULTADO_EXPIRADO_CONSULTE_PROVEDOR',409);
            return ['repetida'=>true]+$answer;
        }
        try {
            self::check(fsync($file),'RESERVA_INVALIDA',500);
            $answer=$fn();
            $nonce=random_bytes(24);
            $payload=$nonce.sodium_crypto_secretbox(json_encode([$digest,time(),$answer],JSON_THROW_ON_ERROR),$nonce,$this->secret);
            self::check(fwrite($file,$payload)===strlen($payload) && fsync($file),'RECONCILIAR_ANTES_DE_REPETIR',409);
            return $answer;
        } finally { fclose($file); }
    }

    private static function summary(string $op,array $r): array
    {
        $m=[];
        if ($op==='consultar_codigo') $m['comprovacao']=hash('sha256',json_encode($r,JSON_THROW_ON_ERROR));
        foreach (['invoiceUrl'=>'url_pagamento','init_point'=>'url_pagamento','identificationField'=>'linha_digitavel','bankSlipUrl'=>'pdf'] as $field=>$target) {
            if (!empty($r[$field])) $m[$target]=$r[$field];
        }
        if ($op==='asaas_qr_pix' && isset($r['payload'])) $m['copia_cola']=$r['payload'];
        if (isset($r['paymentUrl'])) $m['url_pagamento']=$r['paymentUrl'];
        if (isset($r['consentUrl'])) $m['url_consentimento']=$r['consentUrl'];
        if (isset($r['pixCopiaECola'])||isset($r['qrcode'])) $m['copia_cola']=$r['pixCopiaECola']??$r['qrcode'];
        if (in_array($op,['checkout','link_boleto','cobrar_credito','cobrar_debito','consultar_checkout'],true)) {
            foreach ($r['links']??[] as $l) if ($l['rel']==='PAY') $m['url_pagamento']=$l['href'];
        }
        foreach ($r['charges']??[$r] as $charge) if (isset($charge['payment_method']['boleto'])) {
            $b=$charge['payment_method']['boleto'];
            $m['linha_digitavel']=$b['formatted_barcode']??null;
            $m['codigo_barras']=$b['barcode']??null;
            foreach ($charge['links']??[] as $l) if (($l['media']??'')==='application/pdf' || str_ends_with($l['href'],'.pdf')) $m['pdf']=$l['href'];
        }
        if (!empty($r['next']) && is_string($r['next'])) {
            parse_str((string)parse_url($r['next'],PHP_URL_QUERY),$q);
            $m['cursor']=$q['after']??null;
        }
        return $m;
    }

    private function call(string $op,array $data,?string $key=null): array
    {
        self::check($this->enabled($op),'OPERACAO_NAO_HABILITADA',403);
        $s=$this->catalog[$op];
        $kind=$s['adapter'];
        $p=$this->config;
        $d=$this->validate($s['input'],$data);
        $info=['perfil'=>$p['profile'],'ambiente'=>$p['mode'],'operacao'=>$op,'adaptador'=>$kind,'repetida'=>false];
        if ($kind==='local') return $info+['dados'=>['operacoes'=>array_values(array_filter(array_keys($this->catalog),$this->enabled(...)))],'resumo'=>[]];
        $c=['mode'=>$p['mode']]+$p['providers'][$kind==='efi_pix'?'pix':$kind];
        $ctx=$this->context($op,$s,$d,$c);
        $path=preg_replace_callback('/\{(\w+)\}/',fn($m)=>rawurlencode((string)($m[1]==='pixkey'?$ctx['pixkey']:$d[$m[1]])),$s['path']);
        $req=['method'=>$s['method'],'path'=>$path,'body'=>$this->expand($s['body'],$d,$ctx),'query'=>$this->expand($s['query'],$d,$ctx)];
        $run=function() use ($c,$kind,$info,$ctx,$d,$s,$key,$req,$op) {
            if ($op==='iniciar_pagamento' && $c['mode']==='live') {
                $banks=$this->transport->send('pluggy',$c,['method'=>'GET','path'=>'/connectors','query'=>['sandbox'=>false,'supportsPaymentInitiation'=>true],'body'=>null],null);
                self::check((bool)array_filter($banks['results'],fn($b)=>$b['id']===$d['banco_id'] && !empty($b['supportsPaymentInitiation']) && empty($b['isSandbox'])),'BANCO_NAO_HABILITADO',403);
            }
            if ($op==='pagar_boleto') {
                $lookup=$c['mode']==='demo'?$this->consultarCodigo(['codigo'=>$d['codigo']])['dados']:
                    $this->transport->send($kind,$c,['method'=>'GET','body'=>null]+$req,null);
                self::check(hash_equals(self::summary('consultar_codigo',$lookup)['comprovacao'],$d['comprovacao']) &&
                    ($lookup['valores']['final']??null)===$d['valor_centavos'],'REVISE_BOLETO_E_VALOR',409);
            }
            $ctx['demoid']=$d['id']??$d['txid']??$d['envio_id']??'demo-'.substr(hash('sha256',$key??$op),0,12);
            $r=$c['mode']==='demo'?$this->expand($s['demo'],$d,$ctx):$this->transport->send($kind,$c,$req,$key);
            return $info+['dados'=>$r,'resumo'=>self::summary($op,$r)];
        };
        return $s['scope']==='ler'?$run():$this->once($key??'',$op,$d,$run);
    }

    public function __debugInfo(): array
    {
        return ['mode'=>$this->config['mode'],'profile'=>$this->config['profile']];
    }
    public function transacoes(string $contaId, ?string $inicio=null, ?string $fim=null, int $maxPaginas=1000): \Generator
    {
        $params=array_filter(['conta_id'=>$contaId,'inicio'=>$inicio,'fim'=>$fim],fn($v)=>$v!==null);
        $seen=[];
        for ($i=0;$i<$maxPaginas;$i++) {
            $page=$this->extrato($params);
            foreach ($page['dados']['results'] as $record) {
                yield $record;
            }
            $cursor=$page['resumo']['cursor']??null;
            if ($cursor===null) {
                if (!empty($page['dados']['next'])) throw new BankingException('CURSOR_INVALIDO');
                return;
            }
            if (isset($seen[$cursor])) throw new BankingException('CURSOR_REPETIDO');
            $seen[$cursor]=true;
            $params['cursor']=$cursor;
        }
        throw new BankingException('LIMITE_DE_PAGINAS');
    }

}
