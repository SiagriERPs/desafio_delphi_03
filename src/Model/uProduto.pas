unit uProduto;

interface

type
  TProduto = class
  private
    FCodProduto: Integer;
    FNome: string;
    FPrecoVenda: Currency;
  public
    property CodProduto: Integer read FCodProduto write FCodProduto;
    property Nome: string read FNome write FNome;
    property PrecoVenda: Currency read FPrecoVenda write FPrecoVenda;
  end;

implementation

end.
