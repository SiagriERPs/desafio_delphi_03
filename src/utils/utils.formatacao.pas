unit utils.formatacao;

interface

uses
  System.SysUtils;

type
  TFormatacaoUtils = class
  public
    /// <summary>
    /// Converte um texto contendo moeda ('R$ 1.500,00' ou '1500.00' ou '1,500.00')
    /// para Currency de forma resiliente à configuração regional do SO.
    /// Retorna AValorPadrao caso a string seja completamente inválida.
    /// </summary>
    class function ConverterTextoParaMoeda(const AValor: string; const AValorPadrao: Currency = 0): Currency;
    class function RemoverAcentos(const ATexto: string): string;
    class function TextoCorrespondeFiltro(const ATexto, AFiltro: string): Boolean;
  end;

implementation

{ TFormatacaoUtils }

class function TFormatacaoUtils.ConverterTextoParaMoeda(const AValor: string; const AValorPadrao: Currency): Currency;
var
  TextoLimpo: string;
  FormatSettings: TFormatSettings;
  PontoPos, VirgulaPos: Integer;
begin
  if Trim(AValor) = '' then
    Exit(AValorPadrao);

  TextoLimpo := StringReplace(AValor, 'R$', '', [rfReplaceAll, rfIgnoreCase]);
  TextoLimpo := StringReplace(TextoLimpo, ' ', '', [rfReplaceAll]);

  // Se estiver vazia após limpeza
  if TextoLimpo = '' then
    Exit(AValorPadrao);

  // Tentativa 1: tentar converter diretamente com as configurações regionais do sistema
  if TryStrToCurr(TextoLimpo, Result) then
    Exit;

  // Tentativa 2: fallback ignorando cultura (forçar '.' como milhar e ',' como decimal)
  // Remove pontos de milhar e troca vírgula por ponto decimal para usar conversão invariante
  PontoPos := Pos('.', TextoLimpo);
  VirgulaPos := Pos(',', TextoLimpo);

  if (PontoPos > 0) and (VirgulaPos > 0) then
  begin
    if PontoPos < VirgulaPos then
    begin
      // 1.500,00 -> BR style
      TextoLimpo := StringReplace(TextoLimpo, '.', '', [rfReplaceAll]);
      TextoLimpo := StringReplace(TextoLimpo, ',', '.', [rfReplaceAll]);
    end
    else
    begin
      // 1,500.00 -> US style
      TextoLimpo := StringReplace(TextoLimpo, ',', '', [rfReplaceAll]);
    end;
  end
  else if PontoPos > 0 then
  begin
    // Apenas ponto. Se for o único, vamos tratá-mo como decimal (padrão banco)
    // Se houver múltiplos pontos (ex: 1.500.000), falhará a conversão simples.
    // Nada a substituir
  end
  else if VirgulaPos > 0 then
  begin
    // Apenas vírgula, tratar como decimal
    TextoLimpo := StringReplace(TextoLimpo, ',', '.', [rfReplaceAll]);
  end;

  FormatSettings := TFormatSettings.Invariant;
  if not TryStrToCurr(TextoLimpo, Result, FormatSettings) then
    Result := AValorPadrao;
end;

class function TFormatacaoUtils.RemoverAcentos(const ATexto: string): string;
const
  ComAcento = 'áàâãäéèêëíìîïóòôõöúùûüçñÁÀÂÃÄÉÈÊËÍÌÎÏÓÒÔÕÖÚÙÛÜÇÑ';
  SemAcento = 'aaaaaeeeeiiiiooooouuuucnAAAAAEEEEIIIIOOOOOUUUUCN';
var
  I, PosAcento: Integer;
begin
  Result := ATexto;
  for I := 1 to Length(Result) do
  begin
    PosAcento := Pos(Result[I], ComAcento);
    if PosAcento > 0 then
      Result[I] := SemAcento[PosAcento];
  end;
end;

class function TFormatacaoUtils.TextoCorrespondeFiltro(const ATexto, AFiltro: string): Boolean;
var
  TextoUpper, FiltroUpper: string;
  Partes: TArray<string>;
  Parte: string;
  PosAtual, P: Integer;
  TodosPresentes: Boolean;
begin
  if Trim(AFiltro) = '' then
    Exit(True);

  TextoUpper := RemoverAcentos(UpperCase(ATexto));
  FiltroUpper := RemoverAcentos(UpperCase(StringReplace(AFiltro, ' ', '%', [rfReplaceAll])));
  Partes := FiltroUpper.Split(['%']);

  PosAtual := 1;
  TodosPresentes := True;
  for Parte in Partes do
  begin
    if Parte = '' then
      Continue;

    P := Pos(Parte, Copy(TextoUpper, PosAtual, Length(TextoUpper) - PosAtual + 1));
    if P = 0 then
    begin
      TodosPresentes := False;
      Break;
    end;

    PosAtual := PosAtual + P + Length(Parte) - 1;
  end;

  if TodosPresentes then
    Exit(True);

  for Parte in Partes do
  begin
    if Parte = '' then
      Continue;

    if Pos(Parte, TextoUpper) = 0 then
      Exit(False);
  end;

  Result := True;
end;

end.
