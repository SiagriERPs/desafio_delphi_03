unit repository.negociacao;

interface

uses
  System.SysUtils, System.Classes, System.Generics.Collections,
  FireDAC.Comp.Client, FireDAC.Stan.Param, Data.DB,
  connection.interfaces,
  model.negociacao, model.negociacaoitem, model.enums,
  repository.interfaces, repository.base;

type
  TNegociacaoRepository = class(TBaseRepository, INegociacaoRepository)
  public
    function Inserir(ANegociacao: TNegociacao): Integer;
    procedure Atualizar(ANegociacao: TNegociacao);
    procedure Excluir(const AID: Integer);
    function ObterPorId(const AID: Integer): TNegociacao;
    procedure CarregarItens(ANegociacao: TNegociacao);
    procedure AtualizarStatus(const AID: Integer; const AStatus: TStatusNegociacao; const AData: TDateTime);

    function ObterTotalAprovado(const AIDProdutor, AIDDistribuidor: Integer; const AIDDesconsiderar: Integer = 0): Currency;

    function Consultar(const AIDProdutor: Integer = 0;
                       const AIDDistribuidor: Integer = 0;
                       const AStatus: string = ''): TObjectList<TNegociacao>;

    function ObterTotaisDashboard: TDashboardTotais;
    function ListarRecentes(const ALimite: Integer = 10): TObjectList<TNegociacao>;
  end;

implementation

{ TNegociacaoRepository }

function TNegociacaoRepository.Inserir(ANegociacao: TNegociacao): Integer;
var
  Consulta: TFDQuery;
  Item: TNegociacaoItem;
begin
  FConnection.StartTransaction;
  try
    Consulta := CriarQuery;
    try
      ANegociacao.RecalcularTotal;

      Consulta.SQL.Text :=
        'INSERT INTO NEGOCIACAO ' +
        '  (ID_PRODUTOR, ID_DISTRIBUIDOR, STATUS, VALOR_TOTAL, DATA_CADASTRO, ' +
        '   DATA_APROVACAO, DATA_CONCLUSAO, DATA_CANCELAMENTO) ' +
        'VALUES ' +
        '  (:ID_PRODUTOR, :ID_DISTRIBUIDOR, :STATUS, :VALOR_TOTAL, :DATA_CADASTRO, ' +
        '   :DATA_APROVACAO, :DATA_CONCLUSAO, :DATA_CANCELAMENTO) ' +
        'RETURNING ID';

      Consulta.ParamByName('ID_PRODUTOR').AsInteger := ANegociacao.IDProdutor;
      Consulta.ParamByName('ID_DISTRIBUIDOR').AsInteger := ANegociacao.IDDistribuidor;
      Consulta.ParamByName('STATUS').AsString := ANegociacao.Status.AsString;
      Consulta.ParamByName('VALOR_TOTAL').AsCurrency := ANegociacao.ValorTotal;

      if ANegociacao.DataCadastro > 0 then
        Consulta.ParamByName('DATA_CADASTRO').AsDateTime := ANegociacao.DataCadastro
      else
        Consulta.ParamByName('DATA_CADASTRO').AsDateTime := Now;

      if ANegociacao.DataAprovacao > 0 then
        Consulta.ParamByName('DATA_APROVACAO').AsDateTime := ANegociacao.DataAprovacao
      else
        Consulta.ParamByName('DATA_APROVACAO').Clear;

      if ANegociacao.DataConclusao > 0 then
        Consulta.ParamByName('DATA_CONCLUSAO').AsDateTime := ANegociacao.DataConclusao
      else
        Consulta.ParamByName('DATA_CONCLUSAO').Clear;

      if ANegociacao.DataCancelamento > 0 then
        Consulta.ParamByName('DATA_CANCELAMENTO').AsDateTime := ANegociacao.DataCancelamento
      else
        Consulta.ParamByName('DATA_CANCELAMENTO').Clear;

      Consulta.Open;
      Result := Consulta.FieldByName('ID').AsInteger;
      ANegociacao.ID := Result;
      Consulta.Close;

      for Item in ANegociacao.Itens do
      begin
        Item.IDNegociacao := Result;
        Consulta.SQL.Text :=
          'INSERT INTO NEGOCIACAO_ITEM ' +
          '  (ID_NEGOCIACAO, ID_PRODUTO, QUANTIDADE, PRECO_UNITARIO, VALOR_TOTAL) ' +
          'VALUES ' +
          '  (:ID_NEGOCIACAO, :ID_PRODUTO, :QUANTIDADE, :PRECO_UNITARIO, :VALOR_TOTAL) ' +
          'RETURNING ID';

        Consulta.ParamByName('ID_NEGOCIACAO').AsInteger := Item.IDNegociacao;
        Consulta.ParamByName('ID_PRODUTO').AsInteger := Item.IDProduto;
        Consulta.ParamByName('QUANTIDADE').AsFloat := Item.Quantidade;
        Consulta.ParamByName('PRECO_UNITARIO').AsCurrency := Item.PrecoUnitario;
        Consulta.ParamByName('VALOR_TOTAL').AsCurrency := Item.ValorTotal;
        Consulta.Open;
        Item.ID := Consulta.FieldByName('ID').AsInteger;
        Consulta.Close;
      end;

      FConnection.Commit;
    finally
      Consulta.Free;
    end;
  except
    FConnection.Rollback;
    ANegociacao.ID := 0; // Previne vazamento de estado em memória
    raise;
  end;
