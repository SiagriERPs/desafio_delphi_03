unit database.migrator;

interface

uses
  System.SysUtils, System.Classes, Data.DB, FireDAC.Comp.Client,
  FireDAC.DApt, FireDAC.Stan.Param,
  connection.interfaces;

type
  TDatabaseMigrator = class
  private
    class function TabelaExiste(const AConnection: IConnection; const ATabela: string): Boolean;
    class procedure ExecutarDDL(const AConnection: IConnection);
    class procedure InserirCargaInicial(const AConnection: IConnection);
  public
    class procedure InicializarBase(const AConnection: IConnection);
  end;

implementation

{ TDatabaseMigrator }

class function TDatabaseMigrator.TabelaExiste(const AConnection: IConnection; const ATabela: string): Boolean;
var
  Consulta: TFDQuery;
begin
  Consulta := AConnection.CreateQuery;
  try
    Consulta.SQL.Text :=
      'SELECT 1 FROM RDB$RELATIONS ' +
      'WHERE UPPER(TRIM(RDB$RELATION_NAME)) = :TABELA ' +
      '  AND RDB$SYSTEM_FLAG = 0';
    Consulta.ParamByName('TABELA').AsString := UpperCase(Trim(ATabela));
    Consulta.Open;
    Result := not Consulta.IsEmpty;
  finally
    Consulta.Free;
  end;
end;

class procedure TDatabaseMigrator.InicializarBase(const AConnection: IConnection);
var
  Tabelas: TArray<string>;
  Tabela: string;
  PrecisaMigrar: Boolean;
begin
  AConnection.Connect;

  PrecisaMigrar := False;
  Tabelas := ['PRODUTOR', 'DISTRIBUIDOR', 'PRODUTOR_DISTRIBUIDOR_LIMITE', 'PRODUTO', 'NEGOCIACAO', 'NEGOCIACAO_ITEM'];
  for Tabela in Tabelas do
  begin
    if not TabelaExiste(AConnection, Tabela) then
    begin
      PrecisaMigrar := True;
      Break;
    end;
  end;

  if PrecisaMigrar then
  begin
    ExecutarDDL(AConnection);
    InserirCargaInicial(AConnection);
  end;
end;

class procedure TDatabaseMigrator.ExecutarDDL(const AConnection: IConnection);
var
  ConexaoFireDAC: TFDConnection;
