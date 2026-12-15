# Perfis multibanco

Crie uma instância por empresa, conta, provedor e ambiente. Dê a cada combinação um identificador profile e um diretório exclusivos. Para mudar de banco use outra instância. Preserve a chave de cada tentativa e concilie o resultado na mesma conta. Uma resposta incerta nunca deve disparar automaticamente nova cobrança em outro provedor.

## Pix por chave

Quem recebe informa uma vez a chave Pix, o nome do recebedor e a cidade. Para cada pedido, a aplicação informa o valor inteiro em centavos e um identificador alfanumérico de 1 a 25 caracteres sem espaços nem pontuação. O resultado é o texto Pix Copia e Cola para compartilhar ou codificar como QR. A geração local não requer servidor, token, certificado ou consentimento de Open Finance. Não há consulta de titularidade ao DICT.

### Uso no formulário

1. Dê dois cliques no gerenciador ou abra **Gerenciar contas**. Em **Nova conta**, escolha **Pix por chave (sem API)**. Informe um identificador interno e um apelido. A modalidade Pix já vem selecionada.
2. Em **Pix por chave**, preencha chave, nome e cidade. Use CPF ou CNPJ sem máscara, telefone com +DDI, e-mail em minúsculas ou chave aleatória. O nome aceita até 25 caracteres e a cidade até 15. A SDK converte acentos portugueses para caracteres simples. Use abreviações reconhecíveis quando necessário.
3. Clique em **Validar cadastro** para verificar o formato. Confira os dados do recebedor antes de habilitar e salvar. Para gerar um código pagável pelo formulário, use um arquivo de produção. Um arquivo de homologação existente permanece em homologação. Defina outro **AccountsFile** para produção.
4. Na aba **Pix por chave**, digite o valor em reais, por exemplo 159,90, e o pedido, por exemplo PEDIDO123. Clique em **Gerar Pix** e depois em **Copiar código**. Alterar o valor, o pedido ou a conta limpa o código anterior. A geração não registra uma cobrança no banco.
5. Para operações pelo ERP, configure a conta padrão na aba **Contas padrão** ou passe o identificador interno explicitamente. Se o comprador digitar apenas a chave, o identificador do pedido pode não acompanhar o crédito. Oriente-o a usar o código completo.

### Geração direta nas três linguagens

Os exemplos usam uma chave fictícia. Um código gerado com uma chave válida pode receber dinheiro real. O identificador do pedido deve ser exclusivo no sistema do recebedor. A classe local é independente do modo de demonstração dos clientes de API.

#### Delphi

```pascal
uses ArgwsBanking;

function CodigoDaVenda: string;
var P: TArgwsPixLocal;
begin
  P := TArgwsPixLocal.Create('loja@example.com', 'Loja Exemplo', 'Salvador');
  try
    Result := P.CopiaCola(15990, 'PEDIDO123');
  finally
    P.Free;
  end;
end;
```

Com o cadastro VCL carregado, basta chamar `Gestor.PixCopiaCola(15990, 'PEDIDO123')`. O terceiro argumento opcional seleciona a conta. Essa função só aceita uma conta Pix local habilitada.

#### PHP

```php
use Argws\Banking\PixLocal;
use Argws\Banking\BankingManager;

$pix = new PixLocal('loja@example.com', 'Loja Exemplo', 'Salvador');
$codigo = $pix->copiaCola(15990, 'PEDIDO123');

$gestor = new BankingManager();
$gestor->registerPix('matriz', $pix);
$gestor->setDefault('pix', 'matriz');
$codigo = $gestor->pixCopiaCola(15990, 'PEDIDO123');
```

#### Python

```python
from argws_banking import PixLocal, BankingManager

pix = PixLocal("loja@example.com", "Loja Exemplo", "Salvador")
codigo = pix.copia_cola(15990, "PEDIDO123")

with BankingManager() as gestor:
    gestor.register_pix("matriz", pix)
    gestor.set_default("pix", "matriz")
    codigo = gestor.pix_copia_cola(15990, "PEDIDO123")
```

Nos gerenciadores, a rota `pix_copia_cola` também aceita `charge` com canal `pix`, dados `{"valor_centavos":15990,"txid":"PEDIDO123"}` e chave de idempotência de 16 a 64 caracteres. O resultado contém `resumo.copia_cola` e `dados.status = AGUARDANDO_PAGAMENTO`. Em PHP e Python, contas locais podem coexistir com contas de produção. Sem diretório, as reservas de uma instância só com contas locais ficam em memória. Com um diretório, as reservas de rota persistem. A geração direta é determinística e não registra reservas.

