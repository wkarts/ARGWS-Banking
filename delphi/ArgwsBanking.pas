unit ArgwsBanking;

interface
uses Classes, SysUtils, ArgwsJson;

type
  EArgwsBanking = class(Exception)
  private
    FStatus: Integer;
  public
    constructor CreateError(const ACode: string; AStatus: Integer);
    property Status: Integer read FStatus;
  end;
  TArgwsOperationEvent = procedure(Sender: TObject; const Operation: string) of object;
  TArgwsErrorEvent = procedure(Sender: TObject; const Operation, ErrorText: string; Status: Integer) of object;

  TArgwsPixLocal = class
  private
    FKey,FName,FCity:string;
  public
    constructor Create(const ChavePix,Nome,Cidade:string);
    function CopiaCola(ValorCentavos:Int64; const TxId:string):string;
  end;

  TArgwsBanking = class(TComponent)
  private
    FConfig, FCatalog: TBankNode;
    FCache: TStringList;
    FTimeout: Integer;
    FBeforeExecute, FAfterExecute: TArgwsOperationEvent;
    FOnError: TArgwsErrorEvent;
    function Perform(const Op,DataJSON,AKey: string): string;
    function GetMode: string;
    function GetProvider: string;
    function Allowed(const Op: string): Boolean;
    function CallAPI(const Op,DataJSON,AKey: string): string;
  protected
    function SendDirect(const Provider, Verb, Path, Query, Payload, AKey: string;
      C: TBankNode): TBankNode; virtual;
  public
    constructor Create(AOwner: TComponent); override;
    destructor Destroy; override;
    procedure Configure(const ConfigJSON: string);
    procedure TestConnection;
    function Execute(const Operation, DataJSON: string; const Key: string = ''): string;
    function SupportsOperation(const Operation: string): Boolean;
    property Mode: string read GetMode;
    property PixProvider: string read GetProvider;
// <generated:Methods>
    function Capacidades: string;
    function Bancos(const ADados: string): string;
    function Conectar(const ADados, AChave: string): string;
    function Conexao(const ADados: string): string;
    function Desconectar(const ADados, AChave: string): string;
    function Consentimentos(const ADados: string): string;
    function Consentimento(const ADados: string): string;
    function Contas(const ADados: string): string;
    function Cartoes(const ADados: string): string;
    function Conta(const ADados: string): string;
    function Saldo(const ADados: string): string;
    function Extrato(const ADados: string): string;
    function Transacao(const ADados: string): string;
    function Faturas(const ADados: string): string;
    function Fatura(const ADados: string): string;
    function Investimentos(const ADados: string): string;
    function MovimentosInvestimento(const ADados: string): string;
    function Emprestimos(const ADados: string): string;
    function Identidade(const ADados: string): string;
    function InstituicoesRecebedoras: string;
    function Recebedores: string;
    function CriarRecebedor(const ADados, AChave: string): string;
    function CobrarOpenFinance(const ADados, AChave: string): string;
    function PagarQrOpenFinance(const ADados, AChave: string): string;
    function IniciarPagamento(const ADados, AChave: string): string;
    function Solicitacao(const ADados: string): string;
    function Intencao(const ADados: string): string;
    function AgendarPix(const ADados, AChave: string): string;
    function Agendamentos(const ADados: string): string;
    function CancelarAgendamento(const ADados, AChave: string): string;
    function AutorizarPixAutomatico(const ADados, AChave: string): string;
    function CobrarPixAutomatico(const ADados, AChave: string): string;
    function ParcelasPixAutomatico(const ADados: string): string;
    function ParcelaPixAutomatico(const ADados: string): string;
    function CancelarPixAutomatico(const ADados, AChave: string): string;
    function CancelarParcelaPix(const ADados, AChave: string): string;
    function ConectarBoleto(const ADados, AChave: string): string;
    function EmitirBoletoBancario(const ADados, AChave: string): string;
    function BoletoBancario(const ADados: string): string;
    function CancelarBoletoBancario(const ADados, AChave: string): string;
    function CobrarPix(const ADados, AChave: string): string;
    function CobrarPixVencimento(const ADados, AChave: string): string;
    function CobrancaPix(const ADados: string): string;
    function CancelarPix(const ADados, AChave: string): string;
    function PixRecebidos(const ADados: string): string;
    function PixRecebido(const ADados: string): string;
    function DevolverPix(const ADados, AChave: string): string;
    function DevolucaoPix(const ADados: string): string;
    function ConfigurarWebhookPix(const ADados, AChave: string): string;
    function WebhookPix: string;
    function QrPix(const ADados: string): string;
    function EnviarPix(const ADados, AChave: string): string;
    function PixEnviado(const ADados: string): string;
    function ConsultarCodigo(const ADados: string): string;
    function PagarBoleto(const ADados, AChave: string): string;
    function PagamentoBoleto(const ADados: string): string;
    function AgendarPixUnico(const ADados, AChave: string): string;
    function CobrarCredito(const ADados, AChave: string): string;
    function CobrarDebito(const ADados, AChave: string): string;
    function LinkBoleto(const ADados, AChave: string): string;
    function Checkout(const ADados, AChave: string): string;
    function ConsultarCheckout(const ADados: string): string;
    function InativarCheckout(const ADados, AChave: string): string;
    function AtivarCheckout(const ADados, AChave: string): string;
    function EmitirBoleto(const ADados, AChave: string): string;
    function Pedido(const ADados: string): string;
    function Cobranca(const ADados: string): string;
    function Estornar(const ADados, AChave: string): string;
    function AsaasCliente(const ADados, AChave: string): string;
    function AsaasCobrar(const ADados, AChave: string): string;
    function AsaasCobranca(const ADados: string): string;
    function AsaasQrPix(const ADados: string): string;
    function AsaasLinhaDigitavel(const ADados: string): string;
    function AsaasCancelar(const ADados, AChave: string): string;
    function MercadoPagoCheckout(const ADados, AChave: string): string;
    function MercadoPagoPreferencia(const ADados: string): string;
    function MercadoPagoPagamento(const ADados: string): string;
    function CoraBoleto(const ADados, AChave: string): string;
    function CoraConsultar(const ADados: string): string;
    function InterBoleto(const ADados, AChave: string): string;
    function InterConsultar(const ADados: string): string;
// </generated:Methods>
  published
    property OnBeforeExecute: TArgwsOperationEvent read FBeforeExecute write FBeforeExecute;
    property OnAfterExecute: TArgwsOperationEvent read FAfterExecute write FAfterExecute;
    property OnError: TArgwsErrorEvent read FOnError write FOnError;
    property Timeout: Integer read FTimeout write FTimeout default 30000;
  end;

  TArgwsBankingManager = class(TComponent)
  private
    FAccounts, FDefaults, FPins: TStringList;
    FMode, FDirectory, FAccountsFile: string;
    FAutoLoadAccounts:Boolean;
    procedure ApplyBook(const Data, Previous: string; Save: Boolean);
    function IndexOfAccount(const Id:string):Integer;
    function SelectAccount(const Channel, Id:string):Integer;
    procedure Pin(const Key, Target:string);
    procedure SetDirectory(const Value:string);
  protected
    procedure Loaded; override;
  public
    constructor Create(AOwner:TComponent); override;
    destructor Destroy; override;
    procedure RegisterAccount(const Id,RoutesJSON:string; const ConfigJSON:string=''; Enabled:Boolean=True);
    procedure SetEnabled(const Id:string; Enabled:Boolean);
    procedure SetDefault(const Channel,Id:string);
    function Accounts:string;
    function PixCopiaCola(ValorCentavos:Int64; const TxId:string; const Account:string=''):string;
    function Charge(const Channel,DataJSON,Key:string; const Account:string=''):string;
    property RouteDirectory:string read FDirectory write SetDirectory;
    function AccountPath:string;
    function ReadBook:string;
    procedure LoadAccounts;
    procedure SaveAccounts(const Data, Previous:string);
    procedure CheckAccount(const RowJSON, Environment:string; Online:Boolean);
    function ResolveAccount(const Channel:string; const Id:string=''):string;
    {$IFDEF MSWINDOWS}
    function EditAccounts:Boolean;
    {$ENDIF}
  published
    property AutoLoadAccounts:Boolean read FAutoLoadAccounts write FAutoLoadAccounts default False;
    property AccountsFile:string read FAccountsFile write FAccountsFile;
  end;

implementation

uses StrUtils, DateUtils {$IFDEF MSWINDOWS}, Windows, ActiveX, ComObj, Variants, ArgwsAccountEditor{$ENDIF};