end;

procedure TNegociacaoRepository.Atualizar(ANegociacao: TNegociacao);
var
  Consulta: TFDQuery;
  Item: TNegociacaoItem;
begin
  FConnection.StartTransaction;
  try
    Consulta := CriarQuery;
    try
      ANegociacao.RecalcularTotal;

      Consulta.SQL.Text :=
        'UPDATE NEGOCIACAO SET ' +
        '  ID_PRODUTOR = :ID_PRODUTOR, ' +
        '  ID_DISTRIBUIDOR = :ID_DISTRIBUIDOR, ' +
        '  STATUS = :STATUS, ' +
        '  VALOR_TOTAL = :VALOR_TOTAL, ' +
        '  DATA_APROVACAO = :DATA_APROVACAO, ' +
        '  DATA_CONCLUSAO = :DATA_CONCLUSAO, ' +
        '  DATA_CANCELAMENTO = :DATA_CANCELAMENTO ' +
        'WHERE ID = :ID';

      Consulta.ParamByName('ID').AsInteger := ANegociacao.ID;
      Consulta.ParamByName('ID_PRODUTOR').AsInteger := ANegociacao.IDProdutor;
      Consulta.ParamByName('ID_DISTRIBUIDOR').AsInteger := ANegociacao.IDDistribuidor;
      Consulta.ParamByName('STATUS').AsString := ANegociacao.Status.AsString;
      Consulta.ParamByName('VALOR_TOTAL').AsCurrency := ANegociacao.ValorTotal;

      if ANegociacao.DataAprovacao > 0 then
        Consulta.ParamByName('DATA_APROVACAO').AsDateTime := ANegociacao.DataAprovacao
      else
        Consulta.ParamByName('DATA_APROVACAO').Clear;

      if ANegociacao.DataConclusao > 0 then
        Consulta.ParamByName('DATA_CONCLUSAO').AsDateTime := ANegociacao.DataConclusao
      else
        Consulta.ParamByName('DATA_CONCLUSAO').Clear;

      if ANegociacao.DataCancelamento > 0 then
        Consulta.ParamByName('DATA_CANCELAMENTO').AsDateTime := ANegociacao.DataCancelamento
      else
        Consulta.ParamByName('DATA_CANCELAMENTO').Clear;

      Consulta.ExecSQL;

      Consulta.SQL.Text := 'DELETE FROM NEGOCIACAO_ITEM WHERE ID_NEGOCIACAO = :ID_NEGOCIACAO';
      Consulta.ParamByName('ID_NEGOCIACAO').AsInteger := ANegociacao.ID;
      Consulta.ExecSQL;

      for Item in ANegociacao.Itens do
      begin
        Item.IDNegociacao := ANegociacao.ID;
        Consulta.SQL.Text :=
          'INSERT INTO NEGOCIACAO_ITEM ' +
          '  (ID_NEGOCIACAO, ID_PRODUTO, QUANTIDADE, PRECO_UNITARIO, VALOR_TOTAL) ' +
          'VALUES ' +
          '  (:ID_NEGOCIACAO, :ID_PRODUTO, :QUANTIDADE, :PRECO_UNITARIO, :VALOR_TOTAL) ' +
          'RETURNING ID';

        Consulta.ParamByName('ID_NEGOCIACAO').AsInteger := Item.IDNegociacao;
        Consulta.ParamByName('ID_PRODUTO').AsInteger := Item.IDProduto;
        Consulta.ParamByName('QUANTIDADE').AsFloat := Item.Quantidade;
        Consulta.ParamByName('PRECO_UNITARIO').AsCurrency := Item.PrecoUnitario;
        Consulta.ParamByName('VALOR_TOTAL').AsCurrency := Item.ValorTotal;
        Consulta.Open;
        Item.ID := Consulta.FieldByName('ID').AsInteger;
        Consulta.Close;
      end;

      FConnection.Commit;
    finally
      Consulta.Free;
    end;
  except
    FConnection.Rollback;
    raise;
  end;
