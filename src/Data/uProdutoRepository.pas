unit uProdutoRepository;

interface

uses
  System.Generics.Collections, FireDAC.Comp.Client, uProduto;

type
  IProdutoRepository = interface
    ['{A1B2C3D4-0003-4A11-9C11-000000000003}']
    function Inserir(AProduto: TProduto): Integer;
    procedure Atualizar(AProduto: TProduto);
    procedure Excluir(ACodProduto: Integer);
    function BuscarPorCodigo(ACodProduto: Integer): TProduto;
    function Listar(const AFiltro: string = ''): TObjectList<TProduto>;
  end;

  TProdutoRepositoryFireDAC = class(TInterfacedObject, IProdutoRepository)
  private
    FConexao: TFDConnection;
  public
    constructor Create(AConexao: TFDConnection);
    function Inserir(AProduto: TProduto): Integer;
    procedure Atualizar(AProduto: TProduto);
    procedure Excluir(ACodProduto: Integer);
    function BuscarPorCodigo(ACodProduto: Integer): TProduto;
    function Listar(const AFiltro: string = ''): TObjectList<TProduto>;
  end;

implementation

uses
  System.SysUtils;

{ TProdutoRepositoryFireDAC }

constructor TProdutoRepositoryFireDAC.Create(AConexao: TFDConnection);
begin
  inherited Create;
  FConexao := AConexao;
end;

function TProdutoRepositoryFireDAC.Inserir(AProduto: TProduto): Integer;
var
  LQuery: TFDQuery;
begin
  LQuery := TFDQuery.Create(nil);
  try
    LQuery.Connection := FConexao;
    LQuery.SQL.Text := 'INSERT INTO PRODUTO (NOME, PRECO_VENDA) ' +
                       'VALUES (:NOME, :PRECO_VENDA) RETURNING COD_PRODUTO';
    LQuery.ParamByName('NOME').AsString := AProduto.Nome;
    LQuery.ParamByName('PRECO_VENDA').AsCurrency := AProduto.PrecoVenda;
    LQuery.Open;
    Result := LQuery.Fields[0].AsInteger;
  finally
    LQuery.Free;
  end;
end;

procedure TProdutoRepositoryFireDAC.Atualizar(AProduto: TProduto);
var
  LQuery: TFDQuery;
begin
  LQuery := TFDQuery.Create(nil);
  try
    LQuery.Connection := FConexao;
    LQuery.SQL.Text := 'UPDATE PRODUTO ' +
                       'SET NOME = :NOME, ' +
                       '    PRECO_VENDA = :PRECO_VENDA ' +
                       'WHERE COD_PRODUTO = :COD_PRODUTO';
    LQuery.ParamByName('NOME').AsString := AProduto.Nome;
    LQuery.ParamByName('PRECO_VENDA').AsCurrency := AProduto.PrecoVenda;
    LQuery.ParamByName('COD_PRODUTO').AsInteger := AProduto.CodProduto;
    LQuery.ExecSQL;
  finally
    LQuery.Free;
  end;
end;

procedure TProdutoRepositoryFireDAC.Excluir(ACodProduto: Integer);
var
  LQuery: TFDQuery;
begin
  LQuery := TFDQuery.Create(nil);
  try
    LQuery.Connection := FConexao;
    LQuery.SQL.Text := 'DELETE FROM PRODUTO ' +
                       'WHERE COD_PRODUTO = :COD_PRODUTO';
    LQuery.ParamByName('COD_PRODUTO').AsInteger := ACodProduto;
    LQuery.ExecSQL;
  finally
    LQuery.Free;
  end;
end;

function TProdutoRepositoryFireDAC.BuscarPorCodigo(ACodProduto: Integer): TProduto;
var
  LQuery: TFDQuery;
begin
  Result := nil;
  LQuery := TFDQuery.Create(nil);
  try
    LQuery.Connection := FConexao;
    LQuery.SQL.Text := 'SELECT COD_PRODUTO, NOME, PRECO_VENDA ' +
                       'FROM PRODUTO ' +
                       'WHERE COD_PRODUTO = :COD_PRODUTO';
    LQuery.ParamByName('COD_PRODUTO').AsInteger := ACodProduto;
    LQuery.Open;
    if not LQuery.Eof then
    begin
      Result := TProduto.Create;
      Result.CodProduto := LQuery.FieldByName('COD_PRODUTO').AsInteger;
      Result.Nome := LQuery.FieldByName('NOME').AsString;
      Result.PrecoVenda := LQuery.FieldByName('PRECO_VENDA').AsCurrency;
    end;
  finally
    LQuery.Free;
  end;
end;

function TProdutoRepositoryFireDAC.Listar(const AFiltro: string): TObjectList<TProduto>;
var
  LQuery: TFDQuery;
  LProduto: TProduto;
begin
  Result := TObjectList<TProduto>.Create(True);
  LQuery := TFDQuery.Create(nil);
  try
    LQuery.Connection := FConexao;
    LQuery.SQL.Text := 'SELECT COD_PRODUTO, NOME, PRECO_VENDA ' +
                       'FROM PRODUTO ' +
                       'WHERE (CAST(:FILTRO_NOME AS VARCHAR(120)) = '''') ' +
                       '   OR (NOME CONTAINING CAST(:FILTRO_NOME AS VARCHAR(120))) ' +
                       'ORDER BY NOME';
    LQuery.ParamByName('FILTRO_NOME').AsString := Trim(AFiltro);
    LQuery.Open;
    while not LQuery.Eof do
    begin
      LProduto := TProduto.Create;
      LProduto.CodProduto := LQuery.FieldByName('COD_PRODUTO').AsInteger;
      LProduto.Nome := LQuery.FieldByName('NOME').AsString;
      LProduto.PrecoVenda := LQuery.FieldByName('PRECO_VENDA').AsCurrency;
      Result.Add(LProduto);
      LQuery.Next;
    end;
  finally
    LQuery.Free;
  end;
end;

end.