// <generated:Catalog>
function CatalogJSON: string;
begin
  Result := '';
  Result := Result + '{"capacidades":{"method":"LOCAL","path":"","query":{},"body":null,"input":{"properties":{},"type":"object"},"scope":"ler","adapter":"local","sandbox":true,"demo';
  Result := Result + '":{"id":"@demoid","status":"SIMULADO"},"providers":{"inter":{"auth_style":"body","form":true,"sandbox":{"base":"https://cdpj-sandbox.partners.uatinter.co/pix/v2';
  Result := Result + '","oauth":"https://cdpj-sandbox.partners.uatinter.co/oauth/v2/token"},"live":{"base":"https://cdpj.partners.bancointer.com.br/pix/v2","oauth":"https://cdpj.part';
  Result := Result + 'ners.bancointer.com.br/oauth/v2/token"}},"sicoob":{"auth_style":"client","form":true,"live":{"base":"https://api.sicoob.com.br/pix/api/v2","oauth":"https://auth';
  Result := Result + '.sicoob.com.br/auth/realms/cooperado/protocol/openid-connect/token"}},"bb":{"auth_style":"basic","form":true,"live":{"base":"https://api-pix.bb.com.br/pix/v2","';
  Result := Result + 'oauth":"https://oauth.bb.com.br/oauth/token"}},"bradesco":{"auth_style":"basic","form":true,"sandbox":{"base":"https://qrpix-h.bradesco.com.br/v2","oauth":"http';
  Result := Result + 's://qrpix-h.bradesco.com.br/auth/server/oauth/token"},"live":{"base":"https://qrpix.bradesco.com.br/v2","oauth":"https://qrpix.bradesco.com.br/auth/server/oauth';
  Result := Result + '/token"}},"caixa":{"form":true},"custom":{},"efi":{},"cora":{"auth_style":"client","form":true,"sandbox":{"base":"https://matls-clients.api.stage.cora.com.br","';
  Result := Result + 'oauth":"https://matls-clients.api.stage.cora.com.br/token"},"live":{"base":"https://matls-clients.api.cora.com.br","oauth":"https://matls-clients.api.cora.com.b';
  Result := Result + 'r/token"}},"inter_cobranca":{"auth_style":"body","form":true,"sandbox":{"base":"https://cdpj-sandbox.partners.uatinter.co/cobranca/v3","oauth":"https://cdpj-san';
  Result := Result + 'dbox.partners.uatinter.co/oauth/v2/token"},"live":{"base":"https://cdpj.partners.bancointer.com.br/cobranca/v3","oauth":"https://cdpj.partners.bancointer.com.br';
  Result := Result + '/oauth/v2/token"}}},"channels":{"pix":["cobrar_pix","cobrar_pix_vencimento","asaas_cobrar"],"boleto":["emitir_boleto","link_boleto","emitir_boleto_bancario","as';
  Result := Result + 'aas_cobrar","inter_boleto","cora_boleto"],"credito":["cobrar_credito","asaas_cobrar"],"debito":["cobrar_debito"],"checkout":["checkout","mercado_pago_checkout"]';
  Result := Result + '}},"bancos":{"method":"GET","path":"/connectors","query":{"sandbox":"@sandbox","isOpenFinance":"@dados","supportsPaymentInitiation":"@pix","supportsAutomaticPix';
  Result := Result + '":"@automatico","supportsScheduledPayments":"@agendado"},"body":null,"input":{"properties":{"finalidade":{"default":"dados","enum":["dados","pix","automatico","';
  Result := Result + 'agendado"],"type":"string","maxLength":255,"minLength":1}},"type":"object"},"scope":"ler","adapter":"pluggy","sandbox":true,"demo":{"results":[{"id":601,"name":';
  Result := Result + '"Banco Simulado A","isOpenFinance":true,"supportsPaymentInitiation":true,"supportsAutomaticPix":true,"supportsScheduledPayments":true,"products":["ACCOUNTS","CR';
  Result := Result + 'EDIT_CARDS","TRANSACTIONS"]},{"id":602,"name":"Banco Simulado B","isOpenFinance":true,"products":["ACCOUNTS"]}]}},"conectar":{"method":"POST","path":"/connect_t';
  Result := Result + 'oken","query":{},"body":{"options":{"clientUserId":"$usuario","avoidDuplicates":true,"webhookUrl":"@webhook"},"itemId":"$item_id"},"input":{"properties":{"usuar';
  Result := Result + 'io":{"pattern":"^[a-zA-Z0-9_-]{1,40}$","type":"string","maxLength":255,"minLength":1},"item_id":{"default":null,"pattern":"^[a-zA-Z0-9_-]{1,128}$","type":"strin';
  Result := Result + 'g","maxLength":255,"minLength":1}},"required":["usuario"],"type":"object"},"scope":"conectar","adapter":"pluggy","sandbox":true,"demo":{"accessToken":"DEMO-SEM-';
  Result := Result + 'VALIDADE","itemId":"00000000-0000-4000-8000-000000000001"}},"conexao":{"method":"GET","path":"/items/{item_id}","query":{},"body":null,"input":{"properties":{"i';
  Result := Result + 'tem_id":{"pattern":"^[a-zA-Z0-9_-]{1,128}$","type":"string","maxLength":255,"minLength":1}},"required":["item_id"],"type":"object"},"scope":"ler","adapter":"plu';
  Result := Result + 'ggy","sandbox":true,"demo":{"id":"$item_id","status":"UPDATED","connector":{"id":601,"isOpenFinance":true}}},"desconectar":{"method":"DELETE","path":"/items/{it';
  Result := Result + 'em_id}","query":{},"body":null,"input":{"properties":{"item_id":{"pattern":"^[a-zA-Z0-9_-]{1,128}$","type":"string","maxLength":255,"minLength":1},"confirmar":{';
  Result := Result + '"type":"boolean"}},"required":["item_id","confirmar"],"type":"object"},"scope":"gerir","adapter":"pluggy","sandbox":false,"demo":{"id":"@demoid","status":"SIMUL';
  Result := Result + 'ADO"}},"consentimentos":{"method":"GET","path":"/consents","query":{"itemId":"$item_id"},"body":null,"input":{"properties":{"item_id":{"pattern":"^[a-zA-Z0-9_-]';
  Result := Result + '{1,128}$","type":"string","maxLength":255,"minLength":1}},"required":["item_id"],"type":"object"},"scope":"ler","adapter":"pluggy","sandbox":true,"demo":{"resul';
  Result := Result + 'ts":[{"id":"@demoid","status":"AUTHORISED"}]}},"consentimento":{"method":"GET","path":"/consents/{id}","query":{},"body":null,"input":{"properties":{"id":{"patt';
  Result := Result + 'ern":"^[a-zA-Z0-9_-]{1,128}$","type":"string","maxLength":255,"minLength":1}},"required":["id"],"type":"object"},"scope":"ler","adapter":"pluggy","sandbox":true';
  Result := Result + ',"demo":{"id":"@demoid","status":"AUTHORISED"}},"contas":{"method":"GET","path":"/accounts","query":{"itemId":"$item_id","type":"$tipo","page":"$pagina"},"body"';
  Result := Result + ':null,"input":{"properties":{"item_id":{"pattern":"^[a-zA-Z0-9_-]{1,128}$","type":"string","maxLength":255,"minLength":1},"tipo":{"default":null,"enum":["BANK",';
  Result := Result + '"CREDIT"],"type":"string","maxLength":255,"minLength":1},"pagina":{"default":1,"exclusiveMinimum":0,"maximum":2147483647,"type":"integer"}},"required":["item_id';
  Result := Result + '"],"type":"object"},"scope":"ler","adapter":"pluggy","sandbox":true,"demo":{"results":[{"id":"00000000-0000-4000-8000-000000000001","balance":520.1,"currencyCod';
  Result := Result + 'e":"BRL","type":"@accttype"}]}},"cartoes":{"method":"GET","path":"/accounts","query":{"itemId":"$item_id","type":"CREDIT","page":"$pagina"},"body":null,"input":';
  Result := Result + '{"properties":{"item_id":{"pattern":"^[a-zA-Z0-9_-]{1,128}$","type":"string","maxLength":255,"minLength":1},"pagina":{"default":1,"exclusiveMinimum":0,"maximum"';
  Result := Result + ':2147483647,"type":"integer"}},"required":["item_id"],"type":"object"},"scope":"ler","adapter":"pluggy","sandbox":true,"demo":{"results":[{"id":"00000000-0000-4';
  Result := Result + '000-8000-000000000001","balance":520.1,"currencyCode":"BRL","type":"CREDIT","subtype":"CREDIT_CARD","creditData":{"availableCreditLimit":400}}]}},"conta":{"meth';
  Result := Result + 'od":"GET","path":"/accounts/{conta_id}","query":{},"body":null,"input":{"properties":{"conta_id":{"pattern":"^[a-zA-Z0-9_-]{1,128}$","type":"string","maxLength"';
  Result := Result + ':255,"minLength":1}},"required":["conta_id"],"type":"object"},"scope":"ler","adapter":"pluggy","sandbox":true,"demo":{"id":"$conta_id","balance":520.1,"currency';
  Result := Result + 'Code":"BRL","type":"BANK"}},"saldo":{"method":"GET","path":"/accounts/{conta_id}/balance","query":{},"body":null,"input":{"properties":{"conta_id":{"pattern":"^';
  Result := Result + '[a-zA-Z0-9_-]{1,128}$","type":"string","maxLength":255,"minLength":1}},"required":["conta_id"],"type":"object"},"scope":"ler","adapter":"pluggy","sandbox":true,';
  Result := Result + '"demo":{"id":"$conta_id","balance":520.1,"currencyCode":"BRL","type":"BANK"}},"extrato":{"method":"GET","path":"/v2/transactions","query":{"accountId":"$conta_i';
  Result := Result + 'd","dateFrom":"$inicio","dateTo":"$fim","after":"$cursor"},"body":null,"input":{"properties":{"conta_id":{"pattern":"^[a-zA-Z0-9_-]{1,128}$","type":"string","ma';
  Result := Result + 'xLength":255,"minLength":1},"inicio":{"default":null,"pattern":"^\\d{4}-\\d{2}-\\d{2}$","type":"string","maxLength":255,"minLength":1},"fim":{"default":null,"pa';
  Result := Result + 'ttern":"^\\d{4}-\\d{2}-\\d{2}$","type":"string","maxLength":255,"minLength":1},"cursor":{"default":null,"maxLength":4096,"type":"string","minLength":1}},"requir';
  Result := Result + 'ed":["conta_id"],"type":"object"},"scope":"ler","adapter":"pluggy","sandbox":true,"demo":{"results":[{"id":"00000000-0000-4000-8000-000000000001","amount":159.9';
  Result := Result + ',"description":"Exemplo","currencyCode":"BRL"}],"next":null}},"transacao":{"method":"GET","path":"/transactions/{id}","query":{},"body":null,"input":{"propertie';
  Result := Result + 's":{"id":{"pattern":"^[a-zA-Z0-9_-]{1,128}$","type":"string","maxLength":255,"minLength":1}},"required":["id"],"type":"object"},"scope":"ler","adapter":"pluggy"';
  Result := Result + ',"sandbox":true,"demo":{"id":"@demoid","status":"SIMULADO"}},"faturas":{"method":"GET","path":"/bills","query":{"accountId":"$conta_id","page":"$pagina"},"body"';
  Result := Result + ':null,"input":{"properties":{"conta_id":{"pattern":"^[a-zA-Z0-9_-]{1,128}$","type":"string","maxLength":255,"minLength":1},"pagina":{"default":1,"exclusiveMinim';
  Result := Result + 'um":0,"maximum":2147483647,"type":"integer"}},"required":["conta_id"],"type":"object"},"scope":"ler","adapter":"pluggy","sandbox":true,"demo":{"results":[{"id":';
  Result := Result + '"00000000-0000-4000-8000-000000000001","amount":159.9,"description":"Exemplo","currencyCode":"BRL"}],"next":null}},"fatura":{"method":"GET","path":"/bills/{id}"';
  Result := Result + ',"query":{},"body":null,"input":{"properties":{"id":{"pattern":"^[a-zA-Z0-9_-]{1,128}$","type":"string","maxLength":255,"minLength":1}},"required":["id"],"type"';
  Result := Result + ':"object"},"scope":"ler","adapter":"pluggy","sandbox":true,"demo":{"id":"@demoid","status":"SIMULADO"}},"investimentos":{"method":"GET","path":"/v2/investments"';
  Result := Result + ',"query":{"itemId":"$item_id","after":"$cursor"},"body":null,"input":{"properties":{"item_id":{"pattern":"^[a-zA-Z0-9_-]{1,128}$","type":"string","maxLength":25';
  Result := Result + '5,"minLength":1},"cursor":{"default":null,"maxLength":4096,"type":"string","minLength":1}},"required":["item_id"],"type":"object"},"scope":"ler","adapter":"plug';
  Result := Result + 'gy","sandbox":true,"demo":{"results":[{"id":"00000000-0000-4000-8000-000000000001","amount":159.9,"description":"Exemplo","currencyCode":"BRL"}],"next":null}},"';
  Result := Result + 'movimentos_investimento":{"method":"GET","path":"/v2/investments/{id}/transactions","query":{"after":"$cursor"},"body":null,"input":{"properties":{"id":{"patter';
  Result := Result + 'n":"^[a-zA-Z0-9_-]{1,128}$","type":"string","maxLength":255,"minLength":1},"cursor":{"default":null,"maxLength":4096,"type":"string","minLength":1}},"required":';
  Result := Result + '["id"],"type":"object"},"scope":"ler","adapter":"pluggy","sandbox":true,"demo":{"results":[{"id":"00000000-0000-4000-8000-000000000001","amount":159.9,"descript';
  Result := Result + 'ion":"Exemplo","currencyCode":"BRL"}],"next":null}},"emprestimos":{"method":"GET","path":"/loans","query":{"itemId":"$item_id"},"body":null,"input":{"properties';
  Result := Result + '":{"item_id":{"pattern":"^[a-zA-Z0-9_-]{1,128}$","type":"string","maxLength":255,"minLength":1}},"required":["item_id"],"type":"object"},"scope":"ler","adapter"';
  Result := Result + ':"pluggy","sandbox":true,"demo":{"results":[{"id":"00000000-0000-4000-8000-000000000001","amount":159.9,"description":"Exemplo","currencyCode":"BRL"}],"next":nu';
  Result := Result + 'll}},"identidade":{"method":"GET","path":"/identity","query":{"itemId":"$item_id"},"body":null,"input":{"properties":{"item_id":{"pattern":"^[a-zA-Z0-9_-]{1,128';
  Result := Result + '}$","type":"string","maxLength":255,"minLength":1}},"required":["item_id"],"type":"object"},"scope":"ler","adapter":"pluggy","sandbox":true,"demo":{"id":"@demoi';
  Result := Result + 'd","status":"SIMULADO"}},"instituicoes_recebedoras":{"method":"GET","path":"/payments/recipients/institutions","query":{},"body":null,"input":{"properties":{},"';
  Result := Result + 'type":"object"},"scope":"ler","adapter":"pluggy","sandbox":true,"demo":{"id":"@demoid","status":"SIMULADO"}},"recebedores":{"method":"GET","path":"/payments/rec';
  Result := Result + 'ipients","query":{},"body":null,"input":{"properties":{},"type":"object"},"scope":"ler","adapter":"pluggy","sandbox":true,"demo":{"id":"@demoid","status":"SIMUL';
  Result := Result + 'ADO"}},"criar_recebedor":{"method":"POST","path":"/payments/recipients","query":{},"body":{"name":"$nome","taxNumber":"$documento","paymentInstitutionId":"$inst';
  Result := Result + 'ituicao_id","account":{"branch":"$conta.agencia","number":"$conta.numero","type":"$conta.tipo"}},"input":{"properties":{"nome":{"type":"string","maxLength":255,';
  Result := Result + '"minLength":1},"documento":{"pattern":"^([0-9]{11}|[A-Z0-9]{12}[0-9]{2})$","type":"string","maxLength":255,"minLength":1},"instituicao_id":{"pattern":"^[a-zA-Z0';
  Result := Result + '-9_-]{1,128}$","type":"string","maxLength":255,"minLength":1},"conta":{"properties":{"agencia":{"pattern":"^\\d{1,10}$","type":"string","maxLength":255,"minLeng';
  Result := Result + 'th":1},"numero":{"pattern":"^\\d{1,25}$","type":"string","maxLength":255,"minLength":1},"tipo":{"enum":["CHECKING_ACCOUNT","SAVINGS_ACCOUNT","PAYMENT_ACCOUNT"],';
  Result := Result + '"type":"string","maxLength":255,"minLength":1}},"required":["agencia","numero","tipo"],"type":"object"}},"required":["nome","documento","instituicao_id","conta"';
  Result := Result + '],"type":"object"},"scope":"gerir","adapter":"pluggy","sandbox":false,"demo":{"id":"@demoid","status":"SIMULADO"}},"cobrar_open_finance":{"method":"POST","path"';
  Result := Result + ':"/payments/requests","query":{},"body":{"amount":"@amount","recipientId":"$recebedor_id","clientPaymentId":"$referencia","description":"$descricao","isSandbox"';
  Result := Result + ':"@sandbox","callbackUrls":"@callbacks"},"input":{"properties":{"recebedor_id":{"pattern":"^[a-zA-Z0-9_-]{1,128}$","type":"string","maxLength":255,"minLength":1';
  Result := Result + '},"valor_centavos":{"exclusiveMinimum":0,"maximum":999999999999,"type":"integer"},"descricao":{"maxLength":80,"minLength":1,"type":"string"},"referencia":{"patt';
  Result := Result + 'ern":"^[a-zA-Z0-9_-]{1,40}$","type":"string","maxLength":255,"minLength":1}},"required":["recebedor_id","valor_centavos","descricao","referencia"],"type":"objec';
  Result := Result + 't"},"scope":"cobrar","adapter":"pluggy","sandbox":true,"demo":{"id":"@demoid","paymentUrl":"#https://example.invalid/of/@demoid","status":"CREATED"}},"pagar_qr_';
  Result := Result + 'open_finance":{"method":"POST","path":"/payments/requests/pix-qr","query":{},"body":{"pixQrCode":"$copia_cola","isSandbox":"@sandbox"},"input":{"properties":{"c';
  Result := Result + 'opia_cola":{"maxLength":2048,"minLength":20,"type":"string"}},"required":["copia_cola"],"type":"object"},"scope":"iniciar","adapter":"pluggy","sandbox":true,"de';
  Result := Result + 'mo":{"id":"@demoid","paymentUrl":"#https://example.invalid/of/@demoid","status":"CREATED"}},"iniciar_pagamento":{"method":"POST","path":"/payments/intents","que';
  Result := Result + 'ry":{},"body":{"paymentRequestId":"$solicitacao_id","connectorId":"$banco_id","parameters":{"cpf":"$cpf","cnpj":"$cnpj"},"isSandbox":"@sandbox"},"input":{"prope';
  Result := Result + 'rties":{"solicitacao_id":{"pattern":"^[a-zA-Z0-9_-]{1,128}$","type":"string","maxLength":255,"minLength":1},"banco_id":{"exclusiveMinimum":0,"maximum":214748364';
  Result := Result + '7,"type":"integer"},"cpf":{"pattern":"^\\d{11}$","type":"string","maxLength":255,"minLength":1},"cnpj":{"default":null,"pattern":"^\\d{14}$","type":"string","ma';
  Result := Result + 'xLength":255,"minLength":1}},"required":["solicitacao_id","banco_id","cpf"],"type":"object"},"scope":"iniciar","adapter":"pluggy","sandbox":true,"demo":{"id":"@';
  Result := Result + 'demoid","consentUrl":"#https://example.invalid/consent/@demoid","status":"CONSENT_AWAITING_AUTHORIZATION"}},"solicitacao":{"method":"GET","path":"/payments/requ';
  Result := Result + 'ests/{id}","query":{},"body":null,"input":{"properties":{"id":{"pattern":"^[a-zA-Z0-9_-]{1,128}$","type":"string","maxLength":255,"minLength":1}},"required":["i';
  Result := Result + 'd"],"type":"object"},"scope":"ler","adapter":"pluggy","sandbox":true,"demo":{"id":"@demoid","paymentUrl":"#https://example.invalid/of/@demoid","status":"CREATED';
  Result := Result + '"}},"intencao":{"method":"GET","path":"/payments/intents/{id}","query":{},"body":null,"input":{"properties":{"id":{"pattern":"^[a-zA-Z0-9_-]{1,128}$","type":"st';
  Result := Result + 'ring","maxLength":255,"minLength":1}},"required":["id"],"type":"object"},"scope":"ler","adapter":"pluggy","sandbox":true,"demo":{"id":"@demoid","consentUrl":"#h';
  Result := Result + 'ttps://example.invalid/consent/@demoid","status":"CONSENT_AWAITING_AUTHORIZATION"}},"agendar_pix":{"method":"POST","path":"/payments/requests","query":{},"body"';
  Result := Result + ':{"amount":"@amount","recipientId":"$recebedor_id","clientPaymentId":"$referencia","description":"$descricao","isSandbox":"@sandbox","callbackUrls":"@callbacks"';
  Result := Result + ',"schedule":{"type":"$frequencia","startDate":"$inicio","occurrences":"$ocorrencias","dayOfWeek":"@weekday","dayOfMonth":"@monthday"}},"input":{"properties":{"r';
  Result := Result + 'ecebedor_id":{"pattern":"^[a-zA-Z0-9_-]{1,128}$","type":"string","maxLength":255,"minLength":1},"valor_centavos":{"exclusiveMinimum":0,"maximum":999999999999,"t';
  Result := Result + 'ype":"integer"},"descricao":{"maxLength":80,"minLength":1,"type":"string"},"referencia":{"pattern":"^[a-zA-Z0-9_-]{1,40}$","type":"string","maxLength":255,"minL';
  Result := Result + 'ength":1},"inicio":{"pattern":"^\\d{4}-\\d{2}-\\d{2}$","type":"string","maxLength":255,"minLength":1},"ocorrencias":{"maximum":60,"minimum":2,"type":"integer"},';
  Result := Result + '"frequencia":{"enum":["DAILY","MONTHLY","WEEKLY"],"type":"string","maxLength":255,"minLength":1}},"required":["recebedor_id","valor_centavos","descricao","refer';
  Result := Result + 'encia","inicio","ocorrencias","frequencia"],"type":"object"},"scope":"cobrar","adapter":"pluggy","sandbox":true,"demo":{"id":"@demoid","paymentUrl":"#https://ex';
  Result := Result + 'ample.invalid/of/@demoid","status":"CREATED"}},"agendamentos":{"method":"GET","path":"/payments/requests/{id}/schedules","query":{},"body":null,"input":{"proper';
  Result := Result + 'ties":{"id":{"pattern":"^[a-zA-Z0-9_-]{1,128}$","type":"string","maxLength":255,"minLength":1}},"required":["id"],"type":"object"},"scope":"ler","adapter":"plug';
  Result := Result + 'gy","sandbox":true,"demo":{"id":"@demoid","status":"SIMULADO"}},"cancelar_agendamento":{"method":"POST","path":"/payments/requests/{id}/schedules/{agenda_id}/ca';
  Result := Result + 'ncel","query":{},"body":null,"input":{"properties":{"id":{"pattern":"^[a-zA-Z0-9_-]{1,128}$","type":"string","maxLength":255,"minLength":1},"agenda_id":{"patter';
  Result := Result + 'n":"^[a-zA-Z0-9_-]{1,128}$","type":"string","maxLength":255,"minLength":1},"confirmar":{"type":"boolean"}},"required":["id","agenda_id","confirmar"],"type":"obj';
  Result := Result + 'ect"},"scope":"gerir","adapter":"pluggy","sandbox":false,"demo":{"id":"@demoid","status":"SIMULADO"}},"autorizar_pix_automatico":{"method":"POST","path":"/payme';
  Result := Result + 'nts/requests/automatic-pix","query":{},"body":{"recipientId":"$recebedor_id","fixedAmount":"@amount","startDate":"$inicio","interval":"$frequencia","description';
  Result := Result + '":"$descricao","isSandbox":"@sandbox"},"input":{"properties":{"recebedor_id":{"pattern":"^[a-zA-Z0-9_-]{1,128}$","type":"string","maxLength":255,"minLength":1},';
  Result := Result + '"valor_centavos":{"exclusiveMinimum":0,"maximum":999999999999,"type":"integer"},"descricao":{"maxLength":80,"minLength":1,"type":"string"},"inicio":{"pattern":"';
  Result := Result + '^\\d{4}-\\d{2}-\\d{2}$","type":"string","maxLength":255,"minLength":1},"frequencia":{"enum":["WEEKLY","MONTHLY","QUARTERLY","SEMESTER","YEARLY"],"type":"string"';
  Result := Result + ',"maxLength":255,"minLength":1}},"required":["recebedor_id","valor_centavos","descricao","inicio","frequencia"],"type":"object"},"scope":"cobrar","adapter":"plu';
  Result := Result + 'ggy","sandbox":true,"demo":{"id":"@demoid","paymentUrl":"#https://example.invalid/of/@demoid","status":"CREATED"}},"cobrar_pix_automatico":{"method":"POST","pat';
  Result := Result + 'h":"/payments/requests/{id}/automatic-pix/schedule","query":{},"body":{"amount":"@amount","date":"$data","clientPaymentId":"$referencia","description":"$descric';
  Result := Result + 'ao"},"input":{"properties":{"id":{"pattern":"^[a-zA-Z0-9_-]{1,128}$","type":"string","maxLength":255,"minLength":1},"valor_centavos":{"exclusiveMinimum":0,"maxi';
  Result := Result + 'mum":999999999999,"type":"integer"},"descricao":{"maxLength":80,"minLength":1,"type":"string"},"data":{"pattern":"^\\d{4}-\\d{2}-\\d{2}$","type":"string","maxLe';
  Result := Result + 'ngth":255,"minLength":1},"referencia":{"pattern":"^[a-zA-Z0-9_-]{1,40}$","type":"string","maxLength":255,"minLength":1},"confirmar":{"type":"boolean"}},"require';
  Result := Result + 'd":["id","valor_centavos","descricao","data","referencia","confirmar"],"type":"object"},"scope":"debitar","adapter":"pluggy","sandbox":false,"demo":{"id":"@demo';
  Result := Result + 'id","status":"SIMULADO"}},"parcelas_pix_automatico":{"method":"GET","path":"/payments/requests/{id}/automatic-pix/schedules","query":{},"body":null,"input":{"pr';
  Result := Result + 'operties":{"id":{"pattern":"^[a-zA-Z0-9_-]{1,128}$","type":"string","maxLength":255,"minLength":1}},"required":["id"],"type":"object"},"scope":"ler","adapter":"';
  Result := Result + 'pluggy","sandbox":true,"demo":{"id":"@demoid","status":"SIMULADO"}},"parcela_pix_automatico":{"method":"GET","path":"/payments/requests/{id}/automatic-pix/sched';
  Result := Result + 'ules/{agenda_id}","query":{},"body":null,"input":{"properties":{"id":{"pattern":"^[a-zA-Z0-9_-]{1,128}$","type":"string","maxLength":255,"minLength":1},"agenda_';
  Result := Result + 'id":{"pattern":"^[a-zA-Z0-9_-]{1,128}$","type":"string","maxLength":255,"minLength":1}},"required":["id","agenda_id"],"type":"object"},"scope":"ler","adapter":"';
  Result := Result + 'pluggy","sandbox":true,"demo":{"id":"@demoid","status":"SIMULADO"}},"cancelar_pix_automatico":{"method":"POST","path":"/payments/requests/{id}/automatic-pix/can';
  Result := Result + 'cel","query":{},"body":null,"input":{"properties":{"id":{"pattern":"^[a-zA-Z0-9_-]{1,128}$","type":"string","maxLength":255,"minLength":1},"confirmar":{"type":"';
  Result := Result + 'boolean"}},"required":["id","confirmar"],"type":"object"},"scope":"gerir","adapter":"pluggy","sandbox":false,"demo":{"id":"@demoid","status":"SIMULADO"}},"cance';
  Result := Result + 'lar_parcela_pix":{"method":"POST","path":"/payments/requests/{id}/automatic-pix/schedules/{agenda_id}/cancel","query":{},"body":null,"input":{"properties":{"id"';
  Result := Result + ':{"pattern":"^[a-zA-Z0-9_-]{1,128}$","type":"string","maxLength":255,"minLength":1},"agenda_id":{"pattern":"^[a-zA-Z0-9_-]{1,128}$","type":"string","maxLength":';
  Result := Result + '255,"minLength":1},"confirmar":{"type":"boolean"}},"required":["id","agenda_id","confirmar"],"type":"object"},"scope":"gerir","adapter":"pluggy","sandbox":false';
  Result := Result + ',"demo":{"id":"@demoid","status":"SIMULADO"}},"conectar_boleto":{"method":"POST","path":"/boleto-connections/from-item","query":{},"body":{"itemId":"$item_id"},';
  Result := Result + '"input":{"properties":{"item_id":{"pattern":"^[a-zA-Z0-9_-]{1,128}$","type":"string","maxLength":255,"minLength":1}},"required":["item_id"],"type":"object"},"sc';
  Result := Result + 'ope":"gerir","adapter":"pluggy","sandbox":false,"demo":{"id":"@demoid","status":"SIMULADO"}},"emitir_boleto_bancario":{"method":"POST","path":"/boletos","query"';
  Result := Result + ':{},"body":{"boletoConnectionId":"$conexao_id","boleto":{"seuNumero":"$referencia","amount":"@amount","dueDate":"$vencimento","payer":{"taxNumber":"$pagador.doc';
  Result := Result + 'umento","name":"$pagador.nome","addressState":"$pagador.endereco.uf","addressZipCode":"$pagador.endereco.cep","addressCity":"$pagador.endereco.cidade","addressS';
  Result := Result + 'treet":"@street"}}},"input":{"properties":{"conexao_id":{"pattern":"^[a-zA-Z0-9_-]{1,128}$","type":"string","maxLength":255,"minLength":1},"referencia":{"patter';
  Result := Result + 'n":"^[a-zA-Z0-9_-]{1,40}$","type":"string","maxLength":255,"minLength":1},"valor_centavos":{"exclusiveMinimum":0,"maximum":999999999999,"type":"integer"},"venci';
  Result := Result + 'mento":{"pattern":"^\\d{4}-\\d{2}-\\d{2}$","type":"string","maxLength":255,"minLength":1},"pagador":{"properties":{"nome":{"type":"string","maxLength":255,"minL';
  Result := Result + 'ength":1},"documento":{"pattern":"^([0-9]{11}|[A-Z0-9]{12}[0-9]{2})$","type":"string","maxLength":255,"minLength":1},"email":{"pattern":"^[^@\\s]+@[^@\\s]+\\.[^';
  Result := Result + '@\\s]+$","type":"string","maxLength":255,"minLength":1},"endereco":{"properties":{"rua":{"type":"string","maxLength":255,"minLength":1},"numero":{"type":"string';
  Result := Result + '","maxLength":255,"minLength":1},"bairro":{"type":"string","maxLength":255,"minLength":1},"cidade":{"type":"string","maxLength":255,"minLength":1},"uf":{"patter';
  Result := Result + 'n":"^[A-Z]{2}$","type":"string","maxLength":255,"minLength":1},"cep":{"pattern":"^\\d{8}$","type":"string","maxLength":255,"minLength":1}},"required":["rua","nu';
  Result := Result + 'mero","bairro","cidade","uf","cep"],"type":"object"}},"required":["nome","documento","email","endereco"],"type":"object"}},"required":["conexao_id","referencia"';
  Result := Result + ',"valor_centavos","vencimento","pagador"],"type":"object"},"scope":"cobrar","adapter":"pluggy","sandbox":false,"demo":{"id":"@demoid","status":"OPEN","digitable';
  Result := Result + 'Line":"SIMULADO"}},"boleto_bancario":{"method":"GET","path":"/boletos/{id}","query":{},"body":null,"input":{"properties":{"id":{"pattern":"^[a-zA-Z0-9_-]{1,128}';
  Result := Result + '$","type":"string","maxLength":255,"minLength":1}},"required":["id"],"type":"object"},"scope":"ler","adapter":"pluggy","sandbox":true,"demo":{"id":"@demoid","st';
  Result := Result + 'atus":"OPEN","digitableLine":"SIMULADO"}},"cancelar_boleto_bancario":{"method":"POST","path":"/boletos/{id}/cancel","query":{},"body":null,"input":{"properties"';
  Result := Result + ':{"id":{"pattern":"^[a-zA-Z0-9_-]{1,128}$","type":"string","maxLength":255,"minLength":1},"confirmar":{"type":"boolean"}},"required":["id","confirmar"],"type":"';
  Result := Result + 'object"},"scope":"gerir","adapter":"pluggy","sandbox":false,"demo":{"id":"@demoid","status":"SIMULADO"}},"cobrar_pix":{"method":"PUT","path":"/cob/{txid}","quer';
  Result := Result + 'y":{},"body":{"valor":{"original":"@brl"},"chave":"@pixkey","solicitacaoPagador":"$descricao","devedor":"@debtor","calendario":{"expiracao":"$expiracao"}},"inpu';
  Result := Result + 't":{"properties":{"txid":{"pattern":"^[a-zA-Z0-9]{26,35}$","type":"string","maxLength":255,"minLength":1},"valor_centavos":{"exclusiveMinimum":0,"maximum":99999';
  Result := Result + '9999999,"type":"integer"},"descricao":{"maxLength":80,"minLength":1,"type":"string"},"expiracao":{"default":3600,"exclusiveMinimum":0,"maximum":2147483647,"type';
  Result := Result + '":"integer"},"devedor":{"properties":{"nome":{"type":"string","maxLength":255,"minLength":1},"documento":{"pattern":"^([0-9]{11}|[A-Z0-9]{12}[0-9]{2})$","type":';
  Result := Result + '"string","maxLength":255,"minLength":1}},"required":["nome","documento"],"type":"object"}},"required":["txid","valor_centavos","descricao"],"type":"object"},"sc';
  Result := Result + 'ope":"cobrar","adapter":"pix","sandbox":true,"demo":{"txid":"@demoid","status":"ATIVA","pixCopiaECola":"SIMULADO-SEM-VALOR","loc":{"id":123}}},"cobrar_pix_venci';
  Result := Result + 'mento":{"method":"PUT","path":"/cobv/{txid}","query":{},"body":{"valor":{"original":"@brl"},"chave":"@pixkey","solicitacaoPagador":"$descricao","devedor":"@debt';
  Result := Result + 'or","calendario":{"dataDeVencimento":"$vencimento"}},"input":{"properties":{"txid":{"pattern":"^[a-zA-Z0-9]{26,35}$","type":"string","maxLength":255,"minLength"';
  Result := Result + ':1},"valor_centavos":{"exclusiveMinimum":0,"maximum":999999999999,"type":"integer"},"descricao":{"maxLength":80,"minLength":1,"type":"string"},"vencimento":{"pa';
  Result := Result + 'ttern":"^\\d{4}-\\d{2}-\\d{2}$","type":"string","maxLength":255,"minLength":1},"devedor":{"properties":{"nome":{"type":"string","maxLength":255,"minLength":1},"';
  Result := Result + 'documento":{"pattern":"^([0-9]{11}|[A-Z0-9]{12}[0-9]{2})$","type":"string","maxLength":255,"minLength":1}},"required":["nome","documento"],"type":"object"}},"re';
  Result := Result + 'quired":["txid","valor_centavos","descricao","vencimento","devedor"],"type":"object"},"scope":"cobrar","adapter":"pix","sandbox":true,"demo":{"txid":"@demoid","';
  Result := Result + 'status":"ATIVA","pixCopiaECola":"SIMULADO-SEM-VALOR","loc":{"id":123}}},"cobranca_pix":{"method":"GET","path":"/{tipo}/{txid}","query":{},"body":null,"input":{"';
  Result := Result + 'properties":{"txid":{"pattern":"^[a-zA-Z0-9]{26,35}$","type":"string","maxLength":255,"minLength":1},"tipo":{"default":"cob","enum":["cob","cobv"],"type":"strin';
  Result := Result + 'g","maxLength":255,"minLength":1}},"required":["txid"],"type":"object"},"scope":"ler","adapter":"pix","sandbox":true,"demo":{"txid":"@demoid","status":"ATIVA","';
  Result := Result + 'pixCopiaECola":"SIMULADO-SEM-VALOR","loc":{"id":123}}},"cancelar_pix":{"method":"PATCH","path":"/{tipo}/{txid}","query":{},"body":{"status":"REMOVIDA_PELO_USUAR';
  Result := Result + 'IO_RECEBEDOR"},"input":{"properties":{"txid":{"pattern":"^[a-zA-Z0-9]{26,35}$","type":"string","maxLength":255,"minLength":1},"tipo":{"default":"cob","enum":["c';
  Result := Result + 'ob","cobv"],"type":"string","maxLength":255,"minLength":1},"confirmar":{"type":"boolean"}},"required":["txid","confirmar"],"type":"object"},"scope":"gerir","ada';
  Result := Result + 'pter":"pix","sandbox":true,"demo":{"id":"@demoid","status":"SIMULADO"}},"pix_recebidos":{"method":"GET","path":"/pix","query":{"inicio":"$inicio","fim":"$fim","';
  Result := Result + 'txid":"$txid","paginacao.paginaAtual":"$pagina"},"body":null,"input":{"properties":{"inicio":{"pattern":"^\\d{4}-\\d\\d-\\d\\dT\\d\\d:\\d\\d:\\d\\dZ$","type":"s';
  Result := Result + 'tring","maxLength":255,"minLength":1},"fim":{"pattern":"^\\d{4}-\\d\\d-\\d\\dT\\d\\d:\\d\\d:\\d\\dZ$","type":"string","maxLength":255,"minLength":1},"pagina":{"';
  Result := Result + 'default":0,"minimum":0,"type":"integer"},"txid":{"default":null,"pattern":"^[0-9A-Za-z]{1,35}$","type":"string","maxLength":255,"minLength":1}},"required":["ini';
  Result := Result + 'cio","fim"],"type":"object"},"scope":"ler","adapter":"pix","sandbox":true,"demo":{"id":"@demoid","status":"SIMULADO"}},"pix_recebido":{"method":"GET","path":"/p';
  Result := Result + 'ix/{e2eid}","query":{},"body":null,"input":{"properties":{"e2eid":{"pattern":"^E[0-9A-Za-z]{31}$","type":"string","maxLength":255,"minLength":1}},"required":["e';
  Result := Result + '2eid"],"type":"object"},"scope":"ler","adapter":"pix","sandbox":true,"demo":{"id":"@demoid","status":"SIMULADO"}},"devolver_pix":{"method":"PUT","path":"/pix/{e';
  Result := Result + '2eid}/devolucao/{devolucao_id}","query":{},"body":{"valor":"@brl"},"input":{"properties":{"e2eid":{"pattern":"^E[0-9A-Za-z]{31}$","type":"string","maxLength":25';
  Result := Result + '5,"minLength":1},"devolucao_id":{"pattern":"^[0-9A-Za-z]{1,35}$","type":"string","maxLength":255,"minLength":1},"valor_centavos":{"exclusiveMinimum":0,"maximum"';
  Result := Result + ':999999999999,"type":"integer"},"confirmar":{"type":"boolean"}},"required":["e2eid","devolucao_id","valor_centavos","confirmar"],"type":"object"},"scope":"debit';
  Result := Result + 'ar","adapter":"pix","sandbox":true,"demo":{"id":"@demoid","status":"SIMULADO"}},"devolucao_pix":{"method":"GET","path":"/pix/{e2eid}/devolucao/{devolucao_id}","';
  Result := Result + 'query":{},"body":null,"input":{"properties":{"e2eid":{"pattern":"^E[0-9A-Za-z]{31}$","type":"string","maxLength":255,"minLength":1},"devolucao_id":{"pattern":"^';
  Result := Result + '[0-9A-Za-z]{1,35}$","type":"string","maxLength":255,"minLength":1}},"required":["e2eid","devolucao_id"],"type":"object"},"scope":"ler","adapter":"pix","sandbox"';
  Result := Result + ':true,"demo":{"id":"@demoid","status":"SIMULADO"}},"configurar_webhook_pix":{"method":"PUT","path":"/webhook/{pixkey}","query":{},"body":{"webhookUrl":"@webhook';
  Result := Result + '"},"input":{"properties":{"confirmar":{"type":"boolean"}},"required":["confirmar"],"type":"object"},"scope":"gerir","adapter":"pix","sandbox":true,"demo":{"id":';
  Result := Result + '"@demoid","status":"SIMULADO"}},"webhook_pix":{"method":"GET","path":"/webhook/{pixkey}","query":{},"body":null,"input":{"properties":{},"type":"object"},"scope';
  Result := Result + '":"ler","adapter":"pix","sandbox":true,"demo":{"id":"@demoid","status":"SIMULADO"}},"qr_pix":{"method":"GET","path":"/loc/{localizacao_id}/qrcode","query":{},"b';
  Result := Result + 'ody":null,"input":{"properties":{"localizacao_id":{"exclusiveMinimum":0,"maximum":2147483647,"type":"integer"}},"required":["localizacao_id"],"type":"object"},"';
  Result := Result + 'scope":"ler","adapter":"efi_pix","sandbox":true,"demo":{"txid":"@demoid","status":"ATIVA","pixCopiaECola":"SIMULADO-SEM-VALOR","loc":{"id":123}}},"enviar_pix":{';
  Result := Result + '"method":"PUT","path":"/v3/gn/pix/{envio_id}","query":{},"body":{"valor":"@brl","pagador":{"chave":"@pixkey","infoPagador":"$descricao"},"favorecido":{"chave":"';
  Result := Result + '$destino"}},"input":{"properties":{"envio_id":{"pattern":"^[0-9A-Za-z]{1,35}$","type":"string","maxLength":255,"minLength":1},"destino":{"maxLength":77,"minLeng';
  Result := Result + 'th":1,"type":"string"},"valor_centavos":{"exclusiveMinimum":0,"maximum":999999999999,"type":"integer"},"descricao":{"maxLength":80,"minLength":1,"type":"string"';
  Result := Result + '},"confirmar":{"type":"boolean"}},"required":["envio_id","destino","valor_centavos","descricao","confirmar"],"type":"object"},"scope":"debitar","adapter":"efi_p';
  Result := Result + 'ix","sandbox":true,"demo":{"id":"@demoid","status":"SIMULADO"}},"pix_enviado":{"method":"GET","path":"/v2/gn/pix/enviados/id-envio/{envio_id}","query":{},"body"';
  Result := Result + ':null,"input":{"properties":{"envio_id":{"pattern":"^[0-9A-Za-z]{1,35}$","type":"string","maxLength":255,"minLength":1}},"required":["envio_id"],"type":"object"';
  Result := Result + '},"scope":"ler","adapter":"efi_pix","sandbox":true,"demo":{"id":"@demoid","status":"SIMULADO"}},"consultar_codigo":{"method":"GET","path":"/v1/codBarras/{codigo';
  Result := Result + '}","query":{},"body":null,"input":{"properties":{"codigo":{"pattern":"^(?:[0-9]{44}|[0-9]{47,48})$","type":"string","maxLength":255,"minLength":1}},"required":[';
  Result := Result + '"codigo"],"type":"object"},"scope":"ler","adapter":"efi_contas","sandbox":false,"demo":{"codBarras":"$codigo","beneficiario":{"nome":"Empresa Exemplo"},"valores';
  Result := Result + '":{"final":15990}}},"pagar_boleto":{"method":"POST","path":"/v1/codBarras/{codigo}","query":{},"body":{"valor":"$valor_centavos","dataPagamento":"$data","descri';
  Result := Result + 'cao":"$descricao"},"input":{"properties":{"codigo":{"pattern":"^(?:[0-9]{44}|[0-9]{47,48})$","type":"string","maxLength":255,"minLength":1},"valor_centavos":{"e';
  Result := Result + 'xclusiveMinimum":0,"maximum":999999999999,"type":"integer"},"data":{"pattern":"^\\d{4}-\\d{2}-\\d{2}$","type":"string","maxLength":255,"minLength":1},"descricao';
  Result := Result + '":{"maxLength":80,"minLength":1,"type":"string"},"comprovacao":{"pattern":"^[0-9a-f]{64}$","type":"string","maxLength":255,"minLength":1},"confirmar":{"type":"b';
  Result := Result + 'oolean"}},"required":["codigo","valor_centavos","data","descricao","comprovacao","confirmar"],"type":"object"},"scope":"debitar","adapter":"efi_contas","sandbox';
  Result := Result + '":false,"demo":{"idPagamento":"@demoid","status":"PROCESSANDO"}},"pagamento_boleto":{"method":"GET","path":"/v1/{id}","query":{},"body":null,"input":{"propertie';
  Result := Result + 's":{"id":{"pattern":"^[a-zA-Z0-9_-]{1,128}$","type":"string","maxLength":255,"minLength":1}},"required":["id"],"type":"object"},"scope":"ler","adapter":"efi_con';
  Result := Result + 'tas","sandbox":false,"demo":{"idPagamento":"@demoid","status":"PROCESSANDO"}},"agendar_pix_unico":{"method":"POST","path":"/payments/requests","query":{},"body"';
  Result := Result + ':{"amount":"@amount","recipientId":"$recebedor_id","clientPaymentId":"$referencia","description":"$descricao","isSandbox":"@sandbox","callbackUrls":"@callbacks"';
  Result := Result + ',"schedule":{"type":"SINGLE","date":"$data"}},"input":{"properties":{"recebedor_id":{"pattern":"^[a-zA-Z0-9_-]{1,128}$","type":"string","maxLength":255,"minLeng';
  Result := Result + 'th":1},"valor_centavos":{"exclusiveMinimum":0,"maximum":999999999999,"type":"integer"},"descricao":{"maxLength":80,"minLength":1,"type":"string"},"referencia":{';
  Result := Result + '"pattern":"^[a-zA-Z0-9_-]{1,40}$","type":"string","maxLength":255,"minLength":1},"data":{"pattern":"^\\d{4}-\\d{2}-\\d{2}$","type":"string","maxLength":255,"min';
  Result := Result + 'Length":1}},"required":["recebedor_id","valor_centavos","descricao","referencia","data"],"type":"object"},"scope":"cobrar","adapter":"pluggy","sandbox":true,"de';
  Result := Result + 'mo":{"id":"@demoid","paymentUrl":"#https://example.invalid/of/@demoid","status":"CREATED"}},"cobrar_credito":{"method":"POST","path":"/checkouts","query":{},"bo';
  Result := Result + 'dy":{"reference_id":"$referencia","items":[{"reference_id":"$referencia","name":"$descricao","quantity":1,"unit_amount":"$valor_centavos"}],"payment_methods":"@';
  Result := Result + 'methods","payment_methods_configs":"@installments","payment_notification_urls":"@hooks","redirect_url":"@redirect"},"payment_method":"CREDIT_CARD","input":{"pro';
  Result := Result + 'perties":{"referencia":{"pattern":"^[a-zA-Z0-9_-]{1,40}$","type":"string","maxLength":255,"minLength":1},"valor_centavos":{"exclusiveMinimum":0,"maximum":999999';
  Result := Result + '999999,"type":"integer"},"descricao":{"maxLength":80,"minLength":1,"type":"string"},"parcelas":{"default":1,"maximum":18,"minimum":1,"type":"integer"}},"require';
  Result := Result + 'd":["referencia","valor_centavos","descricao"],"type":"object"},"scope":"cobrar","adapter":"pagbank","sandbox":true,"demo":{"id":"@demoid","status":"ACTIVE","pa';
  Result := Result + 'yment_methods":"@methods","links":[{"rel":"PAY","href":"#https://example.invalid/pagar/@demoid"}]}},"cobrar_debito":{"method":"POST","path":"/checkouts","query"';
  Result := Result + ':{},"body":{"reference_id":"$referencia","items":[{"reference_id":"$referencia","name":"$descricao","quantity":1,"unit_amount":"$valor_centavos"}],"payment_meth';
  Result := Result + 'ods":"@methods","payment_methods_configs":"@installments","payment_notification_urls":"@hooks","redirect_url":"@redirect"},"payment_method":"DEBIT_CARD","input"';
  Result := Result + ':{"properties":{"referencia":{"pattern":"^[a-zA-Z0-9_-]{1,40}$","type":"string","maxLength":255,"minLength":1},"valor_centavos":{"exclusiveMinimum":0,"maximum":';
  Result := Result + '999999999999,"type":"integer"},"descricao":{"maxLength":80,"minLength":1,"type":"string"}},"required":["referencia","valor_centavos","descricao"],"type":"object';
  Result := Result + '"},"scope":"cobrar","adapter":"pagbank","sandbox":true,"demo":{"id":"@demoid","status":"ACTIVE","payment_methods":"@methods","links":[{"rel":"PAY","href":"#http';
  Result := Result + 's://example.invalid/pagar/@demoid"}]}},"link_boleto":{"method":"POST","path":"/checkouts","query":{},"body":{"reference_id":"$referencia","items":[{"reference_i';
  Result := Result + 'd":"$referencia","name":"$descricao","quantity":1,"unit_amount":"$valor_centavos"}],"payment_methods":"@methods","payment_methods_configs":"@installments","paym';
  Result := Result + 'ent_notification_urls":"@hooks","redirect_url":"@redirect"},"payment_method":"BOLETO","input":{"properties":{"referencia":{"pattern":"^[a-zA-Z0-9_-]{1,40}$","ty';
  Result := Result + 'pe":"string","maxLength":255,"minLength":1},"valor_centavos":{"exclusiveMinimum":0,"maximum":999999999999,"type":"integer"},"descricao":{"maxLength":80,"minLeng';
  Result := Result + 'th":1,"type":"string"}},"required":["referencia","valor_centavos","descricao"],"type":"object"},"scope":"cobrar","adapter":"pagbank","sandbox":true,"demo":{"id"';
  Result := Result + ':"@demoid","status":"ACTIVE","payment_methods":"@methods","links":[{"rel":"PAY","href":"#https://example.invalid/pagar/@demoid"}]}},"checkout":{"method":"POST",';
  Result := Result + '"path":"/checkouts","query":{},"body":{"reference_id":"$referencia","items":[{"reference_id":"$referencia","name":"$descricao","quantity":1,"unit_amount":"$valo';
  Result := Result + 'r_centavos"}],"payment_methods":"@methods","payment_methods_configs":"@installments","payment_notification_urls":"@hooks","redirect_url":"@redirect"},"input":{"';
  Result := Result + 'properties":{"referencia":{"pattern":"^[a-zA-Z0-9_-]{1,40}$","type":"string","maxLength":255,"minLength":1},"valor_centavos":{"exclusiveMinimum":0,"maximum":999';
  Result := Result + '999999999,"type":"integer"},"descricao":{"maxLength":80,"minLength":1,"type":"string"},"meios":{"items":{"enum":["CREDIT_CARD","DEBIT_CARD","PIX","BOLETO"],"typ';
  Result := Result + 'e":"string"},"maxItems":4,"minItems":1,"type":"array"},"parcelas":{"default":1,"maximum":18,"minimum":1,"type":"integer"}},"required":["referencia","valor_centa';
  Result := Result + 'vos","descricao","meios"],"type":"object"},"scope":"cobrar","adapter":"pagbank","sandbox":true,"demo":{"id":"@demoid","status":"ACTIVE","payment_methods":"@meth';
  Result := Result + 'ods","links":[{"rel":"PAY","href":"#https://example.invalid/pagar/@demoid"}]}},"consultar_checkout":{"method":"GET","path":"/checkouts/{id}","query":{},"body":n';
  Result := Result + 'ull,"input":{"properties":{"id":{"pattern":"^[a-zA-Z0-9_-]{1,128}$","type":"string","maxLength":255,"minLength":1}},"required":["id"],"type":"object"},"scope":"';
  Result := Result + 'ler","adapter":"pagbank","sandbox":true,"demo":{"id":"@demoid","status":"ACTIVE","payment_methods":"@methods","links":[{"rel":"PAY","href":"#https://example.inv';
  Result := Result + 'alid/pagar/@demoid"}]}},"inativar_checkout":{"method":"POST","path":"/checkouts/{id}/inactivate","query":{},"body":null,"input":{"properties":{"id":{"pattern":"';
  Result := Result + '^[a-zA-Z0-9_-]{1,128}$","type":"string","maxLength":255,"minLength":1},"confirmar":{"type":"boolean"}},"required":["id","confirmar"],"type":"object"},"scope":"g';
  Result := Result + 'erir","adapter":"pagbank","sandbox":true,"demo":{"id":"@demoid","status":"SIMULADO"}},"ativar_checkout":{"method":"POST","path":"/checkouts/{id}/activate","quer';
  Result := Result + 'y":{},"body":null,"input":{"properties":{"id":{"pattern":"^[a-zA-Z0-9_-]{1,128}$","type":"string","maxLength":255,"minLength":1},"confirmar":{"type":"boolean"}}';
  Result := Result + ',"required":["id","confirmar"],"type":"object"},"scope":"gerir","adapter":"pagbank","sandbox":true,"demo":{"id":"@demoid","status":"SIMULADO"}},"emitir_boleto":';
  Result := Result + '{"method":"POST","path":"/orders","query":{},"body":{"reference_id":"$referencia","items":[{"reference_id":"$referencia","name":"$descricao","quantity":1,"unit_';
  Result := Result + 'amount":"$valor_centavos"}],"customer":{"name":"$pagador.nome","tax_id":"$pagador.documento","email":"$pagador.email"},"notification_urls":"@hooks","charges":[{';
  Result := Result + '"reference_id":"$referencia","description":"$descricao","amount":{"value":"$valor_centavos","currency":"BRL"},"payment_method":{"type":"BOLETO","boleto":{"due_d';
  Result := Result + 'ate":"$vencimento","holder":{"name":"$pagador.nome","tax_id":"$pagador.documento","email":"$pagador.email","address":{"street":"$pagador.endereco.rua","number":';
  Result := Result + '"$pagador.endereco.numero","locality":"$pagador.endereco.bairro","city":"$pagador.endereco.cidade","region_code":"$pagador.endereco.uf","country":"BRA","postal_';
  Result := Result + 'code":"$pagador.endereco.cep"}},"template":"COBRANCA","days_until_expiration":"1","instruction_lines":{"line_1":"@instruction","line_2":"Pague ate o vencimento"';
  Result := Result + '}}}}]},"input":{"properties":{"referencia":{"pattern":"^[a-zA-Z0-9_-]{1,40}$","type":"string","maxLength":255,"minLength":1},"valor_centavos":{"exclusiveMinimum';
  Result := Result + '":0,"maximum":999999999999,"type":"integer"},"vencimento":{"pattern":"^\\d{4}-\\d{2}-\\d{2}$","type":"string","maxLength":255,"minLength":1},"pagador":{"propert';
  Result := Result + 'ies":{"nome":{"type":"string","maxLength":255,"minLength":1},"documento":{"pattern":"^([0-9]{11}|[A-Z0-9]{12}[0-9]{2})$","type":"string","maxLength":255,"minLen';
  Result := Result + 'gth":1},"email":{"pattern":"^[^@\\s]+@[^@\\s]+\\.[^@\\s]+$","type":"string","maxLength":255,"minLength":1},"endereco":{"properties":{"rua":{"type":"string","max';
  Result := Result + 'Length":255,"minLength":1},"numero":{"type":"string","maxLength":255,"minLength":1},"bairro":{"type":"string","maxLength":255,"minLength":1},"cidade":{"type":"s';
  Result := Result + 'tring","maxLength":255,"minLength":1},"uf":{"pattern":"^[A-Z]{2}$","type":"string","maxLength":255,"minLength":1},"cep":{"pattern":"^\\d{8}$","type":"string","m';
  Result := Result + 'axLength":255,"minLength":1}},"required":["rua","numero","bairro","cidade","uf","cep"],"type":"object"}},"required":["nome","documento","email","endereco"],"typ';
  Result := Result + 'e":"object"},"descricao":{"maxLength":80,"minLength":1,"type":"string"}},"required":["referencia","valor_centavos","vencimento","pagador","descricao"],"type":"o';
  Result := Result + 'bject"},"scope":"cobrar","adapter":"pagbank","sandbox":true,"demo":{"id":"@demoid","charges":[{"id":"#CHAR_@demoid","status":"WAITING","payment_method":{"type":';
  Result := Result + '"BOLETO","boleto":{"barcode":"SIMULADO","formatted_barcode":"SEM VALOR BANCARIO"}},"links":[{"media":"application/pdf","href":"#https://example.invalid/@demoid.';
  Result := Result + 'pdf"}]}]}},"pedido":{"method":"GET","path":"/orders/{id}","query":{},"body":null,"input":{"properties":{"id":{"pattern":"^[a-zA-Z0-9_-]{1,128}$","type":"string"';
  Result := Result + ',"maxLength":255,"minLength":1}},"required":["id"],"type":"object"},"scope":"ler","adapter":"pagbank","sandbox":true,"demo":{"id":"@demoid","charges":[{"id":"#C';
  Result := Result + 'HAR_@demoid","status":"WAITING","payment_method":{"type":"BOLETO","boleto":{"barcode":"SIMULADO","formatted_barcode":"SEM VALOR BANCARIO"}},"links":[{"media":"a';
  Result := Result + 'pplication/pdf","href":"#https://example.invalid/@demoid.pdf"}]}]}},"cobranca":{"method":"GET","path":"/charges/{id}","query":{},"body":null,"input":{"propertie';
  Result := Result + 's":{"id":{"pattern":"^[a-zA-Z0-9_-]{1,128}$","type":"string","maxLength":255,"minLength":1}},"required":["id"],"type":"object"},"scope":"ler","adapter":"pagbank';
  Result := Result + '","sandbox":true,"demo":{"id":"@demoid","status":"SIMULADO"}},"estornar":{"method":"POST","path":"/charges/{id}/cancel","query":{},"body":{"amount":{"value":"$v';
  Result := Result + 'alor_centavos"}},"input":{"properties":{"id":{"pattern":"^[a-zA-Z0-9_-]{1,128}$","type":"string","maxLength":255,"minLength":1},"valor_centavos":{"exclusiveMini';
  Result := Result + 'mum":0,"maximum":999999999999,"type":"integer"},"confirmar":{"type":"boolean"}},"required":["id","valor_centavos","confirmar"],"type":"object"},"scope":"debitar';
  Result := Result + '","adapter":"pagbank","sandbox":true,"demo":{"id":"@demoid","status":"SIMULADO"}},"asaas_cliente":{"method":"POST","path":"/customers","query":{},"body":{"name"';
  Result := Result + ':"$nome","cpfCnpj":"$documento","externalReference":"$referencia"},"input":{"properties":{"nome":{"maxLength":80,"minLength":1,"type":"string"},"documento":{"pa';
  Result := Result + 'ttern":"^([0-9]{11}|[A-Z0-9]{12}[0-9]{2})$","type":"string","maxLength":255,"minLength":1},"referencia":{"pattern":"^[a-zA-Z0-9_-]{1,40}$","type":"string","maxL';
  Result := Result + 'ength":255,"minLength":1}},"required":["nome","documento","referencia"],"type":"object"},"scope":"gerir","adapter":"asaas","sandbox":true,"demo":{"id":"@demoid"';
  Result := Result + ',"status":"SIMULADO"}},"asaas_cobrar":{"method":"POST","path":"/payments","query":{},"body":{"customer":"$cliente_id","billingType":"$meio","value":"@amount","d';
  Result := Result + 'ueDate":"$vencimento","description":"$descricao","externalReference":"$referencia"},"input":{"properties":{"referencia":{"pattern":"^[a-zA-Z0-9_-]{1,40}$","type';
  Result := Result + '":"string","maxLength":255,"minLength":1},"valor_centavos":{"exclusiveMinimum":0,"maximum":999999999999,"type":"integer"},"descricao":{"maxLength":80,"minLength';
  Result := Result + '":1,"type":"string"},"cliente_id":{"pattern":"^[a-zA-Z0-9_-]{1,128}$","type":"string","maxLength":255,"minLength":1},"vencimento":{"pattern":"^\\d{4}-\\d{2}-\\d';
  Result := Result + '{2}$","type":"string","maxLength":255,"minLength":1},"meio":{"enum":["PIX","BOLETO","CREDIT_CARD","UNDEFINED"],"type":"string","maxLength":255,"minLength":1}},"';
  Result := Result + 'required":["referencia","valor_centavos","descricao","cliente_id","vencimento","meio"],"type":"object"},"scope":"cobrar","adapter":"asaas","sandbox":true,"demo"';
  Result := Result + ':{"id":"@demoid","invoiceUrl":"#https://example.invalid/asaas/@demoid","status":"PENDING"}},"asaas_cobranca":{"method":"GET","path":"/payments/{id}","query":{},';
  Result := Result + '"body":null,"input":{"properties":{"id":{"pattern":"^[a-zA-Z0-9_-]{1,128}$","type":"string","maxLength":255,"minLength":1}},"required":["id"],"type":"object"},"';
  Result := Result + 'scope":"ler","adapter":"asaas","sandbox":true,"demo":{"id":"@demoid","invoiceUrl":"#https://example.invalid/asaas/@demoid","status":"PENDING"}},"asaas_qr_pix":{';
  Result := Result + '"method":"GET","path":"/payments/{id}/pixQrCode","query":{},"body":null,"input":{"properties":{"id":{"pattern":"^[a-zA-Z0-9_-]{1,128}$","type":"string","maxLeng';
  Result := Result + 'th":255,"minLength":1}},"required":["id"],"type":"object"},"scope":"ler","adapter":"asaas","sandbox":true,"demo":{"payload":"SIMULADO-SEM-VALOR"}},"asaas_linha_';
  Result := Result + 'digitavel":{"method":"GET","path":"/payments/{id}/identificationField","query":{},"body":null,"input":{"properties":{"id":{"pattern":"^[a-zA-Z0-9_-]{1,128}$","t';
  Result := Result + 'ype":"string","maxLength":255,"minLength":1}},"required":["id"],"type":"object"},"scope":"ler","adapter":"asaas","sandbox":true,"demo":{"identificationField":"S';
  Result := Result + 'IMULADO-SEM-VALOR"}},"asaas_cancelar":{"method":"DELETE","path":"/payments/{id}","query":{},"body":null,"input":{"properties":{"id":{"pattern":"^[a-zA-Z0-9_-]{1';
  Result := Result + ',128}$","type":"string","maxLength":255,"minLength":1},"confirmar":{"type":"boolean"}},"required":["id","confirmar"],"type":"object"},"scope":"gerir","adapter":';
  Result := Result + '"asaas","sandbox":true,"demo":{"id":"@demoid","status":"SIMULADO"}},"mercado_pago_checkout":{"method":"POST","path":"/checkout/preferences","query":{},"body":{"';
  Result := Result + 'external_reference":"$referencia","items":[{"id":"$referencia","title":"$descricao","quantity":1,"currency_id":"BRL","unit_price":"@amount"}],"notification_url"';
  Result := Result + ':"@webhook"},"input":{"properties":{"referencia":{"pattern":"^[a-zA-Z0-9_-]{1,40}$","type":"string","maxLength":255,"minLength":1},"valor_centavos":{"exclusiveM';
  Result := Result + 'inimum":0,"maximum":999999999999,"type":"integer"},"descricao":{"maxLength":80,"minLength":1,"type":"string"}},"required":["referencia","valor_centavos","descri';
  Result := Result + 'cao"],"type":"object"},"scope":"cobrar","adapter":"mercado_pago","sandbox":true,"demo":{"id":"@demoid","init_point":"#https://example.invalid/mercadopago/@demoi';
  Result := Result + 'd"}},"mercado_pago_preferencia":{"method":"GET","path":"/checkout/preferences/{id}","query":{},"body":null,"input":{"properties":{"id":{"pattern":"^[a-zA-Z0-9_-';
  Result := Result + ']{1,128}$","type":"string","maxLength":255,"minLength":1}},"required":["id"],"type":"object"},"scope":"ler","adapter":"mercado_pago","sandbox":true,"demo":{"id"';
  Result := Result + ':"@demoid","init_point":"#https://example.invalid/mercadopago/@demoid"}},"mercado_pago_pagamento":{"method":"GET","path":"/v1/payments/{id}","query":{},"body":n';
  Result := Result + 'ull,"input":{"properties":{"id":{"pattern":"^[a-zA-Z0-9_-]{1,128}$","type":"string","maxLength":255,"minLength":1}},"required":["id"],"type":"object"},"scope":"';
  Result := Result + 'ler","adapter":"mercado_pago","sandbox":true,"demo":{"id":"@demoid","status":"SIMULADO"}},"cora_boleto":{"method":"POST","path":"/v2/invoices","query":{},"body"';
  Result := Result + ':{"code":"$referencia","customer":{"name":"$pagador.nome","email":"$pagador.email","document":{"identity":"$pagador.documento","type":"@doc_type"},"address":{"s';
  Result := Result + 'treet":"$pagador.endereco.rua","number":"$pagador.endereco.numero","district":"$pagador.endereco.bairro","city":"$pagador.endereco.cidade","state":"$pagador.end';
  Result := Result + 'ereco.uf","zip_code":"$pagador.endereco.cep"}},"services":[{"name":"$descricao","description":"$descricao","amount":"$valor_centavos"}],"payment_terms":{"due_da';
  Result := Result + 'te":"$vencimento"}},"input":{"properties":{"referencia":{"pattern":"^[a-zA-Z0-9_-]{1,40}$","type":"string","maxLength":255,"minLength":1},"valor_centavos":{"exc';
  Result := Result + 'lusiveMinimum":0,"maximum":999999999999,"type":"integer"},"vencimento":{"pattern":"^\\d{4}-\\d{2}-\\d{2}$","type":"string","maxLength":255,"minLength":1},"pagad';
  Result := Result + 'or":{"properties":{"nome":{"type":"string","maxLength":255,"minLength":1},"documento":{"pattern":"^([0-9]{11}|[A-Z0-9]{12}[0-9]{2})$","type":"string","maxLength';
  Result := Result + '":255,"minLength":1},"email":{"pattern":"^[^@\\s]+@[^@\\s]+\\.[^@\\s]+$","type":"string","maxLength":255,"minLength":1},"endereco":{"properties":{"rua":{"type":';
  Result := Result + '"string","maxLength":255,"minLength":1},"numero":{"type":"string","maxLength":255,"minLength":1},"bairro":{"type":"string","maxLength":255,"minLength":1},"cidad';
  Result := Result + 'e":{"type":"string","maxLength":255,"minLength":1},"uf":{"pattern":"^[A-Z]{2}$","type":"string","maxLength":255,"minLength":1},"cep":{"pattern":"^\\d{8}$","type';
  Result := Result + '":"string","maxLength":255,"minLength":1}},"required":["rua","numero","bairro","cidade","uf","cep"],"type":"object"}},"required":["nome","documento","email","en';
  Result := Result + 'dereco"],"type":"object"},"descricao":{"maxLength":80,"minLength":1,"type":"string"}},"required":["referencia","valor_centavos","vencimento","pagador","descrica';
  Result := Result + 'o"],"type":"object"},"scope":"cobrar","adapter":"cora","sandbox":true,"demo":{"id":"@demoid","status":"OPEN"}},"cora_consultar":{"method":"GET","path":"/v2/invo';
  Result := Result + 'ices/{id}","query":{},"body":null,"input":{"properties":{"id":{"pattern":"^[a-zA-Z0-9_-]{1,128}$","type":"string","maxLength":255,"minLength":1}},"required":["i';
  Result := Result + 'd"],"type":"object"},"scope":"ler","adapter":"cora","sandbox":true,"demo":{"id":"@demoid","status":"OPEN"}},"inter_boleto":{"method":"POST","path":"/cobrancas",';
  Result := Result + '"query":{},"body":{"seuNumero":"$referencia","valorNominal":"@amount","dataVencimento":"$vencimento","numDiasAgenda":0,"formasRecebimento":["BOLETO","PIX"],"pag';
  Result := Result + 'ador":{"cpfCnpj":"$pagador.documento","tipoPessoa":"@person_type","nome":"$pagador.nome","endereco":"$pagador.endereco.rua","numero":"$pagador.endereco.numero",';
  Result := Result + '"bairro":"$pagador.endereco.bairro","cidade":"$pagador.endereco.cidade","uf":"$pagador.endereco.uf","cep":"$pagador.endereco.cep","email":"$pagador.email"}},"in';
  Result := Result + 'put":{"properties":{"referencia":{"pattern":"^[a-zA-Z0-9_-]{1,40}$","type":"string","maxLength":255,"minLength":1},"valor_centavos":{"exclusiveMinimum":0,"maxim';
  Result := Result + 'um":999999999999,"type":"integer"},"vencimento":{"pattern":"^\\d{4}-\\d{2}-\\d{2}$","type":"string","maxLength":255,"minLength":1},"pagador":{"properties":{"nom';
  Result := Result + 'e":{"type":"string","maxLength":255,"minLength":1},"documento":{"pattern":"^([0-9]{11}|[A-Z0-9]{12}[0-9]{2})$","type":"string","maxLength":255,"minLength":1},"e';
  Result := Result + 'mail":{"pattern":"^[^@\\s]+@[^@\\s]+\\.[^@\\s]+$","type":"string","maxLength":255,"minLength":1},"endereco":{"properties":{"rua":{"type":"string","maxLength":25';
  Result := Result + '5,"minLength":1},"numero":{"type":"string","maxLength":255,"minLength":1},"bairro":{"type":"string","maxLength":255,"minLength":1},"cidade":{"type":"string","ma';
  Result := Result + 'xLength":255,"minLength":1},"uf":{"pattern":"^[A-Z]{2}$","type":"string","maxLength":255,"minLength":1},"cep":{"pattern":"^\\d{8}$","type":"string","maxLength":';
  Result := Result + '255,"minLength":1}},"required":["rua","numero","bairro","cidade","uf","cep"],"type":"object"}},"required":["nome","documento","email","endereco"],"type":"object';
  Result := Result + '"}},"required":["referencia","valor_centavos","vencimento","pagador"],"type":"object"},"scope":"cobrar","adapter":"inter_cobranca","sandbox":true,"demo":{"codig';
  Result := Result + 'oSolicitacao":"@demoid"}},"inter_consultar":{"method":"GET","path":"/cobrancas/{id}","query":{},"body":null,"input":{"properties":{"id":{"pattern":"^[a-zA-Z0-9_';
  Result := Result + '-]{1,128}$","type":"string","maxLength":255,"minLength":1}},"required":["id"],"type":"object"},"scope":"ler","adapter":"inter_cobranca","sandbox":true,"demo":{"';
  Result := Result + 'codigoSolicitacao":"@demoid"}}}';
