unit uStatusNegociacao;

interface

type
  TStatusNegociacao = (snPendente, snAprovada, snConcluida, snCancelada);

const
  STATUS_NEGOCIACAO_CODE: array [TStatusNegociacao] of Char = ('P', 'A', 'C', 'X');
  STATUS_NEGOCIACAO_DESCRICAO: array [TStatusNegociacao] of string = ('Pendente', 'Aprovada', 'Concluída', 'Cancelada');

function StatusNegociacaoFromCode(const ACode: Char): TStatusNegociacao;
function StatusNegociacaoToCode(const AStatus: TStatusNegociacao): Char;
function StatusNegociacaoToDescricao(const AStatus: TStatusNegociacao): string;

implementation

uses
  System.SysUtils;

function StatusNegociacaoFromCode(const ACode: Char): TStatusNegociacao;
var
  LStatus: TStatusNegociacao;
  LCode: Char;
begin
  LCode := UpCase(ACode);
  for LStatus := Low(TStatusNegociacao) to High(TStatusNegociacao) do
    if STATUS_NEGOCIACAO_CODE[LStatus] = LCode then
      Exit(LStatus);
  raise EArgumentException.CreateFmt('Código de status de negociação inválido: "%s"', [ACode]);
end;

function StatusNegociacaoToCode(const AStatus: TStatusNegociacao): Char;
begin
  Result := STATUS_NEGOCIACAO_CODE[AStatus];
end;

function StatusNegociacaoToDescricao(const AStatus: TStatusNegociacao): string;
begin
  Result := STATUS_NEGOCIACAO_DESCRICAO[AStatus];
end;

end.
