unit uDistribuidorService;

interface

uses
  System.Generics.Collections, uDistribuidor, uDistribuidorRepository;

type
  TDistribuidorService = class
  private
    FDistribuidorRepository: IDistribuidorRepository;
  public
    constructor Create(ADistribuidorRepository: IDistribuidorRepository);
    function Salvar(ADistribuidor: TDistribuidor): Integer;
    procedure Excluir(ACodDistribuidor: Integer);
    function BuscarPorCodigo(ACodDistribuidor: Integer): TDistribuidor;
    function Listar(const AFiltro: string = ''): TObjectList<TDistribuidor>;
  end;

implementation

uses
  System.SysUtils, uValidadores, uNegociacaoExceptions;

{ TDistribuidorService }

constructor TDistribuidorService.Create(ADistribuidorRepository: IDistribuidorRepository);
begin
  inherited Create;
  FDistribuidorRepository := ADistribuidorRepository;
end;

function TDistribuidorService.Salvar(ADistribuidor: TDistribuidor): Integer;
begin
  if Trim(ADistribuidor.Nome) = '' then
    raise EValidacaoException.Create('Informe o nome do distribuidor.');

  if Trim(ADistribuidor.Cnpj) = '' then
    raise EValidacaoException.Create('Informe o CPF/CNPJ do produtor.');

  if not ValidarCNPJ(ADistribuidor.Cnpj) then
    raise EValidacaoException.Create('CNPJ inválido.');

  if FDistribuidorRepository.ExisteCnpj(ApenasNumeros(ADistribuidor.Cnpj), ADistribuidor.CodDistribuidor) then
    raise EValidacaoException.Create('Já existe um distribuidor cadastrado com este CNPJ.');

  ADistribuidor.Cnpj := ApenasNumeros(ADistribuidor.Cnpj);

  if ADistribuidor.CodDistribuidor = 0 then
    Result := FDistribuidorRepository.Inserir(ADistribuidor)
  else
  begin
    FDistribuidorRepository.Atualizar(ADistribuidor);
    Result := ADistribuidor.CodDistribuidor;
  end;
end;

procedure TDistribuidorService.Excluir(ACodDistribuidor: Integer);
begin
  FDistribuidorRepository.Excluir(ACodDistribuidor);
end;

function TDistribuidorService.BuscarPorCodigo(ACodDistribuidor: Integer): TDistribuidor;
begin
  Result := FDistribuidorRepository.BuscarPorCodigo(ACodDistribuidor);
end;

function TDistribuidorService.Listar(const AFiltro: string): TObjectList<TDistribuidor>;
begin
  Result := FDistribuidorRepository.Listar(AFiltro);
end;

end.
