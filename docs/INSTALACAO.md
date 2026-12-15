# Como instalar e usar

Todos os exemplos começam em demonstração, sem credenciais. Configure o perfil apenas depois de conferir o fluxo desejado. Os métodos de escrita recebem uma chave de idempotência estável por pedido. Guarde-a no ERP antes do primeiro envio.

Para receber por chave sem contratar uma API, siga o guia de [Pix Copia e Cola local](MULTIBANCO.md#pix-por-chave).

## PHP

Requer PHP 8.1+ de 64 bits e extensões curl, json e sodium. O ZIP PHP da release contém um vendor funcional gerado por Composer. No clone, execute `composer install --working-dir=examples/php` para gerá-lo. Para consumir a tag estável direto do GitHub no seu ERP, use estes comandos.

```bash
composer config repositories.argws-banking vcs https://github.com/wkarts/ARGWS-Banking
composer require "argws/banking:^0.4"
```

Após a indexação no Packagist, basta o segundo comando. Rode `php examples/php/demo.php` a partir da raiz. Para integrar ao seu próprio projeto, copie a pasta php para packages/argws/banking e configure o repositório Composer local. Preserve o vendor do ERP.

```bash
composer config repositories.argws-banking path packages/argws/banking
composer require argws/banking:0.6.2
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

1. Confira o SHA-256 do EXE com `Get-FileHash .\ARGWS-Banking-Delphi-Setup-0.6.2.exe`. O arquivo não possui assinatura Authenticode.
2. Marque uma ou mais linhas na tela de seleção. Escolha a arquitetura da IDE. Se a instalação não aparecer, use o modo manual e selecione a pasta que contém bin e lib. Feche apenas as IDEs selecionadas antes de instalar.
3. Por padrão, o instalador universal extrai os fontes temporariamente e usa o Delphi local para compilar. Instala os BPLs de design e execução, os DCUs, o DCP de execução e metadados em `%LOCALAPPDATA%\ARGWS\Banking\compiled`. O caminho de DCUs pode ser adicionado ao Library Path existente. Caso não exista uma configuração de biblioteca, acrescente manualmente a pasta de saída ao Search Path do projeto. As arquiteturas de destino adicionais exigem compilação própria.
4. Para manter os fontes ou o DemoVCL.exe marque as opções correspondentes. Existe também a opção somente fontes. A atualização reutiliza uma pasta por IDE e arquitetura, como `compiled\22-Win32` para o Delphi 11. Depois de validar e registrar a nova instalação, o instalador limpa os binários antigos reconhecidos daquele alvo. Selecione todas as IDEs que deseja atualizar. As outras IDEs e os dados de contas são preservados. Arquivos adicionais ou em uso podem manter uma pasta antiga no disco. Consulte o log se isso ocorrer. Se algum projeto tiver um caminho manual com sufixo aleatório, atualize-o para o caminho fixo.
5. Na paleta ARGWS, a fachada de banco indica TArgwsBanking e os cartões sobrepostos identificam TArgwsBankingManager. Dê dois cliques no gerenciador para abrir o [cadastro VCL de contas](MULTIBANCO.md). O menu de contexto mantém a simulação com contas fictícias. Valores de Timeout e eventos OnBeforeExecute, OnAfterExecute e OnError ficam no Inspetor de Objetos. Mode e PixProvider podem ser consultados em execução. Use eventos para observação e não lance exceções após operações financeiras bem-sucedidas.
6. Consulte `%LOCALAPPDATA%\ARGWS\Banking\installation.log` para ver a IDE, projeto, comando e saída. O registro de cada IDE é realizado após os testes. Para remover use Aplicativos do Windows.

### Compilação e navegação no Delphi

Antes de trocar os binários, o instalador compila e executa um projeto de teste em uma pasta separada com os três DCUs da SDK, sem fontes. O projeto chama `Bancos` no modo de demonstração. Confira a saída de `TestDcu.exe` no log. O modo binário desativa os símbolos de navegação e depuração da SDK.

Para abrir implementações com Ctrl+clique ou depurar a SDK, selecione **Instalar também os fontes** e mantenha a opção de Library Path marcada. O instalador adiciona os fontes ao Browsing Path da IDE e usa a pasta compilada no Search Path. Se configurar manualmente, use `%LOCALAPPDATA%\ARGWS\Banking\delphi` no Browsing Path.

Se o Delphi ainda solicitar `Argws.Operations.inc`, feche a IDE, atualize o componente e verifique se o projeto possui uma cópia antiga de `ArgwsBanking.pas`, algum DCU antigo ou um caminho antigo no Search Path. No Delphi 11 para Win32, use `%LOCALAPPDATA%\ARGWS\Banking\compiled\22-Win32`. Reabra o projeto e execute **Project > Build**. Não copie arquivos para a pasta `bin` da IDE.

### Instalar pelo código ou distribuir apenas binários

No clone, use PowerShell na raiz. Confira o ID real com Detect e substitua o exemplo abaixo. A instalação direta registra o pacote na pasta de saída do clone. Execute Remove antes de mover ou excluir o clone.

```powershell
.\installer\Delphi.ps1 -Action Detect
.\installer\Delphi.ps1 -Action Install -Selection 37-Win32 -Source .\delphi -LibraryPath -WithSources -KeepDemo
.\installer\Delphi.ps1 -Action Remove
```

O EXE universal contém fontes para a compilação temporária. Se a distribuição não puder conter nenhum fonte Delphi, use o comando abaixo com Delphi licenciado e NSIS 3 instalado. Ele cria em dist outro EXE específico da versão selecionada. Esse EXE inclui só as seis unidades binárias de distribuição, identificador do compilador e a rotina de instalação. A máquina de destino precisa da mesma compilação do Delphi, conferida por SHA-256.

```powershell
.\installer\BuildBinary.ps1 -Selection 37-Win32 -MakeNSIS 'C:\Program Files (x86)\NSIS\makensis.exe'
```

### Uso pelos fontes

Abra `delphi/DemoVCL.dpr` para o formulário ou `delphi/DemoBanking.dpr` para console e compile as units da mesma versão. As operações e o catálogo já fazem parte de `ArgwsBanking.pas`. Para registrar manualmente, abra `ArgwsBankingD.dpk` e use Install na arquitetura da IDE. Mantenha o arquivo ArgwsPalette.dcr ao lado da unit ArgwsRegister.pas. O pacote de design incorpora as units e os ícones. A instalação a partir dos fontes verifica a presença dos recursos no BPL antes do registro. O pacote `ArgwsBankingR.dpk` é opcional para aplicações com pacotes de execução. Compile `TestBanking.dpr` e execute os 81 casos simulados. Use `TestAccounts.dpr` para validar cadastro e roteamento. O instalador aguarda `DemoVCL.exe /selftest` em uma pasta temporária e registra os arquivos selecionados mesmo se o Windows atrasar a limpeza desse diretório.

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
python -m pip install dist/argws_banking-0.6.2-py3-none-any.whl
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
