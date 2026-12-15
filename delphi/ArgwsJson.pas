unit ArgwsJson;

interface

uses Classes, SysUtils;

type
  TBankKind = (bkObject, bkArray, bkString, bkNumber, bkBool, bkNull);
  TBankNode = class
  private
    Keys: TStringList;
    Children: TList;
  public
    Kind: TBankKind;
    Text: string;
    constructor Create(AKind: TBankKind; const AText: string = '');
    destructor Destroy; override;
    function Count: Integer;
    function Key(I: Integer): string;
    function Item(I: Integer): TBankNode;
    function Find(const Name: string): TBankNode;
    function Path(const Names: string): TBankNode;
    function Get(const Names: string; const Fallback: string=''): string;
    function Number(const Names: string; Fallback: Int64=0): Int64;
    function Flag(const Names: string): Boolean;
    function Contains(const S: string): Boolean;
    procedure Put(const Name: string; Child: TBankNode);
    procedure Str(const Name,S: string);
    procedure Num(const Name,S: string);
    procedure Bool(const Name: string; B: Boolean);
    function JSON: string;
    function Dup: TBankNode;
  end;

function ParseBankJSON(const S: string): TBankNode;
function JsonQuote(const S: string): string;
function BankHash(const S: string): string;
function BankBase64(const S: string): string;
function BankEscape(const S: string): string;

implementation

constructor TBankNode.Create(AKind: TBankKind; const AText: string);
begin
  inherited Create;
  Kind:=AKind;
  Text:=AText;
  Children:=TList.Create;
  Keys:=TStringList.Create;
end;

destructor TBankNode.Destroy;
var I: Integer;
begin
  if Children<>nil then for I:=0 to Children.Count-1 do TObject(Children[I]).Free;
  Children.Free;
  Keys.Free;
  inherited;
end;

function TBankNode.Count: Integer;
begin Result:=Children.Count; end;
function TBankNode.Key(I: Integer): string;
begin Result:=Keys[I]; end;
function TBankNode.Item(I: Integer): TBankNode;
begin Result:=TBankNode(Children[I]); end;

function TBankNode.Find(const Name: string): TBankNode;
var I: Integer;
begin
  Result:=nil;
  for I:=0 to Count-1 do if Keys[I]=Name then
  begin Result:=Item(I); Exit; end;
end;

function TBankNode.Path(const Names: string): TBankNode;
var I: Integer;
begin
  I:=Pos('.',Names);
  if I=0 then Result:=Find(Names)
  else begin
    Result:=Find(Copy(Names,1,I-1));
    if Result<>nil then Result:=Result.Path(Copy(Names,I+1,MaxInt));
  end;
end;

function TBankNode.Get(const Names: string; const Fallback: string): string;
var N: TBankNode;
begin
  N:=Path(Names);
  if (N=nil) or (N.Kind=bkNull) then Result:=Fallback else Result:=N.Text;
end;

function TBankNode.Number(const Names: string; Fallback: Int64): Int64;
begin Result:=StrToInt64Def(Get(Names),Fallback); end;

function TBankNode.Flag(const Names: string): Boolean;
var N: TBankNode;
begin N:=Path(Names); Result:=(N<>nil) and (N.Kind=bkBool) and (N.Text='true'); end;

function TBankNode.Contains(const S: string): Boolean;
var I: Integer;
begin
  Result:=False;
  for I:=0 to Count-1 do if Item(I).Text=S then begin Result:=True; Exit; end;
end;

procedure TBankNode.Put(const Name: string; Child: TBankNode);
begin
  if Child=nil then Exit;
  if (Kind=bkObject) and (Find(Name)<>nil) then
  begin Child.Free; raise Exception.Create('CAMPO_DUPLICADO'); end;
  Keys.Add(Name);
  Children.Add(Child);
end;

procedure TBankNode.Str(const Name,S:string);
begin Put(Name,TBankNode.Create(bkString,S)); end;
procedure TBankNode.Num(const Name,S:string);
begin Put(Name,TBankNode.Create(bkNumber,S)); end;
procedure TBankNode.Bool(const Name:string; B:Boolean);
begin
  if B then Put(Name,TBankNode.Create(bkBool,'true'))
  else Put(Name,TBankNode.Create(bkBool,'false'));
end;

function JsonQuote(const S: string): string;
var I: Integer; W: WideString;
begin
  W:=WideString(S);
  Result:='"';
  for I:=1 to Length(W) do
    case Ord(W[I]) of
      34: Result:=Result+'\"';
      92: Result:=Result+'\\';
      32..33,35..91,93..126: Result:=Result+Char(Ord(W[I]));
    else Result:=Result+'\u'+IntToHex(Ord(W[I]),4); end;
  Result:=Result+'"';
