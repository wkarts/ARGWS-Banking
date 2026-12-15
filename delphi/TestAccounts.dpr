program TestAccounts;
{$APPTYPE CONSOLE}
uses SysUtils, Classes, ArgwsBanking, ArgwsJson;

const
  Token='"token_env":"TOKEN_A"';
  OAuth='"client_env":"CLIENT","secret_env":"SECRET","windows_cert":"CURRENT_USER\\MY\\teste","pix_key":"a"';
  Manual=',"base":"https://test.invalid/api","oauth":"https://test.invalid/oauth"';
  Pix='"pix":"cobrar_pix"';
  Asaas='"pix":"asaas_cobrar","boleto":"asaas_cobrar","credito":"asaas_cobrar"';
  Card='"credito":"cobrar_credito","debito":"cobrar_debito","checkout":"checkout"';

type
  TProbe=class(TArgwsBanking)
  public
    Calls:Integer;
    function SendDirect(const Provider,Verb,Path,Query,Payload,AKey:string; C:TBankNode):TBankNode; override;
  end;

function TProbe.SendDirect(const Provider,Verb,Path,Query,Payload,AKey:string; C:TBankNode):TBankNode;
begin
  if not (((Verb='AUTH') and (Path='')) or
    ((Verb='GET') and (((Provider='asaas') and (Path='/myAccount/status/')) or
    ((Provider='mercado_pago') and (Path='/users/me')) or
    ((Provider='pagbank') and (Path='/public-keys/card'))))) or
    (Query<>'') or (Payload<>'') or (AKey<>'') then raise Exception.Create('Operacao proibida');
  Inc(Calls); Result:=nil;
end;

function Entry(const Id,Bank,Routes,Settings:string):string;
begin
  Result:='{"id":"'+Id+'","name":"Loja \u00e1","bank":"'+Bank+'","enabled":true,'+
    '"routes":{'+Routes+'},"settings":{'+Settings+'}}';
end;

function Book:string;
begin
  Result:='{"version":1,"mode":"sandbox","accounts":['+
    Entry('one','asaas',Asaas,Token)+','+Entry('two','asaas',Asaas,'"token_env":"TOKEN_B"')+','+
    Entry('three','pagbank',Card,Token)+'],"defaults":{"pix":"one","boleto":"two",'+
    '"credito":"two","debito":"three","checkout":"three"}}';
end;

var M:TArgwsBankingManager; P:TProbe; Data,Old,Disabled,Dir:string; Guid:TGUID;

procedure Must(Value:Boolean; const S:string);
begin if not Value then raise Exception.Create(S); end;

procedure Validate(const Bank,Routes,Settings:string; const Mode:string='sandbox');
begin M.CheckAccount(Entry('test',Bank,Routes,Settings),Mode,False); end;

procedure Reject(const NewData,OldData,Reason:string);
begin
  try M.SaveAccounts(NewData,OldData);
  except on E:EArgwsBanking do begin if E.Message=Reason then Exit; raise; end; end;
  raise Exception.Create('Aceitou '+Reason);
end;

procedure RejectPix;
begin
  try M.ResolveAccount('pix');
  except on E:EArgwsBanking do begin if E.Message='CONTA_OU_MEIO_INDISPONIVEL' then Exit; raise; end; end;
  raise Exception.Create('Redirecionamento indevido');
end;

