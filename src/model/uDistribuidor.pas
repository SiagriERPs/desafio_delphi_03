unit uDistribuidor;

interface

type

  TDistribuidor = class
  private
    FId: Integer;
    FNome: string;
    FCNPJ: string;
  public
    property Id: Integer read FId write FId;
    property Nome: string read FNome write FNome;
    property CNPJ: string read FCNPJ write FCNPJ;
  end;

implementation

end.
