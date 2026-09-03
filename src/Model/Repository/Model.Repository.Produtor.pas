unit Model.Repository.Produtor;

interface

uses
  System.SysUtils,
  System.Generics.Collections,
  FireDAC.Comp.Client,
  FireDAC.Stan.Param,
  Data.DB,
  DAO.Conexao,
  Model.Entidade.Produtor,
  Model.Entidade.ProdutorLimite,
  Model.Repository.Interfaces;

type
  TProdutorRepository = class(TInterfacedObject, IProdutorRepository)
  public
    function Inserir(AProdutor: TProdutor): Integer;
    procedure Atualizar(AProdutor: TProdutor);
    procedure Excluir(const AID: Integer);
    function ObterPorId(const AID: Integer): TProdutor;
    function Listar(const AFiltroNome: string = ''): TObjectList<TProdutor>;
    procedure GravarLimites(const AIDProdutor: Integer; ALimites: TObjectList<TProdutorLimite>);
    function ObterLimites(const AIDProdutor: Integer): TObjectList<TProdutorLimite>;
    function ObterLimite(const AIDProdutor, AIDDistribuidor: Integer): Double;
  end;

implementation

{ TProdutorRepository }

function TProdutorRepository.Inserir(AProdutor: TProdutor): Integer;
var
  vQry: TFDQuery;
begin
  TDAOConexao.ObterInstancia.IniciarTransacao;
  try
    vQry := TDAOConexao.ObterInstancia.CriarQuery;
    try
      vQry.SQL.Text := 'SELECT GEN_ID(GEN_PRODUTOR_ID, 1) AS NOVO_ID FROM RDB$DATABASE';
      vQry.Open;
      Result := vQry.FieldByName('NOVO_ID').AsInteger;
      AProdutor.ID := Result;
      vQry.Close;

      vQry.SQL.Text :=
        'INSERT INTO PRODUTOR (ID, NOME, CPF_CNPJ, DATA_CADASTRO) ' +
        'VALUES (:ID, :NOME, :CPF_CNPJ, :DATA_CADASTRO)';
      vQry.ParamByName('ID').AsInteger := AProdutor.ID;
      vQry.ParamByName('NOME').AsString := AProdutor.Nome;
      vQry.ParamByName('CPF_CNPJ').AsString := AProdutor.CPFCNPJ;
      vQry.ParamByName('DATA_CADASTRO').AsDateTime := AProdutor.DataCadastro;
      vQry.ExecSQL;
    finally
      vQry.Free;
    end;

    GravarLimites(AProdutor.ID, AProdutor.Limites);
    TDAOConexao.ObterInstancia.ConfirmarTransacao;
  except
    TDAOConexao.ObterInstancia.CancelarTransacao;
    raise;
  end;
end;

procedure TProdutorRepository.Atualizar(AProdutor: TProdutor);
var
  vQry: TFDQuery;
begin
  TDAOConexao.ObterInstancia.IniciarTransacao;
  try
    vQry := TDAOConexao.ObterInstancia.CriarQuery;
    try
      vQry.SQL.Text :=
        'UPDATE PRODUTOR SET ' +
        '  NOME = :NOME, ' +
        '  CPF_CNPJ = :CPF_CNPJ ' +
        'WHERE ID = :ID';
      vQry.ParamByName('ID').AsInteger := AProdutor.ID;
      vQry.ParamByName('NOME').AsString := AProdutor.Nome;
      vQry.ParamByName('CPF_CNPJ').AsString := AProdutor.CPFCNPJ;
      vQry.ExecSQL;
    finally
      vQry.Free;
    end;

    GravarLimites(AProdutor.ID, AProdutor.Limites);
    TDAOConexao.ObterInstancia.ConfirmarTransacao;
  except
    TDAOConexao.ObterInstancia.CancelarTransacao;
    raise;
  end;
end;

procedure TProdutorRepository.Excluir(const AID: Integer);
var
  vQry: TFDQuery;
begin
  TDAOConexao.ObterInstancia.IniciarTransacao;
  try
    vQry := TDAOConexao.ObterInstancia.CriarQuery;
    try
      vQry.SQL.Text := 'DELETE FROM PRODUTOR_LIMITE WHERE ID_PRODUTOR = :ID';
      vQry.ParamByName('ID').AsInteger := AID;
      vQry.ExecSQL;

      vQry.SQL.Text := 'DELETE FROM PRODUTOR WHERE ID = :ID';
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

function TProdutorRepository.ObterPorId(const AID: Integer): TProdutor;
var
  vQry: TFDQuery;
  vLimites: TObjectList<TProdutorLimite>;
  i: Integer;
begin
  Result := nil;
  vQry := TDAOConexao.ObterInstancia.CriarQuery;
  try
    vQry.SQL.Text := 'SELECT ID, NOME, CPF_CNPJ, DATA_CADASTRO FROM PRODUTOR WHERE ID = :ID';
    vQry.ParamByName('ID').AsInteger := AID;
    vQry.Open;
    if not vQry.IsEmpty then
    begin
      Result := TProdutor.Create;
      Result.ID := vQry.FieldByName('ID').AsInteger;
      Result.Nome := vQry.FieldByName('NOME').AsString;
      Result.CPFCNPJ := vQry.FieldByName('CPF_CNPJ').AsString;
      Result.DataCadastro := vQry.FieldByName('DATA_CADASTRO').AsDateTime;

      vLimites := ObterLimites(AID);
      try
        for i := 0 to vLimites.Count - 1 do
        begin
          Result.Limites.Add(vLimites[i]);
        end;
        vLimites.OwnsObjects := False;
      finally
        vLimites.Free;
      end;
    end;
  finally
    vQry.Free;
  end;
