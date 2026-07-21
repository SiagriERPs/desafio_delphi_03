unit uProdutorRepository;

interface

uses
  System.Generics.Collections, FireDAC.Comp.Client, uProdutor;

type
  IProdutorRepository = interface
    ['{A1B2C3D4-0001-4A11-9C11-000000000001}']
    function Inserir(AProdutor: TProdutor): Integer;
    procedure Atualizar(AProdutor: TProdutor);
    procedure Excluir(ACodProdutor: Integer);
    function BuscarPorCodigo(ACodProdutor: Integer): TProdutor;
    function ExisteCpfCnpj(const ACpfCnpj: string; ACodIgnorar: Integer = 0): Boolean;
    function Listar(const AFiltro: string = ''): TObjectList<TProdutor>;
  end;

  TProdutorRepositoryFireDAC = class(TInterfacedObject, IProdutorRepository)
  private
    FConexao: TFDConnection;
  public
    constructor Create(AConexao: TFDConnection);
    function Inserir(AProdutor: TProdutor): Integer;
    procedure Atualizar(AProdutor: TProdutor);
    procedure Excluir(ACodProdutor: Integer);
    function BuscarPorCodigo(ACodProdutor: Integer): TProdutor;
    function ExisteCpfCnpj(const ACpfCnpj: string; ACodIgnorar: Integer = 0): Boolean;
    function Listar(const AFiltro: string = ''): TObjectList<TProdutor>;
  end;

implementation

uses
  System.SysUtils, uValidadores;

{ TProdutorRepositoryFireDAC }

constructor TProdutorRepositoryFireDAC.Create(AConexao: TFDConnection);
begin
  inherited Create;
  FConexao := AConexao;
end;

function TProdutorRepositoryFireDAC.Inserir(AProdutor: TProdutor): Integer;
var
  LQuery: TFDQuery;
begin
  LQuery := TFDQuery.Create(nil);
  try
    LQuery.Connection := FConexao;
    LQuery.SQL.Text := 'INSERT INTO PRODUTOR (NOME, CPF_CNPJ) ' +
                       'VALUES (:NOME, :CPF_CNPJ) RETURNING COD_PRODUTOR';
    LQuery.ParamByName('NOME').AsString := AProdutor.Nome;
    LQuery.ParamByName('CPF_CNPJ').AsString := AProdutor.CpfCnpj;
    LQuery.Open;
    Result := LQuery.Fields[0].AsInteger;
  finally
    LQuery.Free;
  end;
end;

procedure TProdutorRepositoryFireDAC.Atualizar(AProdutor: TProdutor);
var
  LQuery: TFDQuery;
begin
  LQuery := TFDQuery.Create(nil);
  try
    LQuery.Connection := FConexao;
    LQuery.SQL.Text := 'UPDATE PRODUTOR ' +
                       'SET NOME = :NOME, ' +
                       '    CPF_CNPJ = :CPF_CNPJ ' +
                       'WHERE COD_PRODUTOR = :COD_PRODUTOR';
    LQuery.ParamByName('NOME').AsString := AProdutor.Nome;
    LQuery.ParamByName('CPF_CNPJ').AsString := AProdutor.CpfCnpj;
    LQuery.ParamByName('COD_PRODUTOR').AsInteger := AProdutor.CodProdutor;
    LQuery.ExecSQL;
  finally
    LQuery.Free;
  end;
end;

procedure TProdutorRepositoryFireDAC.Excluir(ACodProdutor: Integer);
var
  LQuery: TFDQuery;
begin
  LQuery := TFDQuery.Create(nil);
  try
    LQuery.Connection := FConexao;
    LQuery.SQL.Text := 'DELETE FROM PRODUTOR ' +
                       'WHERE COD_PRODUTOR = :COD_PRODUTOR';
    LQuery.ParamByName('COD_PRODUTOR').AsInteger := ACodProdutor;
    LQuery.ExecSQL;
  finally
    LQuery.Free;
  end;
end;

