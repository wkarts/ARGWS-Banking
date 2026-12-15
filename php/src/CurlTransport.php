<?php
declare(strict_types=1);
namespace Argws\Banking;

final class CurlTransport implements Transport
{
    private array $tokens=[];

    private static function secret(array $c, string $field): string
    {
        $s=getenv($c[$field]??'');
        if ($s===false || $s==='' || strpbrk($s,"\r\n")!==false) {
            throw new BankingException('CONFIGURACAO_AUSENTE_'.$field);
        }
        return $s;
    }

    private function http(string $method,string $url,array $headers,?array $body,array $tls,bool $form=false): array
    {
        $parts=parse_url($url);
        if (($parts['scheme']??'')!=='https' || empty($parts['host']) || isset($parts['user']) || isset($parts['fragment'])) {
            throw new BankingException('URL_INVALIDA');
        }
        foreach ($headers as $line) {
            if (strpbrk($line,"\r\n")!==false) throw new BankingException('HEADER_INVALIDO');
        }
        $h=curl_init($url);
        $buf='';
        $opts=$tls+[
            CURLOPT_CUSTOMREQUEST=>$method, CURLOPT_FOLLOWLOCATION=>false, CURLOPT_TIMEOUT=>30,
            CURLOPT_CONNECTTIMEOUT=>6, CURLOPT_PROXY=>'', CURLOPT_SSL_VERIFYHOST=>2,
            CURLOPT_SSL_VERIFYPEER=>true, CURLOPT_SSLVERSION=>CURL_SSLVERSION_TLSv1_2,
            CURLOPT_WRITEFUNCTION=>static function($h,$chunk) use (&$buf) {
                if (strlen($buf)+strlen($chunk)>16777216) return 0;
                $buf.=$chunk;
                return strlen($chunk);
            }
        ];
        if ($body!==null) {
            $headers[]='Content-Type: '.($form?'application/x-www-form-urlencoded':'application/json');
            $opts[CURLOPT_POSTFIELDS]=$form?http_build_query($body):json_encode($body,JSON_THROW_ON_ERROR);
        }
        $opts[CURLOPT_HTTPHEADER]=$headers;
        if (!curl_setopt_array($h,$opts) || curl_exec($h)===false) {
            throw new BankingException('RESPOSTA_INDETERMINADA',502);
        }
        $status=(int)curl_getinfo($h,CURLINFO_RESPONSE_CODE);
        if ($status<200 || $status>=300) {
            throw new BankingException($status>=400 && $status<500?'PROVEDOR_RECUSOU':'RESPOSTA_INDETERMINADA',$status);
        }
        $result=$buf===''?[]:json_decode($buf,true,512,JSON_BIGINT_AS_STRING);
        if (!is_array($result)) throw new BankingException('RESPOSTA_INVALIDA',502);
        return $result;
    }

    public function send(string $provider,array $options,array $request,?string $key): array
    {
        $c=$options;
        $test=$c['mode']==='sandbox';
        $tls=[];
        $bank=$provider==='pix'?($c['provider']??''):$provider;
        if ($provider==='asaas') {
            $base=$test?'https://api-sandbox.asaas.com/v3':'https://api.asaas.com/v3';
            $headers=['access_token: '.self::secret($c,'token_env'),'User-Agent: ARGWS-Banking'];
        } elseif ($provider==='mercado_pago') {
            $base='https://api.mercadopago.com';
            $token=self::secret($c,'token_env');
            if ($test && !str_starts_with($token,'TEST-')) throw new BankingException('TOKEN_DE_TESTE_OBRIGATORIO');
            $headers=['Authorization: Bearer '.$token];
        } elseif ($provider==='pagbank') {
            $base=$test?'https://sandbox.api.pagseguro.com':'https://api.pagseguro.com';
            $headers=['Authorization: Bearer '.self::secret($c,'token_env')];
            if ($key!==null) $headers[]='x-idempotency-key: '.$key;
        } else {
            if ($provider==='pluggy') {
                $base='https://api.pluggy.ai';
                $auth=$base.'/auth';
            } else {
                $tls=[CURLOPT_SSLCERT=>self::secret($c,'cert_env'),CURLOPT_SSLKEY=>self::secret($c,'key_env')];
                if (isset($c['password_env'])) $tls[CURLOPT_KEYPASSWD]=self::secret($c,'password_env');
                if ($provider==='efi_contas' && !$test) {
                    $base='https://pagarcontas.api.efipay.com.br';
                    $auth=$base.'/v1/oauth/token';
                } elseif (in_array($provider,['pix','cora','inter_cobranca'],true) && $bank!=='efi') {
                    $base=rtrim($c['base'],'/');
                    $auth=$c['oauth'];
                } elseif (in_array($provider,['efi_pix','pix'],true) && ($c['provider']??'efi')==='efi') {
                    $base=$test?'https://pix-h.api.efipay.com.br':'https://pix.api.efipay.com.br';
                    $auth=$base.'/oauth/token';
                    if ($provider==='pix') $base.='/v2';
                } else throw new BankingException('PROVEDOR_INVALIDO');
            }
            $id=self::secret($c,'client_env');
            $style=$provider==='pluggy'?'basic':($c['auth_style']??'basic');
            $secret=$style==='client'?'':self::secret($c,'secret_env');
            $idx=hash('sha256',serialize([$provider,$c,$id,$secret,$tls]));
            if (($this->tokens[$idx][0]??0)<=time()) {
                if ($provider==='pluggy') {
                    $r=$this->http('POST',$auth,[],['clientId'=>$id,'clientSecret'=>$secret],[]);
                    $prefix='X-API-KEY: ';
                    $token=$r['apiKey']??null;
                } else {
                    $body=['grant_type'=>'client_credentials'];
                    if (!empty($c['scope'])) $body['scope']=$c['scope'];
                    $authHeaders=[];
                    if (in_array($style,['client','body'],true)) {
                        $body['client_id']=$id;
                        if ($style==='body') $body['client_secret']=$secret;
                    } else $authHeaders[]='Authorization: Basic '.base64_encode($id.':'.$secret);
                    $r=$this->http('POST',$auth,$authHeaders,$body,$tls,$c['form']??false);
                    $prefix='Authorization: Bearer ';
                    $token=$r['access_token']??null;
                }
                if (!is_string($token) || $token==='') throw new BankingException('TOKEN_INVALIDO');
                $this->tokens[$idx]=[time()+min(3600,(int)($r['expires_in']??3600))-90,$prefix.$token];
            }
            $headers=[$this->tokens[$idx][1]];
        }
        $query=array_map(fn($v)=>is_bool($v)?($v?'true':'false'):$v,$request['query']);
        if ($bank==='bb') $query['gw-dev-app-key']=self::secret($c,'app_key_env');
        if ($bank==='sicoob') $headers[]='client_id: '.self::secret($c,'client_env');
        if (in_array($bank,['inter','inter_cobranca'],true) && !empty($c['account'])) $headers[]='x-conta-corrente: '.$c['account'];
        if ($bank==='cora' && $key!==null) $headers[]='Idempotency-Key: '.$key;
        $url=$base.$request['path'].($query?'?'.http_build_query($query,'','&',PHP_QUERY_RFC3986):'');
        try {
            return $this->http($request['method'],$url,$headers,$request['body'],$tls);
        } catch (BankingException $e) {
            if ($e->getCode()===401 && isset($idx)) unset($this->tokens[$idx]);
            throw $e;
        }
    }
}
