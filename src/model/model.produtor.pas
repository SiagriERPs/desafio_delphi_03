unit model.produtor;

interface

uses
  System.Generics.Collections, model.enums, model.produtorlimite;

type
  TProdutor = class
  private
    FID: Integer;
    FNome: string;
    FCPFCnpj: string;
    FTipoPessoa: TTipoPessoa;
    FLimites: TObjectList<TProdutorLimite>;
  public
    constructor Create;
    destructor Destroy; override;

    property ID: Integer read FID write FID;
    property Nome: string read FNome write FNome;
    property CPFCnpj: string read FCPFCnpj write FCPFCnpj;
    property TipoPessoa: TTipoPessoa read FTipoPessoa write FTipoPessoa;
    property Limites: TObjectList<TProdutorLimite> read FLimites;

    function ObterLimitePorDistribuidor(const AIDDistribuidor: Integer): Currency;
  end;

implementation

{ TProdutor }

constructor TProdutor.Create;
begin
  inherited Create;
  FID := 0;
  FNome := '';
  FCPFCnpj := '';
  FTipoPessoa := tpFisica;
  FLimites := TObjectList<TProdutorLimite>.Create(True);
end;

destructor TProdutor.Destroy;
begin
  FLimites.Free;
  inherited Destroy;
end;

function TProdutor.ObterLimitePorDistribuidor(const AIDDistribuidor: Integer): Currency;
var
  Item: TProdutorLimite;
begin
  Result := 0.0;
  for Item in FLimites do
  begin
    if Item.IDDistribuidor = AIDDistribuidor then
      Exit(Item.LimiteCredito);
  end;
end;

end.
