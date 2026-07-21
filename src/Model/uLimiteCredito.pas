unit uLimiteCredito;

interface

type
  TLimiteCredito = class
  private
    FNroLimiteCredito: Integer;
    FCodProdutor: Integer;
    FCodDistribuidor: Integer;
    FNomeDistribuidor: string;
    FValorLimite: Currency;
  public
    property NroLimiteCredito: Integer read FNroLimiteCredito write FNroLimiteCredito;
    property CodProdutor: Integer read FCodProdutor write FCodProdutor;
    property CodDistribuidor: Integer read FCodDistribuidor write FCodDistribuidor;
    property NomeDistribuidor: string read FNomeDistribuidor write FNomeDistribuidor;
    property ValorLimite: Currency read FValorLimite write FValorLimite;
  end;

implementation

end.
