unit uNegociacaoRepository;

interface

uses
  System.Generics.Collections, FireDAC.Comp.Client, uNegociacao, uNegociacaoResumo,
  uStatusNegociacao;

type
  INegociacaoRepository = interface
    ['{A1B2C3D4-0005-4A11-9C11-000000000005}']
    function Inserir(ANegociacao: TNegociacao): Integer;
    procedure Atualizar(ANegociacao: TNegociacao);
    procedure AtualizarStatus(ANroNegociacao: Integer; AStatus: TStatusNegociacao; ADataTransicao: TDateTime);
    function BuscarPorNumero(ANroNegociacao: Integer): TNegociacao;
    function Consultar(ACodProdutor: Integer = 0; ACodDistribuidor: Integer = 0): TObjectList<TNegociacaoResumo>;
    function SomaComprometida(ACodProdutor, ACodDistribuidor: Integer; ANroNegociacaoIgnorar: Integer = 0): Currency;
  end;

  TNegociacaoRepositoryFireDAC = class(TInterfacedObject, INegociacaoRepository)
  private
    FConexao: TFDConnection;
    procedure InserirItens(ANegociacao: TNegociacao);
    procedure AtualizarValorTotal(ANroNegociacao: Integer);
  public
    constructor Create(AConexao: TFDConnection);
    function Inserir(ANegociacao: TNegociacao): Integer;
    procedure Atualizar(ANegociacao: TNegociacao);
    procedure AtualizarStatus(ANroNegociacao: Integer; AStatus: TStatusNegociacao; ADataTransicao: TDateTime);
    function BuscarPorNumero(ANroNegociacao: Integer): TNegociacao;
    function Consultar(ACodProdutor: Integer = 0; ACodDistribuidor: Integer = 0): TObjectList<TNegociacaoResumo>;
    function SomaComprometida(ACodProdutor, ACodDistribuidor: Integer; ANroNegociacaoIgnorar: Integer = 0): Currency;
  end;

implementation

uses
  System.SysUtils, Data.DB, uNegociacaoItem;

{ TNegociacaoRepositoryFireDAC }

constructor TNegociacaoRepositoryFireDAC.Create(AConexao: TFDConnection);
begin
  inherited Create;
  FConexao := AConexao;
end;

procedure TNegociacaoRepositoryFireDAC.InserirItens(ANegociacao: TNegociacao);
var
  LQuery: TFDQuery;
  LItem: TNegociacaoItem;
begin
  LQuery := TFDQuery.Create(nil);
  try
    LQuery.Connection := FConexao;
    LQuery.SQL.Text := 'INSERT INTO NEGOCIACAO_ITEM (NRO_NEGOCIACAO, COD_PRODUTO, QUANTIDADE, PRECO_UNITARIO) ' +
                       'VALUES (:NRO_NEGOCIACAO, :COD_PRODUTO, :QUANTIDADE, :PRECO_UNITARIO)';
    for LItem in ANegociacao.Itens do
    begin
      LQuery.ParamByName('NRO_NEGOCIACAO').AsInteger := ANegociacao.NroNegociacao;
      LQuery.ParamByName('COD_PRODUTO').AsInteger := LItem.CodProduto;
      LQuery.ParamByName('QUANTIDADE').AsFloat := LItem.Quantidade;
      LQuery.ParamByName('PRECO_UNITARIO').AsCurrency := LItem.PrecoUnitario;
      LQuery.ExecSQL;
    end;
  finally
    LQuery.Free;
  end;
end;

procedure TNegociacaoRepositoryFireDAC.AtualizarValorTotal(ANroNegociacao: Integer);
var
  LQuery: TFDQuery;
begin
  LQuery := TFDQuery.Create(nil);
  try
    LQuery.Connection := FConexao;
    LQuery.SQL.Text := 'UPDATE NEGOCIACAO ' +
                       'SET VALOR_TOTAL = (SELECT COALESCE(SUM(VALOR_TOTAL_ITEM), 0) ' +
                       '                   FROM NEGOCIACAO_ITEM ' +
                       '                   WHERE NRO_NEGOCIACAO = :NRO_NEGOCIACAO) ' +
                       'WHERE NRO_NEGOCIACAO = :NRO_NEGOCIACAO';
    LQuery.ParamByName('NRO_NEGOCIACAO').AsInteger := ANroNegociacao;
    LQuery.ExecSQL;
  finally
    LQuery.Free;
  end;
end;

function TNegociacaoRepositoryFireDAC.Inserir(ANegociacao: TNegociacao): Integer;
var
  LQuery: TFDQuery;
  LTransacaoIniciadaAqui: Boolean;
