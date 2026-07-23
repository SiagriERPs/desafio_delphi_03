unit uProdutor;

interface

type
  TProdutor = class
  private
    FId: Integer;
    FNome: string;
    FCPF_CNPJ: string;
  public
    property Id: Integer read FId write FId;
    property Nome: string read FNome write FNome;
    property CPF_CNPJ: string read FCPF_CNPJ write FCPF_CNPJ;
  end;


implementation

end.