begin
  ConexaoFireDAC := AConnection.GetFDConnection;

  // 1. Tabelas
  ConexaoFireDAC.ExecSQL(
    'CREATE TABLE PRODUTOR (' +
    '    ID INTEGER NOT NULL,' +
    '    NOME VARCHAR(100) NOT NULL,' +
    '    CPF_CNPJ VARCHAR(18) NOT NULL,' +
    '    TIPO_PESSOA CHAR(1) DEFAULT ''F'' NOT NULL,' +
    '    CONSTRAINT PK_PRODUTOR PRIMARY KEY (ID),' +
    '    CONSTRAINT UNQ_PRODUTOR_CPF_CNPJ UNIQUE (CPF_CNPJ)' +
    ')');

  ConexaoFireDAC.ExecSQL(
    'CREATE TABLE DISTRIBUIDOR (' +
    '    ID INTEGER NOT NULL,' +
    '    NOME VARCHAR(100) NOT NULL,' +
    '    CNPJ VARCHAR(18) NOT NULL,' +
    '    CONSTRAINT PK_DISTRIBUIDOR PRIMARY KEY (ID),' +
    '    CONSTRAINT UNQ_DISTRIBUIDOR_CNPJ UNIQUE (CNPJ)' +
    ')');

  ConexaoFireDAC.ExecSQL(
    'CREATE TABLE PRODUTOR_DISTRIBUIDOR_LIMITE (' +
    '    ID INTEGER NOT NULL,' +
    '    ID_PRODUTOR INTEGER NOT NULL,' +
    '    ID_DISTRIBUIDOR INTEGER NOT NULL,' +
    '    LIMITE_CREDITO NUMERIC(15,2) DEFAULT 0 NOT NULL,' +
    '    CONSTRAINT PK_PROD_DIST_LIMITE PRIMARY KEY (ID),' +
    '    CONSTRAINT FK_PDL_PRODUTOR FOREIGN KEY (ID_PRODUTOR) REFERENCES PRODUTOR (ID) ON DELETE CASCADE,' +
    '    CONSTRAINT FK_PDL_DISTRIBUIDOR FOREIGN KEY (ID_DISTRIBUIDOR) REFERENCES DISTRIBUIDOR (ID) ON DELETE CASCADE,' +
    '    CONSTRAINT UNQ_PROD_DIST UNIQUE (ID_PRODUTOR, ID_DISTRIBUIDOR)' +
    ')');

  ConexaoFireDAC.ExecSQL(
    'CREATE TABLE PRODUTO (' +
    '    ID INTEGER NOT NULL,' +
    '    NOME VARCHAR(100) NOT NULL,' +
    '    PRECO_VENDA NUMERIC(15,2) DEFAULT 0 NOT NULL,' +
    '    CONSTRAINT PK_PRODUTO PRIMARY KEY (ID)' +
    ')');

  ConexaoFireDAC.ExecSQL(
    'CREATE TABLE NEGOCIACAO (' +
    '    ID INTEGER NOT NULL,' +
    '    ID_PRODUTOR INTEGER NOT NULL,' +
    '    ID_DISTRIBUIDOR INTEGER NOT NULL,' +
    '    STATUS VARCHAR(15) DEFAULT ''PENDENTE'' NOT NULL,' +
    '    VALOR_TOTAL NUMERIC(15,2) DEFAULT 0 NOT NULL,' +
    '    DATA_CADASTRO TIMESTAMP DEFAULT CURRENT_TIMESTAMP NOT NULL,' +
    '    DATA_APROVACAO TIMESTAMP,' +
    '    DATA_CONCLUSAO TIMESTAMP,' +
    '    DATA_CANCELAMENTO TIMESTAMP,' +
    '    CONSTRAINT PK_NEGOCIACAO PRIMARY KEY (ID),' +
    '    CONSTRAINT FK_NEG_PRODUTOR FOREIGN KEY (ID_PRODUTOR) REFERENCES PRODUTOR (ID),' +
    '    CONSTRAINT FK_NEG_DISTRIBUIDOR FOREIGN KEY (ID_DISTRIBUIDOR) REFERENCES DISTRIBUIDOR (ID)' +
    ')');

  ConexaoFireDAC.ExecSQL(
    'CREATE TABLE NEGOCIACAO_ITEM (' +
    '    ID INTEGER NOT NULL,' +
    '    ID_NEGOCIACAO INTEGER NOT NULL,' +
    '    ID_PRODUTO INTEGER NOT NULL,' +
    '    QUANTIDADE NUMERIC(15,3) DEFAULT 1 NOT NULL,' +
    '    PRECO_UNITARIO NUMERIC(15,2) DEFAULT 0 NOT NULL,' +
    '    VALOR_TOTAL NUMERIC(15,2) DEFAULT 0 NOT NULL,' +
    '    CONSTRAINT PK_NEGOCIACAO_ITEM PRIMARY KEY (ID),' +
    '    CONSTRAINT FK_NI_NEGOCIACAO FOREIGN KEY (ID_NEGOCIACAO) REFERENCES NEGOCIACAO (ID) ON DELETE CASCADE,' +
    '    CONSTRAINT FK_NI_PRODUTO FOREIGN KEY (ID_PRODUTO) REFERENCES PRODUTO (ID)' +
    ')');

  // 2. Geradores (Sequences)
  ConexaoFireDAC.ExecSQL('CREATE GENERATOR GEN_PRODUTOR_ID');
  ConexaoFireDAC.ExecSQL('CREATE GENERATOR GEN_DISTRIBUIDOR_ID');
  ConexaoFireDAC.ExecSQL('CREATE GENERATOR GEN_PROD_DIST_LIMITE_ID');
  ConexaoFireDAC.ExecSQL('CREATE GENERATOR GEN_PRODUTO_ID');
  ConexaoFireDAC.ExecSQL('CREATE GENERATOR GEN_NEGOCIACAO_ID');
  ConexaoFireDAC.ExecSQL('CREATE GENERATOR GEN_NEGOCIACAO_ITEM_ID');

  // 3. Triggers de Auto-Incremento e Timestamp
  ConexaoFireDAC.ExecSQL(
    'CREATE TRIGGER BI_PRODUTOR FOR PRODUTOR ACTIVE BEFORE INSERT POSITION 0 AS ' +
    'BEGIN ' +
    '  IF (NEW.ID IS NULL OR NEW.ID <= 0) THEN NEW.ID = GEN_ID(GEN_PRODUTOR_ID, 1); ' +
    'END');

  ConexaoFireDAC.ExecSQL(
    'CREATE TRIGGER BI_DISTRIBUIDOR FOR DISTRIBUIDOR ACTIVE BEFORE INSERT POSITION 0 AS ' +
    'BEGIN ' +
    '  IF (NEW.ID IS NULL OR NEW.ID <= 0) THEN NEW.ID = GEN_ID(GEN_DISTRIBUIDOR_ID, 1); ' +
    'END');

  ConexaoFireDAC.ExecSQL(
    'CREATE TRIGGER BI_PROD_DIST_LIMITE FOR PRODUTOR_DISTRIBUIDOR_LIMITE ACTIVE BEFORE INSERT POSITION 0 AS ' +
    'BEGIN ' +
    '  IF (NEW.ID IS NULL OR NEW.ID <= 0) THEN NEW.ID = GEN_ID(GEN_PROD_DIST_LIMITE_ID, 1); ' +
    'END');

  ConexaoFireDAC.ExecSQL(
    'CREATE TRIGGER BI_PRODUTO FOR PRODUTO ACTIVE BEFORE INSERT POSITION 0 AS ' +
    'BEGIN ' +
    '  IF (NEW.ID IS NULL OR NEW.ID <= 0) THEN NEW.ID = GEN_ID(GEN_PRODUTO_ID, 1); ' +
    'END');

  ConexaoFireDAC.ExecSQL(
    'CREATE TRIGGER BI_NEGOCIACAO FOR NEGOCIACAO ACTIVE BEFORE INSERT POSITION 0 AS ' +
    'BEGIN ' +
    '  IF (NEW.ID IS NULL OR NEW.ID <= 0) THEN NEW.ID = GEN_ID(GEN_NEGOCIACAO_ID, 1); ' +
    '  IF (NEW.DATA_CADASTRO IS NULL) THEN NEW.DATA_CADASTRO = CURRENT_TIMESTAMP; ' +
    'END');

  ConexaoFireDAC.ExecSQL(
    'CREATE TRIGGER BI_NEGOCIACAO_ITEM FOR NEGOCIACAO_ITEM ACTIVE BEFORE INSERT POSITION 0 AS ' +
    'BEGIN ' +
    '  IF (NEW.ID IS NULL OR NEW.ID <= 0) THEN NEW.ID = GEN_ID(GEN_NEGOCIACAO_ITEM_ID, 1); ' +
    'END');
