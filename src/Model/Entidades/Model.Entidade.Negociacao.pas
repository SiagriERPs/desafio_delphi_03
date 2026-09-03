unit Model.Entidade.Negociacao;

interface

uses
  System.SysUtils,
  System.Generics.Collections,
  Model.Entidade.NegociacaoItem;

type
  TStatusNegociacao = (snPendente, snAprovada, snConcluida, snCancelada);

  TStatusNegociacaoHelper = record helper for TStatusNegociacao
    function ToString: string;
    class function FromString(const AValue: string): TStatusNegociacao; static;
    function PodeAprovar: Boolean;
    function PodeConcluir: Boolean;
    function PodeCancelar: Boolean;
  end;

  TNegociacao = class
  private
    FID: Integer;
    FIDProdutor: Integer;
    FNomeProdutor: string;
    FCPFCNPJProdutor: string;
    FIDDistribuidor: Integer;
    FNomeDistribuidor: string;
    FCNPJDistribuidor: string;
    FStatus: TStatusNegociacao;
    FValorTotal: Double;
    FDataCadastro: TDateTime;
    FDataAprovacao: TDateTime;
    FDataConclusao: TDateTime;
    FDataCancelamento: TDateTime;
    FItens: TObjectList<TNegociacaoItem>;
  public
    constructor Create;
    destructor Destroy; override;
    procedure RecalcularTotal;
    property ID: Integer read FID write FID;
    property IDProdutor: Integer read FIDProdutor write FIDProdutor;
    property NomeProdutor: string read FNomeProdutor write FNomeProdutor;
    property CPFCNPJProdutor: string read FCPFCNPJProdutor write FCPFCNPJProdutor;
    property IDDistribuidor: Integer read FIDDistribuidor write FIDDistribuidor;
    property NomeDistribuidor: string read FNomeDistribuidor write FNomeDistribuidor;
    property CNPJDistribuidor: string read FCNPJDistribuidor write FCNPJDistribuidor;
    property Status: TStatusNegociacao read FStatus write FStatus;
    property ValorTotal: Double read FValorTotal write FValorTotal;
    property DataCadastro: TDateTime read FDataCadastro write FDataCadastro;
    property DataAprovacao: TDateTime read FDataAprovacao write FDataAprovacao;
    property DataConclusao: TDateTime read FDataConclusao write FDataConclusao;
    property DataCancelamento: TDateTime read FDataCancelamento write FDataCancelamento;
    property Itens: TObjectList<TNegociacaoItem> read FItens;
  end;

function StringToStatusNegociacao(const AValue: string): TStatusNegociacao;
function StatusNegociacaoToString(const AStatus: TStatusNegociacao): string;

implementation

function StringToStatusNegociacao(const AValue: string): TStatusNegociacao;
var
  vUpper: string;
begin
  vUpper := UpperCase(Trim(AValue));
  if vUpper = 'APROVADA' then
    Result := snAprovada
  else if (vUpper = 'CONCLUIDA') or (vUpper = 'CONCLUIR') then
    Result := snConcluida
  else if vUpper = 'CANCELADA' then
    Result := snCancelada
  else
    Result := snPendente;
end;

function StatusNegociacaoToString(const AStatus: TStatusNegociacao): string;
begin
  case AStatus of
    snPendente: Result := 'PENDENTE';
    snAprovada: Result := 'APROVADA';
    snConcluida: Result := 'CONCLUIDA';
    snCancelada: Result := 'CANCELADA';
  else
    Result := 'PENDENTE';
  end;
end;

{ TStatusNegociacaoHelper }

function TStatusNegociacaoHelper.ToString: string;
begin
  Result := StatusNegociacaoToString(Self);
end;

class function TStatusNegociacaoHelper.FromString(const AValue: string): TStatusNegociacao;
begin
  Result := StringToStatusNegociacao(AValue);
end;

function TStatusNegociacaoHelper.PodeAprovar: Boolean;
begin
  Result := (Self = snPendente);
end;

function TStatusNegociacaoHelper.PodeConcluir: Boolean;
begin
  Result := (Self = snAprovada);
end;

function TStatusNegociacaoHelper.PodeCancelar: Boolean;
begin
  Result := (Self in [snPendente, snAprovada]);
end;

{ TNegociacao }

constructor TNegociacao.Create;
begin
  inherited Create;
  FID := 0;
  FIDProdutor := 0;
  FNomeProdutor := '';
  FCPFCNPJProdutor := '';
  FIDDistribuidor := 0;
  FNomeDistribuidor := '';
  FCNPJDistribuidor := '';
  FStatus := snPendente;
  FValorTotal := 0.0;
  FDataCadastro := Now;
  FDataAprovacao := 0;
  FDataConclusao := 0;
  FDataCancelamento := 0;
  FItens := TObjectList<TNegociacaoItem>.Create(True);
end;

destructor TNegociacao.Destroy;
begin
  FItens.Free;
  inherited Destroy;
end;

procedure TNegociacao.RecalcularTotal;
var
  i: Integer;
begin
  FValorTotal := 0;
  for i := 0 to FItens.Count - 1 do
    FValorTotal := FValorTotal + FItens[i].ValorTotal;
end;

end.
