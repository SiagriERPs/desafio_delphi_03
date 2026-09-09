unit testes.credito;

interface

procedure ExecutarTestesCredito;

implementation

uses
  System.SysUtils, System.Generics.Collections,
  model.produtor, model.distribuidor, model.negociacao, model.enums,
  repository.interfaces,
  service.interfaces, service.credito;

type
  TMockProdutorRepository = class(TInterfacedObject, IProdutorRepository)
  private
    FProdutores: TObjectList<TProdutor>;
  public
    LimiteConfigurado: Currency;

    constructor Create;
    destructor Destroy; override;

    function Inserir(AProdutor: TProdutor): Integer;
    procedure Atualizar(AProdutor: TProdutor);
    procedure Excluir(const AID: Integer);
    function ObterPorId(const AID: Integer; const ACarregarLimites: Boolean = True): TProdutor;
    function ObterPorDocumento(const ADocumento: string): TProdutor;
    function ListarTodos: TObjectList<TProdutor>;
    procedure CarregarLimites(AProdutor: TProdutor);
    procedure SalvarLimites(AProdutor: TProdutor);
    function ObterLimite(const AIDProdutor, AIDDistribuidor: Integer): Currency;
    procedure DefinirLimite(const AIDProdutor, AIDDistribuidor: Integer; const ALimite: Currency);
    procedure ExcluirLimite(const AIDLimite: Integer);
  end;

  TMockNegociacaoRepository = class(TInterfacedObject, INegociacaoRepository)
  private
    FNegociacoes: TObjectList<TNegociacao>;
  public
    TotalAprovadoConfigurado: Currency;

    constructor Create;
    destructor Destroy; override;

    function Inserir(ANegociacao: TNegociacao): Integer;
    procedure Atualizar(ANegociacao: TNegociacao);
    procedure Excluir(const AID: Integer);
    function ObterPorId(const AID: Integer): TNegociacao;
    procedure CarregarItens(ANegociacao: TNegociacao);
    procedure AtualizarStatus(const AID: Integer; const AStatus: TStatusNegociacao; const AData: TDateTime);
    function ObterTotalAprovado(const AIDProdutor, AIDDistribuidor: Integer; const AIDDesconsiderar: Integer = 0): Currency;
    function Consultar(const AIDProdutor: Integer = 0;
                       const AIDDistribuidor: Integer = 0;
                       const AStatus: string = ''): TObjectList<TNegociacao>;
    function ObterTotaisDashboard: TDashboardTotais;
    function ListarRecentes(const ALimite: Integer = 10): TObjectList<TNegociacao>;
  end;

{ TMockProdutorRepository }

constructor TMockProdutorRepository.Create;
begin
  FProdutores := TObjectList<TProdutor>.Create;
end;

destructor TMockProdutorRepository.Destroy;
begin
  FProdutores.Free;
  inherited;
end;

function TMockProdutorRepository.Inserir(AProdutor: TProdutor): Integer;
begin
  AProdutor.ID := FProdutores.Count + 1;
  FProdutores.Add(TProdutor.Create);
  // Clona estado no mock
  FProdutores.Last.ID := AProdutor.ID;
  FProdutores.Last.Nome := AProdutor.Nome;
  Result := AProdutor.ID;
end;

procedure TMockProdutorRepository.Atualizar(AProdutor: TProdutor); begin end;
procedure TMockProdutorRepository.Excluir(const AID: Integer); begin end;

function TMockProdutorRepository.ObterPorId(const AID: Integer; const ACarregarLimites: Boolean): TProdutor;
var
  P: TProdutor;
begin
  Result := nil;
  for P in FProdutores do
    if P.ID = AID then
    begin
      Result := TProdutor.Create;
      Result.ID := P.ID;
      Result.Nome := P.Nome;
      Break;
    end;
end;

function TMockProdutorRepository.ObterPorDocumento(const ADocumento: string): TProdutor; begin Result := nil; end;
function TMockProdutorRepository.ListarTodos: TObjectList<TProdutor>; begin Result := nil; end;
procedure TMockProdutorRepository.CarregarLimites(AProdutor: TProdutor); begin end;
procedure TMockProdutorRepository.SalvarLimites(AProdutor: TProdutor); begin end;
function TMockProdutorRepository.ObterLimite(const AIDProdutor, AIDDistribuidor: Integer): Currency;
begin
  Result := LimiteConfigurado;
end;
procedure TMockProdutorRepository.DefinirLimite(const AIDProdutor, AIDDistribuidor: Integer; const ALimite: Currency); begin end;
procedure TMockProdutorRepository.ExcluirLimite(const AIDLimite: Integer); begin end;

{ TMockNegociacaoRepository }

constructor TMockNegociacaoRepository.Create;
begin
  FNegociacoes := TObjectList<TNegociacao>.Create;
end;

destructor TMockNegociacaoRepository.Destroy;
begin
  FNegociacoes.Free;
  inherited;
end;

