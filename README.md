# ARGWS-Banking

Bibliotecas independentes para Delphi, PHP e Python. O ERP instancia a SDK da linguagem escolhida e a SDK chama a API HTTPS do provedor diretamente. Nenhum serviço ARGWS precisa ser instalado, escutar porta ou rodar em segundo plano.

## Comece pela demonstração

Baixe a [última versão estável](https://github.com/wkarts/ARGWS-Banking/releases/latest). A release inclui o instalador Windows, os ZIPs completo, Delphi e PHP com vendor, o wheel Python e as somas SHA-256. No clone Git, execute `composer install --working-dir=examples/php` ou `python -m pip install ./python` conforme a linguagem. Para obter todos os fontes pelo Git use `git clone https://github.com/wkarts/ARGWS-Banking.git`. O arquivo de distribuição automático do GitHub é reduzido para o Composer.

## Escolha seu pacote

| Plataforma | Pacote de instalação | Primeira execução local |
|---|---|---|
| Delphi 7 a 13, Windows nativo (alvo) | `delphi/` com TArgwsBanking, projetos DPK e catálogo incorporado | Abra `delphi/DemoVCL.dpr` ou dê dois cliques no componente |
| PHP 8.1+ de 64 bits | Composer `argws/banking` em `php/` ou cópia pronta em `examples/php/vendor/` | `php examples/php/demo.php` |
| Python 3.10+ | Wheel em `dist/` ou pacote-fonte em `python/` | `python -m pip install dist/argws_banking-0.6.0-py3-none-any.whl` e `python examples/demo.py` |

O construtor sem configuração ativa a demonstração local. Os valores e endereços retornados nessa modalidade são fictícios. As 81 operações incluem consultas, cobranças, controle de autorização e cancelamentos. A disponibilidade real varia por banco, credenciamento e produto. As APIs dos parceiros exigem internet e credenciais. A simulação funciona offline depois da instalação.

## Pix por chave, sem API

O [Pix Copia e Cola local](docs/MULTIBANCO.md#pix-por-chave) usa chave, nome e cidade do recebedor. A cada venda, informe o valor em centavos e o identificador do pedido. Delphi, PHP e Python geram o BR Code diretamente, sem token, certificado, servidor ou chamada HTTP. Essa função é separada do simulador. Um código com uma chave válida pode receber dinheiro real. A confirmação do crédito exige acesso à conta.

## Multicontas

Cadastre várias contas por banco com TArgwsBankingManager no Delphi e BankingManager no PHP ou Python. Escolha uma conta por cobrança ou uma padrão para Pix, boleto, crédito, débito e checkout. O [guia de integração](docs/MULTIBANCO.md) mostra as três linguagens. No Delphi, dê dois cliques em **TArgwsBankingManager** ou use **Gerenciar contas** no DemoVCL. O formulário permite configurar credenciais por referência, validar, testar a conexão e salvar as contas com os padrões por meio. Para testar PHP ou Python, execute `php examples/php/contas.php` ou `python examples/contas.py`.

## Um projeto, três distribuições

A pasta `contract/` define os métodos, campos, rotas, exemplos e corpos HTTP comuns. A ferramenta de manutenção gera uma cópia local desses dados em cada pacote. O Delphi compila sua cópia no executável. PHP e Python incluem seu próprio catálogo no pacote. A atualização é feita ao instalar uma nova versão de cada biblioteca. Não há download de código durante a execução.

| Grupo | Funções | Integração inicial |
|---|---|---|
| Open Finance | Conexões, consentimentos, contas, extrato, saldos, cartões, faturas, investimentos, empréstimos | Pluggy |
| Iniciação de pagamentos | Pix por link ou QR, intenção, agendamentos e Pix Automático | Pluggy |
| Cobrança Pix | Imediata, vencimento, cancelamento, recebimentos e devolução | Efí, Inter, BB, Sicoob, Bradesco ou PSP configurável |
| Envio de Pix e pagamento de contas | Pix por chave, leitura e pagamento de boleto com conferência de valor | Efí |
| Boleto | Emissão, linha digitável, consulta e cancelamento conforme produto | PagBank, Pluggy Boleto, Asaas, Inter ou Cora |
| Crédito, débito, boleto e Pix por link | Checkout hospedado, parcelamento de crédito, consulta e estorno | PagBank |

A integração Open Finance utiliza o parceiro Pluggy. PagBank e as APIs do PSP complementam o serviço para adquirência, boleto e Pix. A SDK não implementa credenciamento FAPI de participante direto. Para cartões, o consumidor informa os dados no checkout do provedor. Débito requer aprovação do PagBank.

A versão 0.4 inclui cobrança v3 do Asaas, checkout do Mercado Pago e perfis de Pix configuráveis, inclusive para convênios da Caixa compatíveis com a API Pix padrão. Em perfis legados da Efí, declare explicitamente `providers.pix.provider` como `efi`.

## Documentação

- [Cobertura por banco, credenciais e migração](docs/MULTIBANCO.md)

- [Instalação por linguagem](docs/INSTALACAO.md)
- [Configuração e segurança](docs/CONFIGURACAO.md)
- [Exemplos de jornadas financeiras](docs/JORNADAS.md)
- [Lista dos 81 métodos](docs/OPERACOES.md) e [exemplos JSON](examples/operacoes.json)
- [Manutenção, testes e migração](docs/MANUTENCAO.md)

PHP e Python foram executados com simulação, testes de contrato e mTLS local. Os 81 casos de TestBanking.dpr rodaram em Free Pascal no modo Delphi. A compilação com cada IDE e o transporte WinHTTP ainda precisam de validação no Windows. As integrações bancárias aguardam homologação com cada provedor.
