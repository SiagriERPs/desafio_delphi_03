unit model.produto;

interface

type
  TProduto = class
  private
    FID: Integer;
    FNome: string;
    FPrecoVenda: Currency;
  public
    constructor Create;

    property ID: Integer read FID write FID;
    property Nome: string read FNome write FNome;
    property PrecoVenda: Currency read FPrecoVenda write FPrecoVenda;
  end;

implementation

{ TProduto }

constructor TProduto.Create;
begin
  inherited Create;
  FID := 0;
  FNome := '';
  FPrecoVenda := 0.0;
end;

end.