function TMockNegociacaoRepository.Inserir(ANegociacao: TNegociacao): Integer;
begin
  ANegociacao.ID := FNegociacoes.Count + 1;
  FNegociacoes.Add(TNegociacao.Create);
  FNegociacoes.Last.ID := ANegociacao.ID;
  FNegociacoes.Last.ValorTotal := ANegociacao.ValorTotal;
  Result := ANegociacao.ID;
end;

procedure TMockNegociacaoRepository.Atualizar(ANegociacao: TNegociacao); begin end;
procedure TMockNegociacaoRepository.Excluir(const AID: Integer); begin end;
function TMockNegociacaoRepository.ObterPorId(const AID: Integer): TNegociacao;
var
  N: TNegociacao;
begin
  Result := nil;
  for N in FNegociacoes do
    if N.ID = AID then
    begin
      Result := TNegociacao.Create;
      Result.ID := N.ID;
      Result.ValorTotal := N.ValorTotal;
      Break;
    end;
end;
procedure TMockNegociacaoRepository.CarregarItens(ANegociacao: TNegociacao); begin end;
procedure TMockNegociacaoRepository.AtualizarStatus(const AID: Integer; const AStatus: TStatusNegociacao; const AData: TDateTime); begin end;
function TMockNegociacaoRepository.ObterTotalAprovado(const AIDProdutor, AIDDistribuidor: Integer; const AIDDesconsiderar: Integer): Currency;
begin
  Result := TotalAprovadoConfigurado;
end;
function TMockNegociacaoRepository.Consultar(const AIDProdutor, AIDDistribuidor: Integer; const AStatus: string): TObjectList<TNegociacao>;
begin
  Result := nil;
end;
function TMockNegociacaoRepository.ObterTotaisDashboard: TDashboardTotais;
begin
  Result := Default(TDashboardTotais);
end;
function TMockNegociacaoRepository.ListarRecentes(const ALimite: Integer): TObjectList<TNegociacao>;
begin
  Result := nil;
end;

procedure ExecutarTestesCredito;
var
  MockProdutorRepository: TMockProdutorRepository;
  MockNegociacaoRepository: TMockNegociacaoRepository;
  CreditoService: ICreditoService;
  Resumo: TResumoCredito;
  Bloqueou: Boolean;
begin
  WriteLn('--- Limite de credito ---');

  MockProdutorRepository := TMockProdutorRepository.Create;
  MockNegociacaoRepository := TMockNegociacaoRepository.Create;
  CreditoService := TCreditoService.Create(MockProdutorRepository, MockNegociacaoRepository);

  MockProdutorRepository.LimiteConfigurado := 60000.00;
  MockNegociacaoRepository.TotalAprovadoConfigurado := 0.00;

  Resumo := CreditoService.ObterResumoCredito(1, 1);
  if Resumo.LimiteTotal <> 60000.00 then
    raise Exception.Create('Cenário 1: Limite total incorreto!');
  if Resumo.TotalComprometido <> 0.00 then
    raise Exception.Create('Cenário 1: Total comprometido deveria ser 0!');
  if Resumo.LimiteDisponivel <> 60000.00 then
    raise Exception.Create('Cenário 1: Limite disponível deveria ser 60.000!');

  try
    CreditoService.ValidarCredito(1, 1, 50000.00);
  except
    on E: Exception do
      raise Exception.Create('Cenário 1 falhou: Negociação de 50.000 deveria ser permitida! Erro: ' + E.Message);
  end;

  MockProdutorRepository.LimiteConfigurado := 60000.00;
  MockNegociacaoRepository.TotalAprovadoConfigurado := 20000.00;

  Resumo := CreditoService.ObterResumoCredito(1, 1);
  if Resumo.LimiteDisponivel <> 40000.00 then
    raise Exception.Create('Cenário 2: Limite disponível deveria ser 40.000!');

  Bloqueou := False;
  try
    CreditoService.ValidarCredito(1, 1, 50000.00);
  except
    on E: Exception do
    begin
      Bloqueou := True;
      if Pos('40.000', E.Message) = 0 then
        raise Exception.Create('Cenário 2: A mensagem deve informar saldo disponível de 40.000!');
    end;
  end;

  if not Bloqueou then
    raise Exception.Create('Cenário 2 falhou: A negociação deveria ter sido bloqueada por limite insuficiente!');

  try
    CreditoService.ValidarCredito(1, 1, 40000.00);
  except
    on E: Exception do
      raise Exception.Create('Cenário 3 falhou: Negociação de 40.000 deveria ser permitida! Erro: ' + E.Message);
  end;

  MockProdutorRepository.LimiteConfigurado := 0.00;
  MockNegociacaoRepository.TotalAprovadoConfigurado := 0.00;

  Bloqueou := False;
  try
    CreditoService.ValidarCredito(1, 1, 1000.00);
  except
    Bloqueou := True;
  end;

  if not Bloqueou then
    raise Exception.Create('Cenário 4 falhou: Produtor sem limite deveria ser bloqueado!');

  WriteLn('[OK] Limite de credito');
end;

end.
