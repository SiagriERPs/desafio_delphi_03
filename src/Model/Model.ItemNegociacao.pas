unit Model.ItemNegociacao;

{ Item individual de uma negociacao (produto + quantidade) }

interface

uses
  uAtributosORM;

type
  // Item de negociacao: produto, quantidade, preco unitario e valor total
  [Tabela('ITEM_NEGOCIACAO')]
  {$M+}
  TItemNegociacao = class
  private
    FIdentificador: Integer;
    FCodigoNegociacao: Integer;
    FCodigoProduto: Integer;
    FNomeProduto: string;
    FQuantidade: Double;
    FPrecoUnitario: Currency;
    FValorTotal: Currency;
  published
    [Coluna('ID')]
    [Chave]
    property Identificador: Integer read FIdentificador write FIdentificador;
    [Coluna('NEGOCIACAO_ID')]
    property CodigoNegociacao: Integer read FCodigoNegociacao write FCodigoNegociacao;
    [Coluna('PRODUTO_ID')]
    property CodigoProduto: Integer read FCodigoProduto write FCodigoProduto;
    [Ignorar]
    property NomeProduto: string read FNomeProduto write FNomeProduto;
    [Coluna('QUANTIDADE')]
    property Quantidade: Double read FQuantidade write FQuantidade;
    [Coluna('PRECO_UNITARIO')]
    property PrecoUnitario: Currency read FPrecoUnitario write FPrecoUnitario;
    [Coluna('VALOR_TOTAL')]
    property ValorTotal: Currency read FValorTotal write FValorTotal;
    // Calcula ValorTotal a partir de Quantidade e PrecoUnitario
    procedure Calcular;
  end;

implementation

{ TItemNegociacao }

procedure TItemNegociacao.Calcular;
begin
  FValorTotal := FQuantidade * FPrecoUnitario;
end;

end.
