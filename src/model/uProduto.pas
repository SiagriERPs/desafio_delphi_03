unit uProduto;

interface

type
  TProduto = class
  private
    FId: Integer;
    FNome: string;
    FPrecoVenda: Currency;
  public
    constructor Create(AId: Integer; ANome: string; APrecoVenda: Currency);
    property Id: Integer read FId write FId;
    property Nome: string read FNome write FNome;
    property PrecoVenda: Currency read FPrecoVenda write FPrecoVenda;

  end;

implementation

{ TProduto }

// gambiarra para incluir junto o preco venda no combobox tela Negociacoes
constructor TProduto.Create(AId: Integer; ANome: string; APrecoVenda: Currency);
begin
  Id := AId;
  Nome := ANome;
  PrecoVenda := APrecoVenda;
end;

end.