end;

procedure TNegociacaoRepository.Excluir(const AID: Integer);
var
  Consulta: TFDQuery;
begin
  Consulta := CriarQuery;
  try
    Consulta.SQL.Text := 'DELETE FROM NEGOCIACAO WHERE ID = :ID';
    Consulta.ParamByName('ID').AsInteger := AID;
    Consulta.ExecSQL;
  finally
    Consulta.Free;
  end;
end;

function TNegociacaoRepository.ObterPorId(const AID: Integer): TNegociacao;
var
  Consulta: TFDQuery;
begin
  Result := nil;
  Consulta := CriarQuery;
  try
    Consulta.SQL.Text :=
      'SELECT N.ID, N.ID_PRODUTOR, P.NOME AS PRODUTOR_NOME, P.CPF_CNPJ AS PRODUTOR_DOC, ' +
      '       N.ID_DISTRIBUIDOR, D.NOME AS DISTRIBUIDOR_NOME, D.CNPJ AS DISTRIBUIDOR_CNPJ, ' +
      '       N.STATUS, N.VALOR_TOTAL, N.DATA_CADASTRO, N.DATA_APROVACAO, ' +
      '       N.DATA_CONCLUSAO, N.DATA_CANCELAMENTO ' +
      'FROM NEGOCIACAO N ' +
      'INNER JOIN PRODUTOR P ON (P.ID = N.ID_PRODUTOR) ' +
      'INNER JOIN DISTRIBUIDOR D ON (D.ID = N.ID_DISTRIBUIDOR) ' +
      'WHERE N.ID = :ID';
    Consulta.ParamByName('ID').AsInteger := AID;
    Consulta.Open;

    if not Consulta.IsEmpty then
    begin
      Result := TNegociacao.Create;
      Result.ID := Consulta.FieldByName('ID').AsInteger;
      Result.IDProdutor := Consulta.FieldByName('ID_PRODUTOR').AsInteger;
      Result.NomeProdutor := Consulta.FieldByName('PRODUTOR_NOME').AsString;
      Result.CPFCnpjProdutor := Consulta.FieldByName('PRODUTOR_DOC').AsString;
      Result.IDDistribuidor := Consulta.FieldByName('ID_DISTRIBUIDOR').AsInteger;
      Result.NomeDistribuidor := Consulta.FieldByName('DISTRIBUIDOR_NOME').AsString;
      Result.CNPJDistribuidor := Consulta.FieldByName('DISTRIBUIDOR_CNPJ').AsString;
      Result.Status := StringToStatusNegociacao(Consulta.FieldByName('STATUS').AsString);
      Result.ValorTotal := Consulta.FieldByName('VALOR_TOTAL').AsCurrency;
      Result.DataCadastro := Consulta.FieldByName('DATA_CADASTRO').AsDateTime;
      Result.DataAprovacao := Consulta.FieldByName('DATA_APROVACAO').AsDateTime;
      Result.DataConclusao := Consulta.FieldByName('DATA_CONCLUSAO').AsDateTime;
      Result.DataCancelamento := Consulta.FieldByName('DATA_CANCELAMENTO').AsDateTime;

      CarregarItens(Result);
    end;
  finally
    Consulta.Free;
  end;
end;

procedure TNegociacaoRepository.CarregarItens(ANegociacao: TNegociacao);
var
  Consulta: TFDQuery;
  Item: TNegociacaoItem;