end;

function TBankNode.JSON: string;
var I: Integer;
begin
  if Kind=bkString then Result:=JsonQuote(Text)
  else if Kind in [bkArray,bkObject] then
  begin
    if Kind=bkObject then Result:='{' else Result:='[';
    for I:=0 to Count-1 do begin
      if I<>0 then Result:=Result+',';
      if Kind=bkObject then Result:=Result+JsonQuote(Keys[I])+':';
      Result:=Result+Item(I).JSON;
    end;
    if Kind=bkObject then Result:=Result+'}' else Result:=Result+']';
  end else Result:=Text;
end;

function TBankNode.Dup: TBankNode;
var I: Integer;
begin
  Result:=TBankNode.Create(Kind,Text);
  for I:=0 to Count-1 do Result.Put(Key(I),Item(I).Dup);
end;

function ParseBankJSON(const S: string): TBankNode;
var P,L: Integer;
  procedure Bad;
  begin raise Exception.Create('JSON_INVALIDO'); end;

  function Peek: Char;
  begin if P>L then Result:=#0 else Result:=S[P]; end;

  procedure Space;
  begin while (P<=L) and (Ord(S[P]) in [9,10,13,32]) do Inc(P); end;

  procedure Take(C: Char);
  begin if Peek<>C then Bad; Inc(P); end;

  function ReadString: string;
  var W: WideString; C: Char; H: string;
  begin
    Take('"'); W:='';
    while Peek<>'"' do begin
      C:=Peek; if Ord(C)<32 then Bad; Inc(P);
      if C='\' then begin
        C:=Peek; Inc(P);
        case C of
          '\','/','"': W:=W+WideChar(C);
          't': W:=W+#9;
          'n': W:=W+#10;
          'r': W:=W+#13;
          'b': W:=W+#8;
          'f': W:=W+#12;
          'u': begin
            H:=Copy(S,P,4);
            if Length(H)<>4 then Bad;
            W:=W+WideChar(StrToInt('$'+H));
            Inc(P,4);
          end;
        else Bad; end;
      end else W:=W+WideChar(C);
    end;
    Inc(P); Result:=string(W);
  end;

  function IsDigit: Boolean;
  begin Result:=(Peek>='0') and (Peek<='9'); end;
  procedure Digits;
  begin if not IsDigit then Bad; while IsDigit do Inc(P); end;
  function ReadValue(Depth: Integer): TBankNode;
  var C,Last: Char; Start: Integer; K: string;
  begin
    Result:=nil;
    if Depth>64 then Bad;
    Space; C:=Peek;
    case C of
      '{','[': begin
        Inc(P);
        if C='{' then begin Result:=TBankNode.Create(bkObject); Last:='}'; end
        else begin Result:=TBankNode.Create(bkArray); Last:=']'; end;
        try
          Space;
          if Peek<>Last then repeat
            Space;
            if C='{' then begin K:=ReadString; Space; Take(':'); end;
            Result.Put(K,ReadValue(Depth+1));
            Space;
            if Peek=Last then Break;
            Take(',');
          until False;
          Inc(P);
        except Result.Free; raise; end;
      end;
      '"': Result:=TBankNode.Create(bkString,ReadString);
      't','f','n': begin
        if C='t' then K:='true' else if C='f' then K:='false' else K:='null';
        if Copy(S,P,Length(K))<>K then Bad;
        Inc(P,Length(K));
        if C='n' then Result:=TBankNode.Create(bkNull,K) else Result:=TBankNode.Create(bkBool,K);
      end;
      '-','0'..'9': begin
        Start:=P; if C='-' then Inc(P);
        if Peek='0' then Inc(P) else Digits;
        if Peek='.' then begin Inc(P); Digits; end;
        if (Peek='e') or (Peek='E') then begin
          Inc(P); if (Peek='+') or (Peek='-') then Inc(P); Digits;
        end;
        Result:=TBankNode.Create(bkNumber,Copy(S,Start,P-Start));
      end;
    else Bad; end;
  end;
begin
  P:=1; L:=Length(S);
  if L>16777216 then Bad;
  Result:=ReadValue(0);
  Space;
  if P<=L then begin Result.Free; Bad; end;
end;

function BankEscape(const S: string): string;
var U: UTF8String; I: Integer; C: AnsiChar;
begin
  U:=UTF8Encode(WideString(S)); Result:='';
  for I:=1 to Length(U) do begin
    C:=U[I];
    if C in ['a'..'z','A'..'Z','0'..'9','-','_','.','~'] then Result:=Result+Char(C)
    else Result:=Result+'%'+IntToHex(Ord(C),2);
  end;
end;

