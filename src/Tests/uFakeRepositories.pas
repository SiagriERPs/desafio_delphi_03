unit uFakeRepositories;

interface

uses
  System.Generics.Collections,
  uNegociacao,
  uNegociacaoResumo,
  uNegociacaoItem,
  uStatusNegociacao,
  uNegociacaoRepository,
  uLimiteCreditoRepository,
  uLimiteCredito;

type
  TRegistroFake = record
    CodProdutor: Integer;
    CodDistribuidor: Integer;
    ValorTotal: Currency;
    Status: TStatusNegociacao;
  end;

  TFakeNegociacaoRepository = class(TInterfacedObject, INegociacaoRepository)
  private
    FRegistros: TDictionary<Integer, TRegistroFake>;
    FProximoNumero: Integer;
    FSomaComprometidaOverride: Currency;
  public
    constructor Create;
    destructor Destroy; override;
    function Inserir(ANegociacao: TNegociacao): Integer;
    procedure Atualizar(ANegociacao: TNegociacao);
    procedure AtualizarStatus(ANroNegociacao: Integer; AStatus: TStatusNegociacao; ADataTransicao: TDateTime);
    function BuscarPorNumero(ANroNegociacao: Integer): TNegociacao;
    function Consultar(ACodProdutor: Integer = 0; ACodDistribuidor: Integer = 0): TObjectList<TNegociacaoResumo>;
    function SomaComprometida(ACodProdutor, ACodDistribuidor: Integer; ANroNegociacaoIgnorar: Integer = 0): Currency;
    property SomaComprometidaOverride: Currency read FSomaComprometidaOverride write FSomaComprometidaOverride;
  end;

  TFakeLimiteCreditoRepository = class(TInterfacedObject, ILimiteCreditoRepository)
  private
    FValorLimite: Currency;
  public
    constructor Create(AValorLimite: Currency);

    function ListarPorProdutor(ACodProdutor: Integer): TObjectList<TLimiteCredito>;
    function ObterValorLimite(ACodProdutor, ACodDistribuidor: Integer): Currency;
    procedure SalvarLimites(ACodProdutor: Integer; ALimites: TObjectList<TLimiteCredito>);
  end;

implementation

{ TFakeNegociacaoRepository }

constructor TFakeNegociacaoRepository.Create;
begin
  inherited Create;
  FRegistros := TDictionary<Integer, TRegistroFake>.Create;
  FProximoNumero := 1;
end;

destructor TFakeNegociacaoRepository.Destroy;
begin
  FRegistros.Free;
  inherited Destroy;
end;

function TFakeNegociacaoRepository.Inserir(ANegociacao: TNegociacao): Integer;
var
  LRegistro: TRegistroFake;
begin
  Result := FProximoNumero;
  Inc(FProximoNumero);

  LRegistro.CodProdutor := ANegociacao.CodProdutor;
  LRegistro.CodDistribuidor := ANegociacao.CodDistribuidor;
  LRegistro.ValorTotal := ANegociacao.ValorTotal;
  LRegistro.Status := snPendente;
  FRegistros.Add(Result, LRegistro);

  ANegociacao.NroNegociacao := Result;
end;

procedure TFakeNegociacaoRepository.Atualizar(ANegociacao: TNegociacao);
var
  LRegistro: TRegistroFake;
begin
  LRegistro := FRegistros[ANegociacao.NroNegociacao];
  LRegistro.CodProdutor := ANegociacao.CodProdutor;
  LRegistro.CodDistribuidor := ANegociacao.CodDistribuidor;
  LRegistro.ValorTotal := ANegociacao.ValorTotal;
  FRegistros[ANegociacao.NroNegociacao] := LRegistro;
end;

procedure TFakeNegociacaoRepository.AtualizarStatus(ANroNegociacao: Integer; AStatus: TStatusNegociacao; ADataTransicao: TDateTime);
var
  LRegistro: TRegistroFake;
begin
  LRegistro := FRegistros[ANroNegociacao];
  LRegistro.Status := AStatus;
  FRegistros[ANroNegociacao] := LRegistro;
end;

function TFakeNegociacaoRepository.BuscarPorNumero(ANroNegociacao: Integer): TNegociacao;
var
  LRegistro: TRegistroFake;
  LItem: TNegociacaoItem;
begin
  Result := nil;
  if not FRegistros.TryGetValue(ANroNegociacao, LRegistro) then
    Exit;

  Result := TNegociacao.Create;
  Result.NroNegociacao := ANroNegociacao;
  Result.CodProdutor := LRegistro.CodProdutor;
  Result.CodDistribuidor := LRegistro.CodDistribuidor;
  Result.Status := LRegistro.Status;

  LItem := TNegociacaoItem.Create;
  LItem.Quantidade := 1;
  LItem.PrecoUnitario := LRegistro.ValorTotal;
  Result.Itens.Add(LItem);
end;

function TFakeNegociacaoRepository.Consultar(ACodProdutor: Integer; ACodDistribuidor: Integer): TObjectList<TNegociacaoResumo>;
begin
  Result := TObjectList<TNegociacaoResumo>.Create(True);
end;

function TFakeNegociacaoRepository.SomaComprometida(ACodProdutor, ACodDistribuidor: Integer;
  ANroNegociacaoIgnorar: Integer): Currency;
begin
  Result := FSomaComprometidaOverride;
end;

{ TFakeLimiteCreditoRepository }

constructor TFakeLimiteCreditoRepository.Create(AValorLimite: Currency);
begin
  inherited Create;
  FValorLimite := AValorLimite;
end;

function TFakeLimiteCreditoRepository.ListarPorProdutor(ACodProdutor: Integer): TObjectList<TLimiteCredito>;
begin
  Result := TObjectList<TLimiteCredito>.Create(True);
end;

function TFakeLimiteCreditoRepository.ObterValorLimite(ACodProdutor, ACodDistribuidor: Integer): Currency;
begin
  Result := FValorLimite;
end;

procedure TFakeLimiteCreditoRepository.SalvarLimites(ACodProdutor: Integer; ALimites: TObjectList<TLimiteCredito>);
begin
  // não utilizado
end;

end.
