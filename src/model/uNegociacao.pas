unit uNegociacao;

interface

type
  TNegociacao = class
  private
    FId: Integer;
    FIdProduto: Integer;
    FIdProdutor: Integer;
    FIdDistribuidor: Integer;
    FStatus: string;
    FDataCadastro: TDate;
    FDataAprovacao: TDate;
    FDataConclusao: TDate;
    FDataCancelamento: TDate;
    FCodigoNegociacao: Integer;
    FValorTotalNegoc: Currency;
  public
    property Id: Integer read FId write FId;
    property IdProduto: Integer read FIdProduto write FIdProduto;
    property IdProdutor: Integer read FIdProdutor write FIdProdutor;
    property IdDistribuidor: Integer read FIdDistribuidor write FIdDistribuidor;
    property CodigoNegociacao: Integer read FCodigoNegociacao write FCodigoNegociacao;
    property Status: string read FStatus write FStatus;
    property DataCadastro: TDate read FDataCadastro write FDataCadastro;
    property DataAprovacao: TDate read FDataAprovacao write FDataAprovacao;
    property DataConclusao: TDate read FDataConclusao write FDataConclusao;
    property DataCancelamento: TDate read FDataCancelamento write FDataCancelamento;
    property ValorTotalNegoc: Currency read FValorTotalNegoc write FValorTotalNegoc;
  end;

implementation

end.
