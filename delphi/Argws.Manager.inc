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
