unit model.enums;

interface

type
  { Status da Negociação conforme requisito do desafio:
    "A negociação possui apenas 4 status possíveis, “Pendente”, “Aprovada”, “Concluir” e “Cancelada”.
     Sempre que uma negociação for gravada o status padrão dela será “Pendente”." }
  TStatusNegociacao = (snPendente, snAprovada, snConcluida, snCancelada);

  { Tipo de Pessoa do Produtor (Física ou Jurídica) }
  TTipoPessoa = (tpFisica, tpJuridica);

  TStatusNegociacaoHelper = record helper for TStatusNegociacao
  public
    function AsString: string;
    function AsDisplay: string;
    class function FromString(const AValue: string): TStatusNegociacao; static;
  end;

  TTipoPessoaHelper = record helper for TTipoPessoa
  public
    function AsString: string;
    function AsDisplay: string;
    class function FromString(const AValue: string): TTipoPessoa; static;
  end;

function StringToStatusNegociacao(const AValue: string): TStatusNegociacao;
function StatusNegociacaoToString(const AValue: TStatusNegociacao): string;
function StringToTipoPessoa(const AValue: string): TTipoPessoa;
function TipoPessoaToString(const AValue: TTipoPessoa): string;

implementation

uses
  System.SysUtils;

function StringToStatusNegociacao(const AValue: string): TStatusNegociacao;
var
  ValorNormalizado: string;
begin
  ValorNormalizado := UpperCase(Trim(AValue));
  if (ValorNormalizado = 'APROVADA') or (ValorNormalizado = 'APROVADO') then
    Result := snAprovada
  else if (ValorNormalizado = 'CONCLUIDA') or (ValorNormalizado = 'CONCLUIDO') or (ValorNormalizado = 'CONCLUIR') then
    Result := snConcluida
  else if (ValorNormalizado = 'CANCELADA') or (ValorNormalizado = 'CANCELADO') then
    Result := snCancelada
  else
    Result := snPendente;
end;

function StatusNegociacaoToString(const AValue: TStatusNegociacao): string;
begin
  case AValue of
    snPendente:  Result := 'PENDENTE';
    snAprovada:  Result := 'APROVADA';
    snConcluida: Result := 'CONCLUIDA';
    snCancelada: Result := 'CANCELADA';
  end;
end;

function StringToTipoPessoa(const AValue: string): TTipoPessoa;
var
  ValorNormalizado: string;
begin
  ValorNormalizado := UpperCase(Trim(AValue));
  if (ValorNormalizado = 'J') or (ValorNormalizado = 'JURIDICA') then
    Result := tpJuridica
  else
    Result := tpFisica;
end;

function TipoPessoaToString(const AValue: TTipoPessoa): string;
begin
  case AValue of
    tpFisica:   Result := 'F';
    tpJuridica: Result := 'J';
  end;
end;

{ TStatusNegociacaoHelper }

function TStatusNegociacaoHelper.AsString: string;
begin
  Result := StatusNegociacaoToString(Self);
end;

function TStatusNegociacaoHelper.AsDisplay: string;
begin
  case Self of
    snPendente:  Result := 'Pendente';
    snAprovada:  Result := 'Aprovada';
    snConcluida: Result := 'Concluída';
    snCancelada: Result := 'Cancelada';
  end;
end;

class function TStatusNegociacaoHelper.FromString(const AValue: string): TStatusNegociacao;
begin
  Result := StringToStatusNegociacao(AValue);
end;

{ TTipoPessoaHelper }

function TTipoPessoaHelper.AsString: string;
begin
  Result := TipoPessoaToString(Self);
end;

function TTipoPessoaHelper.AsDisplay: string;
begin
  case Self of
    tpFisica:   Result := 'Pessoa Física';
    tpJuridica: Result := 'Pessoa Jurídica';
  end;
end;

class function TTipoPessoaHelper.FromString(const AValue: string): TTipoPessoa;
begin
  Result := StringToTipoPessoa(AValue);
end;

end.
