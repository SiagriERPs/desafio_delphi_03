unit Model.Entidade.Distribuidor;

interface

uses
  System.SysUtils;

type
  TDistribuidor = class
  private
    FID: Integer;
    FNome: string;
    FCNPJ: string;
    FDataCadastro: TDateTime;
  public
    constructor Create;
    property ID: Integer read FID write FID;
    property Nome: string read FNome write FNome;
    property CNPJ: string read FCNPJ write FCNPJ;
    property DataCadastro: TDateTime read FDataCadastro write FDataCadastro;
  end;

implementation

{ TDistribuidor }

constructor TDistribuidor.Create;
begin
  inherited Create;
  FID := 0;
  FNome := '';
  FCNPJ := '';
  FDataCadastro := Now;
end;

end.