end;
// </generated:Catalog>

constructor EArgwsBanking.CreateError(const ACode: string; AStatus: Integer);
begin inherited Create(ACode); FStatus:=AStatus; end;

procedure Check(OK: Boolean; const Msg: string='PARAMETRO_INVALIDO'; Status: Integer=422);
begin if not OK then raise EArgwsBanking.CreateError(Msg,Status); end;

function OneOf(const S: string; const Choices: array of string): Boolean;
var I: Integer;
begin
  Result:=False;
  for I:=0 to High(Choices) do if S=Choices[I] then begin Result:=True; Exit; end;
end;

function Fits(const S,Chars:string; Min,Max:Integer):Boolean;
var I:Integer;
begin
  Result:=(Length(S)>=Min) and (Length(S)<=Max);
  if Result then for I:=1 to Length(S) do if Pos(S[I],Chars)=0 then begin Result:=False; Exit; end;
end;

const Digits='0123456789'; Upper='ABCDEFGHIJKLMNOPQRSTUVWXYZ';
  Alpha=Digits+Upper+'abcdefghijklmnopqrstuvwxyz'; SafeID=Alpha+'_-';

function DateValue(const S:string):TDateTime;
begin
  Check((Length(S)=10) or (Length(S)=20),'DATA_INVALIDA');
  Check((S[5]='-') and (S[8]='-') and Fits(Copy(S,1,4)+Copy(S,6,2)+Copy(S,9,2),Digits,8,8),'DATA_INVALIDA');
  Result:=EncodeDate(StrToInt(Copy(S,1,4)),StrToInt(Copy(S,6,2)),StrToInt(Copy(S,9,2)));
  if Length(S)=20 then begin
    Check((S[11]='T') and (S[14]=':') and (S[17]=':') and (S[20]='Z') and
      Fits(Copy(S,12,2)+Copy(S,15,2)+Copy(S,18,2),Digits,6,6),'DATA_INVALIDA');
    Result:=Result+EncodeTime(StrToInt(Copy(S,12,2)),StrToInt(Copy(S,15,2)),StrToInt(Copy(S,18,2)),0);
  end;
