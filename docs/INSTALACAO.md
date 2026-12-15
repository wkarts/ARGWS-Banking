# Como instalar e usar

Todos os exemplos começam em demonstração, sem credenciais. Configure o perfil apenas depois de conferir o fluxo desejado. Os métodos de escrita recebem uma chave de idempotência estável por pedido. Guarde-a no ERP antes do primeiro envio.

## PHP

Requer PHP 8.1+ de 64 bits e extensões curl, json e sodium. O ZIP PHP da release contém um vendor funcional gerado por Composer. No clone, execute `composer install --working-dir=examples/php` para gerá-lo. Para consumir a tag estável direto do GitHub no seu ERP, use estes comandos.

```bash
composer config repositories.argws-banking vcs https://github.com/wkarts/ARGWS-Banking
composer require "argws/banking:^0.3"
```

Após a indexação no Packagist, basta o segundo comando. Rode `php examples/php/demo.php` a partir da raiz. Para integrar ao seu próprio projeto, copie a pasta php para packages/argws/banking e configure o repositório Composer local. Preserve o vendor do ERP.

```bash
composer config repositories.argws-banking path packages/argws/banking
composer require argws/banking:0.4.0
```

```php
<?php
require __DIR__.'/vendor/autoload.php';
use Argws\Banking\Banking;

$bank = new Banking();
$pedido = ['referencia'=>'FAT-120', 'valor_centavos'=>15990, 'descricao'=>'Mensalidade'];
$r = $bank->cobrarCredito($pedido + ['parcelas'=>3], 'empresa1-FAT-120-credito');
echo $r['resumo']['url_pagamento'];
```

Para o ambiente contratado, instancie `new Banking($perfil)` com o array de configuração. Exemplo de leitura do perfil abaixo.

```php
$perfil = json_decode(file_get_contents('/etc/argws/profile.json'), true, 512, JSON_THROW_ON_ERROR);
if (!is_array($perfil)) throw new RuntimeException('Perfil inválido');
$bank = new Banking($perfil);
$bancos = $bank->bancos(['finalidade'=>'pix']);
```

O iterador transacoes percorre as páginas de extrato. Trate BankingException por getMessage() e getCode(). O exemplo de provider Laravel em examples/BankingServiceProvider.php registra a instância com escopo de requisição. Em aplicações multiempresa, selecione o perfil e os arquivos pelo vínculo autenticado do usuário. Os segredos lidos com getenv precisam estar disponíveis no ambiente do processo PHP, inclusive no PHP-FPM e nos workers.

## Delphi

O componente utiliza a RTL e o WinHTTP do Windows. O catálogo das operações já acompanha os fontes. Não há DLL da ARGWS, arquivo JSON de rotas externo ou runtime de outra linguagem.

### Instalador por usuário

O alvo são os compiladores nativos de Delphi 7, 2005 a 2010, XE a XE8, 10 a 10.4, 11, 12 e 13. Delphi 8 era .NET e fica fora do escopo. Use Windows com PowerShell 5.1 e TLS 1.2. Os testes portáteis usam Free Pascal em modo Delphi. Valide compilador, IDE e certificado no seu Windows antes de usar em produção.

1. Feche as IDEs. Compare o hash com SHA256SUMS via `Get-FileHash .\ARGWS-Banking-Delphi-Setup-0.4.0.exe`. O executável NSIS não tem assinatura Authenticode.
2. Execute o instalador. Ele grava em `%LOCALAPPDATA%\ARGWS\Banking`, busca os compiladores locais, compila os exemplos e pacotes por versão e executa TestBanking. O pacote de design só é registrado após sucesso. Sem compilador, ficam os fontes.
3. Reabra a IDE, procure TArgwsBanking na paleta ARGWS e acrescente `%LOCALAPPDATA%\ARGWS\Banking\delphi` ao Search Path do projeto. Os pacotes compilados ficam em `compiled` por IDE e arquitetura. Não misture BPLs de versões diferentes.
4. Para desinstalar, feche a IDE e use Aplicativos do Windows. Guarde os perfis e os projetos pessoais fora do diretório da instalação.

### Uso pelos fontes

Abra `delphi/DemoBanking.dpr` e compile com os arquivos .inc junto às units. Para registrar manualmente, abra `ArgwsBankingD.dpk` e use Install na arquitetura da IDE. O pacote de design incorpora as units e dispensa carregar outro BPL. O pacote `ArgwsBankingR.dpk` é opcional para aplicações com pacotes de execução. Compile `TestBanking.dpr` e execute os 68 casos simulados.

```pascal
uses SysUtils, ArgwsBanking;

procedure Exemplo;
var
  Bank: TArgwsBanking;
  Resposta: string;
begin
  Bank := TArgwsBanking.Create(nil);
  try
    Resposta := Bank.CobrarDebito(
      '{"referencia":"FAT-121","descricao":"Mensalidade","valor_centavos":15990}',
      'empresa1-FAT-121-debito');
    Writeln(Resposta);
  finally
    Bank.Free;
  end;
end;
```

Para sair da demonstração, passe o conteúdo JSON do perfil para `Bank.Configure(PerfilJSON)` após criar a instância. Em versões ANSI use JSON ASCII com escapes Unicode para caracteres acentuados. Interrompa o fluxo caso a configuração falhe. As funções são síncronas e retornam string JSON. Em VCL ou FMX, use uma instância por tarefa fora da thread visual e monte dados variáveis com um serializador JSON adequado à versão da IDE. Trate EArgwsBanking.Status e Message. Timeout é expresso em milissegundos. Nenhuma credencial é publicada no DFM.

## Python

Instale o wheel por pip. O gerenciador instala as dependências httpx e cryptography. O armazenamento sqlite3 acompanha instalações padrão do Python.

```bash
python -m pip install dist/argws_banking-0.4.0-py3-none-any.whl
```

```python
from argws_banking import Banking

with Banking() as bank:
    r = bank.checkout(
        referencia="FAT-122", descricao="Mensalidade", valor_centavos=15990,
        meios=["CREDIT_CARD","DEBIT_CARD","BOLETO","PIX"], parcelas=3,
        chave="empresa1-FAT-122-checkout",
    )
    print(r["resumo"]["url_pagamento"])
```

Para usar os provedores, carregue o perfil com json e informe-o a Banking.

```python
import json
from pathlib import Path
from argws_banking import Banking

perfil = json.loads(Path("/etc/argws/profile.json").read_text(encoding="utf-8"))
if not isinstance(perfil, dict):
    raise ValueError("Perfil inválido")
with Banking(perfil) as bank:
    print(bank.bancos(finalidade="pix")["dados"])
```

O iterador transacoes percorre o extrato. BankingError expõe code, status e upstream. O argumento chave das escritas representa a idempotência. A chave Pix de recebimento fica no perfil.
