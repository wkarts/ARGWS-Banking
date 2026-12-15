unit ArgwsDemoForm;

interface
uses Classes, SysUtils, Controls, Forms, StdCtrls, ExtCtrls, Graphics,
     Clipbrd, ArgwsBanking, ArgwsJson;
type
  TBankingDemo = class(TForm)
    TopBar: TPanel;
    TitleLabel: TLabel;
    DemoLabel: TLabel;
    ProviderLabel: TLabel;
    ProviderBox: TComboBox;
    OpLabel: TLabel;
    OpBox: TComboBox;
    InputLabel: TLabel;
    OutputLabel: TLabel;
    InputBox: TMemo;
    OutputBox: TMemo;
    RunButton: TButton;
    ResetButton: TButton;
    CopyButton: TButton;
    AccountsButton:TButton;
    Feedback: TLabel;
    KeyLabel: TLabel;
    KeyBox: TEdit;
    Bank: TArgwsBanking;
    procedure AccountsClick(Sender:TObject);
    procedure FormCreate(Sender: TObject);
    procedure FormDestroy(Sender: TObject);
    procedure ProviderChange(Sender: TObject);
    procedure OpChange(Sender: TObject);
    procedure RunClick(Sender: TObject);
    procedure CopyClick(Sender: TObject);
    procedure BankAfter(Sender: TObject; const Operation: string);
    procedure BankError(Sender: TObject; const Operation, ErrorText: string; Status: Integer);
  private
    Samples: TBankNode;
    function CurrentIndex: Integer;
    function InvokeDemo: string;
  public
    procedure SelfTest;
  end;

implementation
{$R *.dfm}
{$I Argws.Examples.inc}

function Pretty(Node:TBankNode; Depth:Integer):string;
var I:Integer; Prefix:string;
begin
  if not (Node.Kind in [bkObject,bkArray]) or (Node.Count=0) then begin
    Result:=Node.JSON; Exit;
  end;
  Prefix:=StringOfChar(' ',2*Depth);
  if Node.Kind=bkObject then Result:='{' else Result:='[';
  for I:=0 to Node.Count-1 do begin
    if I>0 then Result:=Result+',';
    Result:=Result+#13#10+Prefix+'  ';
    if Node.Kind=bkObject then Result:=Result+JsonQuote(Node.Key(I))+': ';
    Result:=Result+Pretty(Node.Item(I),Depth+1);
  end;
  Result:=Result+#13#10+Prefix;
  if Node.Kind=bkObject then Result:=Result+'}' else Result:=Result+']';
end;

function ProviderName(const K:string):string;
begin
  Result:=K;
  if K='local' then Result:='Recursos locais'
  else if K='pix' then Result:='Pix multibanco'
  else if K='efi_contas' then Result:='Ef'+#237+' | Contas'
  else if K='efi_pix' then Result:='Ef'+#237+' | Pix'
  else if K='pluggy' then Result:='Open Finance | Pluggy'
  else if K='pagbank' then Result:='PagBank'
  else if K='asaas' then Result:='Asaas'
  else if K='mercado_pago' then Result:='Mercado Pago'
  else if K='inter_cobranca' then Result:='Inter | Boleto'
  else if K='cora' then Result:='Cora';
end;

procedure TBankingDemo.AccountsClick(Sender:TObject);
var Manager:TArgwsBankingManager;
begin
  Manager:=TArgwsBankingManager.Create(nil);
  try Manager.EditAccounts; finally Manager.Free; end;
end;

procedure TBankingDemo.FormCreate(Sender:TObject);
var I:Integer; P:string;
begin
  Samples:=ParseBankJSON(ExamplesJSON);
  ProviderBox.Items.Add('Todos os provedores');
  for I:=0 to Samples.Count-1 do begin
    P:=ProviderName(Samples.Item(I).Get('adaptador'));
    if ProviderBox.Items.IndexOf(P)<0 then ProviderBox.Items.Add(P);
  end;
  ProviderBox.ItemIndex:=0;
  ProviderChange(nil);
end;

procedure TBankingDemo.FormDestroy(Sender:TObject);
begin Samples.Free; end;

