unit utils.documentos;

interface

uses
  System.SysUtils;

type
  TDocumentoUtils = class
  public
    class function ApenasNumeros(const ATexto: string): string; static;
    class function SomenteDigitos(const ATexto: string): string; static;
    class function NormalizarCNPJ(const ACNPJ: string): string; static;
    class function ValidarCPF(const ACPF: string): Boolean; static;
    class function ValidarCNPJ(const ACNPJ: string): Boolean; static;
    class function FormatarCPF(const ACPF: string): string; static;
    class function FormatarCNPJ(const ACNPJ: string): string; static;
    class function FormatarCPFouCNPJ(const ADocumento: string): string; static;
    class function FormatarDocumento(const ADocumento: string): string; static;
  end;

function SomenteDigitos(const ATexto: string): string;
function ApenasNumeros(const ATexto: string): string;
function NormalizarCNPJ(const ACNPJ: string): string;
function ValidarCPF(const ACPF: string): Boolean;
function ValidarCNPJ(const ACNPJ: string): Boolean;
function FormatarCPF(const ACPF: string): string;
function FormatarCNPJ(const ACNPJ: string): string;
function FormatarDocumento(const ADocumento: string): string;

implementation

{ TDocumentoUtils }

class function TDocumentoUtils.ApenasNumeros(const ATexto: string): string;
begin
  Result := SomenteDigitos(ATexto);
end;

class function TDocumentoUtils.SomenteDigitos(const ATexto: string): string;
var
  Caractere: Char;
begin
  Result := '';
  for Caractere in ATexto do
  begin
    if CharInSet(Caractere, ['0'..'9']) then
      Result := Result + Caractere;
  end;
end;

class function TDocumentoUtils.NormalizarCNPJ(const ACNPJ: string): string;
var
  Caractere: Char;
begin
  Result := '';
  for Caractere in UpperCase(ACNPJ) do
  begin
    if CharInSet(Caractere, ['.', '/', '-', ' ']) then
      Continue;
    Result := Result + Caractere;
  end;
end;

function TodosDigitosIguais(const ADigitos: string): Boolean;
var
  Indice: Integer;
begin
  Result := True;
  for Indice := 2 to Length(ADigitos) do
  begin
    if ADigitos[Indice] <> ADigitos[1] then
      Exit(False);
  end;
end;

class function TDocumentoUtils.ValidarCPF(const ACPF: string): Boolean;
var
  Digitos: string;
  Soma, Resto, Digito1, Digito2, Indice: Integer;
begin
  Digitos := SomenteDigitos(ACPF);

  if Length(Digitos) <> 11 then
    Exit(False);

  if TodosDigitosIguais(Digitos) then
    Exit(False);

  Soma := 0;
  for Indice := 1 to 9 do
    Soma := Soma + (Ord(Digitos[Indice]) - Ord('0')) * (11 - Indice);

  Resto := 11 - (Soma mod 11);
  if Resto in [10, 11] then
    Digito1 := 0
  else
    Digito1 := Resto;

  if (Ord(Digitos[10]) - Ord('0')) <> Digito1 then
    Exit(False);

  Soma := 0;
  for Indice := 1 to 10 do
    Soma := Soma + (Ord(Digitos[Indice]) - Ord('0')) * (12 - Indice);

  Resto := 11 - (Soma mod 11);
  if Resto in [10, 11] then
    Digito2 := 0
  else
    Digito2 := Resto;

  Result := (Ord(Digitos[11]) - Ord('0')) = Digito2;
end;

class function TDocumentoUtils.ValidarCNPJ(const ACNPJ: string): Boolean;
const
  Peso1: array[1..12] of Integer = (5, 4, 3, 2, 9, 8, 7, 6, 5, 4, 3, 2);
  Peso2: array[1..13] of Integer = (6, 5, 4, 3, 2, 9, 8, 7, 6, 5, 4, 3, 2);
var
  Digitos: string;
  Soma, Resto, Digito1, Digito2, Indice: Integer;
