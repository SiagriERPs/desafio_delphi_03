unit Produto;

interface

type
  IProduto = interface
    ['{F9E8D7C6-B5A4-3291-8076-5F4E3D2C1B0A}']
    function GetId: Integer;
    procedure SetId(const Value: Integer);
    function GetNome: string;
    procedure SetNome(const Value: string);
    function GetPrecoVenda: Currency;
    procedure SetPrecoVenda(const Value: Currency);
    property Id: Integer read GetId write SetId;
    property Nome: string read GetNome write SetNome;
    property PrecoVenda: Currency read GetPrecoVenda write SetPrecoVenda;
  end;

  TProduto = class(TInterfacedObject, IProduto)
  private
    FId: Integer;
    FNome: string;
    FPrecoVenda: Currency;
    function GetId: Integer;
    procedure SetId(const Value: Integer);
    function GetNome: string;
    procedure SetNome(const Value: string);
    function GetPrecoVenda: Currency;
    procedure SetPrecoVenda(const Value: Currency);
  public
    constructor Create;
    destructor Destroy; override;
    property Id: Integer read GetId write SetId;
    property Nome: string read GetNome write SetNome;
    property PrecoVenda: Currency read GetPrecoVenda write SetPrecoVenda;
  end;

implementation

{ TProduto }

constructor TProduto.Create;
begin
  inherited;
  FId         := 0;
  FNome       := '';
  FPrecoVenda := 0;
end;

destructor TProduto.Destroy;
begin
  inherited;
end;

function TProduto.GetId: Integer;
begin
  Result := FId;
end;

procedure TProduto.SetId(const Value: Integer);
begin
  FId := Value;
end;

function TProduto.GetNome: string;
begin
  Result := FNome;
end;

procedure TProduto.SetNome(const Value: string);
begin
  FNome := Value;
end;

function TProduto.GetPrecoVenda: Currency;
begin
  Result := FPrecoVenda;
end;

procedure TProduto.SetPrecoVenda(const Value: Currency);
begin
  FPrecoVenda := Value;
end;

end.
