unit uControllerProdutosNegociacaoItems;

interface

uses
  uDMConexao,
  uControllerBase,
  System.StrUtils,
  FireDAC.Comp.Client,
  FireDAC.Stan.Param,
  uProdutosNegocicacaoItems;

type
  IProdNegociacaoItemsController = interface(IController<TProdutosNegociacaoItems>)
  ['{503A886F-BAC4-47D4-98B1-9EA711C8B106}']
  end;

  TProdNegociacaoController = class(TControllerBase<TProdutosNegociacaoItems>, IProdNegociacaoItemsController)
  class function New: IProdNegociacaoItemsController;
    function Atualizar: IController<TProdutosNegociacaoItems>; override;
    function Excluir: IController<TProdutosNegociacaoItems>; override;
    function Gravar: IController<TProdutosNegociacaoItems>; override;
    function GravarRecuperarID: Integer; override;
    function Pesquisar(ADescricao: string): TFDQuery; override;
  end;

implementation



{ TProdNegociacaoController }

function TProdNegociacaoController.Atualizar: IController<TProdutosNegociacaoItems>;
begin
  FQuery.Close;
  FQuery.SQL.Text := 'update produtos_negociacao_item ' +
                      'set id_produto = :id_produto, id_negociacao = :id_negociacao ' +
                      ' where id = :id';
  FQuery.ParamByName('id').AsInteger := Model.Id;
  FQuery.ParamByName('id_produto').AsInteger := Model.IdProduto;
  FQuery.ParamByName('id_negociacao').AsInteger := Model.IdNegociacao;
  FQuery.ExecSQL;

  Result := Self;
end;

function TProdNegociacaoController.Excluir: IController<TProdutosNegociacaoItems>;
begin
  FQuery.Close;
  FQuery.SQL.Text := 'delete from produtos_negociacao_item where id = :id';
  FQuery.ParamByName('id').AsInteger := Model.Id;
  FQuery.ExecSQL;

  Result := Self;
end;

function TProdNegociacaoController.Gravar: IController<TProdutosNegociacaoItems>;
begin
  FQuery.Close;
  FQuery.SQL.Text := 'insert into produtos_negociacao_item (id_produto, id_negociacao) ' +
                      'values (:id_produto, :id_negociacao)';
  FQuery.ParamByName('id_produto').AsInteger := Model.IdProduto;
  FQuery.ParamByName('id_negociacao').AsInteger := Model.IdNegociacao;
  FQuery.ExecSQL;

  Result := Self;
end;

function TProdNegociacaoController.GravarRecuperarID: Integer;
begin
  Result := 0;

end;

class function TProdNegociacaoController.New: IProdNegociacaoItemsController;
begin
  Result := Self.Create;
end;


function TProdNegociacaoController.Pesquisar(ADescricao: string): TFDQuery;
begin

  FQuery.Close;
  FQuery.SQL.Text := 'select id, id_produto, id_negociacao from produtos_negociacao_item where id_negociacao = :id_negociacao';
  FQuery.ParamByName('id_negociacao').AsInteger := Model.IdNegociacao;
  FQuery.Open;

  Result := FQuery;
end;

end.