end;

function PatternOK(const S,P:string):Boolean;
var I:Integer; T:string;
begin
  Result:=False;
  if P='' then Result:=True
  else if P='^[a-zA-Z0-9_-]{1,128}$' then Result:=Fits(S,SafeID,1,128)
  else if P='^[a-zA-Z0-9_-]{1,40}$' then Result:=Fits(S,SafeID,1,40)
  else if P='^[a-zA-Z0-9]{26,35}$' then Result:=Fits(S,Alpha,26,35)
  else if P='^[0-9A-Za-z]{1,35}$' then Result:=Fits(S,Alpha,1,35)
  else if P='^E[0-9A-Za-z]{31}$' then Result:=Fits(S,Alpha,32,32) and (S[1]='E')
  else if P='^[A-Z]{2}$' then Result:=Fits(S,Upper,2,2)
  else if P='^[0-9a-f]{64}$' then Result:=Fits(S,Digits+'abcdef',64,64)
  else if P='^\d{14}$' then Result:=Fits(S,Digits,14,14)
  else if P='^\d{11}$' then Result:=Fits(S,Digits,11,11)
  else if P='^\d{8}$' then Result:=Fits(S,Digits,8,8)
  else if P='^\d{1,25}$' then Result:=Fits(S,Digits,1,25)
  else if P='^\d{1,10}$' then Result:=Fits(S,Digits,1,10)
  else if P='^([0-9]{11}|[A-Z0-9]{12}[0-9]{2})$' then
    Result:=Fits(S,Digits,11,11) or (Fits(S,Digits+Upper,14,14) and Fits(Copy(S,13,2),Digits,2,2))
  else if P='^(?:[0-9]{44}|[0-9]{47,48})$' then Result:=Fits(S,Digits,44,44) or Fits(S,Digits,47,48)
  else if P='^\d{4}-\d{2}-\d{2}$' then Result:=(Length(S)=10) and (DateValue(S)>=0)
  else if P='^\d{4}-\d\d-\d\dT\d\d:\d\d:\d\dZ$' then Result:=(Length(S)=20) and (DateValue(S)>=0)
  else if P='^[^@\s]+@[^@\s]+\.[^@\s]+$' then begin
    I:=Pos('@',S); T:=Copy(S,I+1,MaxInt);
    Result:=(I>1) and (Pos('@',T)=0) and (Pos(' ',S)=0) and (Pos('.',T)>1) and (Pos('.',T)<Length(T));
  end;
