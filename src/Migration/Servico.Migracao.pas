unit Servico.Migracao;

interface

uses
  System.SysUtils,
  System.Generics.Collections,
  FireDAC.Comp.Client,
  FireDAC.Stan.Option,
  FireDAC.Stan.Param;

type
  EMigracao = class(Exception);

  TServicoMigracao = class
  private
    FPasta: string;
    FInstancia: TFDConnection;
    FTotal: Integer;
    FExecutadas: Integer;
    FOnProgresso: TProc<Integer, Integer, string>;
    function ObterArquivos: TArray<string>;
    function ObterExecutadas: TList<string>;
    procedure CriarTabelaMigracao;
    function TabelaExiste(const ANome: string): Boolean;
    function ColunaTemTamanho(const ATabela, AColuna: string; ATamanhoMin: Integer): Boolean;
    procedure ExecutarSQL(const ASQL: string);
    procedure ExecutarArquivo(const ACaminho: string);
  public
    constructor Create(const AFirebirdPath: string);
    procedure ExecutarTodas;
    property OnProgresso: TProc<Integer, Integer, string> read FOnProgresso write FOnProgresso;
  end;

implementation

uses
  System.IOUtils,
  System.Classes;

{ TServicoMigracao }

constructor TServicoMigracao.Create(const AFirebirdPath: string);
var
  LCandidatos: TArray<string>;
  LCaminho: string;
  LTemp: string;
  LUsuario: string;
  LSenha: string;
begin
  LCandidatos := TArray<string>.Create(
    TPath.Combine(TPath.GetDirectoryName(ParamStr(0)), 'migracoes'),
    TPath.Combine(TPath.GetDirectoryName(ParamStr(0)), '..\migracoes'),
    TPath.Combine(TPath.GetDirectoryName(ParamStr(0)), '..\..\migracoes')
  );
  FPasta := '';
  for LCaminho in LCandidatos do
  begin
    LTemp := TPath.GetFullPath(LCaminho);
    if TDirectory.Exists(LTemp) then
    begin
      FPasta := LTemp;
      Break;
    end;
  end;

  if FPasta = '' then
    raise EMigracao.Create('Pasta de migracoes nao encontrada');

  LUsuario := GetEnvironmentVariable('DB_USER');
  if LUsuario = '' then
    LUsuario := 'SYSDBA';

  LSenha := GetEnvironmentVariable('DB_PASSWORD');
  if LSenha = '' then
    LSenha := 'masterkey';

  FInstancia := TFDConnection.Create(nil);
  FInstancia.Params.Clear;
  FInstancia.Params.Add('DriverID=FB');
  FInstancia.Params.Add('Database=' + AFirebirdPath);
  FInstancia.Params.Add('User_Name=' + LUsuario);
  FInstancia.Params.Add('Password=' + LSenha);
  FInstancia.Params.Add('CharacterSet=UTF8');
  FInstancia.Params.Add('Server=localhost');
  FInstancia.Params.Add('Port=3050');
  FInstancia.Params.Values['VendorLib'] := 'fbclient.dll';
  FInstancia.LoginPrompt := False;
  FInstancia.FetchOptions.Mode := fmOnDemand;
end;

function TServicoMigracao.TabelaExiste(const ANome: string): Boolean;
var
  LQ: TFDQuery;
begin
  LQ := TFDQuery.Create(nil);
  try
    LQ.Connection := FInstancia;
    LQ.SQL.Text := 'SELECT COUNT(*) FROM RDB$RELATIONS WHERE RDB$RELATION_NAME = :N';
    LQ.ParamByName('N').AsString := ANome;
    LQ.Open;
    Result := LQ.Fields[0].AsInteger > 0;
  finally
    LQ.Free;
  end;
end;

function TServicoMigracao.ColunaTemTamanho(const ATabela, AColuna: string; ATamanhoMin: Integer): Boolean;
var
  LQ: TFDQuery;
