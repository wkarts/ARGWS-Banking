program DemoBanking;
{$APPTYPE CONSOLE}
uses
  SysUtils, ArgwsBanking;
var
  Bank: TArgwsBanking;
  Id: TGUID;
  Key: string;
begin
  Bank := TArgwsBanking.Create(nil);
  try
    try
      Writeln(Bank.Bancos('{}'));
      CreateGUID(Id);
      Key := Copy(GUIDToString(Id), 2, 36);
      Writeln(Bank.CobrarCredito('{"referencia":"PED-001","descricao":"Mensalidade","valor_centavos":15990,"parcelas":3}', Key));
      Writeln(Bank.CobrarDebito('{"referencia":"PED-002","descricao":"Mensalidade","valor_centavos":15990}', Key + '-D'));
      Writeln(Bank.LinkBoleto('{"referencia":"PED-003","descricao":"Mensalidade","valor_centavos":15990}', Key + '-B'));
    except
      on E: Exception do
      begin
        Writeln(E.Message);
        ExitCode := 1;
      end;
    end;
  finally
    Bank.Free;
  end;
end.
