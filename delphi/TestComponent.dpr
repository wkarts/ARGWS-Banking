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
procedure TestStatic;
var Pix:TArgwsPixLocal; Code:string;
begin
  Pix:=TArgwsPixLocal.Create('loja@example.com','Loja S'+Char(227)+'o Jos'+Char(233),'S'+Char(227)+'o Paulo');
  try
    Code:=Pix.CopiaCola(15990,'PEDIDO123');
    Require(Code='00020126380014br.gov.bcb.pix0116loja@example.com5204000053039865406159.905802BR'+
      '5913LOJA SAO JOSE6009SAO PAULO62130509PEDIDO123630442AC','BR Code');
    try Pix.CopiaCola(1,'ID-1'); raise Exception.Create('txid invalido aceito');
    except on E:EArgwsBanking do Require(E.Message='TXID_PIX_INVALIDO','txid'); end;
    try Pix.CopiaCola(0,'ID1'); raise Exception.Create('zero aceito');
    except on E:EArgwsBanking do Require(E.Message='VALOR_PIX_INVALIDO','zero'); end;
  finally Pix.Free; end;
end;
var B:TArgwsBanking; O:TObserver; J:TBankNode; S:string;
begin
  TestStatic;
  B:=TArgwsBanking.Create(nil);
  B.PixRecebidos('{"inicio":"2026-01-01T00:00:00Z","fim":"2026-01-02T00:00:00Z","txid":"PEDIDO123"}');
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