function TProdutorRepositoryFireDAC.BuscarPorCodigo(ACodProdutor: Integer): TProdutor;
var
  LQuery: TFDQuery;
begin
  Result := nil;
  LQuery := TFDQuery.Create(nil);
  try
    LQuery.Connection := FConexao;
    LQuery.SQL.Text := 'SELECT COD_PRODUTOR, NOME, CPF_CNPJ, DT_CADASTRO ' +
                       'FROM PRODUTOR ' +
                       'WHERE COD_PRODUTOR = :COD_PRODUTOR';
    LQuery.ParamByName('COD_PRODUTOR').AsInteger := ACodProdutor;
    LQuery.Open;
    if not LQuery.Eof then
    begin
      Result := TProdutor.Create;
      Result.CodProdutor := LQuery.FieldByName('COD_PRODUTOR').AsInteger;
      Result.Nome := LQuery.FieldByName('NOME').AsString;
      Result.CpfCnpj := LQuery.FieldByName('CPF_CNPJ').AsString;
      Result.DataCadastro := LQuery.FieldByName('DT_CADASTRO').AsDateTime;
    end;
  finally
    LQuery.Free;
  end;
end;

function TProdutorRepositoryFireDAC.ExisteCpfCnpj(const ACpfCnpj: string; ACodIgnorar: Integer): Boolean;
var
  LQuery: TFDQuery;
begin
  LQuery := TFDQuery.Create(nil);
  try
    LQuery.Connection := FConexao;
    LQuery.SQL.Text := 'SELECT COUNT(*) QTD ' +
                       'FROM PRODUTOR ' +
                       'WHERE CPF_CNPJ = :CPF_CNPJ ' +
                       '  AND COD_PRODUTOR <> :COD_IGNORAR';
    LQuery.ParamByName('CPF_CNPJ').AsString := ACpfCnpj;
    LQuery.ParamByName('COD_IGNORAR').AsInteger := ACodIgnorar;
    LQuery.Open;
    Result := LQuery.FieldByName('QTD').AsInteger > 0;
  finally
    LQuery.Free;
  end;
end;

function TProdutorRepositoryFireDAC.Listar(const AFiltro: string): TObjectList<TProdutor>;
var
  LQuery: TFDQuery;
  LProdutor: TProdutor;
begin
  Result := TObjectList<TProdutor>.Create(True);
  LQuery := TFDQuery.Create(nil);
  try
    LQuery.Connection := FConexao;
    LQuery.SQL.Text := 'SELECT COD_PRODUTOR, NOME, CPF_CNPJ, DT_CADASTRO ' +
                       'FROM PRODUTOR ' +
                       'WHERE (CAST(:FILTRO_NOME AS VARCHAR(120)) = '''') ' +
                       '   OR (NOME CONTAINING CAST(:FILTRO_NOME AS VARCHAR(120))) ' +
                       '   OR ((CAST(:FILTRO_DOC AS VARCHAR(18)) <> '''') ' +
                       '       AND (CPF_CNPJ CONTAINING CAST(:FILTRO_DOC AS VARCHAR(18)))) ' +
                       'ORDER BY NOME';
    LQuery.ParamByName('FILTRO_NOME').AsString := Trim(AFiltro);
    LQuery.ParamByName('FILTRO_DOC').AsString := ApenasNumeros(AFiltro);
    LQuery.Open;
    while not LQuery.Eof do
    begin
      LProdutor := TProdutor.Create;
      LProdutor.CodProdutor := LQuery.FieldByName('COD_PRODUTOR').AsInteger;
      LProdutor.Nome := LQuery.FieldByName('NOME').AsString;
      LProdutor.CpfCnpj := LQuery.FieldByName('CPF_CNPJ').AsString;
      LProdutor.DataCadastro := LQuery.FieldByName('DT_CADASTRO').AsDateTime;
      Result.Add(LProdutor);
      LQuery.Next;
    end;
  finally
    LQuery.Free;
  end;
end;

end.
