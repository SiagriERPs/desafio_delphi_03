unit uProdutoService;

interface

uses
  System.Generics.Collections, uProduto, uProdutoRepository;

type
  TProdutoService = class
  private
    FProdutoRepository: IProdutoRepository;
  public
    constructor Create(AProdutoRepository: IProdutoRepository);

    function Salvar(AProduto: TProduto): Integer;
    procedure Excluir(ACodProduto: Integer);
    function BuscarPorCodigo(ACodProduto: Integer): TProduto;
    function Listar(const AFiltro: string = ''): TObjectList<TProduto>;
  end;

implementation

uses
  System.SysUtils, uNegociacaoExceptions;

{ TProdutoService }

constructor TProdutoService.Create(AProdutoRepository: IProdutoRepository);
begin
  inherited Create;
  FProdutoRepository := AProdutoRepository;
end;

function TProdutoService.Salvar(AProduto: TProduto): Integer;
begin
  if Trim(AProduto.Nome) = '' then
    raise EValidacaoException.Create('Informe o nome do produto.');

  if AProduto.PrecoVenda < 0 then
    raise EValidacaoException.Create('O preço de venda não pode ser negativo.');

  if AProduto.CodProduto = 0 then
    Result := FProdutoRepository.Inserir(AProduto)
  else
  begin
    FProdutoRepository.Atualizar(AProduto);
    Result := AProduto.CodProduto;
  end;
end;

procedure TProdutoService.Excluir(ACodProduto: Integer);
begin
  FProdutoRepository.Excluir(ACodProduto);
end;

function TProdutoService.BuscarPorCodigo(ACodProduto: Integer): TProduto;
begin
  Result := FProdutoRepository.BuscarPorCodigo(ACodProduto);
end;

function TProdutoService.Listar(const AFiltro: string): TObjectList<TProduto>;
begin
  Result := FProdutoRepository.Listar(AFiltro);
end;

end.
