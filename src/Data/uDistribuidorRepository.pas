unit uDistribuidorRepository;

interface

uses
  System.Generics.Collections, FireDAC.Comp.Client, uDistribuidor;

type
  IDistribuidorRepository = interface
    ['{A1B2C3D4-0002-4A11-9C11-000000000002}']
    function Inserir(ADistribuidor: TDistribuidor): Integer;
    procedure Atualizar(ADistribuidor: TDistribuidor);
    procedure Excluir(ACodDistribuidor: Integer);
    function BuscarPorCodigo(ACodDistribuidor: Integer): TDistribuidor;
    function ExisteCnpj(const ACnpj: string; ACodIgnorar: Integer = 0): Boolean;
    function Listar(const AFiltro: string = ''): TObjectList<TDistribuidor>;
  end;

  TDistribuidorRepositoryFireDAC = class(TInterfacedObject, IDistribuidorRepository)
  private
    FConexao: TFDConnection;
  public
    constructor Create(AConexao: TFDConnection);
    function Inserir(ADistribuidor: TDistribuidor): Integer;
    procedure Atualizar(ADistribuidor: TDistribuidor);
    procedure Excluir(ACodDistribuidor: Integer);
    function BuscarPorCodigo(ACodDistribuidor: Integer): TDistribuidor;
    function ExisteCnpj(const ACnpj: string; ACodIgnorar: Integer = 0): Boolean;
    function Listar(const AFiltro: string = ''): TObjectList<TDistribuidor>;
  end;

implementation

uses
  System.SysUtils, uValidadores;

{ TDistribuidorRepositoryFireDAC }

constructor TDistribuidorRepositoryFireDAC.Create(AConexao: TFDConnection);
begin
  inherited Create;
  FConexao := AConexao;
end;

function TDistribuidorRepositoryFireDAC.Inserir(ADistribuidor: TDistribuidor): Integer;
var
  LQuery: TFDQuery;
begin
  LQuery := TFDQuery.Create(nil);
  try
    LQuery.Connection := FConexao;
    LQuery.SQL.Text := 'INSERT INTO DISTRIBUIDOR (NOME, CNPJ) ' +
                       'VALUES (:NOME, :CNPJ) RETURNING COD_DISTRIBUIDOR';
    LQuery.ParamByName('NOME').AsString := ADistribuidor.Nome;
    LQuery.ParamByName('CNPJ').AsString := ADistribuidor.Cnpj;
    LQuery.Open;
    Result := LQuery.Fields[0].AsInteger;
  finally
    LQuery.Free;
  end;
end;

procedure TDistribuidorRepositoryFireDAC.Atualizar(ADistribuidor: TDistribuidor);
var
  LQuery: TFDQuery;
begin
  LQuery := TFDQuery.Create(nil);
  try
    LQuery.Connection := FConexao;
    LQuery.SQL.Text := 'UPDATE DISTRIBUIDOR ' +
                       'SET NOME = :NOME, ' +
                       '    CNPJ = :CNPJ ' +
                       'WHERE COD_DISTRIBUIDOR = :COD_DISTRIBUIDOR';
    LQuery.ParamByName('NOME').AsString := ADistribuidor.Nome;
    LQuery.ParamByName('CNPJ').AsString := ADistribuidor.Cnpj;
    LQuery.ParamByName('COD_DISTRIBUIDOR').AsInteger := ADistribuidor.CodDistribuidor;
    LQuery.ExecSQL;
  finally
    LQuery.Free;
  end;
end;

procedure TDistribuidorRepositoryFireDAC.Excluir(ACodDistribuidor: Integer);
var
  LQuery: TFDQuery;
begin
  LQuery := TFDQuery.Create(nil);
  try
    LQuery.Connection := FConexao;
    LQuery.SQL.Text := 'DELETE FROM DISTRIBUIDOR ' +
                       'WHERE COD_DISTRIBUIDOR = :COD_DISTRIBUIDOR';
    LQuery.ParamByName('COD_DISTRIBUIDOR').AsInteger := ACodDistribuidor;
    LQuery.ExecSQL;
  finally
    LQuery.Free;
  end;
