unit uProdutosNegocicacaoItems;

interface

type
  TProdutosNegociacaoItems = class
  private
    FId: Integer;
    FIdProduto: Integer;
    FIdNegociacao: Integer;
  public
    property ID: Integer read FId write FId;
    property IdProduto: Integer read FIdProduto write FIdProduto;
    property IdNegociacao: Integer read FIdNegociacao write FIdNegociacao;
  end;

implementation

end.
