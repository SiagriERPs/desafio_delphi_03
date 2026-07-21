unit uNegociacaoResumo;

interface

uses
  uStatusNegociacao;

type
  TNegociacaoResumo = class
  private
    FNroNegociacao: Integer;
    FNomeProdutor: string;
    FNomeDistribuidor: string;
    FDataCadastro: TDateTime;
    FDataAprovacao: TDateTime;
    FDataConclusao: TDateTime;
    FDataCancelamento: TDateTime;
    FValorTotal: Currency;
    FStatus: TStatusNegociacao;
  public
    property NroNegociacao: Integer read FNroNegociacao write FNroNegociacao;
    property NomeProdutor: string read FNomeProdutor write FNomeProdutor;
    property NomeDistribuidor: string read FNomeDistribuidor write FNomeDistribuidor;
    property DataCadastro: TDateTime read FDataCadastro write FDataCadastro;
    property DataAprovacao: TDateTime read FDataAprovacao write FDataAprovacao;
    property DataConclusao: TDateTime read FDataConclusao write FDataConclusao;
    property DataCancelamento: TDateTime read FDataCancelamento write FDataCancelamento;
    property ValorTotal: Currency read FValorTotal write FValorTotal;
    property Status: TStatusNegociacao read FStatus write FStatus;
  end;

implementation

end.