end;

procedure Validate(S,V:TBankNode);
var I:Integer; T,K:string; P,N,R:TBankNode; A:Int64;
begin
  Check((S<>nil) and (V<>nil),'CAMPO_INVALIDO');
  T:=S.Get('type');
  if T='object' then begin
    Check(V.Kind=bkObject);
    P:=S.Find('properties'); R:=S.Find('required');
    for I:=0 to V.Count-1 do Validate(P.Find(V.Key(I)),V.Item(I));
    for I:=0 to P.Count-1 do begin
      K:=P.Key(I);
      if V.Find(K)=nil then begin
        Check((R=nil) or not R.Contains(K),'CAMPO_OBRIGATORIO');
        N:=P.Item(I).Find('default');
        if (N<>nil) and (N.Kind<>bkNull) then V.Put(K,N.Dup);
      end;
    end;
  end
  else if T='array' then begin
    Check((V.Kind=bkArray) and (V.Count>=S.Number('minItems')) and (V.Count<=S.Number('maxItems')));
    for I:=0 to V.Count-1 do Validate(S.Find('items'),V.Item(I));
  end
  else if T='string' then begin
    K:=V.Text;
    Check((V.Kind=bkString) and (Trim(K)=K) and (Length(K)>=S.Number('minLength',1)) and
      (Length(K)<=S.Number('maxLength',255)) and PatternOK(K,S.Get('pattern')),'TEXTO_INVALIDO');
    for I:=1 to Length(K) do Check(Ord(K[I])>=32);
    N:=S.Find('enum'); if N<>nil then Check(N.Contains(K));
  end
  else if T='integer' then begin
    Check((V.Kind=bkNumber) and TryStrToInt64(V.Text,A));
    Check((A>=S.Number('minimum',S.Number('exclusiveMinimum',-1)+1)) and (A<=S.Number('maximum',High(Int64))));
  end else Check((T='boolean') and (V.Kind=bkBool));
end;

function Expand(V,D,X:TBankNode):TBankNode;
var I:Integer; S:string;
begin
  Result:=nil; if (V=nil) or (V.Kind=bkNull) then Exit;
  if V.Kind in [bkObject,bkArray] then begin
    Result:=TBankNode.Create(V.Kind);
    try
      for I:=0 to V.Count-1 do Result.Put(V.Key(I),Expand(V.Item(I),D,X));
    except Result.Free; raise; end;
    Exit;
  end;
  if (V.Kind=bkString) and (V.Text<>'') then begin
    S:=Copy(V.Text,2,MaxInt);
    case V.Text[1] of
      '$': V:=D.Path(S);
      '@': V:=X.Path(S);
      '#': begin
        Result:=TBankNode.Create(bkString,StringReplace(S,'@demoid',X.Get('demoid'),[rfReplaceAll])); Exit;
      end;
    end;
  end;
  if V<>nil then Result:=V.Dup;
end;

procedure Context(const Op,AKey,Mode:string; Spec,D,C,X:TBankNode);
const Week:array[1..7] of string=('MONDAY','TUESDAY','WEDNESDAY','THURSDAY','FRIDAY','SATURDAY','SUNDAY');
var N:Int64; I:Integer; A,M,R:TBankNode; S,Doc,Id:string; DT:TDateTime;
begin
  if D.Find('confirmar')<>nil then Check(D.Flag('confirmar'),'CONFIRMACAO_NECESSARIA');
  if (D.Find('inicio')<>nil) and (D.Find('fim')<>nil) then Check(D.Get('inicio')<=D.Get('fim'));
  if (Op='iniciar_pagamento') and (Mode='sandbox') then Check(D.Number('banco_id')=600);
  if OneOf(Op,['cobrar_pix','cobrar_pix_vencimento','enviar_pix','configurar_webhook_pix','webhook_pix']) then
    Check(C.Get('pix_key')<>'','CHAVE_PIX_AUSENTE');
  if Op='configurar_webhook_pix' then Check(C.Get('webhook')<>'','WEBHOOK_AUSENTE');
  N:=D.Number('valor_centavos');
  if Op='emitir_boleto' then Check(N>=20);
  S:=IntToStr(N div 100)+'.'+Format('%.2d',[Integer(N mod 100)]);
  X.Num('amount',S); X.Str('brl',S); X.Bool('sandbox',Mode='sandbox');
  if D.Find('finalidade')<>nil then X.Bool(D.Get('finalidade'),True);
  X.Str('instruction','Referente a '+D.Get('referencia'));
  X.Str('accttype',D.Get('tipo','BANK')); X.Str('pixkey',C.Get('pix_key'));
  if C.Get('redirect')<>'' then X.Str('redirect',C.Get('redirect'));
  if C.Find('callbacks')<>nil then X.Put('callbacks',C.Find('callbacks').Dup);
  if C.Get('webhook')<>'' then begin
    X.Str('webhook',C.Get('webhook'));
    A:=TBankNode.Create(bkArray); X.Put('hooks',A); A.Str('',C.Get('webhook'));
  end;
  X.Str('street',D.Get('pagador.endereco.rua')+', '+D.Get('pagador.endereco.numero'));
  if Length(D.Get('pagador.documento'))=11 then begin
    X.Str('doc_type','CPF'); X.Str('person_type','FISICA');
  end else begin
    X.Str('doc_type','CNPJ'); X.Str('person_type','JURIDICA');
  end;
  Doc:=D.Get('devedor.documento');
  if Doc<>'' then begin
    R:=TBankNode.Create(bkObject); X.Put('debtor',R); R.Str('nome',D.Get('devedor.nome'));
    if Length(Doc)=11 then R.Str('cpf',Doc) else R.Str('cnpj',Doc);
  end;
  if Op='agendar_pix' then begin
    DT:=DateValue(D.Get('inicio'));
    if D.Get('frequencia')='WEEKLY' then X.Str('weekday',Week[DayOfTheWeek(DT)]);
    if D.Get('frequencia')='MONTHLY' then X.Num('monthday',IntToStr(DayOf(DT)));
  end;
  if Spec.Get('path')='/checkouts' then begin
    A:=TBankNode.Create(bkArray);
    try
      if D.Find('meios')=nil then A.Str('',Spec.Get('payment_method'))
      else for I:=0 to D.Find('meios').Count-1 do begin
        S:=D.Find('meios').Item(I).Text; Check(not A.Contains(S),'MEIOS_INVALIDOS'); A.Str('',S);
      end;
      Check(not A.Contains('DEBIT_CARD') or C.Flag('debit_enabled'),'DEBITO_NAO_HABILITADO',403);
      M:=TBankNode.Create(bkArray); X.Put('methods',M);
      for I:=0 to A.Count-1 do begin
        R:=TBankNode.Create(bkObject); M.Put('',R); R.Str('type',A.Item(I).Text);
      end;
      if A.Contains('CREDIT_CARD') then X.Put('installments',ParseBankJSON(
        '[{"type":"CREDIT_CARD","config_options":[{"option":"INSTALLMENTS_LIMIT","value":'+
        JsonQuote(D.Get('parcelas','1'))+'}]}]'))
      else Check(D.Number('parcelas',1)=1);
    finally A.Free; end;
  end;
  Id:=D.Get('id',D.Get('txid',D.Get('envio_id')));
  if Id='' then begin S:=AKey; if S='' then S:=Op; Id:='demo-'+Copy(BankHash(S),1,12); end;
  X.Str('demoid',Id);
end;

function QueryString(A:TBankNode):string;
var I:Integer;
begin
  Result:='';
  for I:=0 to A.Count-1 do begin
    if I=0 then Result:='?' else Result:=Result+'&';
    Result:=Result+BankEscape(A.Key(I))+'='+BankEscape(A.Item(I).Text);
  end;
end;

function Cursor(const URL:string):string;
var S:string; U:UTF8String; I,N:Integer;
begin
  Result:=''; S:=StringReplace(URL,'?','&',[]);
  I:=Pos('&after=',S); if I=0 then Exit;
  Delete(S,1,I+6); I:=1; N:=0; SetLength(U,Length(S));
  while (I<=Length(S)) and (S[I]<>'&') do begin
    Inc(N);
    if S[I]='%' then begin
      U[N]:=AnsiChar(StrToInt('$'+Copy(S,I+1,2))); Inc(I,2);
    end else if S[I]='+' then U[N]:=' ' else U[N]:=AnsiChar(S[I]);
    Inc(I);
  end;
  SetLength(U,N);
  {$IFDEF UNICODE}
  Result:=UTF8ToString(U);
  {$ELSE}
  Result:=string(UTF8Decode(U));
  {$ENDIF}
end;

function Summary(const Op:string; Data:TBankNode):TBankNode;
var I:Integer; V,A,B,L:TBankNode; S:string;
begin
  Result:=TBankNode.Create(bkObject);
  try
    if Op='consultar_codigo' then Result.Str('comprovacao',BankHash(Data.JSON));
    S:=Data.Get('invoiceUrl',Data.Get('init_point',Data.Get('paymentUrl')));
    if S<>'' then Result.Str('url_pagamento',S);
    if Data.Get('identificationField')<>'' then Result.Str('linha_digitavel',Data.Get('identificationField'));
    if Data.Get('bankSlipUrl')<>'' then Result.Str('pdf',Data.Get('bankSlipUrl'));
    if Data.Get('consentUrl')<>'' then Result.Str('url_consentimento',Data.Get('consentUrl'));
    if Op='asaas_qr_pix' then S:=Data.Get('payload') else S:=Data.Get('pixCopiaECola',Data.Get('qrcode')); if S<>'' then Result.Str('copia_cola',S);
    A:=Data.Find('links');
    if (A<>nil) and OneOf(Op,['checkout','link_boleto','cobrar_credito','cobrar_debito','consultar_checkout']) then
      for I:=0 to A.Count-1 do if A.Item(I).Get('rel')='PAY' then
        begin Result.Str('url_pagamento',A.Item(I).Get('href')); Break; end;
    A:=Data.Find('charges'); V:=Data;
    if (A<>nil) and (A.Count>0) then V:=A.Item(0);
    B:=V.Path('payment_method.boleto');
    if B<>nil then begin
      Result.Str('linha_digitavel',B.Get('formatted_barcode')); Result.Str('codigo_barras',B.Get('barcode'));
      L:=V.Find('links');
      if L<>nil then for I:=0 to L.Count-1 do
        if (L.Item(I).Get('media')='application/pdf') or EndsText('.pdf',L.Item(I).Get('href')) then
          begin Result.Str('pdf',L.Item(I).Get('href')); Break; end;
    end;
    S:=Cursor(Data.Get('next')); if S<>'' then Result.Str('cursor',S);
  except Result.Free; raise; end;
