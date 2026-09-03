unit Controller.Produto;

interface

uses
  System.SysUtils,
  System.Generics.Collections,
  Model.Entidade.Produto,
  Model.Repository.Interfaces,
  Model.Repository.Produto;

type
  TControllerProduto = class
  private
    FRepository: IProdutoRepository;
  public
    constructor Create(ARepository: IProdutoRepository = nil);
    procedure Salvar(AProduto: TProduto);
    procedure Excluir(const AID: Integer);
    function ObterPorId(const AID: Integer): TProduto;
    function Listar(const AFiltroNome: string = ''): TObjectList<TProduto>;
  end;

implementation

{ TControllerProduto }

constructor TControllerProduto.Create(ARepository: IProdutoRepository);
begin
  inherited Create;
  if Assigned(ARepository) then
    FRepository := ARepository
  else
    FRepository := TProdutoRepository.Create;
end;

procedure TControllerProduto.Salvar(AProduto: TProduto);
begin
  if Trim(AProduto.Nome) = '' then
    raise Exception.Create('Informe a descrição/nome do produto.');

  if AProduto.PrecoVenda <= 0 then
    raise Exception.Create('O preço de venda do produto deve ser maior que zero.');

  if AProduto.ID = 0 then
  begin
    AProduto.DataCadastro := Now;
    FRepository.Inserir(AProduto);
  end
  else
    FRepository.Atualizar(AProduto);
end;

procedure TControllerProduto.Excluir(const AID: Integer);
begin
  if AID <= 0 then
    raise Exception.Create('Selecione um produto válido para exclusão.');
  FRepository.Excluir(AID);
end;

function TControllerProduto.ObterPorId(const AID: Integer): TProduto;
begin
  Result := FRepository.ObterPorId(AID);
end;

function TControllerProduto.Listar(const AFiltroNome: string): TObjectList<TProduto>;
begin
  Result := FRepository.Listar(AFiltroNome);
end;

end.