begin
  Digitos := NormalizarCNPJ(ACNPJ);

  if Length(Digitos) <> 14 then
    Exit(False);

  for Indice := 1 to Length(Digitos) do
    if not CharInSet(Digitos[Indice], ['0'..'9', 'A'..'Z']) then
      Exit(False);

  for Indice := 13 to 14 do
    if not CharInSet(Digitos[Indice], ['0'..'9']) then
      Exit(False);

  if TodosDigitosIguais(Digitos) then
    Exit(False);

  Soma := 0;
  for Indice := 1 to 12 do
    Soma := Soma + (Ord(Digitos[Indice]) - Ord('0')) * Peso1[Indice];

  Resto := Soma mod 11;
  if Resto < 2 then
    Digito1 := 0
  else
    Digito1 := 11 - Resto;

  if (Ord(Digitos[13]) - Ord('0')) <> Digito1 then
    Exit(False);

  Soma := 0;
  for Indice := 1 to 13 do
    Soma := Soma + (Ord(Digitos[Indice]) - Ord('0')) * Peso2[Indice];

  Resto := Soma mod 11;
  if Resto < 2 then
    Digito2 := 0
  else
    Digito2 := 11 - Resto;

  Result := (Ord(Digitos[14]) - Ord('0')) = Digito2;
end;

class function TDocumentoUtils.FormatarCPF(const ACPF: string): string;
var
  DocumentoSomenteDigitos: string;
begin
  DocumentoSomenteDigitos := SomenteDigitos(ACPF);
  if Length(DocumentoSomenteDigitos) = 11 then
    Result := Format('%s.%s.%s-%s', [Copy(DocumentoSomenteDigitos, 1, 3), Copy(DocumentoSomenteDigitos, 4, 3), Copy(DocumentoSomenteDigitos, 7, 3), Copy(DocumentoSomenteDigitos, 10, 2)])
  else
    Result := ACPF;
end;

class function TDocumentoUtils.FormatarCNPJ(const ACNPJ: string): string;
var
  DocumentoNormalizado: string;
begin
  DocumentoNormalizado := NormalizarCNPJ(ACNPJ);
  if Length(DocumentoNormalizado) = 14 then
    Result := Format('%s.%s.%s/%s-%s', [Copy(DocumentoNormalizado, 1, 2), Copy(DocumentoNormalizado, 3, 3), Copy(DocumentoNormalizado, 6, 3), Copy(DocumentoNormalizado, 9, 4), Copy(DocumentoNormalizado, 13, 2)])
  else
    Result := ACNPJ;
end;

class function TDocumentoUtils.FormatarCPFouCNPJ(const ADocumento: string): string;
begin
  Result := FormatarDocumento(ADocumento);
end;

class function TDocumentoUtils.FormatarDocumento(const ADocumento: string): string;
var
  DocumentoSomenteDigitos: string;
  DocumentoNormalizado: string;
begin
  DocumentoSomenteDigitos := SomenteDigitos(ADocumento);
  if Length(DocumentoSomenteDigitos) = 11 then
    Result := FormatarCPF(DocumentoSomenteDigitos)
  else
  begin
    DocumentoNormalizado := NormalizarCNPJ(ADocumento);
    if Length(DocumentoNormalizado) = 14 then
      Result := FormatarCNPJ(DocumentoNormalizado)
    else
      Result := ADocumento;
  end;
end;

function SomenteDigitos(const ATexto: string): string;
begin
  Result := TDocumentoUtils.SomenteDigitos(ATexto);
end;

function ApenasNumeros(const ATexto: string): string;
begin
  Result := TDocumentoUtils.ApenasNumeros(ATexto);
end;

function NormalizarCNPJ(const ACNPJ: string): string;
begin
  Result := TDocumentoUtils.NormalizarCNPJ(ACNPJ);
end;

function ValidarCPF(const ACPF: string): Boolean;
begin
  Result := TDocumentoUtils.ValidarCPF(ACPF);
end;

function ValidarCNPJ(const ACNPJ: string): Boolean;
begin
  Result := TDocumentoUtils.ValidarCNPJ(ACNPJ);
end;

function FormatarCPF(const ACPF: string): string;
begin
  Result := TDocumentoUtils.FormatarCPF(ACPF);
end;

function FormatarCNPJ(const ACNPJ: string): string;
begin
  Result := TDocumentoUtils.FormatarCNPJ(ACNPJ);
end;

function FormatarDocumento(const ADocumento: string): string;
begin
  Result := TDocumentoUtils.FormatarDocumento(ADocumento);
end;

end.