end;
{$IFDEF MSWINDOWS}
function Secret(C: TBankNode; const Field: string): string;
begin
  Result := SysUtils.GetEnvironmentVariable(C.Get(Field));
  Check((Result<>'') and (Pos(#10,Result)=0) and (Pos(#13,Result)=0),'CREDENCIAL_AUSENTE');
end;

function HTTP(const Verb, URL, Cert, Header, Token, Payload, Key: string;
  IsForm: Boolean; Timeout: Integer; const ExtraHeader: string=''; const ExtraValue: string='';
  const KeyName: string='x-idempotency-key'): TBankNode;
var Req: OleVariant; Response: string; Status: Integer; HR: HRESULT;
begin
  Check(StartsText('https://',URL) and (Timeout>0),'TRANSPORTE_INVALIDO');
  Check((Pos(#13,Token)=0) and (Pos(#10,Token)=0),'TOKEN_INVALIDO');
  HR := CoInitializeEx(nil,COINIT_APARTMENTTHREADED);
  Check((HR=S_OK) or (HR=S_FALSE) or (HR=HRESULT(-2147417850)),'COM_INDISPONIVEL');
  try
    try
      Req := CreateOleObject('WinHttp.WinHttpRequest.5.1');
      Req.SetTimeouts(6000,6000,Timeout,Timeout);
      Req.Open(Verb,URL,False);
      Req.Option[6] := False; // Sem redirecionamento
      Req.Option[4] := 0;     // Exigir certificado de servidor valido
      Req.Option[9] := 2048;  // TLS 1.2
      if Cert<>'' then Req.SetClientCertificate(Cert);
      if Header<>'' then Req.SetRequestHeader(Header,Token);
      if ExtraHeader<>'' then begin
        Check((Pos(#13,ExtraValue)=0) and (Pos(#10,ExtraValue)=0),'HEADER_INVALIDO');
        Req.SetRequestHeader(ExtraHeader,ExtraValue);
      end;
      if Key<>'' then Req.SetRequestHeader(KeyName,Key);
      if Payload<>'' then
      begin
        if IsForm then Req.SetRequestHeader('Content-Type','application/x-www-form-urlencoded')
        else Req.SetRequestHeader('Content-Type','application/json; charset=utf-8');
        Req.Send(Payload);
      end
      else Req.Send;
      Status := Req.Status;
      Check((Status>=200) and (Status<300),'PROVEDOR_RECUSOU_OU_INDETERMINADO',Status);
      Response := Req.ResponseText;
      if Response='' then Response := '{}';
      Check(Length(Response)<=16777216,'RESPOSTA_MUITO_GRANDE');
      Result := ParseBankJSON(Response);
    except
      on E: EArgwsBanking do raise;
      on E: Exception do raise EArgwsBanking.CreateError('RESPOSTA_INDETERMINADA',502);
    end;
  finally
    Req := Unassigned;
    if (HR=S_OK) or (HR=S_FALSE) then CoUninitialize;
  end;
end;

function TArgwsBanking.SendDirect(const Provider, Verb, Path, Query, Payload, AKey: string;
  C: TBankNode): TBankNode;
var Test: Boolean; Base,Auth,Cert,Body,Token,Scope,ClientId,ClientSecret: string;
    Bank,Style,H,V,QS,KeyName:string; R,Args: TBankNode;
begin
  Test := FConfig.Get('mode')='sandbox';
  if Provider='asaas' then begin
    if Test then Base:='https://api-sandbox.asaas.com/v3' else Base:='https://api.asaas.com/v3';
    Result:=HTTP(Verb,Base+Path+Query,'','access_token',Secret(C,'token_env'),Payload,'',False,FTimeout,'User-Agent','ARGWS-Banking');
    Exit;
  end;
  if Provider='mercado_pago' then begin
    Token:=Secret(C,'token_env');
    Check(not Test or (Copy(Token,1,5)='TEST-'),'TOKEN_DE_TESTE_OBRIGATORIO');
    Result:=HTTP(Verb,'https://api.mercadopago.com'+Path+Query,'','Authorization','Bearer '+Token,Payload,'',False,FTimeout);
    Exit;
  end;
  if Provider='pagbank' then
  begin
    if Test then Base := 'https://sandbox.api.pagseguro.com' else Base := 'https://api.pagseguro.com';
    Result := HTTP(Verb,Base+Path+Query,'','Authorization','Bearer '+Secret(C,'token_env'),Payload,AKey,False,FTimeout); Exit;
  end;
  ClientId := Secret(C,'client_env');
  Style:=C.Get('auth_style','basic');
  if Provider='pluggy' then Style:='basic';
  if Style<>'client' then ClientSecret:=Secret(C,'secret_env');
  Bank:=Provider;
  if Provider='pix' then Bank:=C.Get('provider');
  if Provider='pluggy' then
  begin
    Base := 'https://api.pluggy.ai';
    Args := TBankNode.Create(bkObject);
    try
      Args.Str('clientId',ClientId); Args.Str('clientSecret',ClientSecret);
      R := HTTP('POST',Base+'/auth','','','',Args.JSON,'',False,FTimeout);
    finally Args.Free; end;
    try Token := R.Get('apiKey'); finally R.Free; end;
    Check(Token<>'','TOKEN_INVALIDO');
    if Verb='AUTH' then begin Result:=nil; Exit; end;
    Result := HTTP(Verb,Base+Path+Query,'','X-API-KEY',Token,Payload,'',False,FTimeout); Exit;
  end;
  Cert := C.Get('windows_cert');
  Check((StartsText('CURRENT_USER\MY\',Cert) or StartsText('LOCAL_MACHINE\MY\',Cert)) and (Cert[Length(Cert)]<>'\'),'CERTIFICADO_AUSENTE');
  if Provider='efi_contas' then
  begin
    Check(not Test,'SEM_SANDBOX');
    Base := 'https://pagarcontas.api.efipay.com.br';
    Auth := Base+'/v1/oauth/token';
  end
  else if OneOf(Provider,['pix','cora','inter_cobranca']) and (Bank<>'efi') then
  begin
    Base:=C.Get('base');
    if Copy(Base,Length(Base),1)='/' then Delete(Base,Length(Base),1);
    Auth := C.Get('oauth');
    Check(StartsText('https://',Base) and StartsText('https://',Auth),'URL_INVALIDA');
  end
  else
  begin
    Check(C.Get('provider','efi')='efi','PROVEDOR_INVALIDO');
    if Test then Base := 'https://pix-h.api.efipay.com.br' else Base := 'https://pix.api.efipay.com.br';
    Auth := Base+'/oauth/token';
    if Provider='pix' then Base := Base+'/v2';
  end;
  Scope := C.Get('scope');
  if C.Flag('form') then
  begin
    Body := 'grant_type=client_credentials';
    if OneOf(Style,['client','body']) then Body:=Body+'&client_id='+BankEscape(ClientId);
    if Style='body' then Body:=Body+'&client_secret='+BankEscape(ClientSecret);
    if Scope<>'' then Body:= Body+'&scope='+BankEscape(Scope);
  end
  else
  begin
    Args := TBankNode.Create(bkObject);
    try
      Args.Str('grant_type','client_credentials');
      if OneOf(Style,['client','body']) then Args.Str('client_id',ClientId);
      if Style='body' then Args.Str('client_secret',ClientSecret);
      if Scope<>'' then Args.Str('scope',Scope);
      Body := Args.JSON;
    finally Args.Free; end;
  end;
  H:=''; V:='';
  if Style='basic' then begin H:='Authorization'; V:='Basic '+BankBase64(ClientId+':'+ClientSecret); end;
  R := HTTP('POST',Auth,Cert,H,V,Body,'',C.Flag('form'),FTimeout);
  try Token := R.Get('access_token'); finally R.Free; end;
  Check(Token<>'','TOKEN_INVALIDO');
  if Verb='AUTH' then begin Result:=nil; Exit; end;
  H:=''; V:=''; QS:=Query; KeyName:='';
  if Bank='bb' then begin
    if QS='' then QS:='?' else QS:=QS+'&';
    QS:=QS+'gw-dev-app-key='+BankEscape(Secret(C,'app_key_env'));
  end;
  if Bank='sicoob' then begin H:='client_id'; V:=ClientId; end;
  if OneOf(Bank,['inter','inter_cobranca']) and (C.Get('account')<>'') then begin
    H:='x-conta-corrente'; V:=C.Get('account');
  end;
  if Bank='cora' then KeyName:=AKey;
  Result := HTTP(Verb,Base+Path+QS,Cert,'Authorization','Bearer '+Token,Payload,KeyName,False,FTimeout,H,V,'Idempotency-Key');
end;

procedure Reserve(const FileName:string);
var H:THandle;
begin
  H:=CreateFile(PChar(FileName),GENERIC_WRITE,0,nil,CREATE_NEW,FILE_ATTRIBUTE_NORMAL,0);
  Check(H<>INVALID_HANDLE_VALUE,'RECONCILIAR_ANTES_DE_REPETIR',409);
  try Check(FlushFileBuffers(H),'RESERVA_INVALIDA',500); finally CloseHandle(H); end;
end;
{$ELSE}
function TArgwsBanking.SendDirect(const Provider, Verb, Path, Query, Payload, AKey:string;
  C:TBankNode):TBankNode;
begin Result:=nil; raise EArgwsBanking.CreateError('WINDOWS_OBRIGATORIO',501); end;
procedure Reserve(const FileName:string);
begin raise EArgwsBanking.CreateError('WINDOWS_OBRIGATORIO',501); end;
{$ENDIF}

constructor TArgwsBanking.Create(AOwner:TComponent);
begin
  inherited Create(AOwner);
  FTimeout:=30000;
  FCatalog:=ParseBankJSON(CatalogJSON);
  FCache:=TStringList.Create;
  FConfig:=ParseBankJSON('{"mode":"demo","profile":"demo","max_debit_cents":99999999,'+
    '"scopes":["ler","conectar","gerir","debitar","cobrar","iniciar"],"providers":{"pluggy":{},'+
    '"asaas":{},"cora":{},"inter_cobranca":{},"mercado_pago":{},"pix":{"provider":"efi","pix_key":"demo@example.invalid","webhook":"https://example.invalid/pix"},'+
    '"efi_contas":{},"pagbank":{"debit_enabled":true}}}');
end;

destructor TArgwsBanking.Destroy;
begin FCache.Free; FConfig.Free; FCatalog.Free; inherited; end;

procedure ApplyBank(Catalog,Providers:TBankNode; const Kind,Mode:string);
var C,Rule,Defaults:TBankNode; Bank:string;
  procedure Apply(N:TBankNode; const Field:string);
  var T:TBankNode;
  begin
    if (N=nil) or (N.Find(Field)=nil) then Exit;
    T:=C.Find(Field);
    if T=nil then C.Put(Field,N.Find(Field).Dup)
    else begin T.Kind:=N.Find(Field).Kind; T.Text:=N.Get(Field); end;
  end;
begin
  C:=Providers.Find(Kind);
  if C=nil then Exit;
  Bank:=Kind;
  if Kind='pix' then begin
    Bank:=C.Get('provider');
    Check(not OneOf(Bank,['inter_cobranca','cora']),'PROVEDOR_INVALIDO');
  end;
  Rule:=Catalog.Path('capacidades.providers').Find(Bank);
  Check((Rule<>nil) and (C.Kind=bkObject),'PROVEDOR_INVALIDO');
  Apply(Rule,'form'); Apply(Rule,'auth_style');
  Defaults:=Rule.Find(Mode);
  Apply(Defaults,'base'); Apply(Defaults,'oauth');
  if not OneOf(Bank,['efi','custom']) then begin
    Check((C.Get('base')<>'') and (C.Get('oauth')<>''),'ENDPOINT_DO_CONVENIO_AUSENTE');
    Check(OneOf(C.Get('auth_style'),['basic','client','body']),'OAUTH_INVALIDO');
  end;
end;

procedure TArgwsBanking.Configure(const ConfigJSON:string);
const Fields:array[0..3] of string=('redirect','webhook','callbacks.success','callbacks.error');
var C,P:TBankNode; I,J:Integer; S:string;
begin
  C:=ParseBankJSON(ConfigJSON);
  try
    Check(OneOf(C.Get('mode'),['sandbox','live']),'AMBIENTE_INVALIDO');
    Check((C.Get('mode')<>'live') or (C.Get('live_confirm')='AUTORIZAR_PRODUCAO'),'PRODUCAO_BLOQUEADA');
    Check(Fits(C.Get('profile'),SafeID,1,64),'PERFIL_INVALIDO');
    Check(DirectoryExists(C.Get('directory')),'DIRETORIO_INVALIDO');
    P:=C.Find('providers');
    Check((P<>nil) and (P.Kind=bkObject) and (C.Find('scopes')<>nil) and (C.Find('scopes').Kind=bkArray));
    for I:=0 to P.Count-1 do for J:=0 to 3 do begin
      S:=P.Item(I).Get(Fields[J]); Check((S='') or StartsText('https://',S),'URL_INVALIDA');
    end;
    ApplyBank(FCatalog,P,'pix',C.Get('mode'));
    ApplyBank(FCatalog,P,'cora',C.Get('mode'));
    ApplyBank(FCatalog,P,'inter_cobranca',C.Get('mode'));
    FCache.Clear; FConfig.Free; FConfig:=C; C:=nil;
  finally C.Free; end;
end;

function TArgwsBanking.Allowed(const Op:string):Boolean;
var S,C:TBankNode; K,Scope:string;
begin
  S:=FCatalog.Find(Op); Result:=False; if S=nil then Exit;
  K:=S.Get('adapter'); Scope:=S.Get('scope');
  if K='local' then begin Result:=True; Exit; end;
  C:=FConfig.Path('providers.'+IfThen(K='efi_pix','pix',K));
  Result:=(C<>nil) and (C.Kind=bkObject) and FConfig.Find('scopes').Contains(Scope)
    and ((Scope<>'debitar') or (FConfig.Number('max_debit_cents')>0))
    and ((FConfig.Get('mode')<>'sandbox') or S.Flag('sandbox'))
    and ((Op<>'cobrar_debito') or C.Flag('debit_enabled'))
    and ((K<>'efi_pix') or (C.Get('provider','efi')='efi'));
end;

function TArgwsBanking.GetMode:string;
begin Result:=FConfig.Get('mode'); end;

function TArgwsBanking.GetProvider:string;
begin Result:=FConfig.Get('providers.pix.provider'); end;

function TArgwsBanking.SupportsOperation(const Operation:string):Boolean;
begin Result:=Allowed(Operation); end;

function TArgwsBanking.Execute(const Operation,DataJSON,Key:string):string;
begin Result:=CallAPI(Operation,DataJSON,Key); end;

function TArgwsBanking.CallAPI(const Op,DataJSON,AKey:string):string;
begin
  try
    if Assigned(FBeforeExecute) then FBeforeExecute(Self,Op);
    Result:=Perform(Op,DataJSON,AKey);
  except
    on E:Exception do begin
      if Assigned(FOnError) then begin
        if E is EArgwsBanking then FOnError(Self,Op,E.Message,EArgwsBanking(E).Status)
        else FOnError(Self,Op,E.Message,0);
      end;
      raise;
    end;
  end;
  if Assigned(FAfterExecute) then FAfterExecute(Self,Op);
end;

function TArgwsBanking.Perform(const Op,DataJSON,AKey:string):string;
var S,D,C,X,Q,Resp,Data,A,Prev,Payload:TBankNode;
  K,EnvMode,Profile,Path,Body,KeyHash,Signature,Saved,QS:string;
  I:Integer; Mutation,Found:Boolean;
begin
  Check(Allowed(Op),'OPERACAO_NAO_HABILITADA',403);
  S:=FCatalog.Find(Op); K:=S.Get('adapter'); EnvMode:=FConfig.Get('mode'); Profile:=FConfig.Get('profile');
  Mutation:=S.Get('scope')<>'ler';
  D:=ParseBankJSON(DataJSON);
  X:=TBankNode.Create(bkObject); Resp:=TBankNode.Create(bkObject); Payload:=nil; Q:=nil;
  try
    Validate(S.Find('input'),D);
    Resp.Str('perfil',Profile); Resp.Str('ambiente',EnvMode); Resp.Str('operacao',Op);
    Resp.Str('adaptador',K); Resp.Bool('repetida',False);
    if K='local' then begin
      Data:=TBankNode.Create(bkObject); Resp.Put('dados',Data);
      A:=TBankNode.Create(bkArray); Data.Put('operacoes',A);
      Resp.Put('resumo',TBankNode.Create(bkObject));
      for I:=0 to FCatalog.Count-1 do if Allowed(FCatalog.Key(I)) then A.Str('',FCatalog.Key(I));
      Result:=Resp.JSON; Exit;
    end;
    C:=FConfig.Path('providers.'+IfThen(K='efi_pix','pix',K));
    if S.Get('scope')='debitar' then Check(D.Number('valor_centavos')<=FConfig.Number('max_debit_cents'),'LIMITE_DEBITO',403);
    Context(Op,AKey,EnvMode,S,D,C,X);
    Path:=S.Get('path');
    for I:=0 to D.Count-1 do Path:=StringReplace(Path,'{'+D.Key(I)+'}',BankEscape(D.Item(I).Text),[rfReplaceAll]);
    Path:=StringReplace(Path,'{pixkey}',BankEscape(C.Get('pix_key')),[rfReplaceAll]);
    Check(Pos('{',Path)=0,'ROTA_INVALIDA');
    Q:=Expand(S.Find('query'),D,X); QS:=QueryString(Q);
    Payload:=Expand(S.Find('body'),D,X); if Payload<>nil then Body:=Payload.JSON;
    if Mutation then begin
      Check(Fits(AKey,SafeID,16,64),'CHAVE_IDEMPOTENCIA_INVALIDA');
      KeyHash:=BankHash(EnvMode+':'+Profile+':'+AKey);
      Signature:=BankHash(Op+':'+D.JSON); Saved:=FCache.Values[KeyHash];
      if Saved<>'' then begin
        Check(Copy(Saved,1,64)=Signature,'CHAVE_REUTILIZADA',409);
        Prev:=ParseBankJSON(Copy(Saved,65,MaxInt));
        try Prev.Find('repetida').Text:='true'; Result:=Prev.JSON; finally Prev.Free; end;
        Exit;
      end;
      if EnvMode<>'demo' then Reserve(IncludeTrailingPathDelimiter(FConfig.Get('directory'))+KeyHash+'.argws');
    end;
    if (Op='iniciar_pagamento') and (EnvMode='live') then begin
      Prev:=SendDirect(K,'GET','/connectors','?sandbox=false&supportsPaymentInitiation=true','','',C);
      try
        Found:=False; A:=Prev.Find('results');
        if A<>nil then for I:=0 to A.Count-1 do
          if (A.Item(I).Number('id')=D.Number('banco_id')) and A.Item(I).Flag('supportsPaymentInitiation')
             and not A.Item(I).Flag('isSandbox') then Found:=True;
        Check(Found,'BANCO_NAO_HABILITADO',403);
      finally Prev.Free; end;
    end;
    if Op='pagar_boleto' then begin
      if EnvMode='demo' then Prev:=Expand(FCatalog.Path('consultar_codigo.demo'),D,X)
      else Prev:=SendDirect(K,'GET',Path,'','','',C);
      try
        Check((BankHash(Prev.JSON)=D.Get('comprovacao')) and (Prev.Number('valores.final')=D.Number('valor_centavos')),
              'REVISE_BOLETO_E_VALOR',409);
      finally Prev.Free; end;
    end;
    if EnvMode='demo' then Data:=Expand(S.Find('demo'),D,X)
    else Data:=SendDirect(K,S.Get('method'),Path,QS,Body,AKey,C);
    Resp.Put('dados',Data); Resp.Put('resumo',Summary(Op,Data));
    Result:=Resp.JSON;
    if Mutation then begin
      if FCache.Count>=256 then FCache.Clear;
      FCache.Values[KeyHash]:=Signature+Result;
    end;
  finally Q.Free; Payload.Free; X.Free; Resp.Free; D.Free; end;
end;

// <generated:Operations>
function TArgwsBanking.Capacidades: string;
begin
  Result := CallAPI('capacidades', '{}', '');
end;

function TArgwsBanking.Bancos(const ADados: string): string;
begin
  Result := CallAPI('bancos', ADados, '');
end;

function TArgwsBanking.Conectar(const ADados, AChave: string): string;
begin
  Result := CallAPI('conectar', ADados, AChave);
end;

function TArgwsBanking.Conexao(const ADados: string): string;
begin
  Result := CallAPI('conexao', ADados, '');
end;

function TArgwsBanking.Desconectar(const ADados, AChave: string): string;
begin
  Result := CallAPI('desconectar', ADados, AChave);
end;

function TArgwsBanking.Consentimentos(const ADados: string): string;
begin
  Result := CallAPI('consentimentos', ADados, '');
end;

function TArgwsBanking.Consentimento(const ADados: string): string;
begin
  Result := CallAPI('consentimento', ADados, '');
end;

function TArgwsBanking.Contas(const ADados: string): string;
begin
  Result := CallAPI('contas', ADados, '');
end;

function TArgwsBanking.Cartoes(const ADados: string): string;
begin
  Result := CallAPI('cartoes', ADados, '');
end;

function TArgwsBanking.Conta(const ADados: string): string;
begin
  Result := CallAPI('conta', ADados, '');
end;

function TArgwsBanking.Saldo(const ADados: string): string;
begin
  Result := CallAPI('saldo', ADados, '');
end;

function TArgwsBanking.Extrato(const ADados: string): string;
begin
  Result := CallAPI('extrato', ADados, '');
end;

function TArgwsBanking.Transacao(const ADados: string): string;
begin
  Result := CallAPI('transacao', ADados, '');
end;

function TArgwsBanking.Faturas(const ADados: string): string;
begin
  Result := CallAPI('faturas', ADados, '');
end;

function TArgwsBanking.Fatura(const ADados: string): string;
begin
  Result := CallAPI('fatura', ADados, '');
end;

function TArgwsBanking.Investimentos(const ADados: string): string;
begin
  Result := CallAPI('investimentos', ADados, '');
end;

function TArgwsBanking.MovimentosInvestimento(const ADados: string): string;
begin
  Result := CallAPI('movimentos_investimento', ADados, '');
end;

function TArgwsBanking.Emprestimos(const ADados: string): string;
begin
  Result := CallAPI('emprestimos', ADados, '');
end;

function TArgwsBanking.Identidade(const ADados: string): string;
begin
  Result := CallAPI('identidade', ADados, '');
end;

function TArgwsBanking.InstituicoesRecebedoras: string;
begin
  Result := CallAPI('instituicoes_recebedoras', '{}', '');
end;

function TArgwsBanking.Recebedores: string;
begin
  Result := CallAPI('recebedores', '{}', '');
end;

function TArgwsBanking.CriarRecebedor(const ADados, AChave: string): string;
begin
  Result := CallAPI('criar_recebedor', ADados, AChave);
end;

function TArgwsBanking.CobrarOpenFinance(const ADados, AChave: string): string;
begin
  Result := CallAPI('cobrar_open_finance', ADados, AChave);
end;

function TArgwsBanking.PagarQrOpenFinance(const ADados, AChave: string): string;
begin
  Result := CallAPI('pagar_qr_open_finance', ADados, AChave);
end;

function TArgwsBanking.IniciarPagamento(const ADados, AChave: string): string;
begin
  Result := CallAPI('iniciar_pagamento', ADados, AChave);
end;

function TArgwsBanking.Solicitacao(const ADados: string): string;
begin
  Result := CallAPI('solicitacao', ADados, '');
end;

function TArgwsBanking.Intencao(const ADados: string): string;
begin
  Result := CallAPI('intencao', ADados, '');
end;

function TArgwsBanking.AgendarPix(const ADados, AChave: string): string;
begin
  Result := CallAPI('agendar_pix', ADados, AChave);
end;

function TArgwsBanking.Agendamentos(const ADados: string): string;
begin
  Result := CallAPI('agendamentos', ADados, '');
end;

function TArgwsBanking.CancelarAgendamento(const ADados, AChave: string): string;
begin
  Result := CallAPI('cancelar_agendamento', ADados, AChave);
end;

function TArgwsBanking.AutorizarPixAutomatico(const ADados, AChave: string): string;
begin
  Result := CallAPI('autorizar_pix_automatico', ADados, AChave);
end;

function TArgwsBanking.CobrarPixAutomatico(const ADados, AChave: string): string;
begin
  Result := CallAPI('cobrar_pix_automatico', ADados, AChave);
end;

function TArgwsBanking.ParcelasPixAutomatico(const ADados: string): string;
begin
  Result := CallAPI('parcelas_pix_automatico', ADados, '');
end;

function TArgwsBanking.ParcelaPixAutomatico(const ADados: string): string;
begin
  Result := CallAPI('parcela_pix_automatico', ADados, '');
end;

function TArgwsBanking.CancelarPixAutomatico(const ADados, AChave: string): string;
begin
  Result := CallAPI('cancelar_pix_automatico', ADados, AChave);
end;

function TArgwsBanking.CancelarParcelaPix(const ADados, AChave: string): string;
begin
  Result := CallAPI('cancelar_parcela_pix', ADados, AChave);
end;

function TArgwsBanking.ConectarBoleto(const ADados, AChave: string): string;
begin
  Result := CallAPI('conectar_boleto', ADados, AChave);
end;

function TArgwsBanking.EmitirBoletoBancario(const ADados, AChave: string): string;
begin
  Result := CallAPI('emitir_boleto_bancario', ADados, AChave);
end;

function TArgwsBanking.BoletoBancario(const ADados: string): string;
begin
  Result := CallAPI('boleto_bancario', ADados, '');
end;

function TArgwsBanking.CancelarBoletoBancario(const ADados, AChave: string): string;
begin
  Result := CallAPI('cancelar_boleto_bancario', ADados, AChave);
end;

function TArgwsBanking.CobrarPix(const ADados, AChave: string): string;
begin
  Result := CallAPI('cobrar_pix', ADados, AChave);
end;

function TArgwsBanking.CobrarPixVencimento(const ADados, AChave: string): string;
begin
  Result := CallAPI('cobrar_pix_vencimento', ADados, AChave);
end;

function TArgwsBanking.CobrancaPix(const ADados: string): string;
begin
  Result := CallAPI('cobranca_pix', ADados, '');
end;

function TArgwsBanking.CancelarPix(const ADados, AChave: string): string;
begin
  Result := CallAPI('cancelar_pix', ADados, AChave);
end;

function TArgwsBanking.PixRecebidos(const ADados: string): string;
begin
  Result := CallAPI('pix_recebidos', ADados, '');
end;

function TArgwsBanking.PixRecebido(const ADados: string): string;
begin
  Result := CallAPI('pix_recebido', ADados, '');
end;

function TArgwsBanking.DevolverPix(const ADados, AChave: string): string;
begin
  Result := CallAPI('devolver_pix', ADados, AChave);
end;

function TArgwsBanking.DevolucaoPix(const ADados: string): string;
begin
  Result := CallAPI('devolucao_pix', ADados, '');
end;

function TArgwsBanking.ConfigurarWebhookPix(const ADados, AChave: string): string;
begin
  Result := CallAPI('configurar_webhook_pix', ADados, AChave);
end;

function TArgwsBanking.WebhookPix: string;
begin
  Result := CallAPI('webhook_pix', '{}', '');
end;

function TArgwsBanking.QrPix(const ADados: string): string;
begin
  Result := CallAPI('qr_pix', ADados, '');
end;

function TArgwsBanking.EnviarPix(const ADados, AChave: string): string;
begin
  Result := CallAPI('enviar_pix', ADados, AChave);
end;

function TArgwsBanking.PixEnviado(const ADados: string): string;
begin
  Result := CallAPI('pix_enviado', ADados, '');
end;

function TArgwsBanking.ConsultarCodigo(const ADados: string): string;
begin
  Result := CallAPI('consultar_codigo', ADados, '');
end;

function TArgwsBanking.PagarBoleto(const ADados, AChave: string): string;
begin
  Result := CallAPI('pagar_boleto', ADados, AChave);
end;

function TArgwsBanking.PagamentoBoleto(const ADados: string): string;
begin
  Result := CallAPI('pagamento_boleto', ADados, '');
end;

function TArgwsBanking.AgendarPixUnico(const ADados, AChave: string): string;
begin
  Result := CallAPI('agendar_pix_unico', ADados, AChave);
end;

function TArgwsBanking.CobrarCredito(const ADados, AChave: string): string;
begin
  Result := CallAPI('cobrar_credito', ADados, AChave);
end;

function TArgwsBanking.CobrarDebito(const ADados, AChave: string): string;
begin
  Result := CallAPI('cobrar_debito', ADados, AChave);
end;

function TArgwsBanking.LinkBoleto(const ADados, AChave: string): string;
begin
  Result := CallAPI('link_boleto', ADados, AChave);
end;

function TArgwsBanking.Checkout(const ADados, AChave: string): string;
begin
  Result := CallAPI('checkout', ADados, AChave);
end;

function TArgwsBanking.ConsultarCheckout(const ADados: string): string;
begin
  Result := CallAPI('consultar_checkout', ADados, '');
end;

function TArgwsBanking.InativarCheckout(const ADados, AChave: string): string;
begin
  Result := CallAPI('inativar_checkout', ADados, AChave);
end;

function TArgwsBanking.AtivarCheckout(const ADados, AChave: string): string;
begin
  Result := CallAPI('ativar_checkout', ADados, AChave);
end;

function TArgwsBanking.EmitirBoleto(const ADados, AChave: string): string;
begin
  Result := CallAPI('emitir_boleto', ADados, AChave);
end;

function TArgwsBanking.Pedido(const ADados: string): string;
begin
  Result := CallAPI('pedido', ADados, '');
end;

function TArgwsBanking.Cobranca(const ADados: string): string;
begin
  Result := CallAPI('cobranca', ADados, '');
end;

function TArgwsBanking.Estornar(const ADados, AChave: string): string;
begin
  Result := CallAPI('estornar', ADados, AChave);
end;

function TArgwsBanking.AsaasCliente(const ADados, AChave: string): string;
begin
  Result := CallAPI('asaas_cliente', ADados, AChave);
end;

function TArgwsBanking.AsaasCobrar(const ADados, AChave: string): string;
begin
  Result := CallAPI('asaas_cobrar', ADados, AChave);
end;

function TArgwsBanking.AsaasCobranca(const ADados: string): string;
begin
  Result := CallAPI('asaas_cobranca', ADados, '');
end;

function TArgwsBanking.AsaasQrPix(const ADados: string): string;
begin
  Result := CallAPI('asaas_qr_pix', ADados, '');
end;

function TArgwsBanking.AsaasLinhaDigitavel(const ADados: string): string;
begin
  Result := CallAPI('asaas_linha_digitavel', ADados, '');
end;

function TArgwsBanking.AsaasCancelar(const ADados, AChave: string): string;
begin
  Result := CallAPI('asaas_cancelar', ADados, AChave);
end;

function TArgwsBanking.MercadoPagoCheckout(const ADados, AChave: string): string;
begin
  Result := CallAPI('mercado_pago_checkout', ADados, AChave);
end;

function TArgwsBanking.MercadoPagoPreferencia(const ADados: string): string;
begin
  Result := CallAPI('mercado_pago_preferencia', ADados, '');
end;

function TArgwsBanking.MercadoPagoPagamento(const ADados: string): string;
begin
  Result := CallAPI('mercado_pago_pagamento', ADados, '');
end;

function TArgwsBanking.CoraBoleto(const ADados, AChave: string): string;
begin
  Result := CallAPI('cora_boleto', ADados, AChave);
end;

function TArgwsBanking.CoraConsultar(const ADados: string): string;
begin
  Result := CallAPI('cora_consultar', ADados, '');
end;

function TArgwsBanking.InterBoleto(const ADados, AChave: string): string;
begin
  Result := CallAPI('inter_boleto', ADados, AChave);
end;

function TArgwsBanking.InterConsultar(const ADados: string): string;
begin
  Result := CallAPI('inter_consultar', ADados, '');
end;
// </generated:Operations>

// PixLocal
{ Static BR Code. A valid payload is not proof of payment. }
function ValidPixKey(const S:string):Boolean;
const LowerChars='abcdefghijklmnopqrstuvwxyz0123456789';
var I,P:Integer; Domain,Part:string;
begin
  Result:=False;
  if (Length(S)<1) or (Length(S)>77) then Exit;
  if S[1]='+' then begin
    if Length(S)<3 then Exit;
    Result:=Fits(Copy(S,2,MaxInt),Digits,2,15) and (S[2]<>'0');
    Exit;
  end;
  if Fits(S,Digits,11,11) or (Fits(S,Digits+Upper,14,14) and Fits(Copy(S,13,2),Digits,2,2)) then
  begin Result:=True; Exit; end;
  P:=Pos('@',S);
  if P>0 then begin
    if not Fits(Copy(S,1,P-1),LowerChars+'.!#$''*+/=?^_'+#96+'{|}~-',1,75) then Exit;
    Domain:=Copy(S,P+1,MaxInt)+'.';
    while Domain<>'' do begin
      P:=Pos('.',Domain);
      Part:=Copy(Domain,1,P-1);
      if not Fits(Part,LowerChars+'-',1,63) then Exit;
      if (Part[1]='-') or (Part[Length(Part)]='-') then Exit;
      Delete(Domain,1,P);
    end;
    Result:=True; Exit;
  end;
  if Length(S)<>36 then Exit;
  for I:=1 to 36 do
    if I in [9,14,19,24] then begin if S[I]<>'-' then Exit; end
    else if Pos(S[I],Digits+'abcdef')=0 then Exit;
  Result:=True;
end;

function PixLabel(const Value,Error:string; Limit:Integer):string;
var W:WideString; I,N:Integer; C:Char;
begin
  W:=WideString(Value);
  Result:='';
  for I:=1 to Length(W) do begin
    N:=Ord(W[I]);
    case N of
      192..196,224..228: C:='A';
      200..203,232..235: C:='E';
      204..207,236..239: C:='I';
      210..214,242..246: C:='O';
      217..220,249..252: C:='U';
      199,231: C:='C';
      209,241: C:='N';
      221,253: C:='Y';
      97..122: C:=Char(N-32);
    else
      Check((N>=32) and (N<=126),Error);
      C:=Char(N);
    end;
    Result:=Result+C;
  end;
  Result:=Trim(Result);
  Check(Fits(Result,Digits+Upper+' .&''/()-',1,Limit),Error);
end;

constructor TArgwsPixLocal.Create(const ChavePix,Nome,Cidade:string);
begin
  inherited Create;
  Check(ValidPixKey(ChavePix),'CHAVE_PIX_INVALIDA');
  FKey:=ChavePix;
  FName:=PixLabel(Nome,'NOME_PIX_INVALIDO',25);
  FCity:=PixLabel(Cidade,'CIDADE_PIX_INVALIDA',15);
end;

function TArgwsPixLocal.CopiaCola(ValorCentavos:Int64; const TxId:string):string;
var I,J,Crc:Integer; Amount:string;
  function Field(const Tag,Value:string):string;
  begin Result:=Tag+Format('%.2d',[Length(Value)])+Value; end;
begin
  Check((ValorCentavos>=1) and (ValorCentavos<=999999999999),'VALOR_PIX_INVALIDO');
  Check(Fits(TxId,Alpha,1,25),'TXID_PIX_INVALIDO');
  Amount:=IntToStr(ValorCentavos div 100)+'.'+Format('%.2d',[Integer(ValorCentavos mod 100)]);
  Result:='000201'+Field('26','0014br.gov.bcb.pix'+Field('01',FKey))+
    '520400005303986'+Field('54',Amount)+'5802BR'+Field('59',FName)+Field('60',FCity)+
    Field('62',Field('05',TxId))+'6304';
  Crc:=$FFFF;
  for I:=1 to Length(Result) do begin
    Crc:=Crc xor (Ord(Result[I]) shl 8);
    for J:=1 to 8 do
      if (Crc and $8000)<>0 then Crc:=((Crc shl 1) xor $1021) and $FFFF
      else Crc:=(Crc shl 1) and $FFFF;
  end;
  Result:=Result+IntToHex(Crc,4);
end;

// Manager
type
  TManagedBank = class
    Client: TArgwsBanking;
    LocalPix:TArgwsPixLocal;
    Routes: TBankNode;
    Active: Boolean;
    destructor Destroy; override;
  end;

destructor TManagedBank.Destroy;
begin
  LocalPix.Free;
  Client.Free;
  Routes.Free;
  inherited;
end;

constructor TArgwsBankingManager.Create(AOwner:TComponent);
begin
  inherited Create(AOwner);
  FAccounts:=TStringList.Create;
  FDefaults:=TStringList.Create;
  FPins:=TStringList.Create;
end;

destructor TArgwsBankingManager.Destroy;
var I:Integer;
begin
  if FAccounts<>nil then
    for I:=0 to FAccounts.Count-1 do FAccounts.Objects[I].Free;
  FAccounts.Free;
  FDefaults.Free;
  FPins.Free;
  inherited;
end;

procedure TArgwsBankingManager.SetDirectory(const Value:string);
begin
  Check((FAccounts.Count=0) and DirectoryExists(Value),'DIRETORIO_ROTEAMENTO');
  FDirectory:=ExpandFileName(Value);
end;

function TArgwsBankingManager.IndexOfAccount(const Id:string):Integer;
var I:Integer;
begin
  Result:=-1;
  for I:=0 to FAccounts.Count-1 do
    if FAccounts[I]=Id then begin Result:=I; Exit; end;
end;

procedure TArgwsBankingManager.RegisterAccount(const Id,RoutesJSON,ConfigJSON:string; Enabled:Boolean);
var Entry:TManagedBank; I:Integer; AllowedOps,Local:TBankNode; Op:string;
begin
  Check(Fits(Id,SafeID,1,64),'CONTA_INVALIDA');
  Check(IndexOfAccount(Id)<0,'CONTA_DUPLICADA',409);
  Entry:=TManagedBank.Create;
  try
    Entry.Active:=Enabled;
    Entry.Client:=TArgwsBanking.Create(nil);
    if ConfigJSON<>'' then begin
      Check((FDirectory<>'') and DirectoryExists(FDirectory),'DIRETORIO_ROTEAMENTO');
      Entry.Client.Configure(ConfigJSON);
      Check(Entry.Client.FConfig.Get('profile')=Id,'PERFIL_DIFERENTE');
    end;
    Check((FMode='') or (FMode=Entry.Client.Mode),'AMBIENTES_DIFERENTES');
    Entry.Routes:=ParseBankJSON(RoutesJSON);
    Check((Entry.Routes.Kind=bkObject) and (Entry.Routes.Count>0),'ROTAS_INVALIDAS');
    Local:=Entry.Client.FConfig.Path('providers.pix_local');
    if Local<>nil then begin
      Check((Entry.Routes.Count=1) and (Entry.Routes.Get('pix')='pix_copia_cola'),'ROTA_INVALIDA');
      Entry.LocalPix:=TArgwsPixLocal.Create(Local.Get('pix_key'),Local.Get('merchant'),Local.Get('city'));
    end
    else for I:=0 to Entry.Routes.Count-1 do begin
      AllowedOps:=Entry.Client.FCatalog.Path('capacidades.channels').Find(Entry.Routes.Key(I));
      Op:=Entry.Routes.Item(I).Text;
      Check((AllowedOps<>nil) and AllowedOps.Contains(Op) and Entry.Client.SupportsOperation(Op),'ROTA_INVALIDA');
    end;
    FAccounts.AddObject(Id,Entry);
    FMode:=Entry.Client.Mode;
    Entry:=nil;
  finally Entry.Free; end;
end;

procedure TArgwsBankingManager.SetEnabled(const Id:string; Enabled:Boolean);
var I:Integer;
begin
  I:=IndexOfAccount(Id);
  Check(I>=0,'CONTA_INVALIDA');
  TManagedBank(FAccounts.Objects[I]).Active:=Enabled;
end;

function TArgwsBankingManager.Accounts:string;
var I:Integer; Entry:TManagedBank; A,Row:TBankNode;
begin
  A:=TBankNode.Create(bkArray);
  try
    for I:=0 to FAccounts.Count-1 do begin
      Entry:=TManagedBank(FAccounts.Objects[I]);
      Row:=TBankNode.Create(bkObject);
      A.Put('',Row);
      Row.Str('id',FAccounts[I]);
      Row.Bool('enabled',Entry.Active);
      Row.Put('routes',Entry.Routes.Dup);
    end;
    Result:=A.JSON;
  finally A.Free; end;
end;

function TArgwsBankingManager.SelectAccount(const Channel,Id:string):Integer;
var I:Integer; Chosen:string; Entry:TManagedBank;
begin
  Result:=-1;
  Chosen:=Id;
  if Chosen='' then Chosen:=FDefaults.Values[Channel];
  for I:=0 to FAccounts.Count-1 do begin
    Entry:=TManagedBank(FAccounts.Objects[I]);
    if Entry.Active and (Entry.Routes.Find(Channel)<>nil) and
       ((Chosen='') or (FAccounts[I]=Chosen)) then begin
      Check(Result<0,'INFORME_A_CONTA',409);
      Result:=I;
    end;
  end;
  if Chosen='' then Check(Result>=0,'SEM_CONTA_HABILITADA',403)
  else Check(Result>=0,'CONTA_OU_MEIO_INDISPONIVEL',403);
end;

procedure TArgwsBankingManager.SetDefault(const Channel,Id:string);
begin
  Check(Id<>'','CONTA_INVALIDA');
  SelectAccount(Channel,Id);
  FDefaults.Values[Channel]:=Id;
end;

function TArgwsBankingManager.PixCopiaCola(ValorCentavos:Int64; const TxId,Account:string):string;
var Entry:TManagedBank;
begin
  Entry:=TManagedBank(FAccounts.Objects[SelectAccount('pix',Account)]);
  Check(Entry.LocalPix<>nil,'CONTA_PIX_LOCAL_NECESSARIA');
  Check(FMode='live','PIX_LOCAL_REQUER_PRODUCAO');
  Result:=Entry.LocalPix.CopiaCola(ValorCentavos,TxId);
end;

procedure TArgwsBankingManager.Pin(const Key,Target:string);
var Hash,Old:string;
{$IFDEF MSWINDOWS}
    Path:string; H:THandle; Written:DWORD; Bytes:AnsiString; Stream:TFileStream;
{$ENDIF}
begin
  Check(Fits(Key,SafeID,16,64),'CHAVE_IDEMPOTENCIA_INVALIDA');
  Hash:=BankHash(FMode+':'+Key);
  if FMode='demo' then begin
    Old:=FPins.Values[Hash];
    if Old='' then begin FPins.Values[Hash]:=Target; Exit; end;
  end else begin
    {$IFDEF MSWINDOWS}
    Path:=IncludeTrailingPathDelimiter(FDirectory)+Hash+'.route';
    H:=CreateFile(PChar(Path),GENERIC_WRITE,0,nil,CREATE_NEW,FILE_ATTRIBUTE_NORMAL,0);
    if H<>INVALID_HANDLE_VALUE then begin
      try
        Bytes:=AnsiString(Target);
        Check(WriteFile(H,Bytes[1],Length(Bytes),Written,nil) and
              (Written=DWORD(Length(Bytes))) and FlushFileBuffers(H),'RESERVA_INVALIDA',500);
      finally CloseHandle(H); end;
      Exit;
    end;
    Stream:=TFileStream.Create(Path,fmOpenRead or fmShareDenyWrite);
    try
      Check((Stream.Size>0) and (Stream.Size<256),'RESERVA_INVALIDA',409);
      SetLength(Bytes,Integer(Stream.Size));
      Stream.ReadBuffer(Bytes[1],Length(Bytes));
      Old:=string(Bytes);
    finally Stream.Free; end;
    {$ELSE}
    raise EArgwsBanking.CreateError('WINDOWS_OBRIGATORIO',501);
    {$ENDIF}
  end;
  Check(Old=Target,'CHAVE_VINCULADA_A_OUTRA_ROTA',409);
end;

function TArgwsBankingManager.Charge(const Channel,DataJSON,Key,Account:string):string;
var I:Integer; Entry:TManagedBank; Op,Kind,Id,Code:string; D,R,Info:TBankNode;
begin
  I:=SelectAccount(Channel,Account);
  Entry:=TManagedBank(FAccounts.Objects[I]);
  Id:=FAccounts[I];
  Op:=Entry.Routes.Get(Channel);
  D:=ParseBankJSON(DataJSON);
  try
    Check(D.Kind=bkObject,'PARAMETRO_INVALIDO');
    if Op='pix_copia_cola' then begin
      Check((D.Count=2) and (D.Find('txid')<>nil) and (D.Find('txid').Kind=bkString)
        and (D.Find('valor_centavos')<>nil) and (D.Find('valor_centavos').Kind=bkNumber),'PARAMETRO_INVALIDO');
      Code:=PixCopiaCola(D.Number('valor_centavos'),D.Get('txid'),Id);
      Pin(Key,Id+':'+Channel+':'+Op+':'+BankHash(Code));
      R:=TBankNode.Create(bkObject);
      try
        R.Str('conta',Id); R.Str('meio',Channel); R.Str('operacao',Op); R.Str('ambiente','local');
        Info:=TBankNode.Create(bkObject); R.Put('resumo',Info);
        Info.Str('copia_cola',Code);
        Info:=TBankNode.Create(bkObject); R.Put('dados',Info);
        Info.Str('txid',D.Get('txid')); Info.Num('valor_centavos',D.Get('valor_centavos'));
        Info.Str('status','AGUARDANDO_PAGAMENTO');
        Result:=R.JSON;
      finally R.Free; end;
      Exit;
    end;
    if Op='asaas_cobrar' then begin
      if Channel='pix' then Kind:='PIX'
      else if Channel='boleto' then Kind:='BOLETO'
      else Kind:='CREDIT_CARD';
      if D.Find('meio')=nil then D.Str('meio',Kind)
      else Check(D.Get('meio')=Kind,'MEIO_DIVERGENTE');
    end;
    Pin(Key,Id+':'+Channel+':'+Op);
    R:=ParseBankJSON(Entry.Client.Execute(Op,D.JSON,Key));
    try
      R.Str('conta',Id);
      R.Str('meio',Channel);
      Result:=R.JSON;
    finally R.Free; end;
  finally D.Free; end;
end;

// AccountStore
{ Book format v1. Only references to credentials belong here. }
procedure TArgwsBanking.TestConnection;
var P,R:TBankNode; K,Path,Verb:string; I:Integer;
begin
  Check(Mode<>'demo','TESTE_EXIGE_PERFIL');
  P:=FConfig.Find('providers');
  Check(P.Count>0,'PROVEDOR_INVALIDO');
  for I:=0 to P.Count-1 do begin
    K:=P.Key(I); Path:=''; Verb:='GET';
    if K='asaas' then Path:='/myAccount/status/'
    else if K='mercado_pago' then Path:='/users/me'
    else if K='pagbank' then Path:='/public-keys/card'
    else begin
      Check(OneOf(K,['pix','pluggy','cora','inter_cobranca']),'PROVEDOR_INVALIDO');
      Verb:='AUTH';
    end;
    R:=SendDirect(K,Verb,Path,'','','',P.Item(I));
    R.Free;
  end;
end;

function TArgwsBankingManager.ResolveAccount(const Channel,Id:string):string;
begin
  Result:=FAccounts[SelectAccount(Channel,Id)];
end;

function TArgwsBankingManager.AccountPath:string;
var Base:string;
begin
  if Trim(FAccountsFile)<>'' then begin Result:=ExpandFileName(FAccountsFile); Exit; end;
  Base:=SysUtils.GetEnvironmentVariable('LOCALAPPDATA');
  Check(Base<>'','INFORME_ACCOUNTSFILE');
  Result:=IncludeTrailingPathDelimiter(Base)+'ARGWS\BankingData\contas.json';
end;

function TArgwsBankingManager.ReadBook:string;
var F:TFileStream; B:AnsiString;
begin
  Result:='';
  if not FileExists(AccountPath) then Exit;
  F:=TFileStream.Create(AccountPath,fmOpenRead or fmShareDenyWrite);
  try
    Check((F.Size>0) and (F.Size<=4194304),'ARQUIVO_DE_CONTAS_INVALIDO');
    SetLength(B,Integer(F.Size));
    F.ReadBuffer(B[1],Length(B));
    Result:=string(B);
  finally F.Free; end;
end;

function BookConfig(Row:TBankNode; const Env,Dir:string):string;
var Bank,Name,Value,Style:string;
    I:Integer; Settings,Providers,C,Routes,Config:TBankNode;
    Pix,Boleto,Token,Manual:Boolean;
  procedure EnvField(const Key:string);
  var S:string;
  begin
    S:=Settings.Get(Key);
    Check(Fits(S,Alpha+'_',1,128) and (Pos(S[1],Digits)=0),'VARIAVEL_INVALIDA '+Key);
  end;
  procedure AddProvider(const Provider:string);
  begin
    C:=Settings.Dup;
    Providers.Put(Provider,C);
    if Provider='pix' then C.Str('provider',Bank);
    if Provider='pagbank' then C.Bool('debit_enabled',Routes.Find('debito')<>nil);
    if Bank='custom' then C.Bool('form',True);
  end;
begin
  Check((Row.Kind=bkObject) and (Row.Count=6) and Fits(Row.Get('id'),SafeID,1,64)
    and (Trim(Row.Get('name'))<>'') and (Row.Find('enabled')<>nil)
    and (Row.Find('enabled').Kind=bkBool),'CADASTRO_INVALIDO');
  Check(OneOf(Env,['sandbox','live']),'AMBIENTE_INVALIDO');
  Bank:=Row.Get('bank');
  Token:=OneOf(Bank,['asaas','mercado_pago','pagbank']);
  Check(Token or OneOf(Bank,['bb','bradesco','caixa','inter','sicoob','cora','efi','pluggy','custom','pix_local']),'BANCO_INVALIDO');
  Routes:=Row.Find('routes');
  Check((Routes<>nil) and (Routes.Kind=bkObject) and (Routes.Count>0),'SELECIONE_UM_MEIO');
  Settings:=Row.Find('settings');
  Check((Settings<>nil) and (Settings.Kind=bkObject),'CONFIGURACAO_INVALIDA');
  for I:=0 to Settings.Count-1 do begin
    Name:=Settings.Key(I); Value:=Settings.Item(I).Text;
    Check(OneOf(Name,['token_env','client_env','secret_env','app_key_env','pix_key','account','merchant','city',
      'scope','windows_cert','base','oauth','auth_style','webhook','redirect'])
      and (Settings.Item(I).Kind=bkString) and (Length(Value)<=1024)
      and (Pos(#0,Value)=0) and (Pos(#10,Value)=0) and (Pos(#13,Value)=0),'CAMPO_INVALIDO');
    if EndsText('_env',Name) then EnvField(Name);
    if OneOf(Name,['base','oauth','webhook','redirect']) then
      Check(StartsText('https://',Value) and (Length(Value)>8) and (Pos('@',Value)=0)
        and (Pos(' ',Value)=0) and (Pos('\',Value)=0),'URL_HTTPS_INVALIDA');
  end;
  Manual:=OneOf(Bank,['custom','caixa']) or ((Env='sandbox') and OneOf(Bank,['bb','sicoob']));
  if Manual then
    Check((Settings.Get('oauth')<>'') and (Settings.Get('base')<>''),'ENDPOINT_DO_CONVENIO_AUSENTE')
  else Check((Settings.Find('oauth')=nil) and (Settings.Find('base')=nil),'ENDPOINT_FIXO');
  Style:=Settings.Get('auth_style','basic');
  Check(OneOf(Style,['client','basic','body']),'OAUTH_INVALIDO');
  if Bank='pix_local' then begin
    Check((Settings.Count=3) and (Routes.Count=1) and (Routes.Get('pix')='pix_copia_cola'),'ROTA_INVALIDA');
  end
  else if Token then EnvField('token_env')
  else begin
    EnvField('client_env');
    if not (OneOf(Bank,['cora','sicoob']) or
      (OneOf(Bank,['caixa','custom']) and (Style='client'))) then EnvField('secret_env');
    if Bank='bb' then EnvField('app_key_env');
    if Bank<>'pluggy' then begin
      Value:=Settings.Get('windows_cert');
      Check((StartsText('CURRENT_USER\MY\',Value) or StartsText('LOCAL_MACHINE\MY\',Value))
        and (Value[Length(Value)]<>'\'),'CERTIFICADO_AUSENTE');
    end;
  end;
  Pix:=Routes.Find('pix')<>nil;
  Boleto:=Routes.Find('boleto')<>nil;
  if Pix and (Bank<>'asaas') then Check(Trim(Settings.Get('pix_key'))<>'','CHAVE_PIX_AUSENTE');
  for I:=0 to Routes.Count-1 do
    Check(Routes.Item(I).Kind=bkString,'ROTA_INVALIDA');
  Config:=TBankNode.Create(bkObject);
  try
    Config.Str('profile',Row.Get('id')); Config.Str('mode',Env);
    if Env='live' then Config.Str('live_confirm','AUTORIZAR_PRODUCAO');
    Config.Str('directory',Dir);
    Config.Put('scopes',ParseBankJSON('["ler","cobrar"]'));
    Providers:=TBankNode.Create(bkObject);
    Config.Put('providers',Providers);
    if Token or OneOf(Bank,['pluggy','cora','pix_local']) then AddProvider(Bank)
    else begin
      if Pix then AddProvider('pix');
      if (Bank='inter') and Boleto then AddProvider('inter_cobranca');
    end;
    Result:=Config.JSON;
  finally Config.Free; end;
end;

procedure TArgwsBankingManager.CheckAccount(const RowJSON,Environment:string; Online:Boolean);
var Row:TBankNode; Config:string; Temp:TArgwsBankingManager; Client:TArgwsBanking;
begin
  Temp:=TArgwsBankingManager.Create(nil);
  try
    Temp.RouteDirectory:=GetCurrentDir;
    Row:=ParseBankJSON(RowJSON);
    try
      Config:=BookConfig(Row,Environment,Temp.RouteDirectory);
      Temp.RegisterAccount(Row.Get('id'),Row.Find('routes').JSON,Config);
      Client:=TManagedBank(Temp.FAccounts.Objects[0]).Client;
      if Online then begin
        Check(Row.Get('bank')<>'pix_local','PIX_SEM_CONEXAO');
        Client.TestConnection;
      end;
    finally Row.Free; end;
  finally Temp.Free; end;
end;

procedure CommitBook(Manager:TArgwsBankingManager; const Data,Previous:string);
var FileName,Temp:string; Stream:TFileStream; B:AnsiString;
{$IFDEF MSWINDOWS} Lock:THandle; {$ENDIF}
begin
  FileName:=Manager.AccountPath;
  B:=AnsiString(Data);
  Check(Length(B)<=4194304,'CADASTRO_MUITO_GRANDE');
  {$IFDEF MSWINDOWS}
  Lock:=CreateFile(PChar(FileName+'.lock'),GENERIC_WRITE,0,nil,OPEN_ALWAYS,
    FILE_ATTRIBUTE_TEMPORARY or FILE_FLAG_DELETE_ON_CLOSE,0);
  Check(Lock<>INVALID_HANDLE_VALUE,'ARQUIVO_EM_USO_OU_SEM_PERMISSAO',409);
  try
  {$ENDIF}
    Check(Manager.ReadBook=Previous,'CADASTRO_ALTERADO_REABRA',409);
    Temp:=FileName+'.tmp';
    Stream:=TFileStream.Create(Temp,fmCreate);
    try
      try
        Stream.WriteBuffer(B[1],Length(B));
        {$IFDEF MSWINDOWS}
        Check(FlushFileBuffers(Stream.Handle),'FALHA_AO_GRAVAR',500);
        {$ENDIF}
      finally Stream.Free; end;
      {$IFDEF MSWINDOWS}
      Check(MoveFileEx(PChar(Temp),PChar(FileName),MOVEFILE_REPLACE_EXISTING or MOVEFILE_WRITE_THROUGH),
            'FALHA_AO_SUBSTITUIR',500);
      {$ELSE}
      Check(RenameFile(Temp,FileName),'FALHA_AO_SUBSTITUIR',500);
      {$ENDIF}
    finally
      if FileExists(Temp) then SysUtils.DeleteFile(Temp);
    end;
  {$IFDEF MSWINDOWS}
  finally CloseHandle(Lock); end;
  {$ENDIF}
end;

procedure TArgwsBankingManager.ApplyBook(const Data,Previous:string; Save:Boolean);
var NewManager:TArgwsBankingManager; Book,Rows,D,Row,Old:TBankNode;
    I,J:Integer; Env,Dir,Config,Id,Channel:string; L:TStringList;
begin
  Check(Data<>'','CADASTRO_NAO_ENCONTRADO');
  Book:=ParseBankJSON(Data);
  try
    Rows:=Book.Find('accounts'); D:=Book.Find('defaults'); Env:=Book.Get('mode');
    Check((Book.Get('version')='1') and (Book.Kind=bkObject) and
      (Rows<>nil) and (Rows.Kind=bkArray) and (Rows.Count>0)
      and (D<>nil) and (D.Kind=bkObject),'CADASTRO_INVALIDO');
    if Env='live' then Check((Book.Get('live_confirm')='AUTORIZAR_PRODUCAO')
      and (Book.Count=5),'PRODUCAO_BLOQUEADA')
    else Check((Env='sandbox') and (Book.Count=4),'AMBIENTE_INVALIDO');
    if Save and (Previous<>'') then begin
      Old:=ParseBankJSON(Previous);
      try
        Check(Old.Get('mode')=Env,'USE_OUTRO_ARQUIVO_PARA_O_AMBIENTE');
        Check((Old.Find('accounts')<>nil) and (Old.Find('accounts').Count<=Rows.Count),'FALTAM_CONTAS');
        for I:=0 to Old.Find('accounts').Count-1 do begin
          Row:=Old.Find('accounts').Item(I);
          Check((Row.Get('id')=Rows.Item(I).Get('id')) and
            (Row.Get('bank')=Rows.Item(I).Get('bank')),'IDENTIDADE_DA_CONTA_IMUTAVEL');
        end;
      finally Old.Free; end;
    end;
    NewManager:=TArgwsBankingManager.Create(nil);
    try
      Dir:=AccountPath+'.data';
      Check(DirectoryExists(Dir) or ForceDirectories(Dir),'DIRETORIO_ROTEAMENTO');
      NewManager.RouteDirectory:=Dir;
      for I:=0 to Rows.Count-1 do begin
        Row:=Rows.Item(I);
        Id:=Row.Get('id');
        Config:=BookConfig(Row,Env,Dir);
        NewManager.RegisterAccount(Id,Row.Find('routes').JSON,Config);
      end;
      for J:=0 to D.Count-1 do begin
        Channel:=D.Key(J);
        Check((D.Item(J).Kind=bkString) and (D.Item(J).Text<>''),'PADRAO_INVALIDO');
        NewManager.SetDefault(Channel,D.Item(J).Text);
      end;
      { Disabled defaults stay pinned. Never reroute silently. }
      for I:=0 to Rows.Count-1 do
        NewManager.SetEnabled(Rows.Item(I).Get('id'),Rows.Item(I).Flag('enabled'));
      if Save then CommitBook(Self,Book.JSON,Previous);
      L:=FAccounts; FAccounts:=NewManager.FAccounts; NewManager.FAccounts:=L;
      L:=FDefaults; FDefaults:=NewManager.FDefaults; NewManager.FDefaults:=L;
      FDirectory:=NewManager.FDirectory; FMode:=Env;
      FPins.Clear;
    finally NewManager.Free; end;
  finally Book.Free; end;
end;

procedure TArgwsBankingManager.Loaded;
begin
  inherited Loaded;
  if FAutoLoadAccounts and not (csDesigning in ComponentState) and FileExists(AccountPath) then
    LoadAccounts;
end;

procedure TArgwsBankingManager.LoadAccounts;
begin ApplyBook(ReadBook,'',False); end;

procedure TArgwsBankingManager.SaveAccounts(const Data,Previous:string);
begin ApplyBook(Data,Previous,True); end;

{$IFDEF MSWINDOWS}
function TArgwsBankingManager.EditAccounts:Boolean;
begin Result:=RunAccountEditor(Self); end;
{$ENDIF}
end.
