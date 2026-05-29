unit Model.Distribuidor;

{ Entidade de distribuidor de insumos }

interface

uses
  uAtributosORM;

type
  // Distribuidor de insumos agricolas
  [Tabela('DISTRIBUIDOR')]
  {$M+}
  TDistribuidor = class
  private
    FIdentificador: Integer;
    FNome: string;
    FCnpj: string;
  published
    [Coluna('ID')]
    [Chave]
    property Identificador: Integer read FIdentificador write FIdentificador;
    [Coluna('NOME')]
    property Nome: string read FNome write FNome;
    [Coluna('CNPJ')]
    property Cnpj: string read FCnpj write FCnpj;
  end;

implementation

end.
