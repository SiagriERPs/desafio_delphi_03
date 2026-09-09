unit repository.produtor;

interface

uses
  System.SysUtils, System.Classes, System.Generics.Collections,
  FireDAC.Comp.Client, FireDAC.Stan.Param, Data.DB,
  connection.interfaces,
  model.produtor, model.produtorlimite, model.enums,
  repository.interfaces, repository.base;

type
  TProdutorRepository = class(TBaseRepository, IProdutorRepository)
  public
    function Inserir(AProdutor: TProdutor): Integer;
    procedure Atualizar(AProdutor: TProdutor);
    procedure Excluir(const AID: Integer);
    function ObterPorId(const AID: Integer; const ACarregarLimites: Boolean = True): TProdutor;
    function ObterPorDocumento(const ADocumento: string): TProdutor;
    function ListarTodos: TObjectList<TProdutor>;

    // Gerenciamento de Limites
    procedure CarregarLimites(AProdutor: TProdutor);
    procedure SalvarLimites(AProdutor: TProdutor);
    function ObterLimite(const AIDProdutor, AIDDistribuidor: Integer): Currency;
    procedure DefinirLimite(const AIDProdutor, AIDDistribuidor: Integer; const ALimite: Currency);
    procedure ExcluirLimite(const AIDLimite: Integer);
  end;

implementation

uses
  utils.documentos;

{ TProdutorRepository }

function TProdutorRepository.Inserir(AProdutor: TProdutor): Integer;
var
  Consulta: TFDQuery;
begin
  FConnection.StartTransaction;
  try
    Consulta := CriarQuery;
    try
      Consulta.SQL.Text :=
        'INSERT INTO PRODUTOR (NOME, CPF_CNPJ, TIPO_PESSOA) ' +
        'VALUES (:NOME, :CPF_CNPJ, :TIPO_PESSOA) RETURNING ID';
      Consulta.ParamByName('NOME').AsString := AProdutor.Nome;
      Consulta.ParamByName('CPF_CNPJ').AsString := AProdutor.CPFCnpj;
      Consulta.ParamByName('TIPO_PESSOA').AsString := AProdutor.TipoPessoa.AsString;
      Consulta.Open;
      Result := Consulta.FieldByName('ID').AsInteger;
      AProdutor.ID := Result;

      SalvarLimites(AProdutor);
      FConnection.Commit;
    finally
      Consulta.Free;
    end;
  except
    FConnection.Rollback;
    raise;
  end;
end;

procedure TProdutorRepository.Atualizar(AProdutor: TProdutor);
var
  Consulta: TFDQuery;
begin
  FConnection.StartTransaction;
  try
    Consulta := CriarQuery;
    try
      Consulta.SQL.Text :=
        'UPDATE PRODUTOR SET NOME = :NOME, CPF_CNPJ = :CPF_CNPJ, TIPO_PESSOA = :TIPO_PESSOA ' +
        'WHERE ID = :ID';
      Consulta.ParamByName('ID').AsInteger := AProdutor.ID;
      Consulta.ParamByName('NOME').AsString := AProdutor.Nome;
      Consulta.ParamByName('CPF_CNPJ').AsString := AProdutor.CPFCnpj;
      Consulta.ParamByName('TIPO_PESSOA').AsString := AProdutor.TipoPessoa.AsString;
      Consulta.ExecSQL;

      SalvarLimites(AProdutor);
      FConnection.Commit;
    finally
      Consulta.Free;
    end;
  except
    FConnection.Rollback;
    raise;
  end;
end;

procedure TProdutorRepository.Excluir(const AID: Integer);
var
  Consulta: TFDQuery;
begin
  Consulta := CriarQuery;
  try
    Consulta.SQL.Text := 'DELETE FROM PRODUTOR WHERE ID = :ID';
    Consulta.ParamByName('ID').AsInteger := AID;
    Consulta.ExecSQL;
  finally
    Consulta.Free;
  end;
end;

function TProdutorRepository.ObterPorId(const AID: Integer; const ACarregarLimites: Boolean): TProdutor;
var
  Consulta: TFDQuery;
