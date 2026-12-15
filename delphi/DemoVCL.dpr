program DemoVCL;
uses
  SysUtils, Forms, ArgwsBanking, ArgwsDemoForm in 'ArgwsDemoForm.pas' {BankingDemo};
var
  BankingDemo: TBankingDemo;
begin
  if SameText(ParamStr(1), '/selftest') then begin
    try
      Application.Initialize;
      BankingDemo := TBankingDemo.Create(nil);
      try BankingDemo.SelfTest; finally BankingDemo.Free; end;
    except
      on E: Exception do begin
        if IsConsole then Writeln(E.Message);
        ExitCode := 1;
      end;
    end;
  end else begin
    Application.Initialize;
    Application.Title := 'ARGWS Banking';
    Application.CreateForm(TBankingDemo, BankingDemo);
    Application.Run;
  end;
end.
