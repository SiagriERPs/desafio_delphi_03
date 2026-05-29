unit Mock.RepositorioProdutor;

{ Mock de IRepositorioProdutor para testes unitarios (operacoes em memoria) }

interface

uses
  System.Generics.Collections,
  Model.Produtor,
  Repository.Interfaces;

type
  // Mock de repositorio de produtor com lista em memoria e contadores de chamadas
  TMockRepositorioProdutor = class(TInterfacedObject, IRepositorioProdutor)
  private
    FLista: TObjectList<TProdutor>;
    FLimite: Currency;
    FChamadasSalvar: Integer;
    FChamadasObterLimite: Integer;
  public
    constructor Create;
    destructor Destroy; override;

    // IRepositorioProdutor
    function BuscarPorId(const AIdentificador: Integer): TProdutor;
    function BuscarTodos: TObjectList<TProdutor>;
    procedure Salvar(const AEntidade: TProdutor);
    procedure Excluir(const AIdentificador: Integer);
    function BuscarPorCpfCnpj(const ACpfCnpj: string): TProdutor;
    procedure SalvarLimiteCredito(const AProdutor: TProdutor; const ALimite: TLimiteCredito);
    procedure ExcluirLimiteCredito(const AIdentificadorLimite: Integer);
    function ObterLimite(const ACodigoProdutor, ACodigoDistribuidor: Integer;
      const ABloquear: Boolean = False): Currency;

    // Metodos auxiliares para configuracao do mock
    procedure ConfigurarLimite(const AValor: Currency);
    procedure AdicionarProdutor(const AProdutor: TProdutor);
    function ChamadasSalvar: Integer;
    function ChamadasObterLimite: Integer;
  end;

implementation

uses
  System.SysUtils;

{ TMockRepositorioProdutor }

constructor TMockRepositorioProdutor.Create;
begin
  FLista := TObjectList<TProdutor>.Create(True);
  FLimite := 0;
  FChamadasSalvar := 0;
  FChamadasObterLimite := 0;
end;

destructor TMockRepositorioProdutor.Destroy;
begin
  FLista.Free;
  inherited;
end;

function TMockRepositorioProdutor.BuscarPorId(const AIdentificador: Integer): TProdutor;
begin
  Result := nil;
  for var LProd in FLista do
    if LProd.Identificador = AIdentificador then
    begin
      Result := TProdutor.Create;
      Result.Identificador := LProd.Identificador;
      Result.Nome := LProd.Nome;
      Result.CpfCnpj := LProd.CpfCnpj;
      for var LLimite in LProd.Limites do
      begin
        var LClone := TLimiteCredito.Create;
        LClone.Identificador := LLimite.Identificador;
        LClone.CodigoProdutor := LLimite.CodigoProdutor;
        LClone.CodigoDistribuidor := LLimite.CodigoDistribuidor;
        LClone.NomeDistribuidor := LLimite.NomeDistribuidor;
        LClone.Limite := LLimite.Limite;
        Result.Limites.Add(LClone);
      end;
      Exit;
    end;
end;

function TMockRepositorioProdutor.BuscarTodos: TObjectList<TProdutor>;
var
  LProd: TProdutor;
begin
  Result := TObjectList<TProdutor>.Create(True);
  for LProd in FLista do
  begin
    Result.Add(TProdutor.Create);
    Result.Last.Identificador := LProd.Identificador;
    Result.Last.Nome := LProd.Nome;
    Result.Last.CpfCnpj := LProd.CpfCnpj;
  end;
end;

procedure TMockRepositorioProdutor.Salvar(const AEntidade: TProdutor);
var
  I: Integer;
begin
  Inc(FChamadasSalvar);
  if AEntidade.Identificador = 0 then
  begin
    AEntidade.Identificador := FLista.Count + 1;
    FLista.Add(TProdutor.Create);
    FLista.Last.Identificador := AEntidade.Identificador;
    FLista.Last.Nome := AEntidade.Nome;
    FLista.Last.CpfCnpj := AEntidade.CpfCnpj;
  end
  else
  begin
    for I := 0 to FLista.Count - 1 do
      if FLista[I].Identificador = AEntidade.Identificador then
      begin
        FLista[I].Nome := AEntidade.Nome;
        FLista[I].CpfCnpj := AEntidade.CpfCnpj;
        Exit;
      end;
  end;
end;

procedure TMockRepositorioProdutor.Excluir(const AIdentificador: Integer);
var
  I: Integer;
begin
  for I := FLista.Count - 1 downto 0 do
    if FLista[I].Identificador = AIdentificador then
    begin
      FLista.Delete(I);
      Exit;
    end;
end;

function TMockRepositorioProdutor.BuscarPorCpfCnpj(const ACpfCnpj: string): TProdutor;
begin
  Result := nil;
  for var LProd in FLista do
    if LProd.CpfCnpj = ACpfCnpj then
    begin
      Result := TProdutor.Create;
      Result.Identificador := LProd.Identificador;
      Result.Nome := LProd.Nome;
      Result.CpfCnpj := LProd.CpfCnpj;
      Exit;
    end;
end;

procedure TMockRepositorioProdutor.SalvarLimiteCredito(const AProdutor: TProdutor;
  const ALimite: TLimiteCredito);
begin
  // no-op no mock
end;

procedure TMockRepositorioProdutor.ExcluirLimiteCredito(const AIdentificadorLimite: Integer);
begin
  // no-op no mock
end;

function TMockRepositorioProdutor.ObterLimite(const ACodigoProdutor,
  ACodigoDistribuidor: Integer; const ABloquear: Boolean): Currency;
begin
  Inc(FChamadasObterLimite);
  Result := FLimite;
end;

procedure TMockRepositorioProdutor.ConfigurarLimite(const AValor: Currency);
begin
  FLimite := AValor;
end;

procedure TMockRepositorioProdutor.AdicionarProdutor(const AProdutor: TProdutor);
var
  LClone: TProdutor;
  LLimite: TLimiteCredito;
  LLimiteClone: TLimiteCredito;
begin
  LClone := TProdutor.Create;
  LClone.Identificador := AProdutor.Identificador;
  LClone.Nome := AProdutor.Nome;
  LClone.CpfCnpj := AProdutor.CpfCnpj;
  for LLimite in AProdutor.Limites do
  begin
    LLimiteClone := TLimiteCredito.Create;
    LLimiteClone.Identificador := LLimite.Identificador;
    LLimiteClone.CodigoProdutor := LLimite.CodigoProdutor;
    LLimiteClone.CodigoDistribuidor := LLimite.CodigoDistribuidor;
    LLimiteClone.NomeDistribuidor := LLimite.NomeDistribuidor;
    LLimiteClone.Limite := LLimite.Limite;
    LClone.Limites.Add(LLimiteClone);
  end;
  FLista.Add(LClone);
end;

function TMockRepositorioProdutor.ChamadasSalvar: Integer;
begin
  Result := FChamadasSalvar;
end;

function TMockRepositorioProdutor.ChamadasObterLimite: Integer;
begin
  Result := FChamadasObterLimite;
end;

end.