begin
  Result := nil;
  Consulta := CriarQuery;
  try
    Consulta.SQL.Text := 'SELECT ID, NOME, CPF_CNPJ, TIPO_PESSOA FROM PRODUTOR WHERE ID = :ID';
    Consulta.ParamByName('ID').AsInteger := AID;
    Consulta.Open;

    if not Consulta.IsEmpty then
    begin
      Result := TProdutor.Create;
      Result.ID := Consulta.FieldByName('ID').AsInteger;
      Result.Nome := Consulta.FieldByName('NOME').AsString;
      Result.CPFCnpj := Consulta.FieldByName('CPF_CNPJ').AsString;
      Result.TipoPessoa := StringToTipoPessoa(Consulta.FieldByName('TIPO_PESSOA').AsString);

      if ACarregarLimites then
        CarregarLimites(Result);
    end;
  finally
    Consulta.Free;
  end;
end;

function TProdutorRepository.ObterPorDocumento(const ADocumento: string): TProdutor;
var
  Consulta: TFDQuery;
  DocPuro, DocFormatado: string;
begin
  Result := nil;
  DocPuro := TDocumentoUtils.SomenteDigitos(ADocumento);
  DocFormatado := TDocumentoUtils.FormatarCPFouCNPJ(ADocumento);

  Consulta := CriarQuery;
  try
    Consulta.SQL.Text := 'SELECT ID, NOME, CPF_CNPJ, TIPO_PESSOA FROM PRODUTOR WHERE CPF_CNPJ = :DOC1 OR CPF_CNPJ = :DOC2';
    Consulta.ParamByName('DOC1').AsString := DocPuro;
    Consulta.ParamByName('DOC2').AsString := DocFormatado;
    Consulta.Open;

    if not Consulta.IsEmpty then
    begin
      Result := TProdutor.Create;
      Result.ID := Consulta.FieldByName('ID').AsInteger;
      Result.Nome := Consulta.FieldByName('NOME').AsString;
      Result.CPFCnpj := Consulta.FieldByName('CPF_CNPJ').AsString;
      Result.TipoPessoa := StringToTipoPessoa(Consulta.FieldByName('TIPO_PESSOA').AsString);
      CarregarLimites(Result);
    end;
  finally
    Consulta.Free;
  end;
end;

function TProdutorRepository.ListarTodos: TObjectList<TProdutor>;
var
  Consulta: TFDQuery;
  Item: TProdutor;
begin
  Result := TObjectList<TProdutor>.Create(True);
  Consulta := CriarQuery;
  try
    Consulta.SQL.Text := 'SELECT ID, NOME, CPF_CNPJ, TIPO_PESSOA FROM PRODUTOR ORDER BY ID';
    Consulta.Open;

    while not Consulta.Eof do
    begin
      Item := TProdutor.Create;
      Item.ID := Consulta.FieldByName('ID').AsInteger;
      Item.Nome := Consulta.FieldByName('NOME').AsString;
      Item.CPFCnpj := Consulta.FieldByName('CPF_CNPJ').AsString;
      Item.TipoPessoa := StringToTipoPessoa(Consulta.FieldByName('TIPO_PESSOA').AsString);
      Result.Add(Item);
      Consulta.Next;
    end;
  finally
    Consulta.Free;
  end;
end;

procedure TProdutorRepository.CarregarLimites(AProdutor: TProdutor);
var
  Consulta: TFDQuery;
  Limite: TProdutorLimite;
begin
  if not Assigned(AProdutor) or (AProdutor.ID <= 0) then
    Exit;

  AProdutor.Limites.Clear;
  Consulta := CriarQuery;
  try
    Consulta.SQL.Text :=
      'SELECT L.ID, L.ID_PRODUTOR, L.ID_DISTRIBUIDOR, L.LIMITE_CREDITO, ' +
      '       D.NOME AS NOME_DISTRIBUIDOR, D.CNPJ AS CNPJ_DISTRIBUIDOR ' +
      'FROM PRODUTOR_DISTRIBUIDOR_LIMITE L ' +
      'INNER JOIN DISTRIBUIDOR D ON (D.ID = L.ID_DISTRIBUIDOR) ' +
      'WHERE L.ID_PRODUTOR = :ID_PRODUTOR ' +
      'ORDER BY L.ID';
    Consulta.ParamByName('ID_PRODUTOR').AsInteger := AProdutor.ID;
    Consulta.Open;

    while not Consulta.Eof do
    begin
      Limite := TProdutorLimite.Create;
      Limite.ID := Consulta.FieldByName('ID').AsInteger;
      Limite.IDProdutor := Consulta.FieldByName('ID_PRODUTOR').AsInteger;
      Limite.IDDistribuidor := Consulta.FieldByName('ID_DISTRIBUIDOR').AsInteger;
      Limite.NomeDistribuidor := Consulta.FieldByName('NOME_DISTRIBUIDOR').AsString;
      Limite.CNPJDistribuidor := Consulta.FieldByName('CNPJ_DISTRIBUIDOR').AsString;
      Limite.LimiteCredito := Consulta.FieldByName('LIMITE_CREDITO').AsCurrency;
      AProdutor.Limites.Add(Limite);
      Consulta.Next;
    end;
  finally
    Consulta.Free;
  end;
