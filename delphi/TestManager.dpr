program TestManager;
{$APPTYPE CONSOLE}
uses SysUtils, ArgwsBanking, ArgwsJson;
const
  Routes='{"pix":"asaas_cobrar","boleto":"asaas_cobrar","credito":"asaas_cobrar"}';
  Data='{"referencia":"FAT001","descricao":"Teste","valor_centavos":1500,"cliente_id":"cus_123","vencimento":"2030-01-01"}';
  Key='empresa-teste-0001';
var M:TArgwsBankingManager; R:TBankNode;
procedure Reject(const Code:string);
begin
  try M.Charge('pix',Data,Key);
  except on E:EArgwsBanking do begin if E.Message=Code then Exit; raise; end; end;
  raise Exception.Create(Code);
end;
begin
  M:=TArgwsBankingManager.Create(nil);
  try
    M.RegisterAccount('asaas1',Routes);
    M.RegisterAccount('asaas2',Routes);
    M.RegisterAccount('cora','{"boleto":"cora_boleto"}');
    Reject('INFORME_A_CONTA');
    M.SetDefault('pix','asaas1');
    R:=ParseBankJSON(M.Charge('pix',Data,Key));
    try if R.Get('conta')<>'asaas1' then raise Exception.Create('conta'); finally R.Free; end;
    M.SetEnabled('asaas1',False);
    Reject('CONTA_OU_MEIO_INDISPONIVEL');
    M.SetDefault('pix','asaas2');
    Reject('CHAVE_VINCULADA_A_OUTRA_ROTA');
    M.SetEnabled('asaas1',True);
    R:=ParseBankJSON(M.Charge('pix',Data,Key,'asaas1'));
    try if not R.Flag('repetida') then raise Exception.Create('repeticao'); finally R.Free; end;
    Writeln('Multicontas OK');
  finally M.Free; end;
end.
