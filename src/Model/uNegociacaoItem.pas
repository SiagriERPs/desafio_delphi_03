unit uNegociacaoItem;

interface

type
  TNegociacaoItem = class
  private
    FCodProduto: Integer;
    FNomeProduto: string;
    FQuantidade: Double;
    FPrecoUnitario: Currency;
  public
    function ValorTotalItem: Currency;
    property CodProduto: Integer read FCodProduto write FCodProduto;
    property NomeProduto: string read FNomeProduto write FNomeProduto;
    property Quantidade: Double read FQuantidade write FQuantidade;
    property PrecoUnitario: Currency read FPrecoUnitario write FPrecoUnitario;
  end;

implementation

function TNegociacaoItem.ValorTotalItem: Currency;
begin
  Result := FQuantidade * FPrecoUnitario;
end;

end.