begin
  if not Assigned(ANegociacao) or (ANegociacao.ID <= 0) then
    Exit;

  ANegociacao.Itens.Clear;
  Consulta := CriarQuery;
  try
    Consulta.SQL.Text :=
      'SELECT I.ID, I.ID_NEGOCIACAO, I.ID_PRODUTO, P.NOME AS PRODUTO_NOME, ' +
      '       I.QUANTIDADE, I.PRECO_UNITARIO, I.VALOR_TOTAL ' +
      'FROM NEGOCIACAO_ITEM I ' +
      'INNER JOIN PRODUTO P ON (P.ID = I.ID_PRODUTO) ' +
      'WHERE I.ID_NEGOCIACAO = :ID_NEGOCIACAO ' +
      'ORDER BY I.ID';
    Consulta.ParamByName('ID_NEGOCIACAO').AsInteger := ANegociacao.ID;
    Consulta.Open;

    while not Consulta.Eof do
    begin
      Item := TNegociacaoItem.Create;
      Item.ID := Consulta.FieldByName('ID').AsInteger;
      Item.IDNegociacao := Consulta.FieldByName('ID_NEGOCIACAO').AsInteger;
      Item.IDProduto := Consulta.FieldByName('ID_PRODUTO').AsInteger;
      Item.NomeProduto := Consulta.FieldByName('PRODUTO_NOME').AsString;
      Item.Quantidade := Consulta.FieldByName('QUANTIDADE').AsFloat;
      Item.PrecoUnitario := Consulta.FieldByName('PRECO_UNITARIO').AsCurrency;
      Item.ValorTotal := Consulta.FieldByName('VALOR_TOTAL').AsCurrency;
      ANegociacao.Itens.Add(Item);
      Consulta.Next;
    end;
  finally
    Consulta.Free;
  end;
end;

procedure TNegociacaoRepository.AtualizarStatus(const AID: Integer; const AStatus: TStatusNegociacao; const AData: TDateTime);
var
  Consulta: TFDQuery;
  Sql: string;
begin
  Consulta := CriarQuery;
  try
    Sql := 'UPDATE NEGOCIACAO SET STATUS = :STATUS ';
    case AStatus of
      snAprovada:  Sql := Sql + ', DATA_APROVACAO = :DATA ';
      snConcluida: Sql := Sql + ', DATA_CONCLUSAO = :DATA ';
      snCancelada: Sql := Sql + ', DATA_CANCELAMENTO = :DATA ';
    end;
    Sql := Sql + 'WHERE ID = :ID';

    Consulta.SQL.Text := Sql;
    Consulta.ParamByName('STATUS').AsString := AStatus.AsString;
    Consulta.ParamByName('ID').AsInteger := AID;
    if AStatus in [snAprovada, snConcluida, snCancelada] then
      Consulta.ParamByName('DATA').AsDateTime := AData;

    Consulta.ExecSQL;
  finally
    Consulta.Free;
  end;
end;

function TNegociacaoRepository.ObterTotalAprovado(const AIDProdutor, AIDDistribuidor: Integer; const AIDDesconsiderar: Integer): Currency;
var
  Consulta: TFDQuery;
begin
  Result := 0.0;
  Consulta := CriarQuery;
  try
    Consulta.SQL.Text :=
      'SELECT COALESCE(SUM(VALOR_TOTAL), 0) AS TOTAL ' +
      'FROM NEGOCIACAO ' +
      'WHERE ID_PRODUTOR = :ID_PROD ' +
      '  AND ID_DISTRIBUIDOR = :ID_DIST ' +
      '  AND STATUS = ''APROVADA'' ';

    if AIDDesconsiderar > 0 then
      Consulta.SQL.Add('  AND ID <> :ID_DESC');

    Consulta.ParamByName('ID_PROD').AsInteger := AIDProdutor;
    Consulta.ParamByName('ID_DIST').AsInteger := AIDDistribuidor;
    if AIDDesconsiderar > 0 then
      Consulta.ParamByName('ID_DESC').AsInteger := AIDDesconsiderar;

    Consulta.Open;
    if not Consulta.IsEmpty then
      Result := Consulta.FieldByName('TOTAL').AsCurrency;
  finally
    Consulta.Free;
  end;
end;

function TNegociacaoRepository.Consultar(const AIDProdutor, AIDDistribuidor: Integer; const AStatus: string): TObjectList<TNegociacao>;
var
  Consulta: TFDQuery;
  Item: TNegociacao;