### Conferência dos recebimentos

- Sem acesso autorizado, confira o lançamento na conta recebedora. Um código ou uma imagem de comprovante não comprova o crédito.
- Com acesso à API Pix da instituição, consulte `PixRecebidos`, `pixRecebidos` ou `pix_recebidos` pelo período e pelo txid. O filtro aceita identificadores de 1 a 35 caracteres. As operações de cobrança dinâmica continuam exigindo 26 a 35. Compare o crédito efetivado, a conta, o valor e o txid. Registre o endToEndId com restrição de unicidade e trate divergências e pagamentos duplicados antes de dar baixa.
- No Open Finance, a conta precisa ser compartilhada com uma instituição participante mediante consentimento. A integração de extrato disponível usa Pluggy e exige credenciais da aplicação. O transactionId do extrato não deve ser presumido igual ao txid do pedido. Sem referência inequívoca, encaminhe para conferência. A geração local não monitora o extrato nem executa baixa automática.

Consulte o [Manual de Padrões para Iniciação do Pix](https://www.bcb.gov.br/content/estabilidadefinanceira/pix/Regulamento_Pix/II_ManualdePadroesparaIniciacaodoPix.pdf), a [API Pix](https://github.com/bacen/pix-api) e o [guia de consentimento do Banco Central](https://www.bcb.gov.br/meubc/faqs/p/como-levar-seus-dados-de-um-banco-para-outro).

## Várias contas na mesma aplicação

O componente TArgwsBankingManager e a classe BankingManager das SDKs PHP e Python mantêm várias contas da mesma instituição ou de instituições diferentes. Para usar uma conta isolada continue usando TArgwsBanking ou Banking. A escolha do meio resolve uma operação permitida para aquela conta. Os campos do pedido são os do método correspondente em [OPERACOES.md](OPERACOES.md).

| Meio | Operações aceitas |
|---|---|
| pix | cobrar_pix, cobrar_pix_vencimento, asaas_cobrar |
| boleto | emitir_boleto, link_boleto, emitir_boleto_bancario, asaas_cobrar, inter_boleto, cora_boleto |
| credito | cobrar_credito, asaas_cobrar |
| debito | cobrar_debito |
| checkout | mercado_pago_checkout, checkout |

O canal checkout pode apresentar vários meios no provedor. Para exigir somente um meio, configure uma operação específica que o provedor suporte. No Asaas, charge preenche meio de acordo com a rota e rejeita valores divergentes.

A chamada pode informar a conta explicitamente. Se ela for omitida, vale a padrão do meio. Sem padrão, somente uma conta elegível pode ser escolhida automaticamente. Se a padrão estiver desativada, o gerenciador interrompe a cobrança. A resposta traz conta, meio e operacao. Guarde essas informações e o ID devolvido pelo provedor no título do ERP.

### Cadastro VCL no Delphi

Arraste **TArgwsBankingManager** da paleta ARGWS para o formulário ou DataModule. Dê dois cliques no componente. Você também pode abrir o cadastro pelo botão **Gerenciar contas** do DemoVCL ou por `Gestor.EditAccounts` no ERP. A simulação com contas fictícias continua no menu de contexto do componente. Os títulos, avisos e exemplos do aplicativo utilizam textos neutros. O formulário exibe contagens de contas sem expor o caminho do arquivo.

1. Em **Nova conta**, escolha o banco e informe um identificador exclusivo e um apelido. Exemplo de duas contas Asaas com credenciais distintas na mesma empresa, `matriz` e `filial`. Banco e identificador ficam fixos após salvar. Crie outra conta se mudar a titularidade ou a instituição.
2. Em **Cadastro**, selecione os meios contratados. Para Pix por chave, siga a seção anterior. Pix imediato e Pix com vencimento têm dados de entrada diferentes. Débito está disponível no PagBank mediante habilitação do provedor. O checkout do Mercado Pago é um canal próprio. Para configurar Inter com Pix e boleto, informe escopos que atendam às duas APIs ou separe os perfis.
3. Em **Credenciais**, informe nomes de variáveis de ambiente, como `ASAAS_MATRIZ_TOKEN`. Configure os valores fora do formulário, no ambiente do processo que executará a SDK. Reinicie a IDE ou a aplicação após mudar as variáveis do Windows. Quando necessário, informe a chave Pix e a referência ao certificado instalado com chave privada, como `CURRENT_USER\MY\Minha empresa`.
4. Em **Conexão**, confira o convênio, o escopo OAuth, a conta Inter e os endereços disponíveis para o banco. Para Caixa e PSP Pix personalizado, use os endereços HTTPS oficiais do seu convênio. BB e Sicoob também precisam de URLs na homologação. Confira o destino antes de liberar o envio das credenciais.
5. **Validar cadastro** verifica os campos e canais da conta atual sem acessar a rede. **Testar conexão** solicita confirmação e executa uma verificação em segundo plano, inclusive para uma conta inativa. Para OAuth e Pluggy, verifica a obtenção do token. Para [Asaas](https://docs.asaas.com/reference/consultar-situacao-cadastral-da-conta), consulta o estado cadastral, para [Mercado Pago](https://www.mercadopago.com.br/developers/pt/docs/checkout-api-orders/resources/credentials), o usuário, e para [PagBank](https://developer.pagbank.com.br/reference/consultar-chave-publica), a chave pública card. Uma chave ausente ou falta de permissão de leitura pode impedir essa consulta. O teste não cria cobranças nem comprova a contratação de cada produto.
6. Marque **Habilitar esta conta** quando estiver pronta. Em **Contas padrão**, escolha o destino para cada meio. A lista filtra por meio e situação. Uma conta desativada que já era padrão permanece visível e bloqueia aquela rota. Troque o padrão antes de remover um meio da conta.
7. Clique em **Salvar alterações** antes de selecionar outra conta. A gravação valida o conjunto, rejeita edições concorrentes e atualiza o gerenciador aberto. Fechar sem salvar descarta as edições pendentes após confirmação. O retorno de `EditAccounts` indica se houve alguma gravação na sessão.

Por padrão, o cadastro usa `%LOCALAPPDATA%\ARGWS\BankingData\contas.json`. Use **AccountsFile** no Inspetor de Objetos para separar empresas e ambientes. A primeira gravação fixa homologação ou produção. Proteja a pasta com permissões do Windows. O arquivo guarda dados como chave Pix, conta corrente, referências, rotas e URLs. Nunca inclua credenciais nas URLs. Apenas o caminho e a opção de carregamento vão para o DFM. Preserve a pasta adjacente `.data` com as reservas de idempotência ao fazer backup, restaurar ou mover o cadastro. Não compartilhe um arquivo editável com usuários sem autorização para trocar o destino das cobranças.

Para um componente colocado no formulário, marque **AutoLoadAccounts** para carregar um arquivo existente ao abrir o ERP. O padrão é desligado. Se o arquivo for definido pelo ERP após a criação, chame `LoadAccounts` explicitamente. Para um botão de configuração e uma consulta antes da cobrança, use o exemplo abaixo.

```pascal
procedure TPrincipal.ConfigurarContasClick(Sender: TObject);
begin
  Gestor.EditAccounts;
end;

procedure TPrincipal.FormCreate(Sender: TObject);
begin
  Gestor.AccountsFile := 'C:\DadosERP\Empresa01\homologacao.json';
  if FileExists(Gestor.AccountPath) then Gestor.LoadAccounts;
end;

// Antes de enviar, consulte Gestor.ResolveAccount('pix').
// Resposta := Gestor.Charge('pix', DadosJSON, ChaveDoPedido);
```

Para evitar misturar contas ou sobrescrever dados em memória, use uma instância por arquivo. O carregamento substitui a lista inteira. Mudanças feitas diretamente com RegisterAccount, SetEnabled e SetDefault continuam restritas à memória. Outras instâncias devem recarregar o cadastro após uma alteração. Evite editar simultaneamente durante uma cobrança na mesma instância.

### Demonstração

No Delphi, clique com o botão direito no componente e use **Simular cobranças com contas fictícias**. No PHP execute `php examples/php/contas.php`. Em Python execute `python examples/contas.py`. Ambos usam [o mesmo modelo com seis contas](../examples/accounts.demo.json).

### Integração real por empresa

Mantenha o cadastro e as permissões no ERP. Ao criar um gerenciador, carregue os perfis autorizados, as rotas e as contas padrão dessa empresa a partir do banco de dados. Salve alterações de ativação e de padrão no ERP e atualize os gerenciadores em uso. No uso programático sem arquivo, o ERP é responsável pela persistência. Os exemplos a seguir pressupõem duas configurações já carregadas, cada uma com profile igual ao ID da conta, e uma pasta de roteamento existente e exclusiva da empresa.

```pascal
Gestor := TArgwsBankingManager.Create(nil);
try
  Gestor.RouteDirectory := PastaRotas;
  Gestor.RegisterAccount('asaas-matriz', '{"pix":"asaas_cobrar","credito":"asaas_cobrar"}', PerfilMatrizJSON);
  Gestor.RegisterAccount('asaas-filial', '{"pix":"asaas_cobrar","boleto":"asaas_cobrar"}', PerfilFilialJSON);
  Gestor.SetDefault('pix','asaas-matriz');
  Gestor.SetEnabled('asaas-filial', True);
  Resposta := Gestor.Charge('pix', DadosJSON, ChaveDoPedido, 'asaas-filial');
finally
  Gestor.Free;
end;
```

```php
$gestor = new Argws\Banking\BankingManager($pastaRotas);
$gestor->register('asaas-matriz', ['pix'=>'asaas_cobrar','credito'=>'asaas_cobrar'], $matriz);
$gestor->register('asaas-filial', ['pix'=>'asaas_cobrar','boleto'=>'asaas_cobrar'], $filial);
$gestor->setDefault('pix','asaas-matriz');
$gestor->setEnabled('asaas-filial',true);
$resposta = $gestor->charge('pix',$dados,$chaveDoPedido,'asaas-filial');
```

```python
from argws_banking import BankingManager
with BankingManager(pasta_rotas) as gestor:
    gestor.register("asaas-matriz", {"pix":"asaas_cobrar","credito":"asaas_cobrar"}, matriz)
    gestor.register("asaas-filial", {"pix":"asaas_cobrar","boleto":"asaas_cobrar"}, filial)
    gestor.set_default("pix", "asaas-matriz")
    gestor.set_enabled("asaas-filial", True)
    resposta = gestor.charge("pix", dados, chave_do_pedido, "asaas-filial")
```

### Repetição e concorrência

- Separe instâncias por ambiente e empresa. Use IDs únicos, estáveis e nunca reaproveitados em outra conta. Um perfil pode atender vários meios. Para operar mais de uma conta no mesmo banco, carregue as credenciais e o seletor da conta correspondente em cada perfil.
- No ERP persista a conta, o meio, a operação, o pedido e a chave antes de enviar. Os três gerenciadores usam arquivos .route para impedir que a mesma chave mude de conta, meio ou operação no mesmo diretório e ambiente. Em demonstração esse vínculo fica em memória. A reserva também permanece em caso de falha. Concilie antes de tentar novamente.
- O registro de respostas de cada linguagem é independente. Não repita o mesmo pagamento em outra SDK ou em outro host. Em múltiplos servidores, imponha unicidade transacional e exclusão mútua no banco do ERP. Não apague o histórico ao desativar uma conta.
- Em Delphi use um gerenciador por thread e execute as operações de rede fora da interface. Em PHP use um por requisição ou tarefa. As chamadas são síncronas. Desativar uma conta bloqueia novas escolhas e preserva operações já enviadas.

## Cobertura técnica da versão 0.4

| Perfil | Operações iniciais | Configuração |
|---|---|---|
| asaas | Cliente, cobrança Pix, boleto ou cartão de crédito por link, consulta, QR Pix, linha digitável, exclusão | token_env, API v3 |
| mercado_pago | Checkout Pro por preferência, consulta da preferência e do pagamento | token_env, token TEST- em sandbox |
| cora | Emissão e consulta de boleto v2 | Integração direta com client_id e mTLS, use UUID na chave de emissão |
| inter_cobranca | Emissão de cobrança v3 por boleto com Pix e consulta por código de solicitação | OAuth por formulário, mTLS, escopos do produto e conta se aplicável |
| pix com inter | API Pix v2 | OAuth por formulário, mTLS, account opcional |
| pix com bb | API Pix v2 do Banco do Brasil | mTLS, Basic, app_key_env para gw-dev-app-key. Informe os endpoints do convênio em sandbox |
| pix com bradesco | API Pix v2 com OAuth Basic | mTLS e endpoints do produto QR Pix |
| pix com sicoob | API Pix v2 | mTLS, client_id no formulário e no cabeçalho da API. Informe os endpoints em sandbox se o seu convênio oferecer OAuth e mTLS |
| pix com caixa | Contrato Pix padrão configurável | Informe base, oauth e auth_style do convênio. Sem endereços predefinidos ou homologação Caixa |
| pix com efi | Pix, QR, envio e consulta de envio | mTLS e OAuth Basic |
| efi_contas | Leitura e pagamento de boleto | Contrato separado, apenas live |
| pix com custom | Outro PSP compatível com o contrato Pix do Banco Central | base, oauth, form e auth_style do PSP, com mTLS |
| pagbank | Checkout hospedado, cartão de crédito e débito, boleto, consulta e estorno | token_env e liberação de débito |
| pluggy | Open Finance, contas, extrato, consentimentos e iniciação nos conectores habilitados | client_env e secret_env |

A cobertura depende do produto contratado e dos escopos. Nenhuma integração bancária foi homologada em conta real nesta entrega. A API Pix comum cobre cobranças imediatas e com vencimento, consultas, cancelamento, devolução e webhook conforme o PSP. Os meios apresentados no checkout dependem da adquirente e da conta. Uma preferência criada ou um boleto emitido ainda precisa de confirmação de liquidação.

## Exemplo de configuração

Copie examples/profile.example.json para um diretório protegido. Troque providers pelos objetos necessários. O exemplo abaixo seleciona o Inter para Pix e adiciona Asaas, Mercado Pago e Cora sem exigir Efí. Os campos terminados em _env recebem nomes de variáveis de ambiente. Os certificados PEM servem para PHP e Python. O Delphi usa windows_cert.

```json
{
  "pix": {
    "provider":"inter", "client_env":"INTER_ID", "secret_env":"INTER_SECRET",
    "cert_env":"INTER_CERT", "key_env":"INTER_KEY",
    "windows_cert":"CURRENT_USER\\MY\\Certificado Inter",
    "scope":"cob.read cob.write", "pix_key":"chave-do-recebedor"
  },
  "asaas":{"token_env":"ASAAS_TOKEN"},
  "mercado_pago":{"token_env":"MP_TOKEN"},
  "cora":{
    "client_env":"CORA_ID", "cert_env":"CORA_CERT", "key_env":"CORA_KEY",
    "windows_cert":"CURRENT_USER\\MY\\Certificado Cora"
  }
}
```

Desde a versão 0.4, se usar providers.pix, declare provider explicitamente. Para perfis anteriores da Efí use `"provider":"efi"`. Em perfis com base e oauth manuais, confira os dois domínios HTTPS antes de enviar credenciais. O endereço base inclui o prefixo da versão e termina antes de /cob. O valor de auth_style é basic para HTTP Basic, body para client_id e client_secret no formulário ou client para client_id sem segredo com certificado. As definições embarcadas têm prioridade nos ambientes já mapeados em contract/providers.json. Se o contrato exigir assinatura ou autenticação diferente, é necessário adaptar o transporte.

## Testar sem conta bancária

```php
$bank = new Argws\Banking\Banking();
$r = $bank->asaasCobrar([
    'cliente_id'=>'cus_exemplo', 'meio'=>'PIX', 'valor_centavos'=>15990,
    'referencia'=>'FAT-120', 'descricao'=>'Mensalidade', 'vencimento'=>'2030-06-10'
], 'empresa1-FAT-120-asaas');
echo $r['resumo']['url_pagamento'];
```

```python
from argws_banking import Banking
with Banking() as bank:
    r = bank.mercado_pago_checkout(referencia="FAT-120", descricao="Mensalidade",
                                   valor_centavos=15990, chave="empresa1-FAT-120-mp")
    print(r["resumo"]["url_pagamento"])
```

Em Delphi, dê dois cliques no componente para explorar os exemplos com os mesmos nomes do catálogo. Para produção use os métodos tipados da unit ArgwsBanking. Não armazene credenciais no DFM e não exponha o método Execute a uma entrada arbitrária de usuário.

## Referências de implementação

- [API Pix do Banco Central](https://github.com/bacen/pix-api), [Banco do Brasil](https://www.bb.com.br/site/developers/api-pix/), [Bradesco](https://www.solucoesderh.bradesco.com.br/pix/assets/docs/api_pix_200.pdf), [Sicoob](https://developers.sicoob.com.br/), [Inter](https://developers.inter.co/).
- [Asaas](https://docs.asaas.com/), [Cora](https://developers.cora.com.br/), [Mercado Pago](https://www.mercadopago.com.br/developers/pt/docs/checkout-pro-preferences/overview).
- Confira também os manuais do seu contrato e os limites para emissão de tokens. Reutilize a mesma instância por conta. O transporte Delphi ainda solicita token em cada operação com OAuth.
