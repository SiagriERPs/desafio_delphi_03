unit uControllerProdutorDistribuidor;

interface

uses
  uDMConexao,
  uControllerBase,
  System.StrUtils,
  FireDAC.Comp.Client,
  FireDAC.Stan.Param,
  uProdutorDistribuidores;

type
  IProdutorDistribuidoresController = interface(IController<TProdutorDistribuidor>)
  ['{4CCA01D2-FCC9-43BA-AE2D-63CB41A109B0}']
  end;

  TProdutorDistribuidoresController = class(TControllerBase<TProdutorDistribuidor>, IProdutorDistribuidoresController)
    class function New: IProdutorDistribuidoresController;
    function Atualizar: IController<TProdutorDistribuidor>; override;
    function Excluir: IController<TProdutorDistribuidor>; override;
    function Gravar: IController<TProdutorDistribuidor>; override;
    function Pesquisar(ADescricao: string): TFDQuery; override;
    function PesquisarID(AValor: Integer): TFDQuery; override;
  end;

implementation

uses
  Data.DB;

{ TProdutorDistribuidoresController }

class function TProdutorDistribuidoresController.New: IProdutorDistribuidoresController;
begin
  Result := Self.Create;
end;

function TProdutorDistribuidoresController.Atualizar: IController<TProdutorDistribuidor>;
begin
  FQuery.Close;
  FQuery.SQL.Text := 'update produtor_distrib set id_produtor = :id_produto, id_distribuidor = :id_distribuidor, limite_credito = :limite_credito where id = :id';
  FQuery.ParamByName('id').AsInteger := Model.Id;
  FQuery.ParamByName('id_produtor').AsInteger := Model.IdProduto;
  FQuery.ParamByName('id_distribuidor').AsInteger := Model.IdDistribuidor;
  FQuery.ParamByName('limite_credito').AsFloat := Model.LimiteCredito;
  FQuery.ExecSQL;

  Result := Self;
end;

function TProdutorDistribuidoresController.Excluir: IController<TProdutorDistribuidor>;
begin
  FQuery.Close;
  FQuery.SQL.Text := 'delete from produtor_distrib where id = :id';
  FQuery.ParamByName('id').AsInteger := Model.Id;
  FQuery.ExecSQL;

  Result := Self;
end;

function TProdutorDistribuidoresController.Gravar: IController<TProdutorDistribuidor>;
begin
  FQuery.Close;
  FQuery.SQL.Text := 'insert into produtor_distrib (id_produtor, id_distribuidor, limite_credito) ' +
                      'values (:id_produtor, :id_distribuidor, :limite_credito)';
  FQuery.ParamByName('id_produtor').AsInteger := Model.IdProduto;
  FQuery.ParamByName('id_distribuidor').AsInteger := Model.IdDistribuidor;
  FQuery.ParamByName('limite_credito').AsFloat := Model.LimiteCredito;
  FQuery.ExecSQL;

  Result := Self;
end;

function TProdutorDistribuidoresController.Pesquisar(ADescricao: string): TFDQuery;
begin
  FQuery.Close;
  FQuery.SQL.Text := 'select ' +
                     '   p.nome as nome_produtor, ' +
                     '   p.cpf_cnpj, ' +
                     '   pd.limite_credito, ' +
                     '   d.nome as nome_distribuidor, ' +
                     '   d.cnpj ' +
                     ' from ' +
                     '   produtores p ' +
                     '   join produtor_distrib pd ON pd.id_produtor = p.id ' +
                     '   join distribuidores d ON d.id = pd.id_distribuidor' +
                     ' where ' +
                     '   p.nome like :nome ' +
                     ' order by p.nome asc ';

  FQuery.ParamByName('nome').AsString := IfThen(ADescricao <> '', '%' + ADescricao + '%', '%');
  FQuery.Open;

  if FQuery.FindField('limite_credito') <> nil then
    TFloatField(FQuery.FieldByName('limite_credito')).DisplayFormat := '#,##0.00';

  Result := FQuery;
end;

function TProdutorDistribuidoresController.PesquisarID(AValor: Integer): TFDQuery;
begin
  FQuery.Close;
  FQuery.SQL.Text := 'select ' +
                     '   p.nome as nome_produtor, ' +
                     '   p.cpf_cnpj, ' +
                     '   pd.limite_credito, ' +
                     '   d.nome as nome_distribuidor, ' +
                     '   d.cnpj ' +
                     ' from ' +
                     '   produtores p ' +
                     '   join produtor_distrib pd ON pd.id_produtor = p.id ' +
                     '   join distribuidores d ON d.id = pd.id_distribuidor' +
                     ' where ' +
                     '   p.id like :id_produtor';

  FQuery.ParamByName('id_produtor').AsInteger := AValor;
  FQuery.Open;

  if FQuery.FindField('limite_credito') <> nil then
    TFloatField(FQuery.FieldByName('limite_credito')).DisplayFormat := '#,##0.00';

  Result := FQuery;
end;

end.