begin
  LQ := TFDQuery.Create(nil);
  try
    LQ.Connection := FInstancia;
    LQ.SQL.Text :=
      'SELECT F.RDB$FIELD_LENGTH FROM RDB$RELATION_FIELDS RF ' +
      'JOIN RDB$FIELDS F ON F.RDB$FIELD_NAME = RF.RDB$FIELD_SOURCE ' +
      'WHERE RF.RDB$RELATION_NAME = :T AND RF.RDB$FIELD_NAME = :C';
    LQ.ParamByName('T').AsString := ATabela;
    LQ.ParamByName('C').AsString := AColuna;
    LQ.Open;
    if LQ.Eof then
      Exit(False);
    Result := LQ.Fields[0].AsInteger >= ATamanhoMin;
  finally
    LQ.Free;
  end;
end;

procedure TServicoMigracao.CriarTabelaMigracao;
var
  LQ: TFDQuery;
begin
  LQ := TFDQuery.Create(nil);
  try
    LQ.Connection := FInstancia;
    LQ.SQL.Text := 'SELECT COUNT(*) FROM RDB$RELATIONS WHERE RDB$RELATION_NAME = ''MIGRACAO''';
    LQ.Open;
    if LQ.Fields[0].AsInteger > 0 then
      Exit;

    FInstancia.ExecSQL(
      'CREATE TABLE MIGRACAO (' +
      '  ID            INTEGER       NOT NULL,' +
      '  NOME          VARCHAR(100)  NOT NULL,' +
      '  DATA_EXEC     TIMESTAMP     DEFAULT CURRENT_TIMESTAMP,' +
      '  CONSTRAINT PK_MIGRACAO PRIMARY KEY (ID),' +
      '  CONSTRAINT UQ_MIGRACAO_NOME UNIQUE (NOME))'
    );
    FInstancia.ExecSQL('CREATE GENERATOR GEN_MIGRACAO_ID');
    FInstancia.ExecSQL('SET GENERATOR GEN_MIGRACAO_ID TO 0');
    FInstancia.ExecSQL(
      'CREATE TRIGGER TRG_MIGRACAO_BI FOR MIGRACAO ' +
      'ACTIVE BEFORE INSERT POSITION 0 AS BEGIN ' +
      'IF (NEW.ID IS NULL OR NEW.ID = 0) THEN ' +
      '  NEW.ID = GEN_ID(GEN_MIGRACAO_ID, 1); END'
    );
  finally
    LQ.Free;
  end;
end;

function TServicoMigracao.ObterExecutadas: TList<string>;
var
  LQ: TFDQuery;
begin
  Result := TList<string>.Create;
  LQ := TFDQuery.Create(nil);
  try
    LQ.Connection := FInstancia;
    LQ.SQL.Text := 'SELECT NOME FROM MIGRACAO ORDER BY ID';
    LQ.Open;
    while not LQ.Eof do
    begin
      Result.Add(Trim(LQ.Fields[0].AsString));
      LQ.Next;
    end;
  finally
    LQ.Free;
  end;
end;

function TServicoMigracao.ObterArquivos: TArray<string>;
begin
  Result := TDirectory.GetFiles(FPasta, '*.sql');
  TArray.Sort<string>(Result);
end;

procedure TServicoMigracao.ExecutarSQL(const ASQL: string);
var
  LSQL: string;
begin
  LSQL := Trim(ASQL);
  if LSQL = '' then
    Exit;
  FInstancia.ExecSQL(LSQL);
end;

procedure TServicoMigracao.ExecutarArquivo(const ACaminho: string);
var
  LConteudo: string;
  LReader: TStringReader;
  LBuilder: TStringBuilder;
  LLinha: string;
begin
  LConteudo := TFile.ReadAllText(ACaminho, TEncoding.UTF8);
  LReader := TStringReader.Create(LConteudo);
  LBuilder := TStringBuilder.Create;
  try
    while LReader.Peek > -1 do
    begin
      LLinha := LReader.ReadLine;
      if Trim(LLinha) = 'GO' then
      begin
        if LBuilder.Length > 0 then
        begin
          ExecutarSQL(Trim(LBuilder.ToString));
          LBuilder.Clear;
        end;
      end
      else
        LBuilder.AppendLine(LLinha);
    end;
    if LBuilder.Length > 0 then
      ExecutarSQL(Trim(LBuilder.ToString));
  finally
    LBuilder.Free;
    LReader.Free;
  end;
end;

procedure TServicoMigracao.ExecutarTodas;
var
  LArquivos: TArray<string>;
  LExecutadas: TList<string>;
  LArquivo: string;
  LNome: string;
  LPrimeiraVez: Boolean;
  LQ: TFDQuery;
