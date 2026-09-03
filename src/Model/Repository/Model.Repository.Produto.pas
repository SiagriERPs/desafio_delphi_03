unit Model.Repository.Produto;

interface

uses
  System.SysUtils,
  System.Generics.Collections,
  FireDAC.Comp.Client,
  FireDAC.Stan.Param,
  Data.DB,
  DAO.Conexao,
  Model.Entidade.Produto,
  Model.Repository.Interfaces;

type
  TProdutoRepository = class(TInterfacedObject, IProdutoRepository)
  public
    function Inserir(AProduto: TProduto): Integer;
    procedure Atualizar(AProduto: TProduto);
    procedure Excluir(const AID: Integer);
    function ObterPorId(const AID: Integer): TProduto;
    function Listar(const AFiltroNome: string = ''): TObjectList<TProduto>;
  end;

implementation

{ TProdutoRepository }

function TProdutoRepository.Inserir(AProduto: TProduto): Integer;
var
  vQry: TFDQuery;
begin
  TDAOConexao.ObterInstancia.IniciarTransacao;
  try
    vQry := TDAOConexao.ObterInstancia.CriarQuery;
    try
      vQry.SQL.Text := 'SELECT GEN_ID(GEN_PRODUTO_ID, 1) AS NOVO_ID FROM RDB$DATABASE';
      vQry.Open;
      Result := vQry.FieldByName('NOVO_ID').AsInteger;
      AProduto.ID := Result;
      vQry.Close;

      vQry.SQL.Text :=
        'INSERT INTO PRODUTO (ID, NOME, PRECO_VENDA, DATA_CADASTRO) ' +
        'VALUES (:ID, :NOME, :PRECO_VENDA, :DATA_CADASTRO)';
      vQry.ParamByName('ID').AsInteger := AProduto.ID;
      vQry.ParamByName('NOME').AsString := AProduto.Nome;
      vQry.ParamByName('PRECO_VENDA').AsFloat := AProduto.PrecoVenda;
      vQry.ParamByName('DATA_CADASTRO').AsDateTime := AProduto.DataCadastro;
      vQry.ExecSQL;
    finally
      vQry.Free;
    end;
    TDAOConexao.ObterInstancia.ConfirmarTransacao;
  except
    TDAOConexao.ObterInstancia.CancelarTransacao;
    raise;
  end;
end;

procedure TProdutoRepository.Atualizar(AProduto: TProduto);
var
  vQry: TFDQuery;
begin
  TDAOConexao.ObterInstancia.IniciarTransacao;
  try
    vQry := TDAOConexao.ObterInstancia.CriarQuery;
    try
      vQry.SQL.Text :=
        'UPDATE PRODUTO SET ' +
        '  NOME = :NOME, ' +
        '  PRECO_VENDA = :PRECO_VENDA ' +
        'WHERE ID = :ID';
      vQry.ParamByName('ID').AsInteger := AProduto.ID;
      vQry.ParamByName('NOME').AsString := AProduto.Nome;
      vQry.ParamByName('PRECO_VENDA').AsFloat := AProduto.PrecoVenda;
      vQry.ExecSQL;
    finally
      vQry.Free;
    end;
    TDAOConexao.ObterInstancia.ConfirmarTransacao;
  except
    TDAOConexao.ObterInstancia.CancelarTransacao;
    raise;
  end;
end;

procedure TProdutoRepository.Excluir(const AID: Integer);
var
  vQry: TFDQuery;
begin
  TDAOConexao.ObterInstancia.IniciarTransacao;
  try
    vQry := TDAOConexao.ObterInstancia.CriarQuery;
    try
      vQry.SQL.Text := 'DELETE FROM PRODUTO WHERE ID = :ID';
      vQry.ParamByName('ID').AsInteger := AID;
      vQry.ExecSQL;
    finally
      vQry.Free;
    end;
    TDAOConexao.ObterInstancia.ConfirmarTransacao;
  except
    TDAOConexao.ObterInstancia.CancelarTransacao;
    raise;
  end;
end;

function TProdutoRepository.ObterPorId(const AID: Integer): TProduto;
var
  vQry: TFDQuery;
begin
  Result := nil;
  vQry := TDAOConexao.ObterInstancia.CriarQuery;
  try
    vQry.SQL.Text := 'SELECT ID, NOME, PRECO_VENDA, DATA_CADASTRO FROM PRODUTO WHERE ID = :ID';
    vQry.ParamByName('ID').AsInteger := AID;
    vQry.Open;
    if not vQry.IsEmpty then
    begin
      Result := TProduto.Create;
      Result.ID := vQry.FieldByName('ID').AsInteger;
      Result.Nome := vQry.FieldByName('NOME').AsString;
      Result.PrecoVenda := vQry.FieldByName('PRECO_VENDA').AsFloat;
      Result.DataCadastro := vQry.FieldByName('DATA_CADASTRO').AsDateTime;
    end;
  finally
    vQry.Free;
  end;
end;

function TProdutoRepository.Listar(const AFiltroNome: string): TObjectList<TProduto>;
var
  vQry: TFDQuery;
  vItem: TProduto;
begin
  Result := TObjectList<TProduto>.Create(True);
  vQry := TDAOConexao.ObterInstancia.CriarQuery;
  try
    vQry.SQL.Text := 'SELECT ID, NOME, PRECO_VENDA, DATA_CADASTRO FROM PRODUTO ';
    if Trim(AFiltroNome) <> '' then
    begin
      vQry.SQL.Add('WHERE UPPER(NOME) LIKE :NOME ');
      vQry.ParamByName('NOME').AsString := '%' + UpperCase(AFiltroNome) + '%';
    end;
    vQry.SQL.Add('ORDER BY NOME');
    vQry.Open;

    while not vQry.Eof do
    begin
      vItem := TProduto.Create;
      vItem.ID := vQry.FieldByName('ID').AsInteger;
      vItem.Nome := vQry.FieldByName('NOME').AsString;
      vItem.PrecoVenda := vQry.FieldByName('PRECO_VENDA').AsFloat;
      vItem.DataCadastro := vQry.FieldByName('DATA_CADASTRO').AsDateTime;
      Result.Add(vItem);
      vQry.Next;
    end;
  finally
    vQry.Free;
  end;
end;

end.
