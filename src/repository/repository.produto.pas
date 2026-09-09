unit repository.produto;

interface

uses
  System.SysUtils, System.Classes, System.Generics.Collections,
  FireDAC.Comp.Client, FireDAC.Stan.Param, Data.DB,
  connection.interfaces,
  model.produto, repository.interfaces, repository.base;

type
  TProdutoRepository = class(TBaseRepository, IProdutoRepository)
  public
    function Inserir(AProduto: TProduto): Integer;
    procedure Atualizar(AProduto: TProduto);
    procedure Excluir(const AID: Integer);
    function ObterPorId(const AID: Integer): TProduto;
    function ListarTodos: TObjectList<TProduto>;
  end;

implementation

{ TProdutoRepository }

function TProdutoRepository.Inserir(AProduto: TProduto): Integer;
var
  Consulta: TFDQuery;
begin
  Consulta := CriarQuery;
  try
    Consulta.SQL.Text :=
      'INSERT INTO PRODUTO (NOME, PRECO_VENDA) ' +
      'VALUES (:NOME, :PRECO_VENDA) RETURNING ID';
    Consulta.ParamByName('NOME').AsString := AProduto.Nome;
    Consulta.ParamByName('PRECO_VENDA').AsCurrency := AProduto.PrecoVenda;
    Consulta.Open;
    Result := Consulta.FieldByName('ID').AsInteger;
    AProduto.ID := Result;
  finally
    Consulta.Free;
  end;
end;

procedure TProdutoRepository.Atualizar(AProduto: TProduto);
var
  Consulta: TFDQuery;
begin
  Consulta := CriarQuery;
  try
    Consulta.SQL.Text :=
      'UPDATE PRODUTO SET NOME = :NOME, PRECO_VENDA = :PRECO_VENDA ' +
      'WHERE ID = :ID';
    Consulta.ParamByName('ID').AsInteger := AProduto.ID;
    Consulta.ParamByName('NOME').AsString := AProduto.Nome;
    Consulta.ParamByName('PRECO_VENDA').AsCurrency := AProduto.PrecoVenda;
    Consulta.ExecSQL;
  finally
    Consulta.Free;
  end;
end;

procedure TProdutoRepository.Excluir(const AID: Integer);
var
  Consulta: TFDQuery;
begin
  Consulta := CriarQuery;
  try
    Consulta.SQL.Text := 'DELETE FROM PRODUTO WHERE ID = :ID';
    Consulta.ParamByName('ID').AsInteger := AID;
    Consulta.ExecSQL;
  finally
    Consulta.Free;
  end;
end;

function TProdutoRepository.ObterPorId(const AID: Integer): TProduto;
var
  Consulta: TFDQuery;
begin
  Result := nil;
  Consulta := CriarQuery;
  try
    Consulta.SQL.Text := 'SELECT ID, NOME, PRECO_VENDA FROM PRODUTO WHERE ID = :ID';
    Consulta.ParamByName('ID').AsInteger := AID;
    Consulta.Open;

    if not Consulta.IsEmpty then
    begin
      Result := TProduto.Create;
      Result.ID := Consulta.FieldByName('ID').AsInteger;
      Result.Nome := Consulta.FieldByName('NOME').AsString;
      Result.PrecoVenda := Consulta.FieldByName('PRECO_VENDA').AsCurrency;
    end;
  finally
    Consulta.Free;
  end;
end;

function TProdutoRepository.ListarTodos: TObjectList<TProduto>;
var
  Consulta: TFDQuery;
  Item: TProduto;
begin
  Result := TObjectList<TProduto>.Create(True);
  Consulta := CriarQuery;
  try
    Consulta.SQL.Text := 'SELECT ID, NOME, PRECO_VENDA FROM PRODUTO ORDER BY ID';
    Consulta.Open;

    while not Consulta.Eof do
    begin
      Item := TProduto.Create;
      Item.ID := Consulta.FieldByName('ID').AsInteger;
      Item.Nome := Consulta.FieldByName('NOME').AsString;
      Item.PrecoVenda := Consulta.FieldByName('PRECO_VENDA').AsCurrency;
      Result.Add(Item);
      Consulta.Next;
    end;
  finally
    Consulta.Free;
  end;
end;

end.
