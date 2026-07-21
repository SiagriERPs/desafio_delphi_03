unit uProdutor;

interface

type
  TProdutor = class
  private
    FCodProdutor: Integer;
    FNome: string;
    FCpfCnpj: string;
    FDataCadastro: TDateTime;
  public
    property CodProdutor: Integer read FCodProdutor write FCodProdutor;
    property Nome: string read FNome write FNome;
    property CpfCnpj: string read FCpfCnpj write FCpfCnpj;
    property DataCadastro: TDateTime read FDataCadastro write FDataCadastro;
  end;

implementation

end.
