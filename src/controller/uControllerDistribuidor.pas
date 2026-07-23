unit uControllerDistribuidor;

interface

uses
  uDMConexao,
  uControllerBase,
  System.StrUtils,
  FireDAC.Comp.Client,
  FireDAC.Stan.Param,
  uDistribuidor;

type
  IDistribuidorController = interface(IController<TDistribuidor>)
  ['{B43DF955-4A61-43CD-B912-5EDA560D2734}']
  end;

  TDistribuidorController = class(TControllerBase<TDistribuidor>, IDistribuidorController)
  public
    class function New: IDistribuidorController;
    function Atualizar: IController<TDistribuidor>; override;
    function Excluir: IController<TDistribuidor>; override;
    function Gravar: IController<TDistribuidor>; override;
    function Pesquisar(ADescricao: string): TFDQuery; override;
  end;

implementation

{ TDistribuidorController }

class function TDistribuidorController.New: IDistribuidorController;
begin
  Result := Self.Create;
end;

function TDistribuidorController.Atualizar: IController<TDistribuidor>;
begin
  FQuery.Close;
  FQuery.SQL.Text := 'update distribuidores set nome = :nome, cnpj = :cnpj where id = :id';
  FQuery.ParamByName('id').AsInteger := Model.Id;
  FQuery.ParamByName('nome').AsString := Model.Nome;
  FQuery.ParamByName('cnpj').AsString := Model.CNPJ;
  FQuery.ExecSQL;

  Result := Self;
end;

function TDistribuidorController.Excluir: IController<TDistribuidor>;
begin
  FQuery.Close;
  FQuery.SQL.Text := 'delete from distribuidores where id = :id';
  FQuery.ParamByName('id').AsInteger := Model.Id;
  FQuery.ExecSQL;

  Result := Self;
end;

function TDistribuidorController.Gravar: IController<TDistribuidor>;
begin
  FQuery.Close;
  FQuery.SQL.Text := 'insert into distribuidores (nome, cnpj) values (:nome, :cnpj)';
  FQuery.ParamByName('nome').AsString := Model.Nome;
  FQuery.ParamByName('cnpj').AsString := Model.CNPJ;
  FQuery.ExecSQL;

  Result := Self;
end;

function TDistribuidorController.Pesquisar(ADescricao: string): TFDQuery;
begin
  FQuery.Close;
  FQuery.SQL.Text := 'select id, nome, cnpj from distribuidores where nome like :nome order by nome asc';
  FQuery.ParamByName('nome').AsString := IfThen(ADescricao <> '', '%' + ADescricao + '%', '%');
  FQuery.Open;

  Result := FQuery;
end;

end.
