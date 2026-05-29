unit Credito;

interface

uses
  Distribuidor;

type
  ICredito = interface
    ['{7E4B2C91-3D5F-4A8E-B6C2-1F9D3E7A5B2C}']
    function GetId: Integer;
    procedure SetId(const Value: Integer);
    function GetIdProdutor: Integer;
    procedure SetIdProdutor(const Value: Integer);
    function GetDistribuidor: IDistribuidor;
    procedure SetDistribuidor(const Value: IDistribuidor);
    function GetLimite: Currency;
    procedure SetLimite(const Value: Currency);
    property Id: Integer read GetId write SetId;
    property IdProdutor: Integer read GetIdProdutor write SetIdProdutor;
    property Distribuidor: IDistribuidor read GetDistribuidor write SetDistribuidor;
    property Limite: Currency read GetLimite write SetLimite;
  end;

  TCredito = class(TInterfacedObject, ICredito)
  private
    FId: Integer;
    FIdProdutor: Integer;
    FDistribuidor: IDistribuidor;
    FLimite: Currency;
    function GetId: Integer;
    procedure SetId(const Value: Integer);
    function GetIdProdutor: Integer;
    procedure SetIdProdutor(const Value: Integer);
    function GetDistribuidor: IDistribuidor;
    procedure SetDistribuidor(const Value: IDistribuidor);
    function GetLimite: Currency;
    procedure SetLimite(const Value: Currency);
  public
    constructor Create;
    destructor Destroy; override;
    property Id: Integer read GetId write SetId;
    property IdProdutor: Integer read GetIdProdutor write SetIdProdutor;
    property Distribuidor: IDistribuidor read GetDistribuidor write SetDistribuidor;
    property Limite: Currency read GetLimite write SetLimite;
  end;

implementation

{ TCredito }

constructor TCredito.Create;
begin
  inherited;
  FId         := 0;
  FIdProdutor := 0;
  FLimite     := 0;
end;

destructor TCredito.Destroy;
begin
  FDistribuidor := nil;
  inherited;
end;

function TCredito.GetId: Integer;
begin
  Result := FId;
end;

procedure TCredito.SetId(const Value: Integer);
begin
  FId := Value;
end;

function TCredito.GetIdProdutor: Integer;
begin
  Result := FIdProdutor;
end;

procedure TCredito.SetIdProdutor(const Value: Integer);
begin
  FIdProdutor := Value;
end;

function TCredito.GetDistribuidor: IDistribuidor;
begin
  Result := FDistribuidor;
end;

procedure TCredito.SetDistribuidor(const Value: IDistribuidor);
begin
  FDistribuidor := Value;
end;

function TCredito.GetLimite: Currency;
begin
  Result := FLimite;
end;

procedure TCredito.SetLimite(const Value: Currency);
begin
  FLimite := Value;
end;

end.
