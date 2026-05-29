unit Service.Produtor;

{ Regras de negocio de produtor: CRUD + limites de credito + calculo de saldo }

interface

uses
  System.Generics.Collections,
  Model.Produtor,
  Repository.Interfaces,
  Infra.Connection;

type
  IServicoProdutor = interface
    ['{9F8E7D6C-5B4A-3C2D-1E0F-9A8B7C6D5E4F}']
    function BuscarPorId(const AIdentificador: Integer): TProdutor;
    function BuscarTodos: TObjectList<TProdutor>;
    function BuscarPorCpfCnpj(const ACpfCnpj: string): TProdutor;
    procedure Salvar(const AEntidade: TProdutor);
    procedure Excluir(const AIdentificador: Integer);
    procedure SalvarLimiteCredito(const AProdutor: TProdutor; const ALimite: TLimiteCredito);
    procedure ExcluirLimiteCredito(const AIdentificadorLimite: Integer);
    function CalcularSaldoDisponivel(const ACodigoProdutor, ACodigoDistribuidor: Integer;
      const ABloquear: Boolean = False): Currency;
    function ObterLimite(const ACodigoProdutor, ACodigoDistribuidor: Integer;
      const ABloquear: Boolean = False): Currency;
  end;

  TServicoProdutor = class(TInterfacedObject, IServicoProdutor)
  private
    FRepositorioProdutor: IRepositorioProdutor;
    FRepositorioNegociacao: IRepositorioNegociacao;
    FTransacao: ITransacaoGerenciada;
  public
    constructor Create(const ARepositorioProdutor: IRepositorioProdutor;
      const ARepositorioNegociacao: IRepositorioNegociacao;
      const ATransacao: ITransacaoGerenciada);
    function BuscarPorId(const AIdentificador: Integer): TProdutor;
    function BuscarTodos: TObjectList<TProdutor>;
    function BuscarPorCpfCnpj(const ACpfCnpj: string): TProdutor;
    procedure Salvar(const AEntidade: TProdutor);
    procedure Excluir(const AIdentificador: Integer);
    procedure SalvarLimiteCredito(const AProdutor: TProdutor; const ALimite: TLimiteCredito);
    procedure ExcluirLimiteCredito(const AIdentificadorLimite: Integer);
    function CalcularSaldoDisponivel(const ACodigoProdutor, ACodigoDistribuidor: Integer;
      const ABloquear: Boolean = False): Currency;
    function ObterLimite(const ACodigoProdutor, ACodigoDistribuidor: Integer;
      const ABloquear: Boolean = False): Currency;
  end;

implementation

uses
  System.SysUtils,
  uCriptografia;

{ TServicoProdutor }

constructor TServicoProdutor.Create(
  const ARepositorioProdutor: IRepositorioProdutor;
  const ARepositorioNegociacao: IRepositorioNegociacao;
  const ATransacao: ITransacaoGerenciada);
begin
  inherited Create;
  FRepositorioProdutor := ARepositorioProdutor;
  FRepositorioNegociacao := ARepositorioNegociacao;
  FTransacao := ATransacao;
end;

function TServicoProdutor.BuscarPorId(const AIdentificador: Integer): TProdutor;
begin
  Result := FRepositorioProdutor.BuscarPorId(AIdentificador);
  if Assigned(Result) then
    try
      Result.CpfCnpj := TCriptografia.Descriptografar(Result.CpfCnpj);
    except
      Result.Free;
      raise;
    end;
end;

function TServicoProdutor.BuscarTodos: TObjectList<TProdutor>;
begin
  Result := FRepositorioProdutor.BuscarTodos;
  try
    for var LItem in Result do
      LItem.CpfCnpj := TCriptografia.Descriptografar(LItem.CpfCnpj);
  except
    Result.Free;
    raise;
  end;
end;

function TServicoProdutor.BuscarPorCpfCnpj(const ACpfCnpj: string): TProdutor;
var
  LCpfCnpjCifrado: string;
begin
  LCpfCnpjCifrado := TCriptografia.Criptografar(ACpfCnpj);
  Result := FRepositorioProdutor.BuscarPorCpfCnpj(LCpfCnpjCifrado);
  if Assigned(Result) then
    try
      Result.CpfCnpj := TCriptografia.Descriptografar(Result.CpfCnpj);
    except
      Result.Free;
      raise;
    end;
end;

procedure TServicoProdutor.Salvar(const AEntidade: TProdutor);
var
  LOriginalCpfCnpj: string;
begin
  LOriginalCpfCnpj := AEntidade.CpfCnpj;
  AEntidade.CpfCnpj := TCriptografia.Criptografar(AEntidade.CpfCnpj);
  try
    FTransacao.Iniciar;
    try
      FRepositorioProdutor.Salvar(AEntidade);
      FTransacao.Confirmar;
    except
      FTransacao.Reverter;
      raise;
    end;
  finally
    AEntidade.CpfCnpj := LOriginalCpfCnpj;
  end;
end;

procedure TServicoProdutor.Excluir(const AIdentificador: Integer);
begin
  FTransacao.Iniciar;
  try
    FRepositorioProdutor.Excluir(AIdentificador);
    FTransacao.Confirmar;
  except
    FTransacao.Reverter;
    raise;
  end;
end;

procedure TServicoProdutor.SalvarLimiteCredito(const AProdutor: TProdutor;
  const ALimite: TLimiteCredito);
begin
  FTransacao.Iniciar;
  try
    FRepositorioProdutor.SalvarLimiteCredito(AProdutor, ALimite);
    FTransacao.Confirmar;
  except
    FTransacao.Reverter;
    raise;
  end;
end;

procedure TServicoProdutor.ExcluirLimiteCredito(const AIdentificadorLimite: Integer);
begin
  FTransacao.Iniciar;
  try
    FRepositorioProdutor.ExcluirLimiteCredito(AIdentificadorLimite);
    FTransacao.Confirmar;
  except
    FTransacao.Reverter;
    raise;
  end;
end;

function TServicoProdutor.ObterLimite(const ACodigoProdutor,
  ACodigoDistribuidor: Integer; const ABloquear: Boolean): Currency;
begin
  Result := FRepositorioProdutor.ObterLimite(ACodigoProdutor, ACodigoDistribuidor, ABloquear);
end;

function TServicoProdutor.CalcularSaldoDisponivel(const ACodigoProdutor,
  ACodigoDistribuidor: Integer; const ABloquear: Boolean): Currency;
begin
  var LLimite := FRepositorioProdutor.ObterLimite(ACodigoProdutor, ACodigoDistribuidor, ABloquear);
  var LTotalAprovado := FRepositorioNegociacao.ObterTotalAprovadoProdutor(
    ACodigoProdutor, ACodigoDistribuidor);
  Result := LLimite - LTotalAprovado;
end;

end.
