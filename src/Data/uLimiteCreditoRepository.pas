unit uLimiteCreditoRepository;

interface

uses
  System.Generics.Collections,
  FireDAC.Comp.Client,
  uLimiteCredito;

type
  ILimiteCreditoRepository = interface
    ['{A1B2C3D4-0004-4A11-9C11-000000000004}']
    function ListarPorProdutor(ACodProdutor: Integer): TObjectList<TLimiteCredito>;
    function ObterValorLimite(ACodProdutor, ACodDistribuidor: Integer): Currency;
    procedure SalvarLimites(ACodProdutor: Integer; ALimites: TObjectList<TLimiteCredito>);
  end;

  TLimiteCreditoRepositoryFireDAC = class(TInterfacedObject, ILimiteCreditoRepository)
  private
    FConexao: TFDConnection;
  public
    constructor Create(AConexao: TFDConnection);
    function ListarPorProdutor(ACodProdutor: Integer): TObjectList<TLimiteCredito>;
    function ObterValorLimite(ACodProdutor, ACodDistribuidor: Integer): Currency;
    procedure SalvarLimites(ACodProdutor: Integer; ALimites: TObjectList<TLimiteCredito>);
  end;

implementation

{ TLimiteCreditoRepositoryFireDAC }

constructor TLimiteCreditoRepositoryFireDAC.Create(AConexao: TFDConnection);
begin
  inherited Create;
  FConexao := AConexao;
end;

function TLimiteCreditoRepositoryFireDAC.ListarPorProdutor(ACodProdutor: Integer): TObjectList<TLimiteCredito>;
var
  LQuery: TFDQuery;
  LLimite: TLimiteCredito;
begin
  Result := TObjectList<TLimiteCredito>.Create(True);
  LQuery := TFDQuery.Create(nil);
  try
    LQuery.Connection := FConexao;
    LQuery.SQL.Text := 'SELECT LC.NRO_LIMITE_CREDITO, LC.COD_PRODUTOR, LC.COD_DISTRIBUIDOR, ' +
                       'LC.VALOR_LIMITE, D.NOME NOME_DISTRIBUIDOR ' +
                       'FROM LIMITE_CREDITO LC ' +
                       'JOIN DISTRIBUIDOR D ON D.COD_DISTRIBUIDOR = LC.COD_DISTRIBUIDOR ' +
                       'WHERE LC.COD_PRODUTOR = :COD_PRODUTOR ' +
                       'ORDER BY D.NOME';
    LQuery.ParamByName('COD_PRODUTOR').AsInteger := ACodProdutor;
    LQuery.Open;
    while not LQuery.Eof do
    begin
      LLimite := TLimiteCredito.Create;
      LLimite.NroLimiteCredito := LQuery.FieldByName('NRO_LIMITE_CREDITO').AsInteger;
      LLimite.CodProdutor := LQuery.FieldByName('COD_PRODUTOR').AsInteger;
      LLimite.CodDistribuidor := LQuery.FieldByName('COD_DISTRIBUIDOR').AsInteger;
      LLimite.NomeDistribuidor := LQuery.FieldByName('NOME_DISTRIBUIDOR').AsString;
      LLimite.ValorLimite := LQuery.FieldByName('VALOR_LIMITE').AsCurrency;
      Result.Add(LLimite);
      LQuery.Next;
    end;
  finally
    LQuery.Free;
  end;
end;

function TLimiteCreditoRepositoryFireDAC.ObterValorLimite(ACodProdutor, ACodDistribuidor: Integer): Currency;
var
  LQuery: TFDQuery;
begin
  LQuery := TFDQuery.Create(nil);
  try
    LQuery.Connection := FConexao;
    LQuery.SQL.Text := 'SELECT VALOR_LIMITE ' +
                       'FROM LIMITE_CREDITO ' +
                       'WHERE COD_PRODUTOR = :COD_PRODUTOR ' +
                       '  AND COD_DISTRIBUIDOR = :COD_DISTRIBUIDOR';
    LQuery.ParamByName('COD_PRODUTOR').AsInteger := ACodProdutor;
    LQuery.ParamByName('COD_DISTRIBUIDOR').AsInteger := ACodDistribuidor;
    LQuery.Open;
    if LQuery.Eof then
      Result := 0
    else
      Result := LQuery.FieldByName('VALOR_LIMITE').AsCurrency;
  finally
    LQuery.Free;
  end;
end;

procedure TLimiteCreditoRepositoryFireDAC.SalvarLimites(ACodProdutor: Integer; ALimites: TObjectList<TLimiteCredito>);
var
  LQueryDelete, LQueryInsert: TFDQuery;
  LLimite: TLimiteCredito;
  LTransacaoIniciadaAqui: Boolean;
begin
  LTransacaoIniciadaAqui := not FConexao.InTransaction;
  if LTransacaoIniciadaAqui then
    FConexao.StartTransaction;
  try
    LQueryDelete := TFDQuery.Create(nil);
    try
      LQueryDelete.Connection := FConexao;
      LQueryDelete.SQL.Text := 'DELETE FROM LIMITE_CREDITO ' +
                               'WHERE COD_PRODUTOR = :COD_PRODUTOR';
      LQueryDelete.ParamByName('COD_PRODUTOR').AsInteger := ACodProdutor;
      LQueryDelete.ExecSQL;
    finally
      LQueryDelete.Free;
    end;

    LQueryInsert := TFDQuery.Create(nil);
    try
      LQueryInsert.Connection := FConexao;
      LQueryInsert.SQL.Text := 'INSERT INTO LIMITE_CREDITO (COD_PRODUTOR, COD_DISTRIBUIDOR, VALOR_LIMITE) ' +
                               'VALUES (:COD_PRODUTOR, :COD_DISTRIBUIDOR, :VALOR_LIMITE)';
      for LLimite in ALimites do
      begin
        LQueryInsert.ParamByName('COD_PRODUTOR').AsInteger := ACodProdutor;
        LQueryInsert.ParamByName('COD_DISTRIBUIDOR').AsInteger := LLimite.CodDistribuidor;
        LQueryInsert.ParamByName('VALOR_LIMITE').AsCurrency := LLimite.ValorLimite;
        LQueryInsert.ExecSQL;
      end;
    finally
      LQueryInsert.Free;
    end;

    if LTransacaoIniciadaAqui then
      FConexao.Commit;
  except
    if LTransacaoIniciadaAqui and FConexao.InTransaction then
      FConexao.Rollback;
    raise;
  end;
end;

end.
