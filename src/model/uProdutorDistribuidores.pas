unit uProdutorDistribuidores;

interface

type
  TProdutorDistribuidor = class
  private
    FId: Integer;
    FIdProduto: Integer;
    FIdDistribuidor: Integer;
    FLimiteCredito: Currency;
  public
    property Id: Integer read FId write FId;
    property IdProduto: Integer read FIdProduto write FIdProduto;
    property IdDistribuidor: Integer read FIdDistribuidor write FIdDistribuidor;
    property LimiteCredito: Currency read FLimiteCredito write FLimiteCredito;
  end;

implementation

end.
