unit Model.Service.Validadores;

interface

uses
  System.SysUtils,
  System.Character;

type
  TValidadores = class
  public
    class function ApenasNumeros(const ATexto: string): string;
    class function ValidarCPF(const ACPF: string): Boolean;
    class function ValidarCNPJ(const ACNPJ: string): Boolean;
    class function ValidarCPFouCNPJ(const ADoc: string): Boolean;
    class function FormatarCPFouCNPJ(const ADoc: string): string;
  end;

implementation

{ TValidadores }

class function TValidadores.ApenasNumeros(const ATexto: string): string;
var
  c: Char;
begin
  Result := '';
  for c in ATexto do
  begin
    if c.IsDigit then
      Result := Result + c;
  end;
end;

class function TValidadores.ValidarCPF(const ACPF: string): Boolean;
var
  vDoc: string;
  i, vSoma, vResto, vDigito1, vDigito2: Integer;
begin
  Result := False;
  vDoc := ApenasNumeros(ACPF);

  if Length(vDoc) <> 11 then
    Exit;

  // Verifica digitos repetidos
  if (vDoc = '00000000000') or (vDoc = '11111111111') or (vDoc = '22222222222') or
     (vDoc = '33333333333') or (vDoc = '44444444444') or (vDoc = '55555555555') or
     (vDoc = '66666666666') or (vDoc = '77777777777') or (vDoc = '88888888888') or
     (vDoc = '99999999999') then
    Exit;

  // 1º Digito Verificador
  vSoma := 0;
  for i := 1 to 9 do
    vSoma := vSoma + (StrToInt(vDoc[i]) * (11 - i));

  vResto := 11 - (vSoma mod 11);
  if vResto in [10, 11] then
    vDigito1 := 0
  else
    vDigito1 := vResto;

  if StrToInt(vDoc[10]) <> vDigito1 then
    Exit;

  // 2º Digito Verificador
  vSoma := 0;
  for i := 1 to 10 do
    vSoma := vSoma + (StrToInt(vDoc[i]) * (12 - i));

  vResto := 11 - (vSoma mod 11);
  if vResto in [10, 11] then
    vDigito2 := 0
  else
    vDigito2 := vResto;

  Result := (StrToInt(vDoc[11]) = vDigito2);
end;

class function TValidadores.ValidarCNPJ(const ACNPJ: string): Boolean;
var
  vDoc: string;
  i, vSoma, vResto, vDigito1, vDigito2: Integer;
  vPeso: Integer;
begin
  Result := False;
  vDoc := ApenasNumeros(ACNPJ);

  if Length(vDoc) <> 14 then
    Exit;

  // 1º Digito Verificador
  vSoma := 0;
  vPeso := 2;
  for i := 12 downto 1 do
  begin
    vSoma := vSoma + (StrToInt(vDoc[i]) * vPeso);
    Inc(vPeso);
    if vPeso > 9 then
      vPeso := 2;
  end;

  vResto := vSoma mod 11;
  if vResto < 2 then
    vDigito1 := 0
  else
    vDigito1 := 11 - vResto;

  if StrToInt(vDoc[13]) <> vDigito1 then
    Exit;

  // 2º Digito Verificador
  vSoma := 0;
  vPeso := 2;
  for i := 13 downto 1 do
  begin
    vSoma := vSoma + (StrToInt(vDoc[i]) * vPeso);
    Inc(vPeso);
    if vPeso > 9 then
      vPeso := 2;
  end;

  vResto := vSoma mod 11;
  if vResto < 2 then
    vDigito2 := 0
  else
    vDigito2 := 11 - vResto;

  Result := (StrToInt(vDoc[14]) = vDigito2);
end;

class function TValidadores.ValidarCPFouCNPJ(const ADoc: string): Boolean;
var
  vNum: string;
begin
  vNum := ApenasNumeros(ADoc);
  if Length(vNum) = 11 then
    Result := ValidarCPF(vNum)
  else if Length(vNum) = 14 then
    Result := ValidarCNPJ(vNum)
  else
    Result := False;
end;

class function TValidadores.FormatarCPFouCNPJ(const ADoc: string): string;
var
  vNum: string;
begin
  vNum := ApenasNumeros(ADoc);
  if Length(vNum) = 11 then
    Result := Format('%.3s.%.3s.%.3s-%.2s', [Copy(vNum, 1, 3), Copy(vNum, 4, 3), Copy(vNum, 7, 3), Copy(vNum, 10, 2)])
  else if Length(vNum) = 14 then
    Result := Format('%.2s.%.3s.%.3s/%.4s-%.2s', [Copy(vNum, 1, 2), Copy(vNum, 3, 3), Copy(vNum, 6, 3), Copy(vNum, 9, 4), Copy(vNum, 13, 2)])
  else
    Result := ADoc;
end;

end.
