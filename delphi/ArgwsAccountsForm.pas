unit ArgwsAccountsForm;

interface
uses Classes, SysUtils, Forms, Controls, StdCtrls, Dialogs, Graphics,
     ArgwsBanking, ArgwsJson;

type
  TAccountsDemo = class(TForm)
    Manager:TArgwsBankingManager;
    TitleLabel,HintLabel,AccountLabel,ChannelLabel,TemplateLabel,ResultLabel,DefaultLabel:TLabel;
    AccountList:TListBox;
    TemplateBox,ChannelBox:TComboBox;
    AddButton,ToggleButton,DefaultButton,ChargeButton,AutoButton:TButton;
    LogBox:TMemo;
    procedure FormCreate(Sender:TObject);
    procedure FormDestroy(Sender:TObject);
    procedure AddClick(Sender:TObject);
    procedure ToggleClick(Sender:TObject);
    procedure DefaultClick(Sender:TObject);
    procedure ChargeClick(Sender:TObject);
    procedure SelectAccount(Sender:TObject);
    procedure ChannelChange(Sender:TObject);
  private
    Entries, Samples:TBankNode;
    Defaults:TStringList;
    procedure Reload(Index:Integer);
    function Current:TBankNode;
  public
    procedure SelfTest;
  end;

implementation
{$R *.dfm}
{$I Argws.Examples.inc}

const
  Templates:array[0..5] of string=(
    '{"pix":"asaas_cobrar","boleto":"asaas_cobrar","credito":"asaas_cobrar"}',
    '{"credito":"cobrar_credito","debito":"cobrar_debito","boleto":"emitir_boleto"}',
    '{"pix":"cobrar_pix","boleto":"inter_boleto"}',
    '{"boleto":"cora_boleto"}',
    '{"checkout":"mercado_pago_checkout"}',
    '{"pix":"cobrar_pix"}');

procedure TAccountsDemo.FormCreate(Sender:TObject);
begin
  Defaults:=TStringList.Create;
  Samples:=ParseBankJSON(ExamplesJSON);
  Manager.RegisterAccount('asaas-matriz',Templates[0]);
  Manager.RegisterAccount('asaas-filial',Templates[0]);
  Manager.RegisterAccount('inter-01',Templates[2]);
  Manager.RegisterAccount('pagbank-01',Templates[1]);
  Manager.RegisterAccount('cora-01',Templates[3], '', False);
  Manager.RegisterAccount('mp-01',Templates[4]);
  TemplateBox.ItemIndex:=0;
  Reload(0);
end;

procedure TAccountsDemo.FormDestroy(Sender:TObject);
begin Entries.Free; Samples.Free; Defaults.Free; end;

function TAccountsDemo.Current:TBankNode;
begin Result:=Entries.Item(AccountList.ItemIndex); end;

procedure TAccountsDemo.Reload(Index:Integer);
var I:Integer; Prefix:string;
begin
  FreeAndNil(Entries);
  Entries:=ParseBankJSON(Manager.Accounts);
  AccountList.Clear;
  for I:=0 to Entries.Count-1 do begin
    if Entries.Item(I).Flag('enabled') then Prefix:='Ativa    ' else Prefix:='Inativa  ';
    AccountList.Items.Add(Prefix+' |  '+Entries.Item(I).Get('id'));
  end;
  AccountList.ItemIndex:=Index;
  SelectAccount(nil);
end;

procedure TAccountsDemo.SelectAccount(Sender:TObject);
var Routes:TBankNode; I:Integer;
begin
  if AccountList.ItemIndex<0 then Exit;
  Routes:=Current.Find('routes');
  ChannelBox.Clear;
  for I:=0 to Routes.Count-1 do ChannelBox.Items.Add(Routes.Key(I));
  ChannelBox.ItemIndex:=0;
  ChargeButton.Enabled:=Current.Flag('enabled');
  DefaultButton.Enabled:=ChargeButton.Enabled;
  if ChargeButton.Enabled then ToggleButton.Caption:='Desativar conta'
  else ToggleButton.Caption:='Ativar conta';
  ChannelChange(nil);
end;

procedure TAccountsDemo.ChannelChange(Sender:TObject);
var Id:string;
begin
  Id:=Defaults.Values[ChannelBox.Text];
  if Id='' then Id:='nenhuma';
  DefaultLabel.Caption:='Conta padr'+#227+'o para '+ChannelBox.Text+': '+Id;
end;

procedure TAccountsDemo.AddClick(Sender:TObject);
var Id:string;
begin
  Id:=Trim(InputBox('Cadastrar conta de teste','Identificador sem espa'+#231+'os','conta-'+IntToStr(Entries.Count+1)));
  if Id='' then Exit;
  try
    Manager.RegisterAccount(Id,Templates[TemplateBox.ItemIndex]);
    Reload(Entries.Count);
  except on E:Exception do LogBox.Lines.Add(E.Message); end;
end;

procedure TAccountsDemo.ToggleClick(Sender:TObject);
begin
  Manager.SetEnabled(Current.Get('id'),not Current.Flag('enabled'));
  Reload(AccountList.ItemIndex);
end;

procedure TAccountsDemo.DefaultClick(Sender:TObject);
begin
  Manager.SetDefault(ChannelBox.Text,Current.Get('id'));
  Defaults.Values[ChannelBox.Text]:=Current.Get('id');
  ChannelChange(nil);
end;

procedure TAccountsDemo.ChargeClick(Sender:TObject);
var I:Integer; Id,K,Op,Selected,Response:string; Item,Data:TBankNode; Guid:TGUID;
begin
  try
    K:=ChannelBox.Text;
    Id:=Current.Get('id');
    Selected:=Id;
    if Sender=AutoButton then begin
      Selected:='';
      Id:=Defaults.Values[K];
      if Id='' then raise Exception.Create('Defina uma conta padrao para este meio.');
    end;
    Op:='';
    for I:=0 to Entries.Count-1 do begin
      Item:=Entries.Item(I);
      if Item.Get('id')=Id then Op:=Item.Get('routes.'+K);
    end;
    if Samples.Find(Op)=nil then raise Exception.Create('Operacao indisponivel');
    Data:=Samples.Find(Op).Find('dados').Dup;
    try
      if Op='asaas_cobrar' then begin
        if K='credito' then Data.Find('meio').Text:='CREDIT_CARD';
        if K='boleto' then Data.Find('meio').Text:='BOLETO';
      end;
      CreateGUID(Guid);
      Response:=Manager.Charge(K,Data.JSON,Copy(GUIDToString(Guid),2,36),Selected);
      LogBox.Lines.Add(Id+' / '+K+' / '+Op);
      LogBox.Lines.Add(Response);
      LogBox.Lines.Add('');
    finally Data.Free; end;
  except on E:Exception do LogBox.Lines.Add('Falha: '+E.Message); end;
end;

procedure TAccountsDemo.SelfTest;
begin
  DefaultClick(nil);
  AccountList.ItemIndex:=1;
  SelectAccount(nil);
  ChargeClick(AutoButton);
  ChargeClick(ChargeButton);
  if (Pos('"conta":"asaas-matriz"',LogBox.Text)=0) or
     (Pos('"conta":"asaas-filial"',LogBox.Text)=0) then raise Exception.Create('Multicontas VCL');
end;
end.
