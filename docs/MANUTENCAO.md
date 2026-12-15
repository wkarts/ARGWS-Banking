# Manutenção do ARGWS-Banking

## Integração e release

Abra PRs para develop. O GitHub Actions verifica o catálogo, o Composer, os testes em PHP, Python e Pascal, o instalador NSIS e o script PowerShell no Windows. Um push aprovado pelos testes em develop gera uma prévia, avança main por fast-forward e publica os mesmos artefatos como versão estável. Se main divergir, integre as alterações em develop. O fluxo não força o histórico. O job publica a versão estável na mesma execução pois pushes do GITHUB_TOKEN não iniciam outro fluxo de push.

A versão mínima fica em VERSION. A CI usa tags SemVer, preserva a versão estável do mesmo commit e incrementa patch nos commits seguintes. Para mudar de série atualize VERSION e as versões dos pacotes em conjunto. A versão calculada é aplicada ao diretório temporário do build. O Composer na raiz identifica a versão pela tag. O workflow de limpeza preserva os dois caches mais recentes por branch e exclui apenas os demais caches da SDK com mais de sete dias.

Se a permissão padrão impedir promover mudanças em workflows, configure RELEASE_TOKEN limitado a este repositório com escrita de conteúdo e workflows. Preserve as proteções das branches. Para cadastrar e atualizar o pacote no [Packagist](https://packagist.org/), configure PACKAGIST_USERNAME e PACKAGIST_TOKEN nos segredos de Actions. Use a conta com acesso ao namespace argws e um token com permissão de cadastro no primeiro envio. O workflow Packagist também permite repetir a sincronização na main. Sem essas credenciais, o pacote é instalável pela tag Git ou pelo ZIP com vendor.

## Migração da versão 0.1.0

A mudança de construtor é intencional. Remova a URL e o token do antigo serviço. Em PHP e Python passe a configuração local ao construtor. No Delphi remova BaseURL do DFM e substitua a atribuição de Token por Configure. A aplicação passa a gerenciar credenciais, permissões, certificados e a persistência local. Preserve o histórico anterior para conciliar pagamentos pendentes. A nova edição não importa o banco da antiga.

## Uma alteração compartilhada

1. Em contract/catalog.py edite a assinatura, validação, exemplo e permissão da operação. Em contract/routes.py edite o verbo, rota, consulta e corpo HTTP. Em contract/demo.py mantenha os exemplos simulados.
2. No projeto de manutenção, instale requirements-dev.txt e o pacote Python. Rode `python generate.py`. O gerador cria operações idiomáticas para cada linguagem, atualiza os catálogos incorporados, a tabela, os exemplos e o programa de testes Delphi. Em `delphi/ArgwsBanking.pas`, preserve os marcadores `generated`. O gerador substitui apenas os blocos Methods, Catalog e Operations e recria a unit ArgwsExamples.pas. Toda rota usa dados locais. Os campos iniciados por $ referenciam a entrada, e @ identifica um cálculo implementado nas três linguagens.
3. Se mudar autenticação, segurança ou adicionar um novo cálculo, ajuste os transportes e validadores nativos correspondentes. O gerador não converte automaticamente regras específicas de cada plataforma. Acrescente testes de comportamento antes de distribuir.
4. Para publicar uma nova versão interna, mantenha o mesmo SemVer em php/composer.json, python/pyproject.toml e examples/php/composer.json. Reinstale o exemplo com `composer update argws/banking --no-plugins --no-scripts` em examples/php. Para atualizar a cópia local mesmo sem mudança de versão use `composer reinstall argws/banking`. Na raiz rode `python -m pip wheel --no-deps ./python -w dist`.
5. Valide em ambiente limpo, compile os DPK e TestBanking.dpr no Windows e homologue os provedores afetados. Na raiz, com dist criado, execute `makensis -V2 -DVERSION="$(cat VERSION)" installer/setup.nsi` e `python package.py` para montar os arquivos localmente.

## Testes da entrega

Foi usado Python 3.12 em ambiente isolado e PHP 8.4 com Composer. Para reproduzir, instale o wheel e defina PHP_BIN com o caminho absoluto do PHP CLI. Execute `python -m unittest discover -s tests -v`. Os testes que chamam PHP dependem dessa variável. O teste mTLS cria um provedor fictício temporário em loopback e descarta os certificados no final. O simulador de uso normal dispensa qualquer porta.

- As 81 operações de PHP e Python foram chamadas sem acesso à rede no modo de demonstração.
- A comparação de transportes intercepta as requisições antes do envio e compara caminhos, parâmetros e corpos, incluindo as verificações prévias de boleto e iniciação de pagamento.
- Testes adicionais exercitam o TLS mútuo com OAuth local em PHP e Python, concorrência, persistência, limites de entrada, repetição após falha e verificação de notificação.
- O teste estático de Delphi extrai o catálogo compilável e compara todas as declarações e chamadas. O RAD Studio não estava disponível. Os testes com Free Pascal passaram em modo Delphi. A compilação nas IDEs, o registro do componente e a seleção de certificado pelo Windows continuam pendentes. Não houve movimentação financeira, conexão a contas ou homologação externa.

## Referências

- [Banco Central do Brasil e participantes](https://www.bcb.gov.br/meubc/faqs/p/os-bancos-e-instituicoes-que-participam-do-open-finance) e [API Pix](https://github.com/bacen/pix-api)
- [Pluggy Open Finance](https://docs.pluggy.ai/pt/docs/open-finance/overview), [referência](https://docs.pluggy.ai/pt/reference) e [boleto](https://docs.pluggy.ai/pt/docs/boleto/coverage)
- [Efí Pix](https://dev.efipay.com.br/docs/api-pix/credenciais/) e [pagamento de contas](https://dev.efipay.com.br/docs/api-pagamento-de-contas/pagamentos/)
- [PagBank Checkout](https://developer.pagbank.com.br/reference/objeto-checkout) e [boleto](https://developer.pagbank.com.br/reference/criar-pagar-pedido-com-boleto)
- [WinHTTP e certificado do cliente](https://learn.microsoft.com/en-us/windows/win32/winhttp/iwinhttprequest-setclientcertificate)


## Ícones do Delphi

O pacote de design compila os ícones de ArgwsPalette.dcr pela unit ArgwsRegister.pas. O desenho vetorial está em scripts/palette.py. Para regenerar o DCR ao alterar os desenhos, instale Inkscape e Pillow na máquina de desenvolvimento e execute `python scripts/palette.py` na raiz. Distribua o DCR atualizado junto aos fontes. Os usuários do componente não precisam dessas ferramentas.

A instalação mantém os binários em installer/compiled por alvo quando executada no clone. BuildBinary.ps1 usa installer/build, uma pasta independente, e não substitui a instalação ativa.
