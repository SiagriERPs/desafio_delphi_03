unit repository.distribuidor;

interface

uses
  System.SysUtils, System.Classes, System.Generics.Collections,
  FireDAC.Comp.Client, FireDAC.Stan.Param, Data.DB,
  connection.interfaces,
  model.distribuidor, repository.interfaces, repository.base;

type
  TDistribuidorRepository = class(TBaseRepository, IDistribuidorRepository)
  public
    function Inserir(ADistribuidor: TDistribuidor): Integer;
    procedure Atualizar(ADistribuidor: TDistribuidor);
    procedure Excluir(const AID: Integer);
    function ObterPorId(const AID: Integer): TDistribuidor;
    function ObterPorCNPJ(const ACNPJ: string): TDistribuidor;
    function ListarTodos: TObjectList<TDistribuidor>;
  end;

implementation

uses
  utils.documentos;

{ TDistribuidorRepository }

function TDistribuidorRepository.Inserir(ADistribuidor: TDistribuidor): Integer;
var
  Consulta: TFDQuery;
begin
  Consulta := CriarQuery;
  try
    Consulta.SQL.Text :=
      'INSERT INTO DISTRIBUIDOR (NOME, CNPJ) ' +
      'VALUES (:NOME, :CNPJ) RETURNING ID';
    Consulta.ParamByName('NOME').AsString := ADistribuidor.Nome;
    Consulta.ParamByName('CNPJ').AsString := ADistribuidor.CNPJ;
    Consulta.Open;
    Result := Consulta.FieldByName('ID').AsInteger;
    ADistribuidor.ID := Result;
  finally
    Consulta.Free;
  end;
end;

procedure TDistribuidorRepository.Atualizar(ADistribuidor: TDistribuidor);
var
  Consulta: TFDQuery;
begin
  Consulta := CriarQuery;
  try
    Consulta.SQL.Text :=
      'UPDATE DISTRIBUIDOR SET NOME = :NOME, CNPJ = :CNPJ ' +
      'WHERE ID = :ID';
    Consulta.ParamByName('ID').AsInteger := ADistribuidor.ID;
    Consulta.ParamByName('NOME').AsString := ADistribuidor.Nome;
    Consulta.ParamByName('CNPJ').AsString := ADistribuidor.CNPJ;
    Consulta.ExecSQL;
  finally
    Consulta.Free;
  end;
end;

procedure TDistribuidorRepository.Excluir(const AID: Integer);
var
  Consulta: TFDQuery;
begin
  Consulta := CriarQuery;
  try
    Consulta.SQL.Text := 'DELETE FROM DISTRIBUIDOR WHERE ID = :ID';
    Consulta.ParamByName('ID').AsInteger := AID;
    Consulta.ExecSQL;
  finally
    Consulta.Free;
  end;
end;

function TDistribuidorRepository.ObterPorId(const AID: Integer): TDistribuidor;
var
  Consulta: TFDQuery;
begin
  Result := nil;
  Consulta := CriarQuery;
  try
    Consulta.SQL.Text := 'SELECT ID, NOME, CNPJ FROM DISTRIBUIDOR WHERE ID = :ID';
    Consulta.ParamByName('ID').AsInteger := AID;
    Consulta.Open;

    if not Consulta.IsEmpty then
    begin
      Result := TDistribuidor.Create;
      Result.ID := Consulta.FieldByName('ID').AsInteger;
      Result.Nome := Consulta.FieldByName('NOME').AsString;
      Result.CNPJ := Consulta.FieldByName('CNPJ').AsString;
    end;
  finally
    Consulta.Free;
  end;
end;

function TDistribuidorRepository.ObterPorCNPJ(const ACNPJ: string): TDistribuidor;
var
  Consulta: TFDQuery;
  CNPJPuro, CNPJFormatado: string;
begin
  Result := nil;
  CNPJPuro := TDocumentoUtils.NormalizarCNPJ(ACNPJ);
  CNPJFormatado := TDocumentoUtils.FormatarCNPJ(ACNPJ);

  Consulta := CriarQuery;
  try
    Consulta.SQL.Text := 'SELECT ID, NOME, CNPJ FROM DISTRIBUIDOR WHERE CNPJ = :CNPJ1 OR CNPJ = :CNPJ2';
    Consulta.ParamByName('CNPJ1').AsString := CNPJPuro;
    Consulta.ParamByName('CNPJ2').AsString := CNPJFormatado;
    Consulta.Open;

    if not Consulta.IsEmpty then
    begin
      Result := TDistribuidor.Create;
      Result.ID := Consulta.FieldByName('ID').AsInteger;
      Result.Nome := Consulta.FieldByName('NOME').AsString;
      Result.CNPJ := Consulta.FieldByName('CNPJ').AsString;
    end;
  finally
    Consulta.Free;
  end;
end;

function TDistribuidorRepository.ListarTodos: TObjectList<TDistribuidor>;
var
  Consulta: TFDQuery;
  Item: TDistribuidor;
begin
  Result := TObjectList<TDistribuidor>.Create(True);
  Consulta := CriarQuery;
  try
    Consulta.SQL.Text := 'SELECT ID, NOME, CNPJ FROM DISTRIBUIDOR ORDER BY ID';
    Consulta.Open;

    while not Consulta.Eof do
    begin
      Item := TDistribuidor.Create;
      Item.ID := Consulta.FieldByName('ID').AsInteger;
      Item.Nome := Consulta.FieldByName('NOME').AsString;
      Item.CNPJ := Consulta.FieldByName('CNPJ').AsString;
      Result.Add(Item);
      Consulta.Next;
    end;
  finally
    Consulta.Free;
  end;
end;

end.