end;

procedure TProdutorRepository.SalvarLimites(AProdutor: TProdutor);
var
  Consulta: TFDQuery;
  Limite: TProdutorLimite;
begin
  if not Assigned(AProdutor) or (AProdutor.ID <= 0) then
    Exit;

  Consulta := CriarQuery;
  try
    for Limite in AProdutor.Limites do
    begin
      Limite.IDProdutor := AProdutor.ID;

      Consulta.SQL.Text :=
        'UPDATE OR INSERT INTO PRODUTOR_DISTRIBUIDOR_LIMITE ' +
        '  (ID_PRODUTOR, ID_DISTRIBUIDOR, LIMITE_CREDITO) ' +
        'VALUES (:ID_PRODUTOR, :ID_DISTRIBUIDOR, :LIMITE_CREDITO) ' +
        'MATCHING (ID_PRODUTOR, ID_DISTRIBUIDOR) RETURNING ID';
      Consulta.ParamByName('ID_PRODUTOR').AsInteger := Limite.IDProdutor;
      Consulta.ParamByName('ID_DISTRIBUIDOR').AsInteger := Limite.IDDistribuidor;
      Consulta.ParamByName('LIMITE_CREDITO').AsCurrency := Limite.LimiteCredito;
      Consulta.Open;
      if not Consulta.IsEmpty then
        Limite.ID := Consulta.FieldByName('ID').AsInteger;
      Consulta.Close;
    end;
  finally
    Consulta.Free;
  end;
end;

function TProdutorRepository.ObterLimite(const AIDProdutor, AIDDistribuidor: Integer): Currency;
var
  Consulta: TFDQuery;
begin
  Result := 0.0;
  Consulta := CriarQuery;
  try
    Consulta.SQL.Text :=
      'SELECT LIMITE_CREDITO FROM PRODUTOR_DISTRIBUIDOR_LIMITE ' +
      'WHERE ID_PRODUTOR = :ID_PROD AND ID_DISTRIBUIDOR = :ID_DIST';
    Consulta.ParamByName('ID_PROD').AsInteger := AIDProdutor;
    Consulta.ParamByName('ID_DIST').AsInteger := AIDDistribuidor;
    Consulta.Open;

    if not Consulta.IsEmpty then
      Result := Consulta.FieldByName('LIMITE_CREDITO').AsCurrency;
  finally
    Consulta.Free;
  end;
end;

procedure TProdutorRepository.DefinirLimite(const AIDProdutor, AIDDistribuidor: Integer; const ALimite: Currency);
var
  Consulta: TFDQuery;
begin
  Consulta := CriarQuery;
  try
    Consulta.SQL.Text :=
      'UPDATE OR INSERT INTO PRODUTOR_DISTRIBUIDOR_LIMITE ' +
      '  (ID_PRODUTOR, ID_DISTRIBUIDOR, LIMITE_CREDITO) ' +
      'VALUES (:ID_PROD, :ID_DIST, :LIMITE) ' +
      'MATCHING (ID_PRODUTOR, ID_DISTRIBUIDOR)';
    Consulta.ParamByName('ID_PROD').AsInteger := AIDProdutor;
    Consulta.ParamByName('ID_DIST').AsInteger := AIDDistribuidor;
    Consulta.ParamByName('LIMITE').AsCurrency := ALimite;
    Consulta.ExecSQL;
  finally
    Consulta.Free;
  end;
end;

procedure TProdutorRepository.ExcluirLimite(const AIDLimite: Integer);
var
  Consulta: TFDQuery;
begin
  Consulta := CriarQuery;
  try
    Consulta.SQL.Text := 'DELETE FROM PRODUTOR_DISTRIBUIDOR_LIMITE WHERE ID = :ID';
    Consulta.ParamByName('ID').AsInteger := AIDLimite;
    Consulta.ExecSQL;
  finally
    Consulta.Free;
  end;
end;

end.
