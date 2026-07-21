unit uValidadores;

interface

function ApenasNumeros(const AValue: string): string;
function ValidarCPF(const ACpf: string): Boolean;
function ValidarCNPJ(const ACnpj: string): Boolean;
function ValidarCpfCnpj(const AValue: string): Boolean;
function MascararCpfProgressivo(const AValue: string): string;
function MascararCnpjProgressivo(const AValue: string): string;
function MascararCpfCnpjDinamico(const AValue: string): string;
function MascararMoeda(const AValue: string): string;
function ValorMascaradoParaCurrency(const AValue: string): Currency;
function FormatarMoeda(const AValor: Currency): string;

implementation

uses
  System.SysUtils, System.Character;

function ApenasNumeros(const AValue: string): string;
var
  LChar: Char;
begin
  Result := '';
  for LChar in AValue do
    if LChar.IsDigit then
      Result := Result + LChar;
end;

function CalcularDigitoModulo11(const ANumeros: string; const APesoInicial: Integer): Integer;
var
  I, LPeso, LSoma, LResto: Integer;
begin
  LSoma := 0;
  LPeso := APesoInicial;
  for I := 1 to Length(ANumeros) do
  begin
    LSoma := LSoma + (StrToInt(ANumeros[I]) * LPeso);
    Dec(LPeso);
    if LPeso < 2 then
      LPeso := 9;
  end;
  LResto := LSoma mod 11;
  if LResto < 2 then
    Result := 0
  else
    Result := 11 - LResto;
end;

function ValidarCPF(const ACpf: string): Boolean;
var
  LCpf: string;
  LDigito1, LDigito2: Integer;
begin
  LCpf := ApenasNumeros(ACpf);
  Result := False;

  if Length(LCpf) <> 11 then
    Exit;

  if StringReplace(LCpf, LCpf[1], '', [rfReplaceAll]) = '' then
    Exit;

  LDigito1 := CalcularDigitoModulo11(Copy(LCpf, 1, 9), 10);
  LDigito2 := CalcularDigitoModulo11(Copy(LCpf, 1, 9) + IntToStr(LDigito1), 11);

  Result := (LDigito1 = StrToInt(LCpf[10])) and (LDigito2 = StrToInt(LCpf[11]));
end;

function ValidarCNPJ(const ACnpj: string): Boolean;
var
  LCnpj: string;
  LDigito1, LDigito2: Integer;
begin
  LCnpj := ApenasNumeros(ACnpj);
  Result := False;

  if Length(LCnpj) <> 14 then
    Exit;

  if StringReplace(LCnpj, LCnpj[1], '', [rfReplaceAll]) = '' then
    Exit;

  LDigito1 := CalcularDigitoModulo11(Copy(LCnpj, 1, 12), 5);
  LDigito2 := CalcularDigitoModulo11(Copy(LCnpj, 1, 12) + IntToStr(LDigito1), 6);

  Result := (LDigito1 = StrToInt(LCnpj[13])) and (LDigito2 = StrToInt(LCnpj[14]));
end;

function ValidarCpfCnpj(const AValue: string): Boolean;
var
  LNumeros: string;
begin
  LNumeros := ApenasNumeros(AValue);
  case Length(LNumeros) of
    11: Result := ValidarCPF(LNumeros);
    14: Result := ValidarCNPJ(LNumeros);
  else
    Result := False;
  end;
end;

function MascararCpfProgressivo(const AValue: string): string;
var
  N: string;
begin
  N := ApenasNumeros(AValue);
  if Length(N) > 11 then
    N := Copy(N, 1, 11);

  if Length(N) > 9 then
    Result := Copy(N, 1, 3) + '.' + Copy(N, 4, 3) + '.' + Copy(N, 7, 3) + '-' + Copy(N, 10, Length(N) - 9)
  else if Length(N) > 6 then
    Result := Copy(N, 1, 3) + '.' + Copy(N, 4, 3) + '.' + Copy(N, 7, Length(N) - 6)
  else if Length(N) > 3 then
    Result := Copy(N, 1, 3) + '.' + Copy(N, 4, Length(N) - 3)
  else
    Result := N;
end;

function MascararCnpjProgressivo(const AValue: string): string;
var
  N: string;
begin
  N := ApenasNumeros(AValue);
  if Length(N) > 14 then
    N := Copy(N, 1, 14);

  if Length(N) > 12 then
    Result := Copy(N, 1, 2) + '.' + Copy(N, 3, 3) + '.' + Copy(N, 6, 3) + '/' + Copy(N, 9, 4) + '-' + Copy(N, 13, Length(N) - 12)
  else if Length(N) > 8 then
    Result := Copy(N, 1, 2) + '.' + Copy(N, 3, 3) + '.' + Copy(N, 6, 3) + '/' + Copy(N, 9, Length(N) - 8)
  else if Length(N) > 5 then
    Result := Copy(N, 1, 2) + '.' + Copy(N, 3, 3) + '.' + Copy(N, 6, Length(N) - 5)
  else if Length(N) > 2 then
    Result := Copy(N, 1, 2) + '.' + Copy(N, 3, Length(N) - 2)
  else
    Result := N;
end;

function MascararCpfCnpjDinamico(const AValue: string): string;
var
  N: string;
begin
  N := ApenasNumeros(AValue);
  if Length(N) > 14 then
    N := Copy(N, 1, 14);

  if Length(N) <= 11 then
    Result := MascararCpfProgressivo(N)
  else
    Result := MascararCnpjProgressivo(N);
end;

function MascararMoeda(const AValue: string): string;
const
  LARGURA_MAXIMA = 13;
var
  N: string;
begin
  N := ApenasNumeros(AValue);
  if N = '' then
    Exit('');

  if Length(N) > LARGURA_MAXIMA then
    N := Copy(N, 1, LARGURA_MAXIMA);

  Result := FormatarMoeda(StrToInt64(N) / 100);
end;

function ValorMascaradoParaCurrency(const AValue: string): Currency;
var
  N: string;
begin
  N := ApenasNumeros(AValue);
  if N = '' then
    Result := 0
  else
    Result := StrToInt64(N) / 100;
end;

function FormatarMoeda(const AValor: Currency): string;
var
  LFormato: TFormatSettings;
begin
  LFormato := TFormatSettings.Invariant;
  LFormato.ThousandSeparator := '.';
  LFormato.DecimalSeparator := ',';
  Result := FormatFloat('#,##0.00', AValor, LFormato);
end;

end.
