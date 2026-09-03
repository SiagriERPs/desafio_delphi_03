unit Controller.Produtor;

interface

uses
  System.SysUtils,
  System.Generics.Collections,
  Model.Entidade.Produtor,
  Model.Entidade.ProdutorLimite,
  Model.Repository.Interfaces,
  Model.Repository.Produtor,
  Model.Service.Validadores;

type
  TControllerProdutor = class
  private
    FRepository: IProdutorRepository;
  public
    constructor Create(ARepository: IProdutorRepository = nil);
    procedure Salvar(AProdutor: TProdutor);
    procedure Excluir(const AID: Integer);
    function ObterPorId(const AID: Integer): TProdutor;
    function Listar(const AFiltroNome: string = ''): TObjectList<TProdutor>;
    function ObterLimites(const AIDProdutor: Integer): TObjectList<TProdutorLimite>;
  end;

implementation

{ TControllerProdutor }

constructor TControllerProdutor.Create(ARepository: IProdutorRepository);
begin
  inherited Create;
  if Assigned(ARepository) then
    FRepository := ARepository
  else
    FRepository := TProdutorRepository.Create;
end;

procedure TControllerProdutor.Salvar(AProdutor: TProdutor);
begin
  if Trim(AProdutor.Nome) = '' then
    raise Exception.Create('Informe o nome do produtor.');

  if not TValidadores.ValidarCPFouCNPJ(AProdutor.CPFCNPJ) then
    raise Exception.Create('CPF ou CNPJ inválido para o produtor.');

  if AProdutor.ID = 0 then
  begin
    AProdutor.DataCadastro := Now;
    FRepository.Inserir(AProdutor);
  end
  else
    FRepository.Atualizar(AProdutor);
end;

procedure TControllerProdutor.Excluir(const AID: Integer);
begin
  if AID <= 0 then
    raise Exception.Create('Selecione um produtor válido para exclusão.');
  FRepository.Excluir(AID);
end;

function TControllerProdutor.ObterPorId(const AID: Integer): TProdutor;
begin
  Result := FRepository.ObterPorId(AID);
end;

function TControllerProdutor.Listar(const AFiltroNome: string): TObjectList<TProdutor>;
begin
  Result := FRepository.Listar(AFiltroNome);
end;

function TControllerProdutor.ObterLimites(const AIDProdutor: Integer): TObjectList<TProdutorLimite>;
begin
  Result := FRepository.ObterLimites(AIDProdutor);
end;

end.
