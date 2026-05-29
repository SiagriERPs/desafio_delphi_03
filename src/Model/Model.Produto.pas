unit Model.Produto;

{ Entidade de produto (insumo agricola) }

interface

uses
  uAtributosORM;

type
  // Produto/insumo com nome e preco de venda
  [Tabela('PRODUTO')]
  {$M+}
  TProduto = class
  private
    FIdentificador: Integer;
    FNome: string;
    FPrecoVenda: Currency;
  published
    [Coluna('ID')]
    [Chave]
    property Identificador: Integer read FIdentificador write FIdentificador;
    [Coluna('NOME')]
    property Nome: string read FNome write FNome;
    [Coluna('PRECO_VENDA')]
    property PrecoVenda: Currency read FPrecoVenda write FPrecoVenda;
  end;

implementation

end.