begin
  M:=TArgwsBankingManager.Create(nil);
  try
    CreateGUID(Guid);
    M.AccountsFile:=ExpandFileName(ParamStr(0))+GUIDToString(Guid)+'.json';
    Dir:=M.AccountPath+'.data';
    try
      Validate('bb',Pix,OAuth+Manual+',"app_key_env":"BB_APP"');
      Validate('sicoob',Pix,OAuth+Manual);
      Validate('bradesco',Pix,OAuth);
      Validate('caixa',Pix,OAuth+Manual+',"auth_style":"body"');
      Validate('custom',Pix,OAuth+Manual);
      Validate('cora','"boleto":"cora_boleto"',OAuth);
      Validate('inter',Pix+',"boleto":"inter_boleto"',OAuth);
      Validate('efi','"pix":"cobrar_pix_vencimento"',OAuth);
      Validate('mercado_pago','"checkout":"mercado_pago_checkout"',Token);
      Validate('pluggy','"boleto":"emitir_boleto_bancario"',OAuth,'live');
      Validate('asaas',Asaas,Token);
      Validate('pagbank',Card+',"boleto":"link_boleto"',Token);
      M.AccountsFile:=M.AccountPath+'.pix';
      try
        Data:='{"version":1,"mode":"live","live_confirm":"AUTORIZAR_PRODUCAO","accounts":['+
          Entry('pix01','pix_local','"pix":"pix_copia_cola"','"pix_key":"loja@example.com","merchant":"Loja","city":"Salvador"')+
          '],"defaults":{"pix":"pix01"}}';
        M.SaveAccounts(Data,''); M.LoadAccounts;
        Must(Pos('PEDIDO123',M.PixCopiaCola(120,'PEDIDO123'))>0,'Pix local');
        M.SetEnabled('pix01',False);
        RejectPix;
      finally
        DeleteFile(M.AccountPath);
        RemoveDir(M.AccountPath+'.data');
        M.AccountsFile:=Copy(M.AccountPath,1,Length(M.AccountPath)-4);
      end;
      M.SaveAccounts(Book,'');
      Old:=M.ReadBook;
      M.LoadAccounts;
      Must(M.ResolveAccount('pix')='one','pix');
      Must(M.ResolveAccount('pix','two')='two','conta explicita');
      Must(M.ResolveAccount('boleto')='two','boleto');
      Must(M.ResolveAccount('credito')='two','credito');
      Must(M.ResolveAccount('debito')='three','debito');
      Must(M.ResolveAccount('checkout')='three','checkout');
      Disabled:=StringReplace(Book,'"enabled":true','"enabled":false',[]);
      M.SaveAccounts(Disabled,Old); M.LoadAccounts;
      RejectPix;
      Reject(Book,Old,'CADASTRO_ALTERADO_REABRA');
      Data:=M.ReadBook;
      Reject(StringReplace(Book,'TOKEN_A','chave-$%x',[]),Data,'VARIAVEL_INVALIDA token_env');
      Reject(StringReplace(Book,'token_env','token',[]),Data,'CAMPO_INVALIDO');
      Reject(StringReplace(Book,'asaas_cobrar','cobrar_pix',[]),Data,'ROTA_INVALIDA');
      Reject(StringReplace(Book,'"pix":"one"','"pix":"three"',[]),Data,'CONTA_OU_MEIO_INDISPONIVEL');
      Reject(StringReplace(Book,'"one"','"two"',[]),Data,'IDENTIDADE_DA_CONTA_IMUTAVEL');
      Reject(StringReplace(Book,'sandbox','live',[]),Data,'PRODUCAO_BLOQUEADA');
      Must(M.ReadBook=Data,'arquivo mudou');
      RejectPix;
      M.SaveAccounts(StringReplace(Disabled,'"pix":"one"','"pix":"two"',[]),Data);
      Must(M.ResolveAccount('pix')='two','novo padrao');
      M.SaveAccounts(Book,M.ReadBook);
      Must(M.ResolveAccount('pix')='one','reativacao');
      P:=TProbe.Create(nil);
      try
        P.Configure('{"mode":"sandbox","directory":'+JsonQuote(Dir)+',"profile":"test",'+
          '"scopes":["ler"],"providers":{"asaas":{},"pagbank":{},"mercado_pago":{},"pix":{"provider":"efi"},"pluggy":{}}}');
        P.TestConnection;
        Must(P.Calls=5,'teste de acesso');
      finally P.Free; end;
      Writeln('Contas, persistencia, rotas e consultas de teste OK');
    finally
      if FileExists(M.AccountPath) then DeleteFile(M.AccountPath);
      if DirectoryExists(Dir) then RemoveDir(Dir);
    end;
  finally M.Free; end;
end.
