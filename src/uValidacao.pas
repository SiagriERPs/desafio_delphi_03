unit uValidacao;

{ Utilitario de validacao visual de campos em editores }

interface

uses
  System.SysUtils,
  Vcl.Controls,
  Vcl.Dialogs,
  Vcl.StdCtrls,
  Vcl.Mask;

type
  // Metodos para marcar campos invalidos visualmente
  TValidacao = class
    // Pinta o fundo do TEdit/TMaskEdit com a cor de erro e posiciona o foco
    class procedure MarcarCampoInvalido(const AEdit: TWinControl);
    // Valida formato de CPF (###.###.###-##) ou CNPJ (##.###.###/####-##)
    class function ValidarCpfCnpj(const AValor: string): Boolean;
    // Filtra tecla em campos de nome: bloquear digitos, permitir letras/espaco/acentos
    class procedure FiltrarTeclaNome(var Key: Char);
    // Filtra tecla em campos numericos: bloquear letras, permitir digitos/separador
    class procedure FiltrarTeclaNumerico(var Key: Char);
    // Converte texto em moeda brasileira (R$ 1.234,56) para Currency
    class function ParseCurrencyBR(const AText: string): Currency;
  end;

implementation

uses
  uConstantes,
  System.RegularExpressions;

{ TValidacao }

class procedure TValidacao.MarcarCampoInvalido(const AEdit: TWinControl);
begin
  if AEdit is TEdit then
    TEdit(AEdit).Color := COR_VALIDACAO_INVALIDO
  else if AEdit is TMaskEdit then
    TMaskEdit(AEdit).Color := COR_VALIDACAO_INVALIDO;
  AEdit.SetFocus;
end;

class function TValidacao.ValidarCpfCnpj(const AValor: string): Boolean;
var
  LDigitos: string;
  I, LSoma, LResto, LD1, LD2: Integer;
begin
  Result := False;

  LDigitos := AValor;
  // Remove nao-digitos
  LDigitos := TRegEx.Replace(LDigitos, '\D', '');

  if Length(LDigitos) = 11 then
  begin
    // Impede sequencias obviamente invalidas (ex: 111.111.111-11)
    for I := 0 to 9 do
      if StringOfChar(Chr(Ord('0') + I), 11) = LDigitos then
        Exit;

    // Primeiro digito verificador
    LSoma := 0;
    for I := 0 to 8 do
      LSoma := LSoma + (Ord(LDigitos[I + 1]) - Ord('0')) * (10 - I);
    LResto := LSoma mod 11;
    if LResto < 2 then LD1 := 0 else LD1 := 11 - LResto;

    if LD1 <> (Ord(LDigitos[10]) - Ord('0')) then
      Exit;

    // Segundo digito verificador
    LSoma := 0;
    for I := 0 to 9 do
      LSoma := LSoma + (Ord(LDigitos[I + 1]) - Ord('0')) * (11 - I);
    LResto := LSoma mod 11;
    if LResto < 2 then LD2 := 0 else LD2 := 11 - LResto;

    Result := LD2 = (Ord(LDigitos[11]) - Ord('0'));
  end
  else if Length(LDigitos) = 14 then
  begin
    // Impede sequencias obviamente invalidas
    for I := 0 to 9 do
      if StringOfChar(Chr(Ord('0') + I), 14) = LDigitos then
        Exit;

    // Primeiro digito verificador (pesos: 5,4,3,2,9,8,7,6,5,4,3,2)
    LSoma := 0;
    LSoma := LSoma + (Ord(LDigitos[1]) - Ord('0')) * 5;
    LSoma := LSoma + (Ord(LDigitos[2]) - Ord('0')) * 4;
    LSoma := LSoma + (Ord(LDigitos[3]) - Ord('0')) * 3;
    LSoma := LSoma + (Ord(LDigitos[4]) - Ord('0')) * 2;
    LSoma := LSoma + (Ord(LDigitos[5]) - Ord('0')) * 9;
    LSoma := LSoma + (Ord(LDigitos[6]) - Ord('0')) * 8;
    LSoma := LSoma + (Ord(LDigitos[7]) - Ord('0')) * 7;
    LSoma := LSoma + (Ord(LDigitos[8]) - Ord('0')) * 6;
    LSoma := LSoma + (Ord(LDigitos[9]) - Ord('0')) * 5;
    LSoma := LSoma + (Ord(LDigitos[10]) - Ord('0')) * 4;
    LSoma := LSoma + (Ord(LDigitos[11]) - Ord('0')) * 3;
    LSoma := LSoma + (Ord(LDigitos[12]) - Ord('0')) * 2;
    LResto := LSoma mod 11;
    if LResto < 2 then LD1 := 0 else LD1 := 11 - LResto;

    if LD1 <> (Ord(LDigitos[13]) - Ord('0')) then
      Exit;

    // Segundo digito verificador (pesos: 6,5,4,3,2,9,8,7,6,5,4,3,2)
    LSoma := 0;
    LSoma := LSoma + (Ord(LDigitos[1]) - Ord('0')) * 6;
    LSoma := LSoma + (Ord(LDigitos[2]) - Ord('0')) * 5;
    LSoma := LSoma + (Ord(LDigitos[3]) - Ord('0')) * 4;
    LSoma := LSoma + (Ord(LDigitos[4]) - Ord('0')) * 3;
    LSoma := LSoma + (Ord(LDigitos[5]) - Ord('0')) * 2;
    LSoma := LSoma + (Ord(LDigitos[6]) - Ord('0')) * 9;
    LSoma := LSoma + (Ord(LDigitos[7]) - Ord('0')) * 8;
    LSoma := LSoma + (Ord(LDigitos[8]) - Ord('0')) * 7;
    LSoma := LSoma + (Ord(LDigitos[9]) - Ord('0')) * 6;
    LSoma := LSoma + (Ord(LDigitos[10]) - Ord('0')) * 5;
    LSoma := LSoma + (Ord(LDigitos[11]) - Ord('0')) * 4;
    LSoma := LSoma + (Ord(LDigitos[12]) - Ord('0')) * 3;
    LSoma := LSoma + (Ord(LDigitos[13]) - Ord('0')) * 2;
    LResto := LSoma mod 11;
    if LResto < 2 then LD2 := 0 else LD2 := 11 - LResto;

    Result := LD2 = (Ord(LDigitos[14]) - Ord('0'));
  end;
end;

class procedure TValidacao.FiltrarTeclaNome(var Key: Char);
begin
  if Key < #32 then Exit;
  if Key = #32 then Exit;
  if CharInSet(Key, ['A'..'Z', 'a'..'z']) then Exit;
  if CharInSet(Key, [#192..#255]) then Exit;
  Key := #0;
end;

class procedure TValidacao.FiltrarTeclaNumerico(var Key: Char);
begin
  if Key < #32 then Exit;
  if CharInSet(Key, ['0'..'9']) then Exit;
  if Key = FormatSettings.DecimalSeparator then Exit;
  if Key = '-' then Exit;
  Key := #0;
end;

class function TValidacao.ParseCurrencyBR(const AText: string): Currency;
var
  LText: string;
begin
  LText := Trim(AText);
  LText := StringReplace(LText, 'R$', '', [rfIgnoreCase]);
  LText := Trim(LText);
  LText := StringReplace(LText, '.', '', [rfReplaceAll]);
  Result := StrToCurrDef(LText, 0);
end;

end.
