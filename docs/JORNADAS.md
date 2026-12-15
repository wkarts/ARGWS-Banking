# Jornadas de integração

## Convenções

Cada SDK monta a requisição localmente e acessa diretamente o provedor contratado. Os campos comuns de resposta são `perfil`, `ambiente`, `operacao`, `adaptador`, `repetida`, `resumo` e `dados`. O último conserva a estrutura original do provedor, inclusive suas unidades. Nos pedidos do SDK use centavos inteiros positivos em BRL. O valor 15990 representa R$ 159,90. A Pluggy recebe valores em reais, o Pix recebe string decimal e o PagBank recebe centavos. Para conciliar os valores originais da resposta, utilize aritmética decimal.

Reserve um identificador imutável para cada intenção de negócio antes da chamada. Uma nova tentativa do mesmo pedido usa a mesma chave e os mesmos dados. Para oferecer várias modalidades na mesma fatura prefira um checkout único. Criar links distintos permite receber a mesma fatura mais de uma vez.

## Consentimento e dados

1. Chame `bancos` com finalidade `dados`. Confira os produtos de cada conector e ofereça somente conectores de Open Finance no ambiente correto.
2. Execute `conectar` com identificador interno opaco do usuário. Passe apenas `dados.accessToken` ao widget oficial carregado na página autenticada. Veja `examples/connect.js`. Configure também o painel Pluggy para conectores regulados. A API key e o segredo da aplicação permanecem no ambiente confiável.
3. Receba o itemId e confirme na aplicação confiável por `conexao` a titularidade, clientUserId, ambiente, conector e estado antes de associá-lo ao usuário. Consulte `consentimentos`. Não receba senha bancária no ERP. Para reconectar, passe o item_id ao gerar novo token.
4. Use `contas` e `cartoes`, depois `extrato` e `faturas`. Filtros de data usam AAAA-MM-DD. No Delphi envie o cursor de `resumo.cursor` até a última página. Identifique compras de débito somente quando houver informação específica da instituição. Uma saída de conta também pode ser Pix, tarifa ou transferência.
5. Interrompa a coleta ao perder o consentimento. `desconectar` exclui o item no provedor. Confirme a situação do consentimento na instituição antes de indicar revogação ao cliente.

## Pix

Para cobrar via Open Finance, selecione um recebedor cadastrado com `recebedores` ou use `instituicoes_recebedoras` e `criar_recebedor`. Crie `cobrar_open_finance` e abra `resumo.url_pagamento`. Na jornada personalizada, utilize a mesma solicitação, `bancos(finalidade="pix")`, `iniciar_pagamento` e `resumo.url_consentimento`. O usuário confirma no banco. Consulte `intencao` e `solicitacao`. Para um QR recebido, `pagar_qr_open_finance` cria a solicitação a partir do Pix Copia e Cola.

Há métodos separados para agendamento único, repetição diária, semanal ou mensal e autorização de Pix Automático de valor fixo. No automático, obtenha o consentimento e acompanhe cada parcela. A Pluggy indica janela de D+2 a D+10 para agendar a cobrança automática. Uma autorização bem-sucedida não comprova a liquidação de todas as parcelas.

Para cobrança direta use `cobrar_pix` ou `cobrar_pix_vencimento` com txid alfanumérico de 26 a 35 caracteres. Use `resumo.copia_cola` ou, na Efí, `qr_pix` com o id de loc. Informe `tipo="cobv"` para consultar ou cancelar a cobrança com vencimento. Concilie por txid, endToEndId e valor em `pix_recebidos` ou `pix_recebido`. A devolução referencia o endToEndId original e um identificador de devolução. O envio por chave na Efí usa envio_id estável. Em dúvida, consulte `pix_enviado` antes de qualquer nova ação.

## Cobranças de cartão e boleto

Crédito, débito e boleto por link usam checkout hospedado. O pagador digita os dados diretamente no PagBank. Nunca envie PAN, CVV ou senha ao SDK. Parcelas representam o limite oferecido no crédito. Uma solicitação de débito exige a opção debit_enabled e aprovação do PagBank. A disponibilidade final depende do contrato e do cartão.

No boleto registrado com PagBank, informe pagador, endereço e vencimento. Guarde o id do pedido e o id da cobrança em `dados.charges`. O resumo expõe linha digitável, código de barras e PDF quando retornados. O caminho alternativo de boleto via Pluggy exige uma conexão de boleto compatível. A documentação consultada indica Inter Empresas em produção e produto em beta. Um item de dados de qualquer banco não cria automaticamente essa conexão.

Para pagar uma conta de fornecedor na Efí, consulte o código numérico de 44, 47 ou 48 posições. Mostre beneficiário, vencimento e valor final ao responsável. Só após aprovação, envie os mesmos dados, a comprovação e uma chave persistida. A SDK consulta o título novamente e compara o hash de toda a resposta e o valor exato. Divergências exigem nova revisão. O campo confirmar é uma declaração do integrador, sem substituir os controles de aprovação do ERP.

```python
# Somente no simulador. A execução real requer permissão de débito.
codigo = "0"*44
consulta = bank.consultar_codigo(codigo=codigo)
assert consulta["ambiente"] == "demo"
resultado = bank.pagar_boleto(
    codigo=codigo, data="2030-06-10", descricao="Fornecedor de teste",
    valor_centavos=15990, comprovacao=consulta["resumo"]["comprovacao"],
    confirmar=True, chave="fornecedor-teste-000001",
)
print(resultado["dados"]["idPagamento"])
```

## Baixa e notificações

O retorno HTTP do provedor informa o resultado da solicitação. Links ativos, telas de sucesso, títulos emitidos e pagamentos em processamento permanecem pendentes até a confirmação bancária. Para trabalhar sem servidor, use consultas de situação sob demanda. Se optar por webhooks ou redirecionamentos com callback, configure o receptor HTTPS exigido pelo parceiro.

- Para eventos PagBank assinados com SHA-256, valide os bytes originais e o token correspondente. A edição Python inclui o exemplo em `argws_banking.notifications`. Reconsulte `cobranca` ou `pedido` e compare referência, empresa, ID, valor, moeda, método e estornos. O auxiliar paid_charge adota uma regra conservadora para quitação integral sem devolução.
- Na API Pix configure o endpoint HTTPS do recebedor e o mTLS de entrada exigido pelo PSP. Para a Pluggy, habilite os eventos contratados no painel. Reconsulte o recurso autenticado antes de efetuar qualquer baixa.
- Faça a baixa em transação no ERP com restrição única por empresa, provedor e identificador financeiro. Trate eventos repetidos e fora de ordem. Registre estornos de forma independente.