begin
  Result := TObjectList<TNegociacao>.Create(True);
  Consulta := CriarQuery;
  try
    Consulta.SQL.Text :=
      'SELECT N.ID, N.ID_PRODUTOR, P.NOME AS PRODUTOR_NOME, P.CPF_CNPJ AS PRODUTOR_DOC, ' +
      '       N.ID_DISTRIBUIDOR, D.NOME AS DISTRIBUIDOR_NOME, D.CNPJ AS DISTRIBUIDOR_CNPJ, ' +
      '       N.STATUS, N.VALOR_TOTAL, N.DATA_CADASTRO, N.DATA_APROVACAO, ' +
      '       N.DATA_CONCLUSAO, N.DATA_CANCELAMENTO ' +
      'FROM NEGOCIACAO N ' +
      'INNER JOIN PRODUTOR P ON (P.ID = N.ID_PRODUTOR) ' +
      'INNER JOIN DISTRIBUIDOR D ON (D.ID = N.ID_DISTRIBUIDOR) ' +
      'WHERE 1=1 ';

    if AIDProdutor > 0 then
      Consulta.SQL.Add('  AND N.ID_PRODUTOR = :ID_PRODUTOR');

    if AIDDistribuidor > 0 then
      Consulta.SQL.Add('  AND N.ID_DISTRIBUIDOR = :ID_DISTRIBUIDOR');

    if (AStatus <> '') and (UpperCase(AStatus) <> 'TODOS') then
      Consulta.SQL.Add('  AND N.STATUS = :STATUS');

    Consulta.SQL.Add('ORDER BY N.ID');

    if AIDProdutor > 0 then
      Consulta.ParamByName('ID_PRODUTOR').AsInteger := AIDProdutor;

    if AIDDistribuidor > 0 then
      Consulta.ParamByName('ID_DISTRIBUIDOR').AsInteger := AIDDistribuidor;

    if (AStatus <> '') and (UpperCase(AStatus) <> 'TODOS') then
      Consulta.ParamByName('STATUS').AsString := UpperCase(AStatus);

    Consulta.Open;
    while not Consulta.Eof do
    begin
      Item := TNegociacao.Create;
      Item.ID := Consulta.FieldByName('ID').AsInteger;
      Item.IDProdutor := Consulta.FieldByName('ID_PRODUTOR').AsInteger;
      Item.NomeProdutor := Consulta.FieldByName('PRODUTOR_NOME').AsString;
      Item.CPFCnpjProdutor := Consulta.FieldByName('PRODUTOR_DOC').AsString;
      Item.IDDistribuidor := Consulta.FieldByName('ID_DISTRIBUIDOR').AsInteger;
      Item.NomeDistribuidor := Consulta.FieldByName('DISTRIBUIDOR_NOME').AsString;
      Item.CNPJDistribuidor := Consulta.FieldByName('DISTRIBUIDOR_CNPJ').AsString;
      Item.Status := StringToStatusNegociacao(Consulta.FieldByName('STATUS').AsString);
      Item.ValorTotal := Consulta.FieldByName('VALOR_TOTAL').AsCurrency;
      Item.DataCadastro := Consulta.FieldByName('DATA_CADASTRO').AsDateTime;
      Item.DataAprovacao := Consulta.FieldByName('DATA_APROVACAO').AsDateTime;
      Item.DataConclusao := Consulta.FieldByName('DATA_CONCLUSAO').AsDateTime;
      Item.DataCancelamento := Consulta.FieldByName('DATA_CANCELAMENTO').AsDateTime;

      Result.Add(Item);
      Consulta.Next;
    end;
  finally
    Consulta.Free;
  end;
end;

function TNegociacaoRepository.ObterTotaisDashboard: TDashboardTotais;
var
  Consulta: TFDQuery;
