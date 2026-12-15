unit ArgwsAccountEditor;

interface

uses Classes;

function RunAccountEditor(Manager:TComponent):Boolean;
procedure TestAccountEditor;

implementation

uses SysUtils, Forms, Controls, StdCtrls, Graphics, Dialogs, ComCtrls, ArgwsJson, ArgwsBanking;

const
  Banks:array[0..11] of string=('asaas','bb','bradesco','caixa','cora','efi',
    'inter','mercado_pago','pagbank','sicoob','pluggy','custom');
  Labels:array[0..11] of string=('Asaas','Banco do Brasil','Bradesco','Caixa',
    'Cora','Ef'#237,'Inter','Mercado Pago','PagBank','Sicoob','Pluggy','Outro PSP Pix');
  Channels:array[0..4] of string=('pix','boleto','credito','debito','checkout');
  Methods:array[0..4] of string=('Pix','Boleto','Cart'#227'o de cr'#233'dito','Cart'#227'o de d'#233'bito','Checkout');
  Fields:array[0..11] of string=('token_env','client_env','secret_env','app_key_env',
    'windows_cert','pix_key','account','scope','base','oauth','webhook','redirect');
  FieldNames:array[0..11] of string=('Token (vari'#225'vel)','Client ID (vari'#225'vel)',
    'Client Secret (vari'#225'vel)','Chave de aplica'#231#227'o BB (vari'#225'vel)',
    'Certificado do Windows  |  CURRENT_USER\MY\Nome do certificado',
    'Chave Pix','Conta corrente Inter','Escopos OAuth do conv'#234'nio',
    'URL base da API Pix (HTTPS)','URL do token OAuth (HTTPS)',
    'Webhook (HTTPS, opcional)','Retorno do checkout (HTTPS, opcional)');

type
  TConnectionTest=class(TThread)
  public
    RowJSON,Environment,Failure:string;
    procedure Execute; override;
  end;

  TAccountEditor=class(TForm)
  private
    FManager:TArgwsBankingManager;
    FBook:TBankNode;
    FOriginal:string;
    FIndex:Integer;
    FDirty,FLoading,FSaved,FBusy:Boolean;
    FList:TListBox;
    FPages:TPageControl;
    FInfo,FKeys,FAdvanced,FDefaults:TTabSheet;
    FNameEdit,FId:TEdit;
    FBank,FMode,FStyle:TComboBox;
    FEnabled:TCheckBox;
    FFields:array[0..11] of TEdit;
    FFieldNames:array[0..11] of TLabel;
    FRoutes,FChoice:array[0..4] of TComboBox;
    FIds,FOps:array[0..4] of TStringList;
    FSelected:array[0..4] of string;
    FStatus,FStyleLabel,FTip:TLabel;
    FTest,FNew,FSave,FValidate:TButton;
    function LabelAt(P:TWinControl; X,Y,W:Integer; const S:string):TLabel;
    function Combo(P:TWinControl; X,Y,W:Integer):TComboBox;
    function Input(P:TWinControl; X,Y,W:Integer):TEdit;
    function Button(X,Y,W:Integer; const S:string; Click:TNotifyEvent):TButton;
    function Page(const S:string):TTabSheet;
    function BankCode:string;
    function Environment:string;
    function Row:TBankNode;
    function Draft:TBankNode;
    function Discard:Boolean;
    procedure RefreshDefaults;
    procedure LoadRow(Index:Integer);
    procedure Reload(Index:Integer);
    procedure Changed(Sender:TObject);
    procedure BankChange(Sender:TObject);
    procedure DefaultChange(Sender:TObject);
    procedure PageChange(Sender:TObject);
    procedure SelectRow(Sender:TObject);
    procedure SaveClick(Sender:TObject);
    procedure CheckClick(Sender:TObject);
    procedure Finished(Sender:TObject);
    procedure QueryClose(Sender:TObject; var CanClose:Boolean);
    procedure Status(const S:string; Failed:Boolean=False);
    procedure SetBusy(Value:Boolean);
  public
    constructor CreateFor(Manager:TArgwsBankingManager);
    destructor Destroy; override;
  end;

function Explain(const Reason:string):string; forward;

procedure TConnectionTest.Execute;
var M:TArgwsBankingManager;
begin
  try
    M:=TArgwsBankingManager.Create(nil);
    try M.CheckAccount(RowJSON,Environment,True); finally M.Free; end;
  except
    on E:EArgwsBanking do Failure:=Explain(E.Message)+' ('+IntToStr(E.Status)+')';
    on E:Exception do Failure:='Falha ao verificar a conex'#227'o.';
  end;
end;

function TAccountEditor.LabelAt(P:TWinControl; X,Y,W:Integer; const S:string):TLabel;
begin
  Result:=TLabel.Create(Self);
  Result.Parent:=P;
  Result.AutoSize:=False;
  Result.ShowAccelChar:=False;
  Result.SetBounds(X,Y,W,20);
  Result.Caption:=S;
end;

function TAccountEditor.Page(const S:string):TTabSheet;
begin
  Result:=TTabSheet.Create(Self);
  Result.PageControl:=FPages;
  Result.Caption:=S;
end;

function TAccountEditor.Combo(P:TWinControl; X,Y,W:Integer):TComboBox;
begin
  Result:=TComboBox.Create(Self);
  Result.Parent:=P;
  Result.Style:=csDropDownList;
  Result.SetBounds(X,Y,W,25);
  Result.OnChange:=Changed;
  Result.DropDownCount:=12;
end;

function TAccountEditor.Input(P:TWinControl; X,Y,W:Integer):TEdit;
begin
  Result:=TEdit.Create(Self);
  Result.Parent:=P;
  Result.SetBounds(X,Y,W,25);
  Result.MaxLength:=1024;
  Result.OnChange:=Changed;
end;

function TAccountEditor.Button(X,Y,W:Integer; const S:string; Click:TNotifyEvent):TButton;
begin
  Result:=TButton.Create(Self);
  Result.Parent:=Self;
  Result.SetBounds(X,Y,W,33);
  Result.Caption:=S;
  Result.OnClick:=Click;
end;

constructor TAccountEditor.CreateFor(Manager:TArgwsBankingManager);
var I,X,Y,W:Integer; L:TLabel; P:TTabSheet; B:TButton;
begin
  inherited CreateNew(nil);
  FManager:=Manager;
  FLoading:=True;
  BorderStyle:=bsDialog;
  Position:=poScreenCenter;
  Caption:='ARGWS Banking  |  Contas e cobran'#231'as';
  Font.Name:='Segoe UI'; Font.Height:=-14; Font.Color:=$00433221;
  ClientWidth:=916; ClientHeight:=588;
  OnCloseQuery:=QueryClose;
  L:=LabelAt(Self,20,12,870,'Gerenciar contas banc'#225'rias');
  L.Height:=30; L.Font.Height:=-21; L.Font.Style:=[fsBold];
  L:=LabelAt(Self,20,44,872,FManager.AccountPath);
  L.Hint:=L.Caption; L.ShowHint:=True;
  FNew:=Button(20,78,242,'Nova conta',SelectRow);
  FList:=TListBox.Create(Self);
  FList.Parent:=Self; FList.SetBounds(20,122,242,354);
  FList.ScrollWidth:=760; FList.ItemHeight:=24; FList.OnClick:=SelectRow;
  FPages:=TPageControl.Create(Self);
  FPages.Parent:=Self; FPages.SetBounds(278,78,618,398);
  FInfo:=Page(' Cadastro '); FKeys:=Page(' Credenciais ');
  FAdvanced:=Page(' Conex'#227'o '); FDefaults:=Page(' Contas padr'#227'o ');
  FPages.ActivePage:=FInfo;
  LabelAt(FInfo,16,12,284,'Banco ou provedor');
  FBank:=Combo(FInfo,16,34,280);
  for I:=0 to High(Banks) do FBank.Items.Add(Labels[I]);
  FBank.OnChange:=BankChange;
  LabelAt(FInfo,312,12,272,'Ambiente deste arquivo');
  FMode:=Combo(FInfo,312,34,270);
  FMode.Items.Add('Homologa'#231#227'o'); FMode.Items.Add('Produ'#231#227'o');
  FMode.OnChange:=BankChange;
  LabelAt(FInfo,16,70,280,'Identificador permanente');
  FId:=Input(FInfo,16,92,280); FId.MaxLength:=64;
  LabelAt(FInfo,312,70,270,'Apelido da conta');
  FNameEdit:=Input(FInfo,312,92,270); FNameEdit.MaxLength:=80;
  FEnabled:=TCheckBox.Create(Self);
  FEnabled.Parent:=FInfo;
  FEnabled.SetBounds(16,126,560,24);
  FEnabled.Caption:='Habilitar esta conta para cobran'#231'as';
  FEnabled.OnClick:=Changed;
  for I:=0 to 4 do begin
    FIds[I]:=TStringList.Create; FIds[I].CaseSensitive:=True; FOps[I]:=TStringList.Create;
    LabelAt(FInfo,16,165+I*38,154,Methods[I]);
    FRoutes[I]:=Combo(FInfo,178,162+I*38,404);
    LabelAt(FDefaults,16,80+I*47,158,Methods[I]);
    FChoice[I]:=Combo(FDefaults,176,77+I*47,410);
    FChoice[I].Tag:=I; FChoice[I].OnChange:=DefaultChange;
  end;
  L:=LabelAt(FDefaults,16,14,560,'Escolha uma conta para cada meio. Sem padr'#227'o, a escolha autom'#225'tica exige uma '#250'nica conta habilitada.');
  L.WordWrap:=True; L.Height:=52;
  L:=LabelAt(FDefaults,16,312,560,'Uma conta padr'#227'o desativada bloqueia o meio at'#233' voc'#234' mudar a sele'#231#227'o ou reativar a conta.');
  L.WordWrap:=True; L.Height:=46;
  L:=LabelAt(FKeys,16,12,564,'Informe os nomes das vari'#225'veis de ambiente, por exemplo ASAAS_MATRIZ_TOKEN. Nunca cole senhas ou tokens.');
  L.WordWrap:=True; L.Height:=45;
  for I:=0 to 11 do begin
    P:=FKeys; X:=16; W:=566;
    if I<4 then begin
      X:=16+296*(I mod 2); Y:=66+62*(I div 2); W:=270;
    end else if I=4 then Y:=190
    else if I=5 then Y:=252
    else begin
      P:=FAdvanced; Y:=10+56*(I-6);
      if I<8 then begin Y:=10; X:=16+296*(I-6); W:=270; end;
    end;
    FFieldNames[I]:=LabelAt(P,X,Y,W,FieldNames[I]);
    FFields[I]:=Input(P,X,Y+21,W);
  end;
  FTip:=LabelAt(FKeys,16,312,560,'');
  FTip.Height:=45; FTip.WordWrap:=True;
  FStyleLabel:=LabelAt(FAdvanced,16,66,255,'Autentica'#231#227'o OAuth');
  FStyle:=Combo(FAdvanced,312,64,270);
  FStyle.Items.Add('basic'); FStyle.Items.Add('body'); FStyle.Items.Add('client');
  FStyle.OnChange:=BankChange;
  FPages.OnChange:=PageChange;
  FStatus:=LabelAt(Self,20,486,874,''); FStatus.Height:=42; FStatus.WordWrap:=True;
  FValidate:=Button(20,536,155,'Validar cadastro',CheckClick);
  FTest:=Button(185,536,170,'Testar conex'#227'o',CheckClick);
  FSave:=Button(590,536,170,'Salvar altera'#231#245'es',SaveClick);
  B:=Button(772,536,124,'Fechar',nil); B.Cancel:=True; B.ModalResult:=mrCancel;
  if (Screen.PixelsPerInch>96) and (Screen.WorkAreaWidth>=ClientWidth*Screen.PixelsPerInch div 96+24)
    and (Screen.WorkAreaHeight>=ClientHeight*Screen.PixelsPerInch div 96+60) then
    ScaleBy(Screen.PixelsPerInch,96);
  Reload(0);
end;

destructor TAccountEditor.Destroy;
var I:Integer;
begin
  FBook.Free;
  for I:=0 to 4 do begin FIds[I].Free; FOps[I].Free; end;
  inherited;
end;

function TAccountEditor.BankCode:string;
begin Result:=Banks[FBank.ItemIndex]; end;

function TAccountEditor.Environment:string;
begin
  if FMode.ItemIndex=1 then Result:='live' else Result:='sandbox';
end;

procedure TAccountEditor.Status(const S:string; Failed:Boolean);
begin
  if Failed then FStatus.Font.Color:=$002526A5 else FStatus.Font.Color:=$00496212;
  FStatus.Caption:=S; FStatus.Hint:=S; FStatus.ShowHint:=True;
end;

procedure TAccountEditor.Changed(Sender:TObject);
begin
  if FLoading then Exit;
  FDirty:=True;
  Status('Altera'#231#245'es pendentes. Salve antes de selecionar outra conta.');
end;

procedure TAccountEditor.BankChange(Sender:TObject);
var I:Integer; K:string; Token,Pix,Manual,Style:Boolean;
  procedure Add(N:Integer; const Op,Title:string);
  begin FOps[N].Add(Op); FRoutes[N].Items.Add(Title); end;
begin
  K:=BankCode;
  Token:=(K='asaas') or (K='mercado_pago') or (K='pagbank');
  Pix:=not (Token or (K='cora') or (K='pluggy'));
  Style:=(K='caixa') or (K='custom');
  Manual:=Style or ((Environment='sandbox') and ((K='bb') or (K='sicoob')));
  if Sender=FBank then begin
    for I:=0 to 11 do FFields[I].Clear;
    FStyle.ItemIndex:=0;
  end;
  if (Sender=FBank) or (Sender=nil) then begin
    for I:=0 to 4 do begin
      FOps[I].Clear; FRoutes[I].Items.Clear;
      Add(I,'','N'#227'o utilizar');
    end;
    if Pix then begin
      Add(0,'cobrar_pix','Pix imediato');
      Add(0,'cobrar_pix_vencimento','Pix com vencimento');
    end;
    if K='inter' then Add(1,'inter_boleto','Inter Cobran'#231'a');
    if K='cora' then Add(1,'cora_boleto','Cora');
    if K='pluggy' then Add(1,'emitir_boleto_bancario','Pluggy (somente produ'#231#227'o)');
    if K='asaas' then for I:=0 to 2 do Add(I,'asaas_cobrar','Asaas  /  '+Methods[I]);
    if K='pagbank' then begin
      Add(1,'emitir_boleto','Emitir boleto'); Add(1,'link_boleto','Link de boleto');
      Add(2,'cobrar_credito','Checkout de cr'#233'dito');
      Add(3,'cobrar_debito','D'#233'bito habilitado no contrato');
      Add(4,'checkout','Checkout PagBank');
    end;
    if K='mercado_pago' then Add(4,'mercado_pago_checkout','Checkout Mercado Pago');
    for I:=0 to 4 do begin
      FRoutes[I].ItemIndex:=0;
      FRoutes[I].Enabled:=FOps[I].Count>1;
    end;
  end;
  FFields[0].Enabled:=Token;
  FFields[1].Enabled:=not Token;
  FFields[2].Enabled:=not Token and (K<>'cora') and (K<>'sicoob')
    and not (Style and (FStyle.ItemIndex=2));
  FFields[3].Enabled:=K='bb';
  FFields[4].Enabled:=Pix or (K='cora');
  FFields[5].Enabled:=Pix;
  FFields[6].Enabled:=K='inter';
  FFields[7].Enabled:=FFields[4].Enabled;
  FFields[8].Enabled:=Manual; FFields[9].Enabled:=Manual;
  FFields[10].Enabled:=Token or (K='pluggy') or Pix;
  FFields[11].Enabled:=(K='pagbank') or (K='mercado_pago');
  for I:=0 to 11 do FFieldNames[I].Enabled:=FFields[I].Enabled;
  FStyle.Enabled:=Style; FStyleLabel.Enabled:=Style;
  if Manual then FTip.Caption:='Informe os endere'#231'os HTTPS do conv'#234'nio na aba Conex'#227'o. Confira os dom'#237'nios antes de testar.'
  else if K='pagbank' then FTip.Caption:='O teste consulta a chave p'#250'blica card. Uma chave ausente tamb'#233'm pode causar falha na consulta.'
  else FTip.Caption:='O teste verifica a autentica'#231#227'o ou uma consulta de leitura. Nenhuma cobran'#231'a ser'#225' emitida.';
  Changed(Sender);
end;

function TAccountEditor.Row:TBankNode;
var I:Integer; Settings,Routes:TBankNode;
begin
  Result:=TBankNode.Create(bkObject);
  try
    Result.Str('id',Trim(FId.Text)); Result.Str('name',Trim(FNameEdit.Text));
    Result.Str('bank',BankCode); Result.Bool('enabled',FEnabled.Checked);
    Settings:=TBankNode.Create(bkObject); Result.Put('settings',Settings);
    for I:=0 to 11 do
      if FFields[I].Enabled and (Trim(FFields[I].Text)<>'') then
        Settings.Str(Fields[I],Trim(FFields[I].Text));
    if FStyle.Enabled then Settings.Str('auth_style',FStyle.Text);
    Routes:=TBankNode.Create(bkObject); Result.Put('routes',Routes);
    for I:=0 to 4 do
      if FRoutes[I].ItemIndex>0 then Routes.Str(Channels[I],FOps[I][FRoutes[I].ItemIndex]);
  except Result.Free; raise; end;
end;

function TAccountEditor.Draft:TBankNode;
var I:Integer; D,A,Old:TBankNode;
begin
  Result:=TBankNode.Create(bkObject);
  try
    Result.Num('version','1'); Result.Str('mode',Environment);
    if Environment='live' then Result.Str('live_confirm','AUTORIZAR_PRODUCAO');
    A:=TBankNode.Create(bkArray); Result.Put('accounts',A);
    Old:=FBook.Find('accounts');
    for I:=0 to Old.Count-1 do
      if I=FIndex then A.Put('',Row) else A.Put('',Old.Item(I).Dup);
    if FIndex<0 then A.Put('',Row);
    D:=TBankNode.Create(bkObject); Result.Put('defaults',D);
    for I:=0 to 4 do if FSelected[I]<>'' then D.Str(Channels[I],FSelected[I]);
  except Result.Free; raise; end;
end;

procedure TAccountEditor.RefreshDefaults;
var A,R,NewBook:TBankNode; I,J,N:Integer; Id,S:string;
begin
  NewBook:=Draft;
  try
    A:=NewBook.Find('accounts');
    for I:=0 to 4 do begin
      FIds[I].Clear; FChoice[I].Items.Clear;
      FIds[I].Add(''); FChoice[I].Items.Add('Sem padr'#227'o');
      for J:=0 to A.Count-1 do begin
        R:=A.Item(J); Id:=R.Get('id');
        if (Id='') or (R.Find('routes').Find(Channels[I])=nil) then Continue;
        if not R.Flag('enabled') and (Id<>FSelected[I]) then Continue;
        S:=R.Get('name')+'  ['+Id+']';
        if not R.Flag('enabled') then S:='Desativada  /  '+S;
        FIds[I].Add(Id); FChoice[I].Items.Add(S);
      end;
      N:=FIds[I].IndexOf(FSelected[I]);
      if N<0 then begin
        N:=FIds[I].Add(FSelected[I]);
        FChoice[I].Items.Add('Indispon'#237'vel  /  '+FSelected[I]+'  (altere a sele'#231#227'o)');
      end;
      FChoice[I].ItemIndex:=N;
    end;
  finally NewBook.Free; end;
end;

procedure TAccountEditor.PageChange(Sender:TObject);
begin
  if not FLoading and (FPages.ActivePage=FDefaults) then RefreshDefaults;
end;

procedure TAccountEditor.DefaultChange(Sender:TObject);
var I:Integer;
begin
  I:=TComboBox(Sender).Tag;
  if FChoice[I].ItemIndex>=0 then FSelected[I]:=FIds[I][FChoice[I].ItemIndex];
  Changed(Sender);
end;

procedure TAccountEditor.LoadRow(Index:Integer);
var I:Integer; R:TBankNode;
begin
  FLoading:=True;
  try
    FIndex:=Index; FList.ItemIndex:=Index;
    FPages.ActivePage:=FInfo;
    FMode.ItemIndex:=Ord(FBook.Get('mode')='live'); FMode.Enabled:=FOriginal='';
    FBank.Enabled:=Index<0; FId.ReadOnly:=Index>=0;
    FId.Clear; FNameEdit.Clear; FEnabled.Checked:=False;
    FBank.ItemIndex:=0; FStyle.ItemIndex:=0;
    for I:=0 to 11 do FFields[I].Clear;
    if Index>=0 then begin
      R:=FBook.Find('accounts').Item(Index);
      FId.Text:=R.Get('id'); FNameEdit.Text:=R.Get('name');
      FEnabled.Checked:=R.Flag('enabled');
      for I:=0 to High(Banks) do if Banks[I]=R.Get('bank') then FBank.ItemIndex:=I;
      FStyle.ItemIndex:=FStyle.Items.IndexOf(R.Get('settings.auth_style','basic'));
      for I:=0 to 11 do FFields[I].Text:=R.Get('settings.'+Fields[I]);
    end;
    BankChange(nil);
    for I:=0 to 4 do begin
      FSelected[I]:=FBook.Get('defaults.'+Channels[I]);
      if Index>=0 then FRoutes[I].ItemIndex:=FOps[I].IndexOf(R.Get('routes.'+Channels[I]));
    end;
    FDirty:=False;
    if Index<0 then Status('Nova conta. Use letras, n'#250'meros, h'#237'fen ou sublinhado no identificador. Escolha pelo menos um meio.')
    else Status('Conta '+FId.Text+'  |  '+FMode.Text+'. Use Contas padr'#227'o para escolher o destino de cada meio.');
  finally FLoading:=False; end;
end;

procedure TAccountEditor.Reload(Index:Integer);
var A,R,B:TBankNode; I,J:Integer; S:string; M:TArgwsBankingManager;
begin
  FOriginal:=FManager.ReadBook;
  if FOriginal='' then B:=ParseBankJSON('{"mode":"sandbox","accounts":[],"defaults":{}}')
  else begin
    M:=TArgwsBankingManager.Create(nil);
    try
      M.AccountsFile:=FManager.AccountPath;
      M.LoadAccounts;
      if M.ReadBook<>FOriginal then raise Exception.Create('Arquivo alterado. Reabra o cadastro.');
    finally M.Free; end;
    B:=ParseBankJSON(FOriginal);
  end;
  FBook.Free; FBook:=B;
  A:=B.Find('accounts'); FList.Items.Clear;
  for I:=0 to A.Count-1 do begin
    R:=A.Item(I);
    if R.Flag('enabled') then S:='Ativa' else S:='Inativa';
    for J:=0 to High(Banks) do if Banks[J]=R.Get('bank') then S:=S+' | '+Labels[J];
    FList.Items.Add(S+' | '+R.Get('name')+' ['+R.Get('id')+']');
  end;
  if Index>=A.Count then Index:=A.Count-1;
  LoadRow(Index);
end;

function TAccountEditor.Discard:Boolean;
begin
  Result:=not FDirty;
  if not Result then Result:=MessageDlg('Descartar altera'#231#245'es ainda n'#227'o salvas?',
    mtConfirmation,[mbYes,mbNo],0)=mrYes;
end;

procedure TAccountEditor.SelectRow(Sender:TObject);
var N:Integer;
begin
  if FLoading then Exit;
  N:=FList.ItemIndex;
  if Sender=FNew then N:=-1 else if N=FIndex then Exit;
  if Discard then LoadRow(N) else FList.ItemIndex:=FIndex;
end;

procedure TAccountEditor.QueryClose(Sender:TObject; var CanClose:Boolean);
begin
  CanClose:=False;
  if not FBusy then CanClose:=Discard;
end;

function Explain(const Reason:string):string;
begin
  Result:=Reason;
  if Pos('VARIAVEL_INVALIDA ',Reason)=1 then begin
    Result:='Confira a vari'#225'vel na aba Credenciais. Use o nome, sem o valor.';
    if Pos('token_env',Reason)>0 then Result:='Preencha o nome da vari'#225'vel do token na aba Credenciais.'
    else if Pos('client_env',Reason)>0 then Result:='Preencha a vari'#225'vel Client ID na aba Credenciais.'
    else if Pos('secret_env',Reason)>0 then Result:='Preencha a vari'#225'vel Client Secret na aba Credenciais.'
    else if Pos('app_key_env',Reason)>0 then Result:='Preencha a vari'#225'vel da chave de aplica'#231#227'o do BB.';
  end
  else if Reason='CADASTRO_INVALIDO' then Result:='Informe o identificador e o apelido da conta.'
  else if Reason='CONTA_DUPLICADA' then Result:='O identificador j'#225' existe. Escolha outro para esta conta.'
  else if Reason='CERTIFICADO_AUSENTE' then Result:='Confira o caminho do certificado na aba Credenciais.'
  else if Reason='CREDENCIAL_AUSENTE' then Result:='Uma vari'#225'vel de credencial est'#225' vazia ou inacess'#237'vel neste processo.'
  else if Reason='SELECIONE_UM_MEIO' then Result:='Escolha ao menos um meio de cobran'#231'a no Cadastro.'
  else if Reason='CONTA_OU_MEIO_INDISPONIVEL' then Result:='Confira as contas padr'#227'o. Um meio selecionado ficou indispon'#237'vel.'
  else if Reason='CHAVE_PIX_AUSENTE' then Result:='Informe a chave Pix na aba Credenciais.'
  else if Reason='ROTA_INVALIDA' then Result:='Meio indispon'#237'vel para este provedor ou ambiente.'
  else if Reason='CADASTRO_ALTERADO_REABRA' then Result:='O arquivo mudou em outra janela. Reabra o cadastro para atualizar.';
end;

procedure TAccountEditor.SaveClick(Sender:TObject);
var B:TBankNode; Index:Integer;
begin
  try
    if (Environment='live') and (MessageDlg('Salvar as configura'#231#245'es de produ'#231#227'o? As contas habilitadas poder'#227'o receber cobran'#231'as reais.',
      mtWarning,[mbYes,mbNo],0)<>mrYes) then Exit;
    if not FEnabled.Checked and (FIndex>=0) and FBook.Find('accounts').Item(FIndex).Flag('enabled') then
      if MessageDlg('Desativar a conta '+FId.Text+'? Os meios que a utilizam como padr'#227'o ficar'#227'o bloqueados.',
        mtConfirmation,[mbYes,mbNo],0)<>mrYes then Exit;
    B:=Draft;
    try
      Index:=FIndex;
      if Index<0 then Index:=B.Find('accounts').Count-1;
      FManager.SaveAccounts(B.JSON,FOriginal);
      FSaved:=True;
      FDirty:=False;
    finally B.Free; end;
    Reload(Index);
    Status('Cadastro e contas padr'#227'o salvos. A configura'#231#227'o foi aplicada ao gerenciador.');
  except
    on E:Exception do Status(Explain(E.Message),True);
  end;
end;

procedure TAccountEditor.SetBusy(Value:Boolean);
begin
  FBusy:=Value;
  FPages.Enabled:=not Value; FList.Enabled:=not Value;
  FNew.Enabled:=not Value; FValidate.Enabled:=not Value;
  FTest.Enabled:=not Value; FSave.Enabled:=not Value;
end;

procedure TAccountEditor.CheckClick(Sender:TObject);
var R:TBankNode; Worker:TConnectionTest; Msg:string;
begin
  try
    R:=Row;
    try
      FManager.CheckAccount(R.JSON,Environment,False);
      if Sender=FValidate then begin
        Status('Cadastro v'#225'lido localmente. Para verificar o acesso ao provedor, use Testar conex'#227'o.');
        Exit;
      end;
      Msg:='Testar '+FBank.Text+' em '+FMode.Text+' sem emitir cobran'#231'as?';
      if FFields[9].Enabled then Msg:=Msg+#13#10+'Confirme o destino das credenciais: '+FFields[9].Text;
      if MessageDlg(Msg,mtConfirmation,[mbYes,mbNo],0)<>mrYes then Exit;
      Worker:=TConnectionTest.Create(True);
      Worker.Environment:=Environment; Worker.RowJSON:=R.JSON;
      Worker.FreeOnTerminate:=True;
      Worker.OnTerminate:=Finished;
      SetBusy(True);
      Status('Verificando acesso ao provedor...');
      {$IFDEF UNICODE}
      {$IFNDEF VER200}
      Worker.Start;
      {$ELSE}
      Worker.Resume;
      {$ENDIF}
      {$ELSE}
      Worker.Resume;
      {$ENDIF}
    finally R.Free; end;
  except
    on E:Exception do begin SetBusy(False); Status(Explain(E.Message),True); end;
  end;
end;

procedure TAccountEditor.Finished(Sender:TObject);
var S:string;
begin
  SetBusy(False);
  S:=TConnectionTest(Sender).Failure;
  if S='' then Status('Acesso confirmado. O teste n'#227'o valida a libera'#231#227'o de todos os meios pelo banco.')
  else Status('Teste sem confirma'#231#227'o de acesso. '+S,True);
end;

function RunAccountEditor(Manager:TComponent):Boolean;
var Editor:TAccountEditor;
begin
  Editor:=TAccountEditor.CreateFor(Manager as TArgwsBankingManager);
  try Editor.ShowModal; Result:=Editor.FSaved; finally Editor.Free; end;
end;

procedure TestAccountEditor;
var Manager:TArgwsBankingManager; Editor:TAccountEditor; B:TBankNode; Unique:TGUID; I:Integer;
begin
  Manager:=TArgwsBankingManager.Create(nil);
  try
    CreateGUID(Unique);
    Manager.AccountsFile:=ParamStr(0)+GUIDToString(Unique)+'.selftest.json';
    if FileExists(Manager.AccountPath) then raise Exception.Create('Arquivo de teste ja existe');
    Editor:=TAccountEditor.CreateFor(Manager);
    try
      for I:=0 to High(Banks) do begin
        Editor.FBank.ItemIndex:=I; Editor.BankChange(Editor.FBank);
        if Editor.BankCode<>Banks[I] then raise Exception.Create('Provedor');
      end;
      Editor.FBank.ItemIndex:=0; Editor.BankChange(Editor.FBank);
      Editor.FId.Text:='matriz'; Editor.FNameEdit.Text:='Matriz';
      Editor.FFields[0].Text:='ASAAS_TEST_TOKEN'; Editor.FEnabled.Checked:=True;
      Editor.FRoutes[0].ItemIndex:=1;
      Editor.RefreshDefaults;
      Editor.FChoice[0].ItemIndex:=1;
      Editor.DefaultChange(Editor.FChoice[0]);
      B:=Editor.Draft;
      try
        if B.Get('defaults.pix')<>'matriz' then raise Exception.Create('Padrao');
        Manager.CheckAccount(B.Find('accounts').Item(0).JSON,'sandbox',False);
      finally B.Free; end;
      Editor.SaveClick(nil);
      if not Editor.FSaved then raise Exception.Create(Editor.FStatus.Caption);
      Editor.LoadRow(-1);
      Editor.FId.Text:='filial'; Editor.FNameEdit.Text:='Filial';
      Editor.FFields[0].Text:='ASAAS_FILIAL_TOKEN'; Editor.FEnabled.Checked:=True;
      Editor.FRoutes[1].ItemIndex:=1; Editor.RefreshDefaults;
      Editor.FChoice[1].ItemIndex:=1; Editor.DefaultChange(Editor.FChoice[1]);
      Editor.SaveClick(nil);
      Manager.LoadAccounts;
      if (Manager.ResolveAccount('pix')<>'matriz') or (Manager.ResolveAccount('boleto')<>'filial') then
        raise Exception.Create('Roteamento');
    finally
      Editor.Free;
      if FileExists(Manager.AccountPath) then DeleteFile(Manager.AccountPath);
      if DirectoryExists(Manager.AccountPath+'.data') then RemoveDir(Manager.AccountPath+'.data');
    end;
  finally Manager.Free; end;
end;
end.
