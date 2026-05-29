unit Service.Distribuidor;

{ Servico de Distribuidor com criptografia de CNPJ }

interface

uses
  System.Generics.Collections,
  Model.Distribuidor,
  Repository.Interfaces;

type
  IServicoDistribuidor = interface
    ['{A1B2C3D4-E5F6-7890-ABCD-EF1234567890}']
    function BuscarPorId(const AIdentificador: Integer): TDistribuidor;
    function BuscarTodos: TObjectList<TDistribuidor>;
    function BuscarPorCnpj(const ACnpj: string): TDistribuidor;
    procedure Salvar(const AEntidade: TDistribuidor);
    procedure Excluir(const AIdentificador: Integer);
  end;

  TServicoDistribuidor = class(TInterfacedObject, IServicoDistribuidor)
  private
    FRepositorio: IRepositorioDistribuidor;
  public
    constructor Create(const ARepositorio: IRepositorioDistribuidor);
    function BuscarPorId(const AIdentificador: Integer): TDistribuidor;
    function BuscarTodos: TObjectList<TDistribuidor>;
    function BuscarPorCnpj(const ACnpj: string): TDistribuidor;
    procedure Salvar(const AEntidade: TDistribuidor);
    procedure Excluir(const AIdentificador: Integer);
  end;

implementation

uses
  System.SysUtils,
  uCriptografia;

{ TServicoDistribuidor }

constructor TServicoDistribuidor.Create(const ARepositorio: IRepositorioDistribuidor);
begin
  inherited Create;
  FRepositorio := ARepositorio;
end;

function TServicoDistribuidor.BuscarPorId(const AIdentificador: Integer): TDistribuidor;
begin
  Result := FRepositorio.BuscarPorId(AIdentificador);
  if Assigned(Result) then
    try
      Result.Cnpj := TCriptografia.Descriptografar(Result.Cnpj);
    except
    end;
end;

function TServicoDistribuidor.BuscarTodos: TObjectList<TDistribuidor>;
begin
  Result := FRepositorio.BuscarTodos;
  for var LItem in Result do
    try
      LItem.Cnpj := TCriptografia.Descriptografar(LItem.Cnpj);
    except
    end;
end;

function TServicoDistribuidor.BuscarPorCnpj(const ACnpj: string): TDistribuidor;
var
  LCnpjCifrado: string;
begin
  LCnpjCifrado := TCriptografia.Criptografar(ACnpj);
  Result := FRepositorio.BuscarPorCnpj(LCnpjCifrado);
  if Assigned(Result) then
    try
      Result.Cnpj := TCriptografia.Descriptografar(Result.Cnpj);
    except
    end;
end;

procedure TServicoDistribuidor.Salvar(const AEntidade: TDistribuidor);
var
  LOriginalCnpj: string;
begin
  LOriginalCnpj := AEntidade.Cnpj;
  AEntidade.Cnpj := TCriptografia.Criptografar(AEntidade.Cnpj);
  try
    FRepositorio.Salvar(AEntidade);
  finally
    AEntidade.Cnpj := LOriginalCnpj;
  end;
end;

procedure TServicoDistribuidor.Excluir(const AIdentificador: Integer);
begin
  FRepositorio.Excluir(AIdentificador);
end;

end.
