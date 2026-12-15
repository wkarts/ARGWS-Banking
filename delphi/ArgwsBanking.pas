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
    {$I Argws.Methods.inc}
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

{$I Argws.Catalog.inc}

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

{$I Argws.Operations.inc}
{$I Argws.PixLocal.inc}
{$I Argws.Manager.inc}
{$I Argws.AccountStore.inc}
end.
