unit model.negociacaoitem;

interface

type
  TNegociacaoItem = class
  private
    FID: Integer;
    FIDNegociacao: Integer;
    FIDProduto: Integer;
    FNomeProduto: string;
    FQuantidade: Double;
    FPrecoUnitario: Currency;
    FValorTotal: Currency;
    procedure SetQuantidade(const Value: Double);
    procedure SetPrecoUnitario(const Value: Currency);
    procedure RecalcularTotal;
  public
    constructor Create;

    property ID: Integer read FID write FID;
    property IDNegociacao: Integer read FIDNegociacao write FIDNegociacao;
    property IDProduto: Integer read FIDProduto write FIDProduto;
    property NomeProduto: string read FNomeProduto write FNomeProduto;
    property Quantidade: Double read FQuantidade write SetQuantidade;
    property PrecoUnitario: Currency read FPrecoUnitario write SetPrecoUnitario;
    property ValorTotal: Currency read FValorTotal write FValorTotal;
  end;

implementation

{ TNegociacaoItem }

constructor TNegociacaoItem.Create;
begin
  inherited Create;
  FID := 0;
  FIDNegociacao := 0;
  FIDProduto := 0;
  FNomeProduto := '';
  FQuantidade := 1;
  FPrecoUnitario := 0.0;
  FValorTotal := 0.0;
end;

procedure TNegociacaoItem.SetPrecoUnitario(const Value: Currency);
begin
  FPrecoUnitario := Value;
  RecalcularTotal;
end;

procedure TNegociacaoItem.SetQuantidade(const Value: Double);
begin
  FQuantidade := Value;
  RecalcularTotal;
end;

procedure TNegociacaoItem.RecalcularTotal;
begin
  FValorTotal := FQuantidade * FPrecoUnitario;
end;

end.