procedure TBankingDemo.ProviderChange(Sender:TObject);
var I:Integer;
begin
  OpBox.Clear;
  for I:=0 to Samples.Count-1 do
    if (ProviderBox.ItemIndex=0) or (ProviderBox.Text=ProviderName(Samples.Item(I).Get('adaptador'))) then
      OpBox.Items.Add(Samples.Item(I).Get('delphi'));
  OpBox.ItemIndex:=0;
  OpChange(nil);
end;

function TBankingDemo.CurrentIndex:Integer;
var I:Integer;
begin
  for I:=0 to Samples.Count-1 do
    if Samples.Item(I).Get('delphi')=OpBox.Text then begin Result:=I; Exit; end;
  raise Exception.Create('Selecione uma opera'+#231+#227+'o.');
end;

procedure TBankingDemo.OpChange(Sender:TObject);
var Item,J:TBankNode; Id:TGUID; I:Integer;
begin
  if OpBox.ItemIndex<0 then Exit;
  I:=CurrentIndex;
  Item:=Samples.Item(I);
  InputBox.Text:=Pretty(Item.Find('dados'),0);
  if (Samples.Key(I)='pagar_boleto') and (Bank.Mode='demo') then begin
    J:=ParseBankJSON(Bank.ConsultarCodigo('{"codigo":'+JsonQuote(Item.Get('dados.codigo'))+'}'));
    try
      InputBox.Text:=StringReplace(InputBox.Text,StringOfChar('0',64),J.Get('resumo.comprovacao'),[]);
    finally J.Free; end;
  end;
  KeyBox.Enabled:=Item.Flag('escrita');
  KeyBox.Clear;
  if KeyBox.Enabled then begin
    CreateGUID(Id);
    KeyBox.Text:=Copy(GUIDToString(Id),2,36);
  end;
  OutputBox.Clear;
  CopyButton.Enabled:=False;
  Feedback.Font.Color:=$00675440;
  Feedback.Caption:=ProviderName(Item.Get('adaptador'))+'    /    '+IntToStr(OpBox.Items.Count)+' opera'+#231+#245+'es no filtro';
end;

function TBankingDemo.InvokeDemo:string;
begin
  if Bank.Mode<>'demo' then raise Exception.Create('Este exemplo aceita somente o modo demo.');
  Result:=Bank.Execute(Samples.Key(CurrentIndex),InputBox.Text,KeyBox.Text);
end;

procedure TBankingDemo.RunClick(Sender:TObject);
var J:TBankNode;
begin
  OutputBox.Clear;
  CopyButton.Enabled:=False;
  try
    J:=ParseBankJSON(InvokeDemo);
    try OutputBox.Text:=Pretty(J,0); finally J.Free; end;
    CopyButton.Enabled:=True;
  except
    on E:Exception do begin
      Feedback.Font.Color:=clMaroon;
      Feedback.Caption:='Confira os dados da simula'+#231+#227+'o.';
      OutputBox.Text:=E.Message;
    end;
  end;
end;

procedure TBankingDemo.CopyClick(Sender:TObject);
begin
  Clipboard.AsText:=OutputBox.Text;
  Feedback.Caption:='Resposta copiada.';
end;

procedure TBankingDemo.BankAfter(Sender:TObject;const Operation:string);
begin
  Feedback.Font.Color:=clGreen;
  Feedback.Caption:='Simula'+#231+#227+'o conclu'+#237+'da    /    '+Operation;
end;

procedure TBankingDemo.BankError(Sender:TObject;const Operation,ErrorText:string;Status:Integer);
begin
  Feedback.Font.Color:=clMaroon;
  Feedback.Caption:=Operation+'  '+IntToStr(Status)+'  '+ErrorText;
end;

procedure TBankingDemo.SelfTest;
var I:Integer; J:TBankNode;
begin
  if (OpBox.Items.Count=0) or (OpBox.Items.Count<>Samples.Count) then raise Exception.Create('Catalogo VCL');
  for I:=0 to Samples.Count-1 do begin
    OpBox.ItemIndex:=I;
    OpChange(nil);
    J:=ParseBankJSON(InvokeDemo);
    try
      if (J.Get('ambiente')<>'demo') or (J.Get('operacao')<>Samples.Key(I)) then raise Exception.Create(Samples.Key(I));
    finally J.Free; end;
  end;
end;
end.
