unit Model.Entidade.Produtor;

interface

uses
  System.SysUtils,
  System.Generics.Collections,
  Model.Entidade.ProdutorLimite;

type
  TProdutor = class
  private
    FID: Integer;
    FNome: string;
    FCPFCNPJ: string;
    FDataCadastro: TDateTime;
    FLimites: TObjectList<TProdutorLimite>;
  public
    constructor Create;
    destructor Destroy; override;
    property ID: Integer read FID write FID;
    property Nome: string read FNome write FNome;
    property CPFCNPJ: string read FCPFCNPJ write FCPFCNPJ;
    property DataCadastro: TDateTime read FDataCadastro write FDataCadastro;
    property Limites: TObjectList<TProdutorLimite> read FLimites;
  end;

implementation

{ TProdutor }

constructor TProdutor.Create;
begin
  inherited Create;
  FID := 0;
  FNome := '';
  FCPFCNPJ := '';
  FDataCadastro := Now;
  FLimites := TObjectList<TProdutorLimite>.Create(True);
end;

destructor TProdutor.Destroy;
begin
  FLimites.Free;
  inherited Destroy;
end;

end.