begin
  LTransacaoIniciadaAqui := not FConexao.InTransaction;
  if LTransacaoIniciadaAqui then
    FConexao.StartTransaction;
  try
    LQuery := TFDQuery.Create(nil);
    try
      LQuery.Connection := FConexao;
      LQuery.SQL.Text := 'INSERT INTO NEGOCIACAO (COD_PRODUTOR, COD_DISTRIBUIDOR) ' +
                         'VALUES (:COD_PRODUTOR, :COD_DISTRIBUIDOR) RETURNING NRO_NEGOCIACAO';
      LQuery.ParamByName('COD_PRODUTOR').AsInteger := ANegociacao.CodProdutor;
      LQuery.ParamByName('COD_DISTRIBUIDOR').AsInteger := ANegociacao.CodDistribuidor;
      LQuery.Open;
      Result := LQuery.Fields[0].AsInteger;
    finally
      LQuery.Free;
    end;

    ANegociacao.NroNegociacao := Result;
    InserirItens(ANegociacao);
    AtualizarValorTotal(Result);

    if LTransacaoIniciadaAqui then
      FConexao.Commit;
  except
    if LTransacaoIniciadaAqui and FConexao.InTransaction then
      FConexao.Rollback;
    raise;
  end;
end;

procedure TNegociacaoRepositoryFireDAC.Atualizar(ANegociacao: TNegociacao);
var
  LQuery: TFDQuery;
  LTransacaoIniciadaAqui: Boolean;
begin
  LTransacaoIniciadaAqui := not FConexao.InTransaction;
  if LTransacaoIniciadaAqui then
    FConexao.StartTransaction;
  try
    LQuery := TFDQuery.Create(nil);
    try
      LQuery.Connection := FConexao;
      LQuery.SQL.Text := 'UPDATE NEGOCIACAO ' +
                         'SET COD_PRODUTOR = :COD_PRODUTOR, ' +
                         '    COD_DISTRIBUIDOR = :COD_DISTRIBUIDOR ' +
                         'WHERE NRO_NEGOCIACAO = :NRO_NEGOCIACAO';
      LQuery.ParamByName('COD_PRODUTOR').AsInteger := ANegociacao.CodProdutor;
      LQuery.ParamByName('COD_DISTRIBUIDOR').AsInteger := ANegociacao.CodDistribuidor;
      LQuery.ParamByName('NRO_NEGOCIACAO').AsInteger := ANegociacao.NroNegociacao;
      LQuery.ExecSQL;

      LQuery.SQL.Text := 'DELETE FROM NEGOCIACAO_ITEM ' +
                         'WHERE NRO_NEGOCIACAO = :NRO_NEGOCIACAO';
      LQuery.ParamByName('NRO_NEGOCIACAO').AsInteger := ANegociacao.NroNegociacao;
      LQuery.ExecSQL;
    finally
      LQuery.Free;
    end;

    InserirItens(ANegociacao);
    AtualizarValorTotal(ANegociacao.NroNegociacao);

    if LTransacaoIniciadaAqui then
      FConexao.Commit;
  except
    if LTransacaoIniciadaAqui and FConexao.InTransaction then
      FConexao.Rollback;
    raise;
  end;
end;

procedure TNegociacaoRepositoryFireDAC.AtualizarStatus(ANroNegociacao: Integer; AStatus: TStatusNegociacao; ADataTransicao: TDateTime);
var
  LQuery: TFDQuery;
  LCampoData: string;
begin
  case AStatus of
    snAprovada:   LCampoData := 'DT_APROVACAO';
    snConcluida:  LCampoData := 'DT_CONCLUSAO';
    snCancelada:  LCampoData := 'DT_CANCELAMENTO';
  else
    LCampoData := '';
  end;

  LQuery := TFDQuery.Create(nil);
  try
    LQuery.Connection := FConexao;
    if LCampoData <> '' then
      LQuery.SQL.Text := Format('UPDATE NEGOCIACAO ' +
                                'SET STATUS = :STATUS, ' +
                                '    %s = :DATA_TRANSICAO ' +
                                'WHERE NRO_NEGOCIACAO = :NRO_NEGOCIACAO', [LCampoData])
    else
      LQuery.SQL.Text := 'UPDATE NEGOCIACAO ' +
                         'SET STATUS = :STATUS ' +
                         'WHERE NRO_NEGOCIACAO = :NRO_NEGOCIACAO';

    LQuery.ParamByName('STATUS').AsString := StatusNegociacaoToCode(AStatus);
    if LCampoData <> '' then
      LQuery.ParamByName('DATA_TRANSICAO').AsDateTime := ADataTransicao;
    LQuery.ParamByName('NRO_NEGOCIACAO').AsInteger := ANroNegociacao;
    LQuery.ExecSQL;
  finally
    LQuery.Free;
  end;