end;

class procedure TDatabaseMigrator.InserirCargaInicial(const AConnection: IConnection);
var
  Consulta: TFDQuery;
begin
  Consulta := AConnection.CreateQuery;
  try
    AConnection.StartTransaction;
    try
      // Produtores
      Consulta.ExecSQL(
        'INSERT INTO PRODUTOR (ID, NOME, CPF_CNPJ, TIPO_PESSOA) ' +
        'VALUES (1, ''Produtor Rural Joao da Silva'', ''52.756.241/0001-38'', ''J'')');

      Consulta.ExecSQL(
        'INSERT INTO PRODUTOR (ID, NOME, CPF_CNPJ, TIPO_PESSOA) ' +
        'VALUES (2, ''Fazenda Santa Maria - Maria Souza'', ''123.456.789-09'', ''F'')');

      // Distribuidores
      Consulta.ExecSQL(
        'INSERT INTO DISTRIBUIDOR (ID, NOME, CNPJ) ' +
        'VALUES (1, ''Agroinsumos do Cerrado Ltda'', ''11.222.333/0001-81'')');

      Consulta.ExecSQL(
        'INSERT INTO DISTRIBUIDOR (ID, NOME, CNPJ) ' +
        'VALUES (2, ''NutriCampo Fertilizantes S/A'', ''44.555.666/0001-92'')');

      // Limites de Crédito
      Consulta.ExecSQL(
        'INSERT INTO PRODUTOR_DISTRIBUIDOR_LIMITE (ID, ID_PRODUTOR, ID_DISTRIBUIDOR, LIMITE_CREDITO) ' +
        'VALUES (1, 1, 1, 60000.00)');

      Consulta.ExecSQL(
        'INSERT INTO PRODUTOR_DISTRIBUIDOR_LIMITE (ID, ID_PRODUTOR, ID_DISTRIBUIDOR, LIMITE_CREDITO) ' +
        'VALUES (2, 1, 2, 100000.00)');

      Consulta.ExecSQL(
        'INSERT INTO PRODUTOR_DISTRIBUIDOR_LIMITE (ID, ID_PRODUTOR, ID_DISTRIBUIDOR, LIMITE_CREDITO) ' +
        'VALUES (3, 2, 1, 80000.00)');

      // Produtos
      Consulta.ExecSQL('INSERT INTO PRODUTO (ID, NOME, PRECO_VENDA) VALUES (1, ''Adubo NPK 04-14-08 (Saco 50kg)'', 180.00)');
      Consulta.ExecSQL('INSERT INTO PRODUTO (ID, NOME, PRECO_VENDA) VALUES (2, ''Ureia Agricola 46% (Saco 50kg)'', 210.00)');
      Consulta.ExecSQL('INSERT INTO PRODUTO (ID, NOME, PRECO_VENDA) VALUES (3, ''Semente de Soja Transgenica (Saco 40kg)'', 320.00)');
      Consulta.ExecSQL('INSERT INTO PRODUTO (ID, NOME, PRECO_VENDA) VALUES (4, ''Fungicida Sistemico Premium (Litro)'', 95.00)');
      Consulta.ExecSQL('INSERT INTO PRODUTO (ID, NOME, PRECO_VENDA) VALUES (5, ''Herbicida Dessecante Glifosato (Galão 20L)'', 450.00)');

      // Negociação de exemplo aprovada (R$ 19.999,94 - matemática exata do edital)
      Consulta.ExecSQL(
        'INSERT INTO NEGOCIACAO (ID, ID_PRODUTOR, ID_DISTRIBUIDOR, STATUS, VALOR_TOTAL, DATA_CADASTRO, DATA_APROVACAO) ' +
        'VALUES (1, 1, 1, ''APROVADA'', 19999.94, CURRENT_TIMESTAMP, CURRENT_TIMESTAMP)');

      Consulta.ExecSQL(
        'INSERT INTO NEGOCIACAO_ITEM (ID, ID_NEGOCIACAO, ID_PRODUTO, QUANTIDADE, PRECO_UNITARIO, VALOR_TOTAL) ' +
        'VALUES (1, 1, 1, 100, 180.00, 18000.00)');

      Consulta.ExecSQL(
        'INSERT INTO NEGOCIACAO_ITEM (ID, ID_NEGOCIACAO, ID_PRODUTO, QUANTIDADE, PRECO_UNITARIO, VALOR_TOTAL) ' +
        'VALUES (2, 1, 4, 21.052, 95.00, 1999.94)');

      // Atualizar geradores
      Consulta.ExecSQL('SET GENERATOR GEN_PRODUTOR_ID TO 2');
      Consulta.ExecSQL('SET GENERATOR GEN_DISTRIBUIDOR_ID TO 2');
      Consulta.ExecSQL('SET GENERATOR GEN_PROD_DIST_LIMITE_ID TO 3');
      Consulta.ExecSQL('SET GENERATOR GEN_PRODUTO_ID TO 5');
      Consulta.ExecSQL('SET GENERATOR GEN_NEGOCIACAO_ID TO 1');
      Consulta.ExecSQL('SET GENERATOR GEN_NEGOCIACAO_ITEM_ID TO 2');

      AConnection.Commit;
    except
      AConnection.Rollback;
      raise;
    end;
  finally
    Consulta.Free;
  end;
end;

end.
