unit uControllerProdutor;

interface

uses
  uDMConexao,
  uControllerBase,
  System.StrUtils,
  FireDAC.Comp.Client,
  FireDAC.Stan.Param,
  uProdutor;

type
  IProdutorController = interface(IController<TProdutor>)
  ['{1D2D0511-8D97-4AAD-B6AE-FFED1BC2AA46}']
  end;

  TProdutorController = class(TControllerBase<TProdutor>, IProdutorController)
  public
    class function New: IProdutorController;
    function Atualizar: IController<TProdutor>; override;
    function Excluir: IController<TProdutor>; override;
    function Gravar: IController<TProdutor>; override;
    function Pesquisar(ADescricao: string): TFDQuery; override;
  end;

implementation

{ TProdutorController }

class function TProdutorController.New: IProdutorController;
begin
  Result := Self.Create;
end;

function TProdutorController.Atualizar: IController<TProdutor>;
begin
  FQuery.Close;
  FQuery.SQL.Text := 'update produtores set nome = :nome, cpf_cnpj = :cpf_cnpj, limite_credito = :limite_credito where id = :id';
  FQuery.ParamByName('id').AsInteger := Model.Id;
  FQuery.ParamByName('nome').AsString := Model.Nome;
  FQuery.ParamByName('cpf_cnpj').AsString := Model.CPF_CNPJ;
  FQuery.ExecSQL;

  Result := Self;
end;

function TProdutorController.Excluir: IController<TProdutor>;
begin
  FQuery.Close;
  FQuery.SQL.Text := 'delete from produtores where id = :id';
  FQuery.ParamByName('id').AsInteger := Model.Id;
  FQuery.ExecSQL;

  Result := Self;
end;

function TProdutorController.Gravar: IController<TProdutor>;
begin
  FQuery.Close;
  FQuery.SQL.Text := 'insert into produtores (nome, cpf_cnpj, limite_credito) values (:nome, :cpf_cnpj, :limite_credito)';
  FQuery.ParamByName('nome').AsString := Model.Nome;
  FQuery.ParamByName('cpf_cnpj').AsString := Model.CPF_CNPJ;
  FQuery.ExecSQL;

  Result := Self;
end;

function TProdutorController.Pesquisar(ADescricao: string): TFDQuery;
begin
  FQuery.Close;
  FQuery.SQL.Text := 'select id, nome, cpf_cnpj from produtores where nome like :nome order by nome asc';
  FQuery.ParamByName('nome').AsString := IfThen(ADescricao <> '', '%' + ADescricao + '%', '%');
  FQuery.Open;

  Result := FQuery;
end;

end.