end;

function TNegociacaoRepositoryFireDAC.BuscarPorNumero(ANroNegociacao: Integer): TNegociacao;
var
  LQuery, LQueryItens: TFDQuery;
  LItem: TNegociacaoItem;
begin
  Result := nil;
  LQuery := TFDQuery.Create(nil);
  try
    LQuery.Connection := FConexao;
    LQuery.SQL.Text := 'SELECT N.NRO_NEGOCIACAO, N.COD_PRODUTOR, N.COD_DISTRIBUIDOR, ' +
                       '       N.DT_CADASTRO, N.DT_APROVACAO, N.DT_CONCLUSAO, ' +
                       '       N.DT_CANCELAMENTO, N.VALOR_TOTAL, N.STATUS, ' +
                       '       P.NOME NOME_PRODUTOR, D.NOME NOME_DISTRIBUIDOR ' +
                       'FROM NEGOCIACAO N ' +
                       'JOIN PRODUTOR P ON P.COD_PRODUTOR = N.COD_PRODUTOR ' +
                       'JOIN DISTRIBUIDOR D ON D.COD_DISTRIBUIDOR = N.COD_DISTRIBUIDOR ' +
                       'WHERE N.NRO_NEGOCIACAO = :NRO_NEGOCIACAO';
    LQuery.ParamByName('NRO_NEGOCIACAO').AsInteger := ANroNegociacao;
    LQuery.Open;
    if LQuery.Eof then
      Exit;

    Result := TNegociacao.Create;
    Result.NroNegociacao := LQuery.FieldByName('NRO_NEGOCIACAO').AsInteger;
    Result.CodProdutor := LQuery.FieldByName('COD_PRODUTOR').AsInteger;
    Result.CodDistribuidor := LQuery.FieldByName('COD_DISTRIBUIDOR').AsInteger;
    Result.NomeProdutor := LQuery.FieldByName('NOME_PRODUTOR').AsString;
    Result.NomeDistribuidor := LQuery.FieldByName('NOME_DISTRIBUIDOR').AsString;
    Result.DataCadastro := LQuery.FieldByName('DT_CADASTRO').AsDateTime;
    if not LQuery.FieldByName('DT_APROVACAO').IsNull then
      Result.DataAprovacao := LQuery.FieldByName('DT_APROVACAO').AsDateTime;
    if not LQuery.FieldByName('DT_CONCLUSAO').IsNull then
      Result.DataConclusao := LQuery.FieldByName('DT_CONCLUSAO').AsDateTime;
    if not LQuery.FieldByName('DT_CANCELAMENTO').IsNull then
      Result.DataCancelamento := LQuery.FieldByName('DT_CANCELAMENTO').AsDateTime;
    Result.Status := StatusNegociacaoFromCode(LQuery.FieldByName('STATUS').AsString[1]);

    LQueryItens := TFDQuery.Create(nil);
    try
      LQueryItens.Connection := FConexao;
      LQueryItens.SQL.Text := 'SELECT NI.COD_PRODUTO, ' +
                              '       NI.QUANTIDADE, NI.PRECO_UNITARIO, PR.NOME NOME_PRODUTO ' +
                              'FROM NEGOCIACAO_ITEM NI ' +
                              'JOIN PRODUTO PR ON PR.COD_PRODUTO = NI.COD_PRODUTO ' +
                              'WHERE NI.NRO_NEGOCIACAO = :NRO_NEGOCIACAO ' +
                              'ORDER BY NI.NRO_NEGOCIACAO_ITEM';
      LQueryItens.ParamByName('NRO_NEGOCIACAO').AsInteger := ANroNegociacao;
      LQueryItens.Open;
      while not LQueryItens.Eof do
      begin
        LItem := TNegociacaoItem.Create;
        LItem.CodProduto := LQueryItens.FieldByName('COD_PRODUTO').AsInteger;
        LItem.NomeProduto := LQueryItens.FieldByName('NOME_PRODUTO').AsString;
        LItem.Quantidade := LQueryItens.FieldByName('QUANTIDADE').AsFloat;
        LItem.PrecoUnitario := LQueryItens.FieldByName('PRECO_UNITARIO').AsCurrency;
        Result.Itens.Add(LItem);
        LQueryItens.Next;
      end;
    finally
      LQueryItens.Free;
    end;
  finally
    LQuery.Free;
  end;
