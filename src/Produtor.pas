unit Produtor;

interface

uses
  System.Generics.Collections,
  Credito,
  Distribuidor;

type
  IProdutor = interface
    ['{A1B2C3D4-E5F6-7A8B-9C0D-1E2F3A4B5C6D}']
    function GetId: Integer;
    procedure SetId(const Value: Integer);
    function GetNome: string;
    procedure SetNome(const Value: string);
    function GetCpfCnpj: string;
    procedure SetCpfCnpj(const Value: string);
    function GetCreditos: TList<ICredito>;
    procedure AdicionarCredito(const ACredito: ICredito);
    procedure RemoverCredito(const ACredito: ICredito);
    function ObterLimiteCredito(const ADistribuidor: IDistribuidor): Currency;
    function ValidarCreditoDisponivel(const ADistribuidor: IDistribuidor;
      const AValorNegociacao: Currency; const ATotalAprovado: Currency): Boolean;
    property Id: Integer read GetId write SetId;
    property Nome: string read GetNome write SetNome;
    property CpfCnpj: string read GetCpfCnpj write SetCpfCnpj;
    property Creditos: TList<ICredito> read GetCreditos;
  end;

  TProdutor = class(TInterfacedObject, IProdutor)
  private
    FId: Integer;
    FNome: string;
    FCpfCnpj: string;
    FCreditos: TList<ICredito>;
    function GetId: Integer;
    procedure SetId(const Value: Integer);
    function GetNome: string;
    procedure SetNome(const Value: string);
    function GetCpfCnpj: string;
    procedure SetCpfCnpj(const Value: string);
    function GetCreditos: TList<ICredito>;
  public
    constructor Create;
    destructor Destroy; override;
    procedure AdicionarCredito(const ACredito: ICredito);
    procedure RemoverCredito(const ACredito: ICredito);
    function ObterLimiteCredito(const ADistribuidor: IDistribuidor): Currency;
    function ValidarCreditoDisponivel(const ADistribuidor: IDistribuidor;
      const AValorNegociacao: Currency; const ATotalAprovado: Currency): Boolean;
    property Id: Integer read GetId write SetId;
    property Nome: string read GetNome write SetNome;
    property CpfCnpj: string read GetCpfCnpj write SetCpfCnpj;
    property Creditos: TList<ICredito> read GetCreditos;
  end;

implementation

{ TProdutor }

constructor TProdutor.Create;
begin
  inherited;
  FId       := 0;
  FNome     := '';
  FCpfCnpj  := '';
  FCreditos := TList<ICredito>.Create;
end;

destructor TProdutor.Destroy;
begin
  FCreditos.Free;
  inherited;
end;

function TProdutor.GetId: Integer;
begin
  Result := FId;
end;

procedure TProdutor.SetId(const Value: Integer);
begin
  FId := Value;
end;

function TProdutor.GetNome: string;
begin
  Result := FNome;
end;

procedure TProdutor.SetNome(const Value: string);
begin
  FNome := Value;
end;

function TProdutor.GetCpfCnpj: string;
begin
  Result := FCpfCnpj;
end;

procedure TProdutor.SetCpfCnpj(const Value: string);
begin
  FCpfCnpj := Value;
end;

function TProdutor.GetCreditos: TList<ICredito>;
begin
  Result := FCreditos;
end;

procedure TProdutor.AdicionarCredito(const ACredito: ICredito);
begin
  if not FCreditos.Contains(ACredito) then
    FCreditos.Add(ACredito);
end;

procedure TProdutor.RemoverCredito(const ACredito: ICredito);
begin
  FCreditos.Remove(ACredito);
end;

function TProdutor.ObterLimiteCredito(const ADistribuidor: IDistribuidor): Currency;
var
  LCredito: ICredito;
begin
  Result := 0;
  for LCredito in FCreditos do
  begin
    if LCredito.Distribuidor.Id = ADistribuidor.Id then
    begin
      Result := LCredito.Limite;
      Break;
    end;
  end;
end;

function TProdutor.ValidarCreditoDisponivel(const ADistribuidor: IDistribuidor;
  const AValorNegociacao: Currency; const ATotalAprovado: Currency): Boolean;
var
  LLimite: Currency;
begin
  LLimite := ObterLimiteCredito(ADistribuidor);
  Result  := (AValorNegociacao + ATotalAprovado) <= LLimite;
end;

end.
