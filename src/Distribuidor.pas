unit Distribuidor;

interface

type
  IDistribuidor = interface
    ['{2A3F5D8E-1B4C-4E7A-9F2D-6C8B3A1E5F9D}']
    function GetId: Integer;
    procedure SetId(const Value: Integer);
    function GetNome: string;
    procedure SetNome(const Value: string);
    function GetCnpj: string;
    procedure SetCnpj(const Value: string);
    property Id: Integer read GetId write SetId;
    property Nome: string read GetNome write SetNome;
    property Cnpj: string read GetCnpj write SetCnpj;
  end;

  TDistribuidor = class(TInterfacedObject, IDistribuidor)
  private
    FId: Integer;
    FNome: string;
    FCnpj: string;
    function GetId: Integer;
    procedure SetId(const Value: Integer);
    function GetNome: string;
    procedure SetNome(const Value: string);
    function GetCnpj: string;
    procedure SetCnpj(const Value: string);
  public
    constructor Create;
    destructor Destroy; override;
    property Id: Integer read GetId write SetId;
    property Nome: string read GetNome write SetNome;
    property Cnpj: string read GetCnpj write SetCnpj;
  end;

implementation

{ TDistribuidor }

constructor TDistribuidor.Create;
begin
  inherited;
  FId   := 0;
  FNome := '';
  FCnpj := '';
end;

destructor TDistribuidor.Destroy;
begin
  inherited;
end;

function TDistribuidor.GetId: Integer;
begin
  Result := FId;
end;

procedure TDistribuidor.SetId(const Value: Integer);
begin
  FId := Value;
end;

function TDistribuidor.GetNome: string;
begin
  Result := FNome;
end;

procedure TDistribuidor.SetNome(const Value: string);
begin
  FNome := Value;
end;

function TDistribuidor.GetCnpj: string;
begin
  Result := FCnpj;
end;

procedure TDistribuidor.SetCnpj(const Value: string);
begin
  FCnpj := Value;
end;

end.
