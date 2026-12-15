{ Static BR Code. A valid payload is not proof of payment. }
function ValidPixKey(const S:string):Boolean;
const LowerChars='abcdefghijklmnopqrstuvwxyz0123456789';
var I,P:Integer; Domain,Part:string;
begin
  Result:=False;
  if (Length(S)<1) or (Length(S)>77) then Exit;
  if S[1]='+' then begin
    if Length(S)<3 then Exit;
    Result:=Fits(Copy(S,2,MaxInt),Digits,2,15) and (S[2]<>'0');
    Exit;
  end;
  if Fits(S,Digits,11,11) or (Fits(S,Digits+Upper,14,14) and Fits(Copy(S,13,2),Digits,2,2)) then
  begin Result:=True; Exit; end;
  P:=Pos('@',S);
  if P>0 then begin
    if not Fits(Copy(S,1,P-1),LowerChars+'.!#$''*+/=?^_'+#96+'{|}~-',1,75) then Exit;
    Domain:=Copy(S,P+1,MaxInt)+'.';
    while Domain<>'' do begin
      P:=Pos('.',Domain);
      Part:=Copy(Domain,1,P-1);
      if not Fits(Part,LowerChars+'-',1,63) then Exit;
      if (Part[1]='-') or (Part[Length(Part)]='-') then Exit;
      Delete(Domain,1,P);
    end;
    Result:=True; Exit;
  end;
  if Length(S)<>36 then Exit;
  for I:=1 to 36 do
    if I in [9,14,19,24] then begin if S[I]<>'-' then Exit; end
    else if Pos(S[I],Digits+'abcdef')=0 then Exit;
  Result:=True;
end;

function PixLabel(const Value,Error:string; Limit:Integer):string;
var W:WideString; I,N:Integer; C:Char;
begin
  W:=WideString(Value);
  Result:='';
  for I:=1 to Length(W) do begin
    N:=Ord(W[I]);
    case N of
      192..196,224..228: C:='A';
      200..203,232..235: C:='E';
      204..207,236..239: C:='I';
      210..214,242..246: C:='O';
      217..220,249..252: C:='U';
      199,231: C:='C';
      209,241: C:='N';
      221,253: C:='Y';
      97..122: C:=Char(N-32);
    else
      Check((N>=32) and (N<=126),Error);
      C:=Char(N);
    end;
    Result:=Result+C;
  end;
  Result:=Trim(Result);
  Check(Fits(Result,Digits+Upper+' .&''/()-',1,Limit),Error);
end;

constructor TArgwsPixLocal.Create(const ChavePix,Nome,Cidade:string);
begin
  inherited Create;
  Check(ValidPixKey(ChavePix),'CHAVE_PIX_INVALIDA');
  FKey:=ChavePix;
  FName:=PixLabel(Nome,'NOME_PIX_INVALIDO',25);
  FCity:=PixLabel(Cidade,'CIDADE_PIX_INVALIDA',15);
end;

function TArgwsPixLocal.CopiaCola(ValorCentavos:Int64; const TxId:string):string;
var I,J,Crc:Integer; Amount:string;
  function Field(const Tag,Value:string):string;
  begin Result:=Tag+Format('%.2d',[Length(Value)])+Value; end;
begin
  Check((ValorCentavos>=1) and (ValorCentavos<=999999999999),'VALOR_PIX_INVALIDO');
  Check(Fits(TxId,Alpha,1,25),'TXID_PIX_INVALIDO');
  Amount:=IntToStr(ValorCentavos div 100)+'.'+Format('%.2d',[Integer(ValorCentavos mod 100)]);
  Result:='000201'+Field('26','0014br.gov.bcb.pix'+Field('01',FKey))+
    '520400005303986'+Field('54',Amount)+'5802BR'+Field('59',FName)+Field('60',FCity)+
    Field('62',Field('05',TxId))+'6304';
  Crc:=$FFFF;
  for I:=1 to Length(Result) do begin
    Crc:=Crc xor (Ord(Result[I]) shl 8);
    for J:=1 to 8 do
      if (Crc and $8000)<>0 then Crc:=((Crc shl 1) xor $1021) and $FFFF
      else Crc:=(Crc shl 1) and $FFFF;
  end;
  Result:=Result+IntToHex(Crc,4);
end;
