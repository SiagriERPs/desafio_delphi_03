unit uNegociacao;

interface

uses
  System.Generics.Collections,
  uStatusNegociacao,
  uNegociacaoItem;

type
  TNegociacao = class
  private
    FNroNegociacao: Integer;
    FCodProdutor: Integer;
    FCodDistribuidor: Integer;
    FNomeProdutor: string;
    FNomeDistribuidor: string;
    FDataCadastro: TDateTime;
    FDataAprovacao: TDateTime;
    FDataConclusao: TDateTime;
    FDataCancelamento: TDateTime;
    FStatus: TStatusNegociacao;
    FItens: TObjectList<TNegociacaoItem>;
    function GetValorTotal: Currency;
  public
    constructor Create;
    destructor Destroy; override;

    property NroNegociacao: Integer read FNroNegociacao write FNroNegociacao;
    property CodProdutor: Integer read FCodProdutor write FCodProdutor;
    property CodDistribuidor: Integer read FCodDistribuidor write FCodDistribuidor;
    property NomeProdutor: string read FNomeProdutor write FNomeProdutor;
    property NomeDistribuidor: string read FNomeDistribuidor write FNomeDistribuidor;
    property DataCadastro: TDateTime read FDataCadastro write FDataCadastro;
    property DataAprovacao: TDateTime read FDataAprovacao write FDataAprovacao;
    property DataConclusao: TDateTime read FDataConclusao write FDataConclusao;
    property DataCancelamento: TDateTime read FDataCancelamento write FDataCancelamento;
    property Status: TStatusNegociacao read FStatus write FStatus;
    property Itens: TObjectList<TNegociacaoItem> read FItens;
    property ValorTotal: Currency read GetValorTotal;
  end;

implementation

constructor TNegociacao.Create;
begin
  inherited Create;
  FItens := TObjectList<TNegociacaoItem>.Create(True);
  FStatus := snPendente;
end;

destructor TNegociacao.Destroy;
begin
  FItens.Free;
  inherited Destroy;
end;

function TNegociacao.GetValorTotal: Currency;
var
  LItem: TNegociacaoItem;
begin
  Result := 0;
  for LItem in FItens do
    Result := Result + LItem.ValorTotalItem;
end;

end.
