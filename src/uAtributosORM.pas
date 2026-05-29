unit uAtributosORM;

{ Atributos customizados para mapeamento objeto-relacional (mini-ORM) }

interface

type
  Mapeamento = class(TCustomAttribute)
  private
    FNome: string;
  public
    constructor Create(const ANome: string);
    property Nome: string read FNome;
  end;

  TabelaAttribute = class(Mapeamento);

  ColunaAttribute = class(Mapeamento);

  ChaveAttribute = class(TCustomAttribute);

  IgnorarAttribute = class(TCustomAttribute);

implementation

{ Mapeamento }

constructor Mapeamento.Create(const ANome: string);
begin
  FNome := ANome;
end;

end.
