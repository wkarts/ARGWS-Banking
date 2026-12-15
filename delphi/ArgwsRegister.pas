unit ArgwsRegister;
interface
procedure Register;
implementation
uses Classes, ArgwsBanking;
procedure Register;
begin
  RegisterComponents('ARGWS', [TArgwsBanking]);
end;
end.
