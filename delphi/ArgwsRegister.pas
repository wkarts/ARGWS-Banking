unit ArgwsRegister;
interface
procedure Register;
implementation
{$R ArgwsPalette.dcr}
uses Classes, DesignIntf, DesignEditors, ArgwsBanking, ArgwsDemoForm, ArgwsAccountsForm;

type
  TBankEditor = class(TComponentEditor)
  public
    procedure Edit; override;
    function GetVerbCount: Integer; override;
    function GetVerb(Index: Integer): string; override;
    procedure ExecuteVerb(Index: Integer); override;
  end;

procedure TBankEditor.Edit;
var Demo:TBankingDemo;
begin
  if Component is TArgwsBankingManager then begin
    TArgwsBankingManager(Component).EditAccounts;
    Exit;
  end;
  Demo:=TBankingDemo.Create(nil);
  try Demo.ShowModal; finally Demo.Free; end;
end;

function TBankEditor.GetVerbCount:Integer;
begin Result:=2; end;
function TBankEditor.GetVerb(Index:Integer):string;
begin
  if Index=1 then Result:='Simular cobrancas com contas ficticias'
  else if Component is TArgwsBankingManager then Result:='Gerenciar contas e meios de cobranca...'
  else Result:='Abrir simulador banc'#225'rio';
end;
procedure TBankEditor.ExecuteVerb(Index:Integer);
var Accounts:TAccountsDemo;
begin
  if Index=0 then Edit
  else if Index=1 then begin
    Accounts:=TAccountsDemo.Create(nil);
    try Accounts.ShowModal; finally Accounts.Free; end;
  end;
end;
procedure Register;
begin
  RegisterComponents('ARGWS', [TArgwsBanking, TArgwsBankingManager]);
  RegisterComponentEditor(TArgwsBankingManager,TBankEditor);
  RegisterComponentEditor(TArgwsBanking, TBankEditor);
end;
end.
