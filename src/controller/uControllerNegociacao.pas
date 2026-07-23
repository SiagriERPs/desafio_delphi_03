unit uControllerNegociacao;

interface

uses
  uDMConexao,
  uControllerBase,
  System.StrUtils,
  FireDAC.Comp.Client,
  FireDAC.Stan.Param,
  uNegociacao;

type
  INegociacaoController = interface(IController<TNegociacao>)
  ['{172591C0-C3E5-4FF2-9267-74D76CE839EF}']
    function BuscarUltimoCodigoNegociacao: Integer;
    function PesquisarNegociacao(ACodigo_Contrato: Integer): TFDQuery;
    function AlterarStatusContratos: TFDQuery;
  end;

  TNegociacaoController = class(TControllerBase<TNegociacao>, INegociacaoController)
    class function New: INegociacaoController;
    function Atualizar: IController<TNegociacao>; override;
    function Excluir: IController<TNegociacao>; override;
    function Gravar: IController<TNegociacao>; override;
    function GravarRecuperarID: Integer; override;
    function Pesquisar(ADescricao: string): TFDQuery; override;
    function PesquisarID(AId: Integer): TFDQuery; override;
    function BuscarUltimoCodigoNegociacao: Integer;
    function AlterarStatusContratos: TFDQuery;
    function PesquisarNegociacao(ACodigo_Contrato: Integer): TFDQuery;
    function PesquisarFiltro(AFiltro: string): TFDQuery;
  end;

implementation

uses
  Data.DB;

{ TNegociacaoController }

class function TNegociacaoController.New: INegociacaoController;
begin
  Result := Self.Create;
end;

function TNegociacaoController.AlterarStatusContratos: TFDQuery;

begin
  FQuery.Close;
  FQuery.SQL.Text := 'update negociacoes set status = :status where id = :id';
  FQuery.ParamByName('status').AsString := Model.Status;
  FQuery.ParamByName('id').AsInteger := Model.Id;
  FQuery.ExecSQL;

  Result := FQuery;
end;

function TNegociacaoController.Atualizar: IController<TNegociacao>;
begin
  FQuery.Close;
  FQuery.SQL.Text := 'update negociacoes set id_produto = :id_produto, id_produtor = :id_produtor, ' +
                      ' id_distribuidor = :id_distribuidor, status = :status, valor_total_negoc = :valor_total_negoc, data_cadastro = :data_cadastro, ' +
                      ' data_aprovacao = :data_aprovacao, data_conculsao = :data_conclusao, data_cancelamento = :data_cancelamento ' +
                      ' where id = :id';
  FQuery.ParamByName('id').AsInteger := Model.Id;
  FQuery.ParamByName('id_produto').AsInteger := Model.IdProduto;
  FQuery.ParamByName('id_produtor').AsInteger := Model.IdProdutor;
  FQuery.ParamByName('id_distribuidor').AsInteger := Model.IdDistribuidor;
  FQuery.ParamByName('status').AsString := Model.Status;
  FQuery.ParamByName('valor_total_negoc').AsCurrency := model.ValorTotalNegoc;
  FQuery.ParamByName('data_cadastro').AsDate := Model.DataCadastro;
  FQuery.ParamByName('data_aprovacao').AsDate := Model.DataAprovacao;
  FQuery.ParamByName('data_conclusao').AsDate := Model.DataConclusao;
  FQuery.ParamByName('data_cancelamento').AsDate := Model.DataCancelamento;
  FQuery.ExecSQL;

  Result := Self;
end;

function TNegociacaoController.BuscarUltimoCodigoNegociacao: Integer;
begin
  FQuery.Close;
  FQuery.SQL.Text := 'select MAX(codigo_negociacao) as codigo_negociacao from negociacoes ';
  FQuery.Open;

  Result := FQuery.FieldByName('codigo_negociacao').AsInteger;
end;

