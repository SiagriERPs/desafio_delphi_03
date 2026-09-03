unit Model.Repository.Distribuidor;

interface

uses
  System.SysUtils,
  System.Generics.Collections,
  FireDAC.Comp.Client,
  FireDAC.Stan.Param,
  Data.DB,
  DAO.Conexao,
  Model.Entidade.Distribuidor,
  Model.Repository.Interfaces;

type
  TDistribuidorRepository = class(TInterfacedObject, IDistribuidorRepository)
  public
    function Inserir(ADistribuidor: TDistribuidor): Integer;
    procedure Atualizar(ADistribuidor: TDistribuidor);
    procedure Excluir(const AID: Integer);
    function ObterPorId(const AID: Integer): TDistribuidor;
    function Listar(const AFiltroNome: string = ''): TObjectList<TDistribuidor>;
  end;

implementation

{ TDistribuidorRepository }

function TDistribuidorRepository.Inserir(ADistribuidor: TDistribuidor): Integer;
var
  vQry: TFDQuery;
begin
  TDAOConexao.ObterInstancia.IniciarTransacao;
  try
    vQry := TDAOConexao.ObterInstancia.CriarQuery;
    try
      vQry.SQL.Text := 'SELECT GEN_ID(GEN_DISTRIBUIDOR_ID, 1) AS NOVO_ID FROM RDB$DATABASE';
      vQry.Open;
      Result := vQry.FieldByName('NOVO_ID').AsInteger;
      ADistribuidor.ID := Result;
      vQry.Close;

      vQry.SQL.Text :=
        'INSERT INTO DISTRIBUIDOR (ID, NOME, CNPJ, DATA_CADASTRO) ' +
        'VALUES (:ID, :NOME, :CNPJ, :DATA_CADASTRO)';
      vQry.ParamByName('ID').AsInteger := ADistribuidor.ID;
      vQry.ParamByName('NOME').AsString := ADistribuidor.Nome;
      vQry.ParamByName('CNPJ').AsString := ADistribuidor.CNPJ;
      vQry.ParamByName('DATA_CADASTRO').AsDateTime := ADistribuidor.DataCadastro;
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

procedure TDistribuidorRepository.Atualizar(ADistribuidor: TDistribuidor);
var
  vQry: TFDQuery;
begin
  TDAOConexao.ObterInstancia.IniciarTransacao;
  try
    vQry := TDAOConexao.ObterInstancia.CriarQuery;
    try
      vQry.SQL.Text :=
        'UPDATE DISTRIBUIDOR SET ' +
        '  NOME = :NOME, ' +
        '  CNPJ = :CNPJ ' +
        'WHERE ID = :ID';
      vQry.ParamByName('ID').AsInteger := ADistribuidor.ID;
      vQry.ParamByName('NOME').AsString := ADistribuidor.Nome;
      vQry.ParamByName('CNPJ').AsString := ADistribuidor.CNPJ;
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

procedure TDistribuidorRepository.Excluir(const AID: Integer);
var
  vQry: TFDQuery;
begin
  TDAOConexao.ObterInstancia.IniciarTransacao;
  try
    vQry := TDAOConexao.ObterInstancia.CriarQuery;
    try
      vQry.SQL.Text := 'DELETE FROM DISTRIBUIDOR WHERE ID = :ID';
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

function TDistribuidorRepository.ObterPorId(const AID: Integer): TDistribuidor;
var
  vQry: TFDQuery;
begin
  Result := nil;
  vQry := TDAOConexao.ObterInstancia.CriarQuery;
  try
    vQry.SQL.Text := 'SELECT ID, NOME, CNPJ, DATA_CADASTRO FROM DISTRIBUIDOR WHERE ID = :ID';
    vQry.ParamByName('ID').AsInteger := AID;
    vQry.Open;
    if not vQry.IsEmpty then
    begin
      Result := TDistribuidor.Create;
      Result.ID := vQry.FieldByName('ID').AsInteger;
      Result.Nome := vQry.FieldByName('NOME').AsString;
      Result.CNPJ := vQry.FieldByName('CNPJ').AsString;
      Result.DataCadastro := vQry.FieldByName('DATA_CADASTRO').AsDateTime;
    end;
  finally
    vQry.Free;
  end;
end;

function TDistribuidorRepository.Listar(const AFiltroNome: string): TObjectList<TDistribuidor>;
var
  vQry: TFDQuery;
  vItem: TDistribuidor;
begin
  Result := TObjectList<TDistribuidor>.Create(True);
  vQry := TDAOConexao.ObterInstancia.CriarQuery;
  try
    vQry.SQL.Text := 'SELECT ID, NOME, CNPJ, DATA_CADASTRO FROM DISTRIBUIDOR ';
    if Trim(AFiltroNome) <> '' then
    begin
      vQry.SQL.Add('WHERE UPPER(NOME) LIKE :NOME ');
      vQry.ParamByName('NOME').AsString := '%' + UpperCase(AFiltroNome) + '%';
    end;
    vQry.SQL.Add('ORDER BY NOME');
    vQry.Open;

    while not vQry.Eof do
    begin
      vItem := TDistribuidor.Create;
      vItem.ID := vQry.FieldByName('ID').AsInteger;
      vItem.Nome := vQry.FieldByName('NOME').AsString;
      vItem.CNPJ := vQry.FieldByName('CNPJ').AsString;
      vItem.DataCadastro := vQry.FieldByName('DATA_CADASTRO').AsDateTime;
      Result.Add(vItem);
      vQry.Next;
    end;
  finally
    vQry.Free;
  end;
end;

end.