end;

function TDistribuidorRepositoryFireDAC.BuscarPorCodigo(ACodDistribuidor: Integer): TDistribuidor;
var
  LQuery: TFDQuery;
begin
  Result := nil;
  LQuery := TFDQuery.Create(nil);
  try
    LQuery.Connection := FConexao;
    LQuery.SQL.Text := 'SELECT COD_DISTRIBUIDOR, NOME, CNPJ, DT_CADASTRO ' +
                       'FROM DISTRIBUIDOR ' +
                       'WHERE COD_DISTRIBUIDOR = :COD_DISTRIBUIDOR';
    LQuery.ParamByName('COD_DISTRIBUIDOR').AsInteger := ACodDistribuidor;
    LQuery.Open;
    if not LQuery.Eof then
    begin
      Result := TDistribuidor.Create;
      Result.CodDistribuidor := LQuery.FieldByName('COD_DISTRIBUIDOR').AsInteger;
      Result.Nome := LQuery.FieldByName('NOME').AsString;
      Result.Cnpj := LQuery.FieldByName('CNPJ').AsString;
      Result.DataCadastro := LQuery.FieldByName('DT_CADASTRO').AsDateTime;
    end;
  finally
    LQuery.Free;
  end;
end;

function TDistribuidorRepositoryFireDAC.ExisteCnpj(const ACnpj: string; ACodIgnorar: Integer): Boolean;
var
  LQuery: TFDQuery;
begin
  LQuery := TFDQuery.Create(nil);
  try
    LQuery.Connection := FConexao;
    LQuery.SQL.Text := 'SELECT COUNT(*) QTD ' +
                       'FROM DISTRIBUIDOR ' +
                       'WHERE CNPJ = :CNPJ ' +
                       '  AND COD_DISTRIBUIDOR <> :COD_IGNORAR';
    LQuery.ParamByName('CNPJ').AsString := ACnpj;
    LQuery.ParamByName('COD_IGNORAR').AsInteger := ACodIgnorar;
    LQuery.Open;
    Result := LQuery.FieldByName('QTD').AsInteger > 0;
  finally
    LQuery.Free;
  end;
end;

function TDistribuidorRepositoryFireDAC.Listar(const AFiltro: string): TObjectList<TDistribuidor>;
var
  LQuery: TFDQuery;
  LDistribuidor: TDistribuidor;
begin
  Result := TObjectList<TDistribuidor>.Create(True);
  LQuery := TFDQuery.Create(nil);
  try
    LQuery.Connection := FConexao;
    LQuery.SQL.Text := 'SELECT COD_DISTRIBUIDOR, NOME, CNPJ, DT_CADASTRO ' +
                       'FROM DISTRIBUIDOR ' +
                       'WHERE (CAST(:FILTRO_NOME AS VARCHAR(120)) = '''') ' +
                       '   OR (NOME CONTAINING CAST(:FILTRO_NOME AS VARCHAR(120))) ' +
                       '   OR ((CAST(:FILTRO_DOC AS VARCHAR(18)) <> '''') ' +
                       '       AND (CNPJ CONTAINING CAST(:FILTRO_DOC AS VARCHAR(18)))) ' +
                       'ORDER BY NOME';
    LQuery.ParamByName('FILTRO_NOME').AsString := Trim(AFiltro);
    LQuery.ParamByName('FILTRO_DOC').AsString := ApenasNumeros(AFiltro);
    LQuery.Open;
    while not LQuery.Eof do
    begin
      LDistribuidor := TDistribuidor.Create;
      LDistribuidor.CodDistribuidor := LQuery.FieldByName('COD_DISTRIBUIDOR').AsInteger;
      LDistribuidor.Nome := LQuery.FieldByName('NOME').AsString;
      LDistribuidor.Cnpj := LQuery.FieldByName('CNPJ').AsString;
      LDistribuidor.DataCadastro := LQuery.FieldByName('DT_CADASTRO').AsDateTime;
      Result.Add(LDistribuidor);
      LQuery.Next;
    end;
  finally
    LQuery.Free;
  end;
end;

end.