function TNegociacaoController.Excluir: IController<TNegociacao>;
begin
  FQuery.Close;
  FQuery.SQL.Text := 'delete from negociacoes where id = :id';
  FQuery.ParamByName('id').AsInteger := Model.Id;
  FQuery.ExecSQL;

  Result := Self;
end;

function TNegociacaoController.Gravar: IController<TNegociacao>;
begin

end;

function TNegociacaoController.GravarRecuperarID: Integer;
begin
  FQuery.Close;
  FQuery.SQL.Text := 'insert into negociacoes (id_produto, id_produtor, id_distribuidor, status, valor_total_negoc, codigo_negociacao, valor_total_negoc, data_cadastro, data_aprovacao, data_conclusao, data_cancelamento) ' +
                      'values (:id_produto, :id_produtor, :id_distribuidor, :status, :valor_total_negoc , :codigo_negociacao, :valor_total_negoc, :data_cadastro, :data_aprovacao, :data_conclusao, :data_cancelamento)' +
                      'returning id';
  FQuery.ParamByName('id_produto').AsInteger := Model.IdProduto;
  FQuery.ParamByName('id_produtor').AsInteger := Model.IdProdutor;
  FQuery.ParamByName('id_distribuidor').AsInteger := Model.IdDistribuidor;
  FQuery.ParamByName('status').AsString := Model.Status;
  FQuery.ParamByName('codigo_negociacao').AsInteger := Model.CodigoNegociacao;
  FQuery.ParamByName('valor_total_negoc').AsCurrency := Model.ValorTotalNegoc;

  if Model.DataCadastro = 0 then
    FQuery.ParamByName('data_cadastro').Clear
  else
    FQuery.ParamByName('data_cadastro').AsDate := Model.DataCadastro;

  if Model.DataAprovacao = 0 then
    FQuery.ParamByName('data_aprovacao').Clear
  else
    FQuery.ParamByName('data_aprovacao').AsDate := Model.DataAprovacao;

  if Model.DataConclusao = 0 then
    FQuery.ParamByName('data_conclusao').Clear
  else
    FQuery.ParamByName('data_conclusao').AsDate := Model.DataConclusao;

  if Model.DataCancelamento = 0 then
    FQuery.ParamByName('data_cancelamento').Clear
  else
    FQuery.ParamByName('data_cancelamento').AsDate := Model.DataCancelamento;

  FQuery.Open;

  Result := FQuery.FieldByName('id').AsInteger;
end;

function TNegociacaoController.Pesquisar(ADescricao: string): TFDQuery;
begin
  FQuery.Close;
  FQuery.SQL.Text := 'select ' +
                     '   n.id, ' +
                     '   n.id_produto, ' +
                     '   n.id_produtor, ' +
                     '   n.id_distribuidor, ' +
                     '   n.status, ' +
                     '   n.codigo_negociacao, ' +
                     '   n.data_cadastro, ' +
                     '   n.data_aprovacao, ' +
                     '   n.data_conclusao, ' +
                     '   n.data_cancelamento, ' +
                     '   p.nome_produto, ' +
                     '   p.preco_venda, ' +
                     '   pd.nome as nome_produtor, ' +
                     '   d.nome as nome_distribuidor, ' +
                     '   prodist.limite_credito, ' +
                     '   n.valor_total_negoc ' +
                     ' from ' +
                     '   negociacoes n  ' +
                     '   join produtos p on p.id = n.id_produto ' +
                     '   join produtores pd on pd.id = n.id_produtor ' +
                     '   join distribuidores d on d.id = n.id_distribuidor ' +
                     '   left join produtor_distrib prodist ON prodist.id_produtor = pd.id  ' +
                     ' where ' +
                     '   pd.nome like :nome ' +
                     ' order by ' +
                     '   n.data_cadastro desc';

  FQuery.ParamByName('nome').AsString := IfThen(ADescricao <> '', '%' + ADescricao + '%', '%');
  FQuery.Open;

  if FQuery.FindField('limite_credito') <> nil then
    TFloatField(FQuery.FieldByName('limite_credito')).DisplayFormat := '#,##0.00';

  Result := FQuery;
