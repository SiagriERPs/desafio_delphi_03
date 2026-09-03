unit Model.Entidade.Produto;

interface

uses
  System.SysUtils;

type
  TProduto = class
  private
    FID: Integer;
    FNome: string;
    FPrecoVenda: Double;
    FDataCadastro: TDateTime;
  public
    constructor Create;
    property ID: Integer read FID write FID;
    property Nome: string read FNome write FNome;
    property PrecoVenda: Double read FPrecoVenda write FPrecoVenda;
    property DataCadastro: TDateTime read FDataCadastro write FDataCadastro;
  end;

implementation

{ TProduto }

constructor TProduto.Create;
begin
  inherited Create;
  FID := 0;
  FNome := '';
  FPrecoVenda := 0.0;
  FDataCadastro := Now;
end;

end.
