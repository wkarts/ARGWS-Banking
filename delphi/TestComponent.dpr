program TestComponent;
{$APPTYPE CONSOLE}
uses SysUtils, Classes, ArgwsBanking, ArgwsJson;
type
  TObserver = class
    Started,Completed,Failed:Integer;
    procedure BeforeOp(Sender:TObject; const Operation:string);
    procedure AfterOp(Sender:TObject; const Operation:string);
    procedure ErrorOp(Sender:TObject; const Operation,ErrorText:string; Status:Integer);
  end;
procedure TObserver.BeforeOp(Sender:TObject; const Operation:string);
begin Inc(Started); end;
procedure TObserver.AfterOp(Sender:TObject; const Operation:string);
begin Inc(Completed); end;
procedure TObserver.ErrorOp(Sender:TObject; const Operation,ErrorText:string; Status:Integer);
begin Inc(Failed); end;
procedure Require(Ok:Boolean; const Msg:string);
begin if not Ok then raise Exception.Create(Msg); end;
var B:TArgwsBanking; O:TObserver; J:TBankNode; S:string;
begin
  B:=TArgwsBanking.Create(nil);
  O:=TObserver.Create;
  try
    B.OnBeforeExecute:=O.BeforeOp;
    B.OnAfterExecute:=O.AfterOp;
    B.OnError:=O.ErrorOp;
    Require(B.Mode='demo','Mode');
    J:=ParseBankJSON(B.Execute('asaas_qr_pix','{"id":"id123"}'));
    try Require(J.Get('resumo.copia_cola')='SIMULADO-SEM-VALOR','Pix');
    finally J.Free; end;
    try B.Execute('inexistente','{}'); except on E:EArgwsBanking do Require(E.Status=403,'Status'); end;
    Require((O.Started=2) and (O.Completed=1) and (O.Failed=1),'Eventos');
    S:='{"profile":"teste","directory":".","mode":"sandbox","scopes":["cobrar","ler"],"providers":{"pix":{"provider":"inter"}}}';
    B.Configure(S);
    Require((B.PixProvider='inter') and B.SupportsOperation('cobrar_pix'),'Inter');
    Require(not B.SupportsOperation('qr_pix'),'Vazamento de capacidade da Efi');
    Require(not B.SupportsOperation('cora_boleto'),'Cora sem perfil');
    Writeln('Eventos e selecao de banco OK');
  finally O.Free; B.Free; end;
end.
