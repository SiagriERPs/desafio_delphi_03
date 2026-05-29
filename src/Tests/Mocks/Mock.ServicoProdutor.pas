unit Mock.ServicoProdutor;

{ Mock de IServicoProdutor para testes unitarios }

interface

uses
  System.Generics.Collections,
  Model.Produtor,
  Service.Produtor;

type
  TMockServicoProdutor = class(TInterfacedObject, IServicoProdutor)
  private
    FSaldoDisponivel: Currency;
    FChamadasSalvar: Integer;
  public
    constructor Create(const ASaldoDisponivel: Currency = 0);
    procedure ConfigurarSaldo(const AValor: Currency);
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
    property ChamadasSalvar: Integer read FChamadasSalvar;
  end;

implementation

{ TMockServicoProdutor }

constructor TMockServicoProdutor.Create(const ASaldoDisponivel: Currency);
begin
  FSaldoDisponivel := ASaldoDisponivel;
  FChamadasSalvar := 0;
end;

procedure TMockServicoProdutor.ConfigurarSaldo(const AValor: Currency);
begin
  FSaldoDisponivel := AValor;
end;

function TMockServicoProdutor.BuscarPorId(const AIdentificador: Integer): TProdutor;
begin
  Result := nil;
end;

function TMockServicoProdutor.BuscarTodos: TObjectList<TProdutor>;
begin
  Result := TObjectList<TProdutor>.Create(True);
end;

function TMockServicoProdutor.BuscarPorCpfCnpj(const ACpfCnpj: string): TProdutor;
begin
  Result := nil;
end;

procedure TMockServicoProdutor.Salvar(const AEntidade: TProdutor);
begin
  Inc(FChamadasSalvar);
end;

procedure TMockServicoProdutor.Excluir(const AIdentificador: Integer);
begin
end;

procedure TMockServicoProdutor.SalvarLimiteCredito(const AProdutor: TProdutor;
  const ALimite: TLimiteCredito);
begin
end;

procedure TMockServicoProdutor.ExcluirLimiteCredito(const AIdentificadorLimite: Integer);
begin
end;

function TMockServicoProdutor.CalcularSaldoDisponivel(const ACodigoProdutor,
  ACodigoDistribuidor: Integer; const ABloquear: Boolean): Currency;
begin
  Result := FSaldoDisponivel;
end;

function TMockServicoProdutor.ObterLimite(const ACodigoProdutor,
  ACodigoDistribuidor: Integer; const ABloquear: Boolean): Currency;
begin
  Result := FSaldoDisponivel;
end;

end.
