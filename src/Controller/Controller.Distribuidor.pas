unit Controller.Distribuidor;

interface

uses
  System.SysUtils,
  System.Generics.Collections,
  Model.Entidade.Distribuidor,
  Model.Repository.Interfaces,
  Model.Repository.Distribuidor,
  Model.Service.Validadores;

type
  TControllerDistribuidor = class
  private
    FRepository: IDistribuidorRepository;
  public
    constructor Create(ARepository: IDistribuidorRepository = nil);
    procedure Salvar(ADistribuidor: TDistribuidor);
    procedure Excluir(const AID: Integer);
    function ObterPorId(const AID: Integer): TDistribuidor;
    function Listar(const AFiltroNome: string = ''): TObjectList<TDistribuidor>;
  end;

implementation

{ TControllerDistribuidor }

constructor TControllerDistribuidor.Create(ARepository: IDistribuidorRepository);
begin
  inherited Create;
  if Assigned(ARepository) then
    FRepository := ARepository
  else
    FRepository := TDistribuidorRepository.Create;
end;

procedure TControllerDistribuidor.Salvar(ADistribuidor: TDistribuidor);
begin
  if Trim(ADistribuidor.Nome) = '' then
    raise Exception.Create('Informe o nome do distribuidor.');

  if not TValidadores.ValidarCNPJ(ADistribuidor.CNPJ) then
    raise Exception.Create('CNPJ inválido para o distribuidor.');

  if ADistribuidor.ID = 0 then
  begin
    ADistribuidor.DataCadastro := Now;
    FRepository.Inserir(ADistribuidor);
  end
  else
    FRepository.Atualizar(ADistribuidor);
end;

procedure TControllerDistribuidor.Excluir(const AID: Integer);
begin
  if AID <= 0 then
    raise Exception.Create('Selecione um distribuidor válido para exclusão.');
  FRepository.Excluir(AID);
end;

function TControllerDistribuidor.ObterPorId(const AID: Integer): TDistribuidor;
begin
  Result := FRepository.ObterPorId(AID);
end;

function TControllerDistribuidor.Listar(const AFiltroNome: string): TObjectList<TDistribuidor>;
begin
  Result := FRepository.Listar(AFiltroNome);
end;

end.
