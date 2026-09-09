unit model.distribuidor;

interface

type
  TDistribuidor = class
  private
    FID: Integer;
    FNome: string;
    FCNPJ: string;
  public
    constructor Create;

    property ID: Integer read FID write FID;
    property Nome: string read FNome write FNome;
    property CNPJ: string read FCNPJ write FCNPJ;
  end;

implementation

{ TDistribuidor }

constructor TDistribuidor.Create;
begin
  inherited Create;
  FID := 0;
  FNome := '';
  FCNPJ := '';
end;

end.
