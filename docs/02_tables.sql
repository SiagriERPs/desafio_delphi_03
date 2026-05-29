/* =============================================================
   02_tables.sql
   Firebird 2.1 - Criação das tabelas
   ============================================================= */




/* ------------------------------------------------------------- */
/* DISTRIBUIDOR                                                   */
/* ------------------------------------------------------------- */
CREATE TABLE DISTRIBUIDOR (
    ID    INTEGER       NOT NULL,
    NOME  VARCHAR(150)  NOT NULL,
    CNPJ  VARCHAR(18)   NOT NULL,

    CONSTRAINT PK_DISTRIBUIDOR         PRIMARY KEY (ID),
    CONSTRAINT UQ_DISTRIBUIDOR_CNPJ    UNIQUE (CNPJ)
);

/* ------------------------------------------------------------- */
/* PRODUTOR                                                       */
/* ------------------------------------------------------------- */
CREATE TABLE PRODUTOR (
    ID        INTEGER      NOT NULL,
    NOME      VARCHAR(150) NOT NULL,
    CPF_CNPJ  VARCHAR(18)  NOT NULL,

    CONSTRAINT PK_PRODUTOR            PRIMARY KEY (ID),
    CONSTRAINT UQ_PRODUTOR_CPF_CNPJ   UNIQUE (CPF_CNPJ)
);

/* ------------------------------------------------------------- */
/* CREDITO                                                        */
/* Limite de crédito de um Produtor com um Distribuidor.         */
/* Um produtor só pode ter um registro por distribuidor.         */
/* ------------------------------------------------------------- */
CREATE TABLE CREDITO (
    ID              INTEGER        NOT NULL,
    ID_PRODUTOR     INTEGER        NOT NULL,
    ID_DISTRIBUIDOR INTEGER        NOT NULL,
    LIMITE          NUMERIC(15, 2) DEFAULT 0 NOT NULL ,

    CONSTRAINT PK_CREDITO                  PRIMARY KEY (ID),
    CONSTRAINT FK_CREDITO_PRODUTOR
        FOREIGN KEY (ID_PRODUTOR)     REFERENCES PRODUTOR     (ID) ON DELETE CASCADE,
    CONSTRAINT FK_CREDITO_DISTRIBUIDOR
        FOREIGN KEY (ID_DISTRIBUIDOR) REFERENCES DISTRIBUIDOR (ID),
    CONSTRAINT UQ_CREDITO_PROD_DIST        UNIQUE (ID_PRODUTOR, ID_DISTRIBUIDOR),
    CONSTRAINT CK_CREDITO_LIMITE           CHECK (LIMITE >= 0)
);

/* ------------------------------------------------------------- */
/* PRODUTO                                                        */
/* ------------------------------------------------------------- */
CREATE TABLE PRODUTO (
    ID           INTEGER        NOT NULL,
    NOME         VARCHAR(150)   NOT NULL,
    PRECO_VENDA  NUMERIC(15, 2)DEFAULT 0 NOT NULL ,

    CONSTRAINT PK_PRODUTO        PRIMARY KEY (ID),
    CONSTRAINT CK_PRODUTO_PRECO  CHECK (PRECO_VENDA >= 0)
);

/* ------------------------------------------------------------- */
/* NEGOCIACAO                                                     */
/*   STATUS:  P = Pendente  (padrão ao inserir)                  */
/*            A = Aprovada                                       */
/*            C = Concluida                                      */
/*            X = Cancelada                                      */
/* ------------------------------------------------------------- */
CREATE TABLE NEGOCIACAO (
    ID              INTEGER        NOT NULL,
    ID_PRODUTOR     INTEGER        NOT NULL,
    ID_DISTRIBUIDOR INTEGER        NOT NULL,
    TOTAL           NUMERIC(15, 2)DEFAULT 0 NOT NULL ,
    STATUS          CHAR(1)       DEFAULT 'P' NOT NULL ,

    CONSTRAINT PK_NEGOCIACAO            PRIMARY KEY (ID),
    CONSTRAINT FK_NEGOCIACAO_PRODUTOR
        FOREIGN KEY (ID_PRODUTOR)     REFERENCES PRODUTOR     (ID),
    CONSTRAINT FK_NEGOCIACAO_DISTRIBUIDOR
        FOREIGN KEY (ID_DISTRIBUIDOR) REFERENCES DISTRIBUIDOR (ID),
    CONSTRAINT CK_NEGOCIACAO_STATUS     CHECK (STATUS IN ('P', 'A', 'C', 'X'))
);

/* ------------------------------------------------------------- */
/* ITEM_NEGOCIACAO                                                */
/* ------------------------------------------------------------- */
CREATE TABLE ITEM_NEGOCIACAO (
    ID              INTEGER        NOT NULL,
    ID_NEGOCIACAO   INTEGER        NOT NULL,
    ID_PRODUTO      INTEGER        NOT NULL,
    QUANTIDADE      INTEGER       DEFAULT 1 NOT NULL ,
    PRECO_UNITARIO  NUMERIC(15, 2)DEFAULT 0 NOT NULL ,

    CONSTRAINT PK_ITEM_NEGOCIACAO        PRIMARY KEY (ID),
    CONSTRAINT FK_ITEM_NEG_NEGOCIACAO
        FOREIGN KEY (ID_NEGOCIACAO) REFERENCES NEGOCIACAO (ID) ON DELETE CASCADE,
    CONSTRAINT FK_ITEM_NEG_PRODUTO
        FOREIGN KEY (ID_PRODUTO)    REFERENCES PRODUTO    (ID),
    CONSTRAINT CK_ITEM_QUANTIDADE        CHECK (QUANTIDADE > 0),
    CONSTRAINT CK_ITEM_PRECO             CHECK (PRECO_UNITARIO >= 0)
);