end;

function TNegociacaoRepositoryFireDAC.Consultar(ACodProdutor: Integer; ACodDistribuidor: Integer): TObjectList<TNegociacaoResumo>;
var
  LQuery: TFDQuery;
  LResumo: TNegociacaoResumo;
  LSql: string;
begin
  Result := TObjectList<TNegociacaoResumo>.Create(True);
  LSql := 'SELECT N.NRO_NEGOCIACAO, N.DT_CADASTRO, N.DT_APROVACAO, N.DT_CONCLUSAO, ' +
          'N.DT_CANCELAMENTO, N.VALOR_TOTAL, N.STATUS, P.NOME NOME_PRODUTOR, D.NOME NOME_DISTRIBUIDOR ' +
          'FROM NEGOCIACAO N ' +
          'JOIN PRODUTOR P ON P.COD_PRODUTOR = N.COD_PRODUTOR ' +
          'JOIN DISTRIBUIDOR D ON D.COD_DISTRIBUIDOR = N.COD_DISTRIBUIDOR ' +
          'WHERE (:COD_PRODUTOR = 0 OR N.COD_PRODUTOR = :COD_PRODUTOR) ' +
          '  AND (:COD_DISTRIBUIDOR = 0 OR N.COD_DISTRIBUIDOR = :COD_DISTRIBUIDOR) ' +
          'ORDER BY N.DT_CADASTRO DESC';

  LQuery := TFDQuery.Create(nil);
  try
    LQuery.Connection := FConexao;
    LQuery.SQL.Text := LSql;
    LQuery.ParamByName('COD_PRODUTOR').AsInteger := ACodProdutor;
    LQuery.ParamByName('COD_DISTRIBUIDOR').AsInteger := ACodDistribuidor;
    LQuery.Open;
    while not LQuery.Eof do
    begin
      LResumo := TNegociacaoResumo.Create;
      LResumo.NroNegociacao := LQuery.FieldByName('NRO_NEGOCIACAO').AsInteger;
      LResumo.NomeProdutor := LQuery.FieldByName('NOME_PRODUTOR').AsString;
      LResumo.NomeDistribuidor := LQuery.FieldByName('NOME_DISTRIBUIDOR').AsString;
      LResumo.DataCadastro := LQuery.FieldByName('DT_CADASTRO').AsDateTime;
      if not LQuery.FieldByName('DT_APROVACAO').IsNull then
        LResumo.DataAprovacao := LQuery.FieldByName('DT_APROVACAO').AsDateTime;
      if not LQuery.FieldByName('DT_CONCLUSAO').IsNull then
        LResumo.DataConclusao := LQuery.FieldByName('DT_CONCLUSAO').AsDateTime;
      if not LQuery.FieldByName('DT_CANCELAMENTO').IsNull then
        LResumo.DataCancelamento := LQuery.FieldByName('DT_CANCELAMENTO').AsDateTime;
      LResumo.ValorTotal := LQuery.FieldByName('VALOR_TOTAL').AsCurrency;
      LResumo.Status := StatusNegociacaoFromCode(LQuery.FieldByName('STATUS').AsString[1]);
      Result.Add(LResumo);
      LQuery.Next;
    end;
  finally
    LQuery.Free;
  end;
end;

function TNegociacaoRepositoryFireDAC.SomaComprometida(ACodProdutor, ACodDistribuidor: Integer; ANroNegociacaoIgnorar: Integer): Currency;
var
  LQuery: TFDQuery;
begin
  LQuery := TFDQuery.Create(nil);
  try
    LQuery.Connection := FConexao;
    LQuery.SQL.Text := 'SELECT COALESCE(SUM(VALOR_TOTAL), 0) TOTAL ' +
                       'FROM NEGOCIACAO ' +
                       'WHERE COD_PRODUTOR = :COD_PRODUTOR ' +
                       '  AND COD_DISTRIBUIDOR = :COD_DISTRIBUIDOR ' +
                       '  AND STATUS IN (''P'', ''A'') ' +
                       '  AND NRO_NEGOCIACAO <> :NRO_IGNORAR';
    LQuery.ParamByName('COD_PRODUTOR').AsInteger := ACodProdutor;
    LQuery.ParamByName('COD_DISTRIBUIDOR').AsInteger := ACodDistribuidor;
    LQuery.ParamByName('NRO_IGNORAR').AsInteger := ANroNegociacaoIgnorar;
    LQuery.Open;
    Result := LQuery.FieldByName('TOTAL').AsCurrency;
  finally
    LQuery.Free;
  end;
end;

end.