function BankBase64(const S: string): string;
const Alphabet='ABCDEFGHIJKLMNOPQRSTUVWXYZabcdefghijklmnopqrstuvwxyz0123456789+/';
var U: UTF8String; I,B,N: Integer;
begin
  U:=UTF8Encode(WideString(S)); B:=0; N:=0; Result:='';
  for I:=1 to Length(U) do begin
    B:=((B and 63) shl 8) or Ord(U[I]); Inc(N,8);
    while N>=6 do begin Dec(N,6); Result:=Result+Alphabet[1+((B shr N) and 63)]; end;
  end;
  if N>0 then Result:=Result+Alphabet[1+((B shl (6-N)) and 63)];
  while Length(Result) mod 4<>0 do Result:=Result+'=';
end;

{$Q-}{$R-}
function Ror32(A: Cardinal; N: Integer): Cardinal;
begin Result:=(A shr N) or (A shl (32-N)); end;

function BankHash(const S: string): string;
const
  K: array[0..63] of Cardinal=(
  $428a2f98,$71374491,$b5c0fbcf,$e9b5dba5,$3956c25b,$59f111f1,$923f82a4,$ab1c5ed5,
  $d807aa98,$12835b01,$243185be,$550c7dc3,$72be5d74,$80deb1fe,$9bdc06a7,$c19bf174,
  $e49b69c1,$efbe4786,$0fc19dc6,$240ca1cc,$2de92c6f,$4a7484aa,$5cb0a9dc,$76f988da,
  $983e5152,$a831c66d,$b00327c8,$bf597fc7,$c6e00bf3,$d5a79147,$06ca6351,$14292967,
  $27b70a85,$2e1b2138,$4d2c6dfc,$53380d13,$650a7354,$766a0abb,$81c2c92e,$92722c85,
  $a2bfe8a1,$a81a664b,$c24b8b70,$c76c51a3,$d192e819,$d6990624,$f40e3585,$106aa070,
  $19a4c116,$1e376c08,$2748774c,$34b0bcb5,$391c0cb3,$4ed8aa4a,$5b9cca4f,$682e6ff3,
  $748f82ee,$78a5636f,$84c87814,$8cc70208,$90befffa,$a4506ceb,$bef9a3f7,$c67178f2);
var H: array[0..7] of Cardinal; W: array[0..63] of Cardinal;
    U: UTF8String; Bytes: array of Byte;
    I,J,N,L: Integer; A,B,C,D,E,F,G,T,P,Q,X,Y: Cardinal;
begin
  H[0]:=$6a09e667; H[1]:=$bb67ae85; H[2]:=$3c6ef372; H[3]:=$a54ff53a;
  H[4]:=$510e527f; H[5]:=$9b05688c; H[6]:=$1f83d9ab; H[7]:=$5be0cd19;
  U:=UTF8Encode(WideString(S)); L:=Length(U); N:=((L+72) div 64)*64;
  SetLength(Bytes,N); if L>0 then Move(U[1],Bytes[0],L);
  Bytes[L]:=128;
  for I:=0 to 7 do Bytes[N-1-I]:=Byte((Int64(L)*8) shr (8*I));
  J:=0;
  while J<N do begin
    for I:=0 to 15 do begin
      W[I]:=(Cardinal(Bytes[J]) shl 24) or (Cardinal(Bytes[J+1]) shl 16) or
        (Cardinal(Bytes[J+2]) shl 8) or Bytes[J+3]; Inc(J,4);
    end;
    for I:=16 to 63 do begin
      X:=W[I-15]; Y:=W[I-2];
      W[I]:=W[I-16]+(Ror32(X,7) xor Ror32(X,18) xor (X shr 3))+W[I-7]+
        (Ror32(Y,17) xor Ror32(Y,19) xor (Y shr 10));
    end;
    A:=H[0]; B:=H[1]; C:=H[2]; D:=H[3]; E:=H[4]; F:=H[5]; G:=H[6]; T:=H[7];
    for I:=0 to 63 do begin
      P:=T+(Ror32(E,6) xor Ror32(E,11) xor Ror32(E,25))+((E and F) xor ((not E) and G))+K[I]+W[I];
      Q:=(Ror32(A,2) xor Ror32(A,13) xor Ror32(A,22))+((A and B) xor (A and C) xor (B and C));
      T:=G; G:=F; F:=E; E:=D+P; D:=C; C:=B; B:=A; A:=P+Q;
    end;
    Inc(H[0],A); Inc(H[1],B); Inc(H[2],C); Inc(H[3],D);
    Inc(H[4],E); Inc(H[5],F); Inc(H[6],G); Inc(H[7],T);
  end;
  Result:='';
  for I:=0 to 7 do Result:=Result+LowerCase(IntToHex(Integer(H[I]),8));
end;
end.
