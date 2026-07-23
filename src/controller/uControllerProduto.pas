unit uControllerProduto;

interface

uses
  uDMConexao,
  uControllerBase,
  System.StrUtils,
  FireDAC.Comp.Client,
  FireDAC.Stan.Param,
  uProduto;

type
  IProdutoController = interface(IController<TProduto>)
    ['{843FCB13-0EF5-4FBF-93E1-111008D34980}']
  end;

  TProdutoController = class(TControllerBase<TProduto>, IProdutoController)
  public
    class function New: IProdutoController;
    function Atualizar: IController<TProduto>; override;
    function Excluir: IController<TProduto>; override;
    function Gravar: IController<TProduto>; override;
    function Pesquisar(ADescricao: string): TFDQuery; override;
  end;

implementation

uses
  Data.DB;

{ TProdutoController }

class function TProdutoController.New: IProdutoController;
begin
  Result := Self.Create;
end;

function TProdutoController.Atualizar: IController<TProduto>;
begin
  FQuery.Close;
  FQuery.SQL.Text := 'update produtos set nome_produto = :nome_produto, preco_venda = :preco_venda where id = :id';
  FQuery.ParamByName('id').AsInteger := Model.Id;
  FQuery.ParamByName('nome_produto').AsString := Model.Nome;
  FQuery.ParamByName('preco_venda').AsFloat := Model.PrecoVenda;
  FQuery.ExecSQL;

  Result := Self;
end;

function TProdutoController.Excluir: IController<TProduto>;
begin
  FQuery.Close;
  FQuery.SQL.Text := 'delete from produtos where id = :id';
  FQuery.ParamByName('id').AsInteger := Model.Id;
  FQuery.ExecSQL;

  Result := Self;
end;

function TProdutoController.Gravar: IController<TProduto>;
begin
  FQuery.Close;
  FQuery.SQL.Text := 'insert into produtos (nome_produto, preco_venda) values (:nome_produto, :preco_venda)';
  FQuery.ParamByName('nome_produto').AsString := Model.Nome;
  FQuery.ParamByName('preco_venda').AsFloat := Model.PrecoVenda;
  FQuery.ExecSQL;

  Result := Self;
end;

function TProdutoController.Pesquisar(ADescricao: string): TFDQuery;
begin
  FQuery.Close;
  FQuery.SQL.Text := 'select id, nome_produto, preco_venda from produtos where nome_produto like :nome_produto order by nome_produto asc';
  FQuery.ParamByName('nome_produto').AsString := IfThen(ADescricao <> '', '%' + ADescricao + '%', '%');
  FQuery.Open;

  if FQuery.FindField('preco_venda') <> nil then
    TFloatField(FQuery.FieldByName('preco_venda')).DisplayFormat := '#,##0.00';

  Result := FQuery;
end;

end.
