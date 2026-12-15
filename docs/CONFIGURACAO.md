# Perfis de conexão direta

Use `examples/profile.example.json` como modelo e crie um arquivo protegido por empresa, ambiente e conta. Remova do objeto providers tudo o que não contratar. Cada instância lê um perfil. O acesso às operações e aos recursos do usuário deve ser autorizado pela aplicação hospedeira. A opção capacidades indica o que está configurado localmente e não comprova uma autorização do parceiro.

## Preparação

1. Defina um identificador profile estável e o mode sandbox. Crie o diretório absoluto de trabalho antes da primeira chamada. Conceda permissão exclusiva à conta do aplicativo. Use disco local persistente e mantenha backup.
2. Os nomes terminados em _env indicam variáveis do ambiente do processo. Utilize o mecanismo de segredos do sistema. Nunca inclua segredo, chave privada, token ou certificado no repositório ou instalador. Em desktops fora do seu controle, não distribua credenciais mestras. Para operações privilegiadas use ambiente controlado e credenciais por empresa.
3. PHP e Python usam ledger_key_env para localizar uma chave de 32 bytes aleatórios em Base64. Gere uma única vez e preserve-a no cofre. Delphi usa somente marcas persistentes em disco e guarda a resposta em memória. Dispensa essa chave.
4. Para produção use mode live e o campo adicional `"live_confirm":"AUTORIZAR_PRODUCAO"` no nível principal. Separe as credenciais de homologação e produção. Nas escritas financeiras confira o ambiente antes de enviar. O perfil deve ser configurado apenas por administradores de confiança.

Para gerar a chave local escolha um dos comandos e guarde o resultado com segurança.

```bash
php -r "echo strtr(base64_encode(random_bytes(32)), '+/', '-_');"
python -c "from cryptography.fernet import Fernet; print(Fernet.generate_key().decode())"
```

| Escopo | Acesso |
|---|---|
| ler | Consultas |
| conectar | Token temporário para a jornada de dados |
| cobrar | Emitir cobranças e solicitações de autorização |
| iniciar | Solicitar iniciação no banco do pagador |
| gerir | Cadastros de recebedores, cancelamentos, desconexões, webhook |
| debitar | Enviar, devolver, estornar, pagar boleto e solicitar débito de Pix Automático |

Para debitar, o perfil precisa incluir esse escopo e max_debit_cents positivo. O limite vale por operação. No ERP valide aprovação, titularidade, empresa, beneficiário e limites acumulados. O parâmetro confirmar não substitui autorização do usuário.

## Provedores

- Pluggy usa client_env e secret_env. Habilite os conectores regulados e produtos contratados no painel. Para iniciar pagamentos use um recebedor cadastrado. O ambiente de sandbox usa o mesmo host da produção. Empregue credenciais de teste isoladas. A intenção de pagamento usa o conector 600 em sandbox. Algumas escritas sem separação explícita de ambiente ficam bloqueadas nessa modalidade. No perfil podem ser configurados webhook e callbacks com success e error em HTTPS. O widget de autorização é usado na aplicação autenticada do integrador. Veja examples/connect.js.
- PagBank usa token_env. O campo debit_enabled inicia desligado. Ative-o somente depois da liberação do débito pelo parceiro. webhook e redirect são opcionais, em HTTPS. Os dados de cartão são preenchidos na página hospedada do PagBank.
- Efí Pix usa client_env, secret_env e pix_key. No PHP e Python, cert_env e key_env indicam variáveis com os caminhos dos arquivos PEM do certificado e da chave privada. password_env pode indicar a senha da chave. Em Delphi use windows_cert com a referência ao certificado instalado com chave privada no Windows, por exemplo `CURRENT_USER\MY\Nome exclusivo do certificado`. Use uma identificação única e valide o certificado escolhido em homologação. O transporte Delphi usa TLS 1.2 e desativa redirects.
- Para pagamento de boletos via Efí, configure outro objeto efi_contas em providers com as credenciais e certificado específicos do produto. Este adaptador só fica disponível em live. A emissão de boletos é um fluxo separado.
- Para outro PSP com API Pix padrão, configure o objeto pix conforme o fragmento abaixo. As URLs devem ser as do PSP e a base deve incluir a versão. Confira se o banco exige cabeçalhos próprios ou assinatura adicional. O adaptador genérico atende OAuth client_credentials via Basic e mTLS. O campo form seleciona corpo de formulário ou JSON. As operações exclusivas da Efí ficam indisponíveis. Para custom o próprio integrador informa as URLs de homologação ou produção. O modo sandbox não altera os endereços personalizados.

```json
{
  "provider":"custom",
  "base":"https://psp.example.invalid/pix/v2",
  "oauth":"https://psp.example.invalid/oauth/token",
  "form":true,
  "scope":"cob.read cob.write pix.read",
  "client_env":"PSP_ID", "secret_env":"PSP_SECRET",
  "cert_env":"PSP_CERT_PATH", "key_env":"PSP_KEY_PATH",
  "windows_cert":"CURRENT_USER\\MY\\Certificado exclusivo da empresa",
  "pix_key":"substituir"
}
```

## Repetição e conciliação

Cada escrita exige uma chave estável de 16 a 64 caracteres ASCII com letras, dígitos, sublinhado ou hífen. Gere antes da primeira chamada e mantenha-a com o pedido. As reservas antecedem o envio. Uma falha de transporte ou resposta indeterminada exige consulta ao provedor. Criar outra chave pode duplicar o débito.

- A edição Python guarda a reserva e a resposta cifrada com Fernet em SQLite. Após 24 horas, uma escrita seguinte remove o conteúdo vencido e preserva a reserva.
- PHP cria um arquivo exclusivo por chave e cifra o resultado com libsodium. Após 24 horas bloqueia o reaproveitamento da resposta. Os arquivos permanecem no disco. Defina política de retenção que preserve as reservas enquanto houver risco de reenvio.
- Delphi cria um arquivo de reserva exclusivo antes da transmissão. A resposta é reutilizada na mesma instância enquanto permanecer no cache de 256 entradas. Depois de reiniciar ou limpar o cache, uma chave reservada exige conciliação. A ordem dos campos JSON deve ser preservada ao repetir uma chamada.
- A garantia é local. Não há deduplicação global entre instalações, linguagens ou versões. Se dois aplicativos puderem movimentar a mesma conta, coordene a intenção no ERP com uma restrição única por empresa e pedido. Preserve o txid ou envio_id original. Após migrar, não reenvie pendências da versão anterior sem conciliar.

A consulta de boleto produz uma comprovação específica da biblioteca. Use a mesma SDK para consultar e pagar o título. Se o provedor alterar o retorno, repita a conferência humana. Webhooks são opcionais para o uso do SDK. Quando a operação contratada exigir uma URL pública, configure o receptor da aplicação ou do parceiro. A SDK não instala esse receptor.
