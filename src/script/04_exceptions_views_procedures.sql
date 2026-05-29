/* =============================================================
   04_exceptions_views_procedures.sql
   Firebird 2.1 - Exceptions, Views e Stored Procedures
   ============================================================= */

/* ------------------------------------------------------------- */
/* EXCEPTIONS                                                    */
/* ------------------------------------------------------------- */
CREATE EXCEPTION EX_NEGOCIACAO_NAO_ENCONTRADA
  'Negociacao nao encontrada.';

CREATE EXCEPTION EX_TRANSICAO_STATUS_INVALIDA
  'Transicao de status invalida para esta negociacao.';

CREATE EXCEPTION EX_CREDITO_INSUFICIENTE
  'Produtor nao possui credito suficiente com o distribuidor para esta negociacao.';

/* ------------------------------------------------------------- */
/* VIEW: credito consumido (negociações Aprovadas)               */
/* ------------------------------------------------------------- */
CREATE VIEW VW_CREDITO_CONSUMIDO (
    ID_PRODUTOR,
    ID_DISTRIBUIDOR,
    TOTAL_APROVADO
)
AS
SELECT
    N.ID_PRODUTOR,
    N.ID_DISTRIBUIDOR,
    COALESCE(SUM(N.TOTAL), 0)
FROM NEGOCIACAO N
WHERE N.STATUS = 'A'
GROUP BY N.ID_PRODUTOR, N.ID_DISTRIBUIDOR;

/* ------------------------------------------------------------- */
/* VIEW: crédito disponível por produtor/distribuidor            */
/* ------------------------------------------------------------- */
CREATE VIEW VW_CREDITO_DISPONIVEL (
    ID_PRODUTOR,
    ID_DISTRIBUIDOR,
    LIMITE,
    TOTAL_APROVADO,
    DISPONIVEL
)
AS
SELECT
    C.ID_PRODUTOR,
    C.ID_DISTRIBUIDOR,
    C.LIMITE,
    COALESCE(V.TOTAL_APROVADO, 0),
    C.LIMITE - COALESCE(V.TOTAL_APROVADO, 0)
FROM CREDITO C
LEFT JOIN VW_CREDITO_CONSUMIDO V
       ON V.ID_PRODUTOR     = C.ID_PRODUTOR
      AND V.ID_DISTRIBUIDOR = C.ID_DISTRIBUIDOR;

/* ------------------------------------------------------------- */
/* SP: valida crédito antes de gravar uma negociação             */
/*                                                               */
/*   Parâmetros de entrada:                                      */
/*     P_ID_PRODUTOR     - ID do produtor                        */
/*     P_ID_DISTRIBUIDOR - ID do distribuidor                    */
/*     P_VALOR           - valor total da negociação a validar   */
/*                                                               */
/*   Retorno:                                                    */
/*     APROVADO   - 1 = crédito suficiente / 0 = bloqueado       */
/*     DISPONIVEL - saldo disponível atual                       */
/* ------------------------------------------------------------- */
SET TERM ^ ;

CREATE PROCEDURE SP_VALIDAR_CREDITO (
    P_ID_PRODUTOR     INTEGER,
    P_ID_DISTRIBUIDOR INTEGER,
    P_VALOR           NUMERIC(15, 2)
)
RETURNS (
    APROVADO   SMALLINT,
    DISPONIVEL NUMERIC(15, 2)
)
AS
BEGIN
  SELECT DISPONIVEL
    FROM VW_CREDITO_DISPONIVEL
   WHERE ID_PRODUTOR     = :P_ID_PRODUTOR
     AND ID_DISTRIBUIDOR = :P_ID_DISTRIBUIDOR
    INTO :DISPONIVEL;

  IF (DISPONIVEL IS NULL) THEN
    DISPONIVEL = 0;

  IF (:P_VALOR <= :DISPONIVEL) THEN
    APROVADO = 1;
  ELSE
    APROVADO = 0;

  SUSPEND;
END ^

/* ------------------------------------------------------------- */
/* SP: altera o status de uma negociação com validação           */
/*                                                               */
/*   P_NOVO_STATUS:                                              */
/*     'A' = Aprovar   (Pendente  -> Aprovada)                   */
/*     'C' = Concluir  (Aprovada  -> Concluida)                  */
/*     'X' = Cancelar  (Pendente ou Aprovada -> Cancelada)       */
/* ------------------------------------------------------------- */
CREATE PROCEDURE SP_ALTERAR_STATUS_NEGOCIACAO (
    P_ID_NEGOCIACAO INTEGER,
    P_NOVO_STATUS   CHAR(1)
)
AS
DECLARE VARIABLE V_STATUS_ATUAL CHAR(1);
BEGIN
  SELECT STATUS
    FROM NEGOCIACAO
   WHERE ID = :P_ID_NEGOCIACAO
    INTO :V_STATUS_ATUAL;

  IF (V_STATUS_ATUAL IS NULL) THEN
    EXCEPTION EX_NEGOCIACAO_NAO_ENCONTRADA;

  /* Aprovar: somente de Pendente */
  IF (:P_NOVO_STATUS = 'A' AND :V_STATUS_ATUAL <> 'P') THEN
    EXCEPTION EX_TRANSICAO_STATUS_INVALIDA;

  /* Concluir: somente de Aprovada */
  IF (:P_NOVO_STATUS = 'C' AND :V_STATUS_ATUAL <> 'A') THEN
    EXCEPTION EX_TRANSICAO_STATUS_INVALIDA;

  /* Cancelar: somente de Pendente ou Aprovada */
  IF (:P_NOVO_STATUS = 'X' AND
      (:V_STATUS_ATUAL <> 'P' AND :V_STATUS_ATUAL <> 'A')) THEN
    EXCEPTION EX_TRANSICAO_STATUS_INVALIDA;

  UPDATE NEGOCIACAO
     SET STATUS = :P_NOVO_STATUS
   WHERE ID = :P_ID_NEGOCIACAO;
END ^

SET TERM ; ^