begin
  if not FInstancia.Connected then
  begin
    if not TFile.Exists(FInstancia.Params.Database) then
    begin
      FOnProgresso(0, 1, 'Criando banco de dados...');
      FInstancia.Params.Add('CreateDatabase=True');
    end;
    FInstancia.Open;
  end;

  LPrimeiraVez := not TabelaExiste('PRODUTOR');

  LArquivos := ObterArquivos;

  if LPrimeiraVez then
  begin
    FOnProgresso(0, 1, 'Preparando banco de dados pela primeira vez...');
    CriarTabelaMigracao;

    FTotal := Length(LArquivos);
    FExecutadas := 0;

    for LArquivo in LArquivos do
    begin
      LNome := TPath.GetFileName(LArquivo);
      FOnProgresso(FExecutadas, FTotal, 'Executando: ' + LNome);
      try
        ExecutarArquivo(LArquivo);
      except
        on E: Exception do
          if Pos('already exists', E.Message) = 0 then
            raise EMigracao.Create('Falha na migracao ' + LNome + ': ' + E.Message);
      end;
      LQ := TFDQuery.Create(nil);
      try
        LQ.Connection := FInstancia;
        LQ.SQL.Text := 'INSERT INTO MIGRACAO (NOME) VALUES (:N)';
        LQ.ParamByName('N').AsString := LNome;
        LQ.ExecSQL;
      finally
        LQ.Free;
      end;
      Inc(FExecutadas);
    end;
  end
  else
  begin
    CriarTabelaMigracao;

    LExecutadas := ObterExecutadas;
    try
      FTotal := Length(LArquivos);
      FExecutadas := LExecutadas.Count;

      for LArquivo in LArquivos do
      begin
        LNome := TPath.GetFileName(LArquivo);

        if LExecutadas.Contains(LNome) then
          Continue;

        FOnProgresso(FExecutadas, FTotal, 'Executando: ' + LNome);

        try
          ExecutarArquivo(LArquivo);
        except
          on E: Exception do
            if Pos('already exists', E.Message) = 0 then
              raise EMigracao.Create('Falha na migracao ' + LNome + ': ' + E.Message);
        end;

        LQ := TFDQuery.Create(nil);
        try
          LQ.Connection := FInstancia;
          LQ.SQL.Text := 'INSERT INTO MIGRACAO (NOME) VALUES (:N)';
          LQ.ParamByName('N').AsString := LNome;
          LQ.ExecSQL;
        finally
          LQ.Free;
        end;
        Inc(FExecutadas);
      end;
    finally
      LExecutadas.Free;
    end;
  end;

  if not ColunaTemTamanho('DISTRIBUIDOR', 'CNPJ', 64) then
  begin
    FOnProgresso(FExecutadas, FTotal, 'Ajustando coluna DISTRIBUIDOR.CNPJ...');
    FInstancia.ExecSQL('ALTER TABLE DISTRIBUIDOR DROP CONSTRAINT UQ_DISTRIBUIDOR_CNPJ');
    FInstancia.ExecSQL('ALTER TABLE DISTRIBUIDOR ALTER COLUMN CNPJ TYPE VARCHAR(64)');
    FInstancia.ExecSQL('ALTER TABLE DISTRIBUIDOR ADD CONSTRAINT UQ_DISTRIBUIDOR_CNPJ UNIQUE (CNPJ)');
  end;

  if not ColunaTemTamanho('PRODUTOR', 'CPF_CNPJ', 64) then
  begin
    FOnProgresso(FExecutadas, FTotal, 'Ajustando coluna PRODUTOR.CPF_CNPJ...');
    FInstancia.ExecSQL('ALTER TABLE PRODUTOR DROP CONSTRAINT UQ_PRODUTOR_CPF_CNPJ');
    FInstancia.ExecSQL('ALTER TABLE PRODUTOR ALTER COLUMN CPF_CNPJ TYPE VARCHAR(64)');
    FInstancia.ExecSQL('ALTER TABLE PRODUTOR ADD CONSTRAINT UQ_PRODUTOR_CPF_CNPJ UNIQUE (CPF_CNPJ)');
  end;

  FOnProgresso(FTotal, FTotal, 'Concluido');
end;

end.
