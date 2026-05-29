/*==============================================================================
  Migracao 005: Stored procedure de saldo de credito
  Depende de: 002 (LIMITE_CREDITO), 003 (NEGOCIACAO)
==============================================================================*/
CREATE PROCEDURE SP_SALDO_CREDITO (
  P_PRODUTOR_ID     INTEGER,
  P_DISTRIBUIDOR_ID INTEGER
)
RETURNS (
  LIMITE     NUMERIC(15,2),
  UTILIZADO  NUMERIC(15,2),
  SALDO      NUMERIC(15,2)
)
AS BEGIN
  SELECT COALESCE(LIMITE, 0)
    FROM LIMITE_CREDITO
   WHERE PRODUTOR_ID     = :P_PRODUTOR_ID
     AND DISTRIBUIDOR_ID = :P_DISTRIBUIDOR_ID
  INTO :LIMITE;
  IF (LIMITE IS NULL) THEN LIMITE = 0;
  SELECT COALESCE(SUM(VALOR_TOTAL), 0)
    FROM NEGOCIACAO
   WHERE PRODUTOR_ID     = :P_PRODUTOR_ID
     AND DISTRIBUIDOR_ID = :P_DISTRIBUIDOR_ID
     AND STATUS          = 'A'
  INTO :UTILIZADO;
  SALDO = LIMITE - UTILIZADO;
  SUSPEND;
END
GO
