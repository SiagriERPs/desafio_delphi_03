unit Model.Entidade.NegociacaoItem;

interface

type
  TNegociacaoItem = class
  private
    FID: Integer;
    FIDNegociacao: Integer;
    FIDProduto: Integer;
    FNomeProduto: string;
    FQuantidade: Double;
    FPrecoUnitario: Double;
    FValorTotal: Double;
    procedure SetQuantidade(const Value: Double);
    procedure SetPrecoUnitario(const Value: Double);
    procedure RecalcularTotal;
  public
    constructor Create;
    property ID: Integer read FID write FID;
    property IDNegociacao: Integer read FIDNegociacao write FIDNegociacao;
    property IDProduto: Integer read FIDProduto write FIDProduto;
    property NomeProduto: string read FNomeProduto write FNomeProduto;
    property Quantidade: Double read FQuantidade write SetQuantidade;
    property PrecoUnitario: Double read FPrecoUnitario write SetPrecoUnitario;
    property ValorTotal: Double read FValorTotal write FValorTotal;
  end;

implementation

{ TNegociacaoItem }

constructor TNegociacaoItem.Create;
begin
  FID := 0;
  FIDNegociacao := 0;
  FIDProduto := 0;
  FNomeProduto := '';
  FQuantidade := 1.0;
  FPrecoUnitario := 0.0;
  FValorTotal := 0.0;
end;

procedure TNegociacaoItem.RecalcularTotal;
begin
  FValorTotal := FQuantidade * FPrecoUnitario;
end;

procedure TNegociacaoItem.SetPrecoUnitario(const Value: Double);
begin
  FPrecoUnitario := Value;
  RecalcularTotal;
end;

procedure TNegociacaoItem.SetQuantidade(const Value: Double);
begin
  FQuantidade := Value;
  RecalcularTotal;
end;

end.
