unit uDistribuidor;

interface

type
  TDistribuidor = class
  private
    FCodDistribuidor: Integer;
    FNome: string;
    FCnpj: string;
    FDataCadastro: TDateTime;
  public
    property CodDistribuidor: Integer read FCodDistribuidor write FCodDistribuidor;
    property Nome: string read FNome write FNome;
    property Cnpj: string read FCnpj write FCnpj;
    property DataCadastro: TDateTime read FDataCadastro write FDataCadastro;
  end;

implementation

end.
