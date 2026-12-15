unit ArgwsRegister;
interface
procedure Register;
implementation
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
var Demo:TBankingDemo; Accounts:TAccountsDemo;
begin
  if Component is TArgwsBankingManager then begin
    Accounts:=TAccountsDemo.Create(nil);
    try Accounts.ShowModal; finally Accounts.Free; end;
    Exit;
  end;
  Demo:=TBankingDemo.Create(nil);
  try Demo.ShowModal; finally Demo.Free; end;
end;

function TBankEditor.GetVerbCount:Integer;
begin Result:=1; end;
function TBankEditor.GetVerb(Index:Integer):string;
begin Result:='Abrir demonstracao VCL do ARGWS Banking'; end;
procedure TBankEditor.ExecuteVerb(Index:Integer);
begin if Index=0 then Edit; end;
procedure Register;
begin
  RegisterComponents('ARGWS', [TArgwsBanking, TArgwsBankingManager]);
  RegisterComponentEditor(TArgwsBankingManager,TBankEditor);
  RegisterComponentEditor(TArgwsBanking, TBankEditor);
end;
end.
