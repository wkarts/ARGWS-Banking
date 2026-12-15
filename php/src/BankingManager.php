<?php
declare(strict_types=1);
namespace Argws\Banking;

final class BankingManager
{
    private array $accounts = [];
    private array $defaults = [];
    private array $pins = [];
    private ?string $mode = null;
    private array $catalog;

    public function __construct(private readonly ?string $directory = null)
    {
        $this->catalog = json_decode(file_get_contents(__DIR__.'/contract.json'), true, 512, JSON_THROW_ON_ERROR);
    }

    public function register(string $id, array $routes, ?array $config=null, bool $enabled=true, ?Transport $transport=null): void
    {
        if (!preg_match('/^[a-zA-Z0-9_-]{1,64}$/D',$id)) throw new BankingException('CONTA_INVALIDA',422);
        if (isset($this->accounts[$id])) throw new BankingException('CONTA_DUPLICADA',409);
        $mode = $config===null ? 'demo' : ($config['mode']??'');
        if ($this->mode!==null && $mode!==$this->mode) throw new BankingException('AMBIENTES_DIFERENTES',422);
        if ($config!==null) {
            if (($config['profile']??null)!==$id) throw new BankingException('PERFIL_DIFERENTE',422);
            if (!$this->directory || !is_dir($this->directory)) throw new BankingException('DIRETORIO_ROTEAMENTO',422);
        }
        if (!$routes) throw new BankingException('ROTAS_INVALIDAS',422);
        $client = new Banking($config,$transport);
        $enabledOps = $client->capacidades()['dados']['operacoes'];
        foreach ($routes as $channel=>$op) {
            if (!in_array($op,$this->catalog['capacidades']['channels'][$channel]??[],true) || !in_array($op,$enabledOps,true)) {
                throw new BankingException('ROTA_INVALIDA',422);
            }
        }
        $this->accounts[$id] = compact('client','routes','enabled');
        $this->mode = $mode;
    }

    public function registerPix(string $id, PixLocal $client, bool $enabled=true): void
    {
        if (!preg_match('/^[a-zA-Z0-9_-]{1,64}$/D',$id)) throw new BankingException('CONTA_INVALIDA',422);
        if (isset($this->accounts[$id])) throw new BankingException('CONTA_DUPLICADA',409);
        if ($this->mode!==null && $this->mode!=='live') throw new BankingException('AMBIENTES_DIFERENTES',422);
        if ($this->directory!==null && !is_dir($this->directory)) throw new BankingException('DIRETORIO_ROTEAMENTO',422);
        $routes=['pix'=>'pix_copia_cola'];
        $this->accounts[$id]=compact('client','routes','enabled');
        $this->mode='live';
    }

    public function pixCopiaCola(mixed $valorCentavos, mixed $txid, ?string $account=null): string
    {
        $client=$this->accounts[$this->select('pix',$account)]['client'];
        if (!$client instanceof PixLocal) throw new BankingException('CONTA_PIX_LOCAL_NECESSARIA',422);
        return $client->copiaCola($valorCentavos,$txid);
    }

    public function setEnabled(string $id, bool $enabled): void
    {
        if (!isset($this->accounts[$id])) throw new BankingException('CONTA_INVALIDA',422);
        $this->accounts[$id]['enabled'] = $enabled;
    }

    public function accounts(): array
    {
        $result=[];
        foreach ($this->accounts as $id=>$c) $result[]=['id'=>(string)$id,'enabled'=>$c['enabled'],'routes'=>$c['routes']];
        return $result;
    }

    public function setDefault(string $channel, string $id): void
    {
        $this->defaults[$channel] = $this->select($channel,$id);
    }

    private function select(string $channel, ?string $account): string
    {
        $id = $account ?? $this->defaults[$channel] ?? null;
        $valid = array_filter($this->accounts,fn($c)=>$c['enabled'] && isset($c['routes'][$channel]));
        if ($id===null) {
            if (!$valid) throw new BankingException('SEM_CONTA_HABILITADA',403);
            if (count($valid)!==1) throw new BankingException('INFORME_A_CONTA',409);
            $id = (string)array_key_first($valid);
        }
        if (!isset($valid[$id])) throw new BankingException('CONTA_OU_MEIO_INDISPONIVEL',403);
        return $id;
    }

    private function pin(string $key, string $target): void
    {
        if (!preg_match('/^[a-zA-Z0-9_-]{16,64}$/D',$key)) throw new BankingException('CHAVE_IDEMPOTENCIA_INVALIDA',422);
        $name = hash('sha256',$this->mode.':'.$key);
        if ($this->mode==='demo' || $this->directory===null) {
            $previous = $this->pins[$name] ??= $target;
        } else {
            $path = $this->directory.DIRECTORY_SEPARATOR.$name.'.route';
            $file = @fopen($path,'xb');
            if ($file) {
                try {
                    if (fwrite($file,$target)!==strlen($target) || !fsync($file)) throw new BankingException('RESERVA_INVALIDA',500);
                    $previous = $target;
                } finally { fclose($file); }
            } else $previous = @file_get_contents($path);
        }
        if ($previous!==$target) throw new BankingException('CHAVE_VINCULADA_A_OUTRA_ROTA',409);
    }

    public function charge(string $channel, array $data, string $key, ?string $account=null): array
    {
        $id = $this->select($channel,$account);
        $c = $this->accounts[$id];
        $op = $c['routes'][$channel];
        if ($op==='pix_copia_cola') {
            if (count($data)!==2 || !isset($data['valor_centavos'],$data['txid'])) throw new BankingException('PARAMETRO_INVALIDO',422);
            $code=$this->pixCopiaCola($data['valor_centavos'],$data['txid'],$id);
            $this->pin($key,"$id:$channel:$op:".hash('sha256',$code));
            return ['conta'=>$id,'meio'=>$channel,'operacao'=>$op,'ambiente'=>'local',
                'resumo'=>['copia_cola'=>$code],'dados'=>$data+['status'=>'AGUARDANDO_PAGAMENTO']];
        }
        if ($op==='asaas_cobrar') {
            $method = ['pix'=>'PIX','credito'=>'CREDIT_CARD','boleto'=>'BOLETO'][$channel];
            if (array_key_exists('meio',$data) && $data['meio']!==$method) throw new BankingException('MEIO_DIVERGENTE',422);
            $data['meio']=$method;
        }
        $this->pin($key,"$id:$channel:$op");
        $method = lcfirst(str_replace(' ','',ucwords(str_replace('_',' ',$op))));
        return ['conta'=>$id,'meio'=>$channel]+$c['client']->$method($data,$key);
    }

    public function __debugInfo(): array { return $this->accounts(); }
}
