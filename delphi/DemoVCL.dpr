program DemoVCL;
uses
  SysUtils, Forms, ArgwsBanking, ArgwsAccountEditor, ArgwsAccountsForm, ArgwsDemoForm in 'ArgwsDemoForm.pas' {BankingDemo};
var
  BankingDemo: TBankingDemo;
  AccountsDemo: TAccountsDemo;
  LogFile:TextFile;
begin
  if SameText(ParamStr(1), '/selftest') then begin
    try
      Application.Initialize;
      TestAccountEditor;
      BankingDemo := TBankingDemo.Create(nil);
      try BankingDemo.SelfTest; finally BankingDemo.Free; end;
      AccountsDemo:=TAccountsDemo.Create(nil);
      try AccountsDemo.SelfTest; finally AccountsDemo.Free; end;
    except
      on E: Exception do begin
        if IsConsole then Writeln(E.Message);
        try
          AssignFile(LogFile,ParamStr(0)+'.log');
          Rewrite(LogFile);
          try Writeln(LogFile,E.ClassName+' '+E.Message); finally CloseFile(LogFile); end;
        except
          { Preserve the original failure when logging is unavailable. }
        end;
        ExitCode := 1;
      end;
    end;
  end else begin
    Application.Initialize;
    Application.Title := 'Simulador banc'#225'rio';
    Application.CreateForm(TBankingDemo, BankingDemo);
    Application.Run;
  end;
end.