end;

function TProdutorRepository.Listar(const AFiltroNome: string): TObjectList<TProdutor>;
var
  vQry: TFDQuery;
  vItem: TProdutor;
begin
  Result := TObjectList<TProdutor>.Create(True);
  vQry := TDAOConexao.ObterInstancia.CriarQuery;
  try
    vQry.SQL.Text := 'SELECT ID, NOME, CPF_CNPJ, DATA_CADASTRO FROM PRODUTOR ';
    if Trim(AFiltroNome) <> '' then
    begin
      vQry.SQL.Add('WHERE UPPER(NOME) LIKE :NOME ');
      vQry.ParamByName('NOME').AsString := '%' + UpperCase(AFiltroNome) + '%';
    end;
    vQry.SQL.Add('ORDER BY NOME');
    vQry.Open;

    while not vQry.Eof do
    begin
      vItem := TProdutor.Create;
      vItem.ID := vQry.FieldByName('ID').AsInteger;
      vItem.Nome := vQry.FieldByName('NOME').AsString;
      vItem.CPFCNPJ := vQry.FieldByName('CPF_CNPJ').AsString;
      vItem.DataCadastro := vQry.FieldByName('DATA_CADASTRO').AsDateTime;
      Result.Add(vItem);
      vQry.Next;
    end;
  finally
    vQry.Free;
  end;
end;

procedure TProdutorRepository.GravarLimites(const AIDProdutor: Integer; ALimites: TObjectList<TProdutorLimite>);
var
  vQry: TFDQuery;
  i: Integer;
begin
  vQry := TDAOConexao.ObterInstancia.CriarQuery;
  try
    vQry.SQL.Text := 'DELETE FROM PRODUTOR_LIMITE WHERE ID_PRODUTOR = :ID_PRODUTOR';
    vQry.ParamByName('ID_PRODUTOR').AsInteger := AIDProdutor;
    vQry.ExecSQL;

    if Assigned(ALimites) then
    begin
      for i := 0 to ALimites.Count - 1 do
      begin
        if (ALimites[i].IDDistribuidor > 0) and (ALimites[i].LimiteCredito > 0) then
        begin
          vQry.SQL.Text :=
            'INSERT INTO PRODUTOR_LIMITE (ID_PRODUTOR, ID_DISTRIBUIDOR, LIMITE_CREDITO) ' +
            'VALUES (:ID_PRODUTOR, :ID_DISTRIBUIDOR, :LIMITE_CREDITO)';
          vQry.ParamByName('ID_PRODUTOR').AsInteger := AIDProdutor;
          vQry.ParamByName('ID_DISTRIBUIDOR').AsInteger := ALimites[i].IDDistribuidor;
          vQry.ParamByName('LIMITE_CREDITO').AsFloat := ALimites[i].LimiteCredito;
          vQry.ExecSQL;
        end;
      end;
    end;
  finally
    vQry.Free;
  end;
end;

function TProdutorRepository.ObterLimites(const AIDProdutor: Integer): TObjectList<TProdutorLimite>;
var
  vQry: TFDQuery;
  vItem: TProdutorLimite;
begin
  Result := TObjectList<TProdutorLimite>.Create(True);
  vQry := TDAOConexao.ObterInstancia.CriarQuery;
  try
    vQry.SQL.Text :=
      'SELECT PL.ID, PL.ID_PRODUTOR, PL.ID_DISTRIBUIDOR, PL.LIMITE_CREDITO, D.NOME AS DISTRIBUIDOR_NOME ' +
      'FROM PRODUTOR_LIMITE PL ' +
      'INNER JOIN DISTRIBUIDOR D ON D.ID = PL.ID_DISTRIBUIDOR ' +
      'WHERE PL.ID_PRODUTOR = :ID_PRODUTOR ' +
      'ORDER BY D.NOME';
    vQry.ParamByName('ID_PRODUTOR').AsInteger := AIDProdutor;
    vQry.Open;

    while not vQry.Eof do
    begin
      vItem := TProdutorLimite.Create;
      vItem.ID := vQry.FieldByName('ID').AsInteger;
      vItem.IDProdutor := vQry.FieldByName('ID_PRODUTOR').AsInteger;
      vItem.IDDistribuidor := vQry.FieldByName('ID_DISTRIBUIDOR').AsInteger;
      vItem.NomeDistribuidor := vQry.FieldByName('DISTRIBUIDOR_NOME').AsString;
      vItem.LimiteCredito := vQry.FieldByName('LIMITE_CREDITO').AsFloat;
      Result.Add(vItem);
      vQry.Next;
    end;
  finally
    vQry.Free;
  end;
end;

function TProdutorRepository.ObterLimite(const AIDProdutor, AIDDistribuidor: Integer): Double;
var
  vQry: TFDQuery;
begin
  Result := 0.0;
  vQry := TDAOConexao.ObterInstancia.CriarQuery;
  try
    vQry.SQL.Text :=
      'SELECT LIMITE_CREDITO FROM PRODUTOR_LIMITE ' +
      'WHERE ID_PRODUTOR = :ID_PRODUTOR AND ID_DISTRIBUIDOR = :ID_DISTRIBUIDOR';
    vQry.ParamByName('ID_PRODUTOR').AsInteger := AIDProdutor;
    vQry.ParamByName('ID_DISTRIBUIDOR').AsInteger := AIDDistribuidor;
    vQry.Open;
    if not vQry.IsEmpty then
      Result := vQry.FieldByName('LIMITE_CREDITO').AsFloat;
  finally
    vQry.Free;
  end;
end;

end.
