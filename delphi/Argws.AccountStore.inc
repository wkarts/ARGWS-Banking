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