end;

function TNegociacaoController.PesquisarFiltro(AFiltro: string): TFDQuery;
begin
  FQuery.Close;
  FQuery.SQL.Text := 'select ' +
                     '   n.id, ' +
                     '   n.id_produto, ' +
                     '   n.id_produtor, ' +
                     '   n.id_distribuidor, ' +
                     '   n.status, ' +
                     '   n.codigo_negociacao, ' +
                     '   n.data_cadastro, ' +
                     '   n.data_aprovacao, ' +
                     '   n.data_conclusao, ' +
                     '   n.data_cancelamento, ' +
                     '   pd.nome as nome_produtor, ' +
                     '   d.nome as nome_distribuidor, ' +
                     '   prodist.limite_credito, ' +
                     '   n.valor_total_negoc ' +
                     ' from ' +
                     '   negociacoes n  ' +
                     '   join produtores pd on pd.id = n.id_produtor ' +
                     '   join distribuidores d on d.id = n.id_distribuidor ' +
                     '   left join produtor_distrib prodist ON prodist.id_produtor = pd.id  ' +
                     ' where ' +
                     AFiltro +
                     ' order by ' +
                     '   n.data_cadastro desc';
  FQuery.Open;

  if FQuery.FindField('limite_credito') <> nil then
    TFloatField(FQuery.FieldByName('limite_credito')).DisplayFormat := '#,##0.00';

  if FQuery.FindField('valor_total_negoc') <> nil then
    TFloatField(FQuery.FieldByName('valor_total_negoc')).DisplayFormat := '#,##0.00';

  Result := FQuery;
end;

function TNegociacaoController.PesquisarNegociacao(ACodigo_Contrato: Integer): TFDQuery;
begin
  FQuery.Close;
  FQuery.SQL.Text := 'select ' +
                     '   n.id, ' +
                     '   n.id_produto, ' +
                     '   n.id_produtor, ' +
                     '   n.id_distribuidor, ' +
                     '   n.status, ' +
                     '   n.codigo_negociacao, ' +
                     '   n.data_cadastro, ' +
                     '   n.data_aprovacao, ' +
                     '   n.data_conclusao, ' +
                     '   n.data_cancelamento, ' +
                     '   pd.nome as nome_produtor, ' +
                     '   d.nome as nome_distribuidor, ' +
                     '   prodist.limite_credito, ' +
                     '   n.valor_total_negoc ' +
                     ' from ' +
                     '   negociacoes n  ' +
                     '   join produtores pd on pd.id = n.id_produtor ' +
                     '   join distribuidores d on d.id = n.id_distribuidor ' +
                     '   left join produtor_distrib prodist ON prodist.id_produtor = pd.id  ' +
                     ' where ' +
                     '   n.codigo_negociacao = :codigo_negociacao ' +
                     ' order by ' +
                     '   n.data_cadastro desc';
  FQuery.ParamByName('codigo_negociacao').AsInteger:= ACodigo_Contrato;
  FQuery.Open;

  if FQuery.FindField('valor_total_negoc') <> nil then
    TFloatField(FQuery.FieldByName('valor_total_negoc')).DisplayFormat := '#,##0.00';

  Result := FQuery;
end;

function TNegociacaoController.PesquisarID(AId: Integer): TFDQuery;
begin
  FQuery.Close;
  FQuery.SQL.Text := 'select ' +
                     '   p.id, ' +
                     '   p.nome_produto, ' +
                     '   p.preco_venda ' +
                     ' from ' +
                     '   produtos p ' +
                     '   join produtos_negociacao_item pni on pni.id_produto = p.id ' +
                     ' where ' +
                     '   pni.id_negociacao = :id_negociacao';
  FQuery.ParamByName('id_negociacao').AsInteger:= AId;
  FQuery.Open;

  if FQuery.FindField('preco_venda') <> nil then
    TFloatField(FQuery.FieldByName('preco_venda')).DisplayFormat := '#,##0.00';

  Result := FQuery;
end;

end.