begin
  Result := Default(TDashboardTotais);
  Consulta := CriarQuery;
  try
    Consulta.SQL.Text :=
      'SELECT ' +
      '  COUNT(*) AS TOTAL, ' +
      '  SUM(CASE WHEN STATUS = ''PENDENTE'' THEN 1 ELSE 0 END) AS PENDENTES, ' +
      '  SUM(CASE WHEN STATUS = ''APROVADA'' THEN 1 ELSE 0 END) AS APROVADAS, ' +
      '  SUM(CASE WHEN STATUS = ''CONCLUIDA'' THEN 1 ELSE 0 END) AS CONCLUIDAS, ' +
      '  SUM(CASE WHEN STATUS = ''CANCELADA'' THEN 1 ELSE 0 END) AS CANCELADAS, ' +
      '  SUM(CASE WHEN STATUS IN (''APROVADA'', ''CONCLUIDA'') THEN VALOR_TOTAL ELSE 0 END) AS VOLUME ' +
      'FROM NEGOCIACAO';
    Consulta.Open;
    if not Consulta.IsEmpty then
    begin
      Result.TotalNegociacoes := Consulta.FieldByName('TOTAL').AsInteger;
      Result.TotalPendentes := Consulta.FieldByName('PENDENTES').AsInteger;
      Result.TotalAprovadas := Consulta.FieldByName('APROVADAS').AsInteger;
      Result.TotalConcluidas := Consulta.FieldByName('CONCLUIDAS').AsInteger;
      Result.TotalCanceladas := Consulta.FieldByName('CANCELADAS').AsInteger;
      Result.VolumeFinanceiro := Consulta.FieldByName('VOLUME').AsCurrency;
    end;
  finally
    Consulta.Free;
  end;
end;

function TNegociacaoRepository.ListarRecentes(const ALimite: Integer): TObjectList<TNegociacao>;
var
  Consulta: TFDQuery;
  Negociacao: TNegociacao;
begin
  Result := TObjectList<TNegociacao>.Create(True);
  try
    Consulta := CriarQuery;
    try
      Consulta.SQL.Text :=
        Format(
          'SELECT FIRST %d ' +
          '  N.ID, N.ID_PRODUTOR, N.ID_DISTRIBUIDOR, N.STATUS, N.VALOR_TOTAL, ' +
          '  N.DATA_CADASTRO, N.DATA_APROVACAO, N.DATA_CONCLUSAO, N.DATA_CANCELAMENTO, ' +
          '  P.NOME AS PRODUTOR_NOME, P.CPF_CNPJ AS PRODUTOR_DOC, ' +
          '  D.NOME AS DISTRIBUIDOR_NOME, D.CNPJ AS DISTRIBUIDOR_CNPJ ' +
          'FROM NEGOCIACAO N ' +
          'LEFT JOIN PRODUTOR P ON P.ID = N.ID_PRODUTOR ' +
          'LEFT JOIN DISTRIBUIDOR D ON D.ID = N.ID_DISTRIBUIDOR ' +
          'ORDER BY N.ID DESC', [ALimite]);
      Consulta.Open;
      while not Consulta.Eof do
      begin
        Negociacao := TNegociacao.Create;
        Negociacao.ID := Consulta.FieldByName('ID').AsInteger;
        Negociacao.IDProdutor := Consulta.FieldByName('ID_PRODUTOR').AsInteger;
        Negociacao.NomeProdutor := Consulta.FieldByName('PRODUTOR_NOME').AsString;
        Negociacao.CPFCnpjProdutor := Consulta.FieldByName('PRODUTOR_DOC').AsString;
        Negociacao.IDDistribuidor := Consulta.FieldByName('ID_DISTRIBUIDOR').AsInteger;
        Negociacao.NomeDistribuidor := Consulta.FieldByName('DISTRIBUIDOR_NOME').AsString;
        Negociacao.CNPJDistribuidor := Consulta.FieldByName('DISTRIBUIDOR_CNPJ').AsString;
        Negociacao.Status := StringToStatusNegociacao(Consulta.FieldByName('STATUS').AsString);
        Negociacao.ValorTotal := Consulta.FieldByName('VALOR_TOTAL').AsCurrency;
        Negociacao.DataCadastro := Consulta.FieldByName('DATA_CADASTRO').AsDateTime;
        if not Consulta.FieldByName('DATA_APROVACAO').IsNull then
          Negociacao.DataAprovacao := Consulta.FieldByName('DATA_APROVACAO').AsDateTime;
        if not Consulta.FieldByName('DATA_CONCLUSAO').IsNull then
          Negociacao.DataConclusao := Consulta.FieldByName('DATA_CONCLUSAO').AsDateTime;
        if not Consulta.FieldByName('DATA_CANCELAMENTO').IsNull then
          Negociacao.DataCancelamento := Consulta.FieldByName('DATA_CANCELAMENTO').AsDateTime;

        Result.Add(Negociacao);
        Consulta.Next;
      end;
    finally
      Consulta.Free;
    end;
  except
    Result.Free;
    raise;
  end;
end;

end.
