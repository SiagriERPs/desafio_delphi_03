unit model.produtorlimite;

interface

type
  TProdutorLimite = class
  private
    FID: Integer;
    FIDProdutor: Integer;
    FIDDistribuidor: Integer;
    FNomeDistribuidor: string;
    FCNPJDistribuidor: string;
    FLimiteCredito: Currency;
  public
    constructor Create;

    property ID: Integer read FID write FID;
    property IDProdutor: Integer read FIDProdutor write FIDProdutor;
    property IDDistribuidor: Integer read FIDDistribuidor write FIDDistribuidor;
    property NomeDistribuidor: string read FNomeDistribuidor write FNomeDistribuidor;
    property CNPJDistribuidor: string read FCNPJDistribuidor write FCNPJDistribuidor;
    property LimiteCredito: Currency read FLimiteCredito write FLimiteCredito;
  end;

implementation

{ TProdutorLimite }

constructor TProdutorLimite.Create;
begin
  inherited Create;
  FID := 0;
  FIDProdutor := 0;
  FIDDistribuidor := 0;
  FNomeDistribuidor := '';
  FCNPJDistribuidor := '';
  FLimiteCredito := 0.0;
end;

end.
