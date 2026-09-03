unit Model.Repository.Negociacao;

interface

uses
  System.SysUtils,
  System.Generics.Collections,
  FireDAC.Comp.Client,
  FireDAC.Stan.Param,
  Data.DB,
  DAO.Conexao,
  Model.Entidade.Negociacao,
  Model.Entidade.NegociacaoItem,
  Model.Repository.Interfaces;

type
  TNegociacaoRepository = class(TInterfacedObject, INegociacaoRepository)
  private
    procedure GravarItens(const AIDNegociacao: Integer; AItens: TObjectList<TNegociacaoItem>);
    function ObterItens(const AIDNegociacao: Integer): TObjectList<TNegociacaoItem>;
  public
    function Inserir(ANegociacao: TNegociacao): Integer;
    procedure Atualizar(ANegociacao: TNegociacao);
    procedure AlterarStatus(const AID: Integer; const AStatus: TStatusNegociacao; const AData: TDateTime);
    function ObterPorId(const AID: Integer): TNegociacao;
    function ObterTotalComprometido(const AIDProdutor, AIDDistribuidor: Integer; const AExcluirIdNegociacao: Integer = 0): Double;
    function Consultar(const AIDProdutor, AIDDistribuidor: Integer; const AStatus: string; const ADataIni, ADataFim: TDateTime): TObjectList<TNegociacao>;
  end;

implementation

{ TNegociacaoRepository }

function TNegociacaoRepository.Inserir(ANegociacao: TNegociacao): Integer;
var
  vQry: TFDQuery;
begin
  TDAOConexao.ObterInstancia.IniciarTransacao;
  try
    vQry := TDAOConexao.ObterInstancia.CriarQuery;
    try
      vQry.SQL.Text := 'SELECT GEN_ID(GEN_NEGOCIACAO_ID, 1) AS NOVO_ID FROM RDB$DATABASE';
      vQry.Open;
      Result := vQry.FieldByName('NOVO_ID').AsInteger;
      ANegociacao.ID := Result;
      vQry.Close;

      vQry.SQL.Text :=
        'INSERT INTO NEGOCIACAO (' +
        '  ID, ID_PRODUTOR, ID_DISTRIBUIDOR, STATUS, VALOR_TOTAL, ' +
        '  DATA_CADASTRO, DATA_APROVACAO, DATA_CONCLUSAO, DATA_CANCELAMENTO' +
        ') VALUES (' +
        '  :ID, :ID_PRODUTOR, :ID_DISTRIBUIDOR, :STATUS, :VALOR_TOTAL, ' +
        '  :DATA_CADASTRO, :DATA_APROVACAO, :DATA_CONCLUSAO, :DATA_CANCELAMENTO' +
        ')';
      vQry.ParamByName('ID').AsInteger := ANegociacao.ID;
      vQry.ParamByName('ID_PRODUTOR').AsInteger := ANegociacao.IDProdutor;
      vQry.ParamByName('ID_DISTRIBUIDOR').AsInteger := ANegociacao.IDDistribuidor;
      vQry.ParamByName('STATUS').AsString := StatusNegociacaoToString(ANegociacao.Status);
      vQry.ParamByName('VALOR_TOTAL').AsFloat := ANegociacao.ValorTotal;
      vQry.ParamByName('DATA_CADASTRO').AsDateTime := ANegociacao.DataCadastro;

      if ANegociacao.DataAprovacao > 0 then
        vQry.ParamByName('DATA_APROVACAO').AsDateTime := ANegociacao.DataAprovacao
      else
        vQry.ParamByName('DATA_APROVACAO').Clear;

      if ANegociacao.DataConclusao > 0 then
        vQry.ParamByName('DATA_CONCLUSAO').AsDateTime := ANegociacao.DataConclusao
      else
        vQry.ParamByName('DATA_CONCLUSAO').Clear;

      if ANegociacao.DataCancelamento > 0 then
        vQry.ParamByName('DATA_CANCELAMENTO').AsDateTime := ANegociacao.DataCancelamento
      else
        vQry.ParamByName('DATA_CANCELAMENTO').Clear;

      vQry.ExecSQL;
    finally
      vQry.Free;
    end;

    GravarItens(ANegociacao.ID, ANegociacao.Itens);
    TDAOConexao.ObterInstancia.ConfirmarTransacao;
  except
    TDAOConexao.ObterInstancia.CancelarTransacao;
    raise;
  end;
end;

procedure TNegociacaoRepository.Atualizar(ANegociacao: TNegociacao);
var
  vQry: TFDQuery;
begin
  TDAOConexao.ObterInstancia.IniciarTransacao;
  try
    vQry := TDAOConexao.ObterInstancia.CriarQuery;
    try
      vQry.SQL.Text :=
        'UPDATE NEGOCIACAO SET ' +
        '  ID_PRODUTOR = :ID_PRODUTOR, ' +
        '  ID_DISTRIBUIDOR = :ID_DISTRIBUIDOR, ' +
        '  STATUS = :STATUS, ' +
        '  VALOR_TOTAL = :VALOR_TOTAL, ' +
        '  DATA_APROVACAO = :DATA_APROVACAO, ' +
        '  DATA_CONCLUSAO = :DATA_CONCLUSAO, ' +
        '  DATA_CANCELAMENTO = :DATA_CANCELAMENTO ' +
        'WHERE ID = :ID';
      vQry.ParamByName('ID').AsInteger := ANegociacao.ID;
      vQry.ParamByName('ID_PRODUTOR').AsInteger := ANegociacao.IDProdutor;
      vQry.ParamByName('ID_DISTRIBUIDOR').AsInteger := ANegociacao.IDDistribuidor;
      vQry.ParamByName('STATUS').AsString := StatusNegociacaoToString(ANegociacao.Status);
      vQry.ParamByName('VALOR_TOTAL').AsFloat := ANegociacao.ValorTotal;

      if ANegociacao.DataAprovacao > 0 then
        vQry.ParamByName('DATA_APROVACAO').AsDateTime := ANegociacao.DataAprovacao
      else
        vQry.ParamByName('DATA_APROVACAO').Clear;

      if ANegociacao.DataConclusao > 0 then
        vQry.ParamByName('DATA_CONCLUSAO').AsDateTime := ANegociacao.DataConclusao
      else
        vQry.ParamByName('DATA_CONCLUSAO').Clear;

      if ANegociacao.DataCancelamento > 0 then
        vQry.ParamByName('DATA_CANCELAMENTO').AsDateTime := ANegociacao.DataCancelamento
      else
        vQry.ParamByName('DATA_CANCELAMENTO').Clear;

      vQry.ExecSQL;
    finally
      vQry.Free;
    end;

    GravarItens(ANegociacao.ID, ANegociacao.Itens);
    TDAOConexao.ObterInstancia.ConfirmarTransacao;
  except
    TDAOConexao.ObterInstancia.CancelarTransacao;
    raise;
  end;
end;

procedure TNegociacaoRepository.AlterarStatus(const AID: Integer; const AStatus: TStatusNegociacao; const AData: TDateTime);
var
  vQry: TFDQuery;
  vCampoData: string;
begin
  case AStatus of
    snAprovada: vCampoData := ', DATA_APROVACAO = :DATA_EVENTO';
    snConcluida: vCampoData := ', DATA_CONCLUSAO = :DATA_EVENTO';
    snCancelada: vCampoData := ', DATA_CANCELAMENTO = :DATA_EVENTO';
  else
    vCampoData := '';
  end;

  TDAOConexao.ObterInstancia.IniciarTransacao;
  try
    vQry := TDAOConexao.ObterInstancia.CriarQuery;
    try
      vQry.SQL.Text := 'UPDATE NEGOCIACAO SET STATUS = :STATUS ' + vCampoData + ' WHERE ID = :ID';
      vQry.ParamByName('STATUS').AsString := StatusNegociacaoToString(AStatus);
      vQry.ParamByName('ID').AsInteger := AID;
      if vCampoData <> '' then
        vQry.ParamByName('DATA_EVENTO').AsDateTime := AData;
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

procedure TNegociacaoRepository.GravarItens(const AIDNegociacao: Integer; AItens: TObjectList<TNegociacaoItem>);
var
  vQry: TFDQuery;
  i: Integer;
begin
  vQry := TDAOConexao.ObterInstancia.CriarQuery;
  try
    vQry.SQL.Text := 'DELETE FROM NEGOCIACAO_ITEM WHERE ID_NEGOCIACAO = :ID_NEGOCIACAO';
    vQry.ParamByName('ID_NEGOCIACAO').AsInteger := AIDNegociacao;
    vQry.ExecSQL;

    if Assigned(AItens) then
    begin
      for i := 0 to AItens.Count - 1 do
      begin
        vQry.SQL.Text :=
          'INSERT INTO NEGOCIACAO_ITEM (' +
          '  ID, ID_NEGOCIACAO, ID_PRODUTO, QUANTIDADE, PRECO_UNITARIO, VALOR_TOTAL' +
          ') VALUES (' +
          '  GEN_ID(GEN_NEGOCIACAO_ITEM_ID, 1), :ID_NEGOCIACAO, :ID_PRODUTO, :QUANTIDADE, :PRECO_UNITARIO, :VALOR_TOTAL' +
          ')';
        vQry.ParamByName('ID_NEGOCIACAO').AsInteger := AIDNegociacao;
        vQry.ParamByName('ID_PRODUTO').AsInteger := AItens[i].IDProduto;
        vQry.ParamByName('QUANTIDADE').AsFloat := AItens[i].Quantidade;
        vQry.ParamByName('PRECO_UNITARIO').AsFloat := AItens[i].PrecoUnitario;
        vQry.ParamByName('VALOR_TOTAL').AsFloat := AItens[i].ValorTotal;
        vQry.ExecSQL;
      end;
    end;
  finally
    vQry.Free;
  end;
end;

function TNegociacaoRepository.ObterItens(const AIDNegociacao: Integer): TObjectList<TNegociacaoItem>;
var
  vQry: TFDQuery;
  vItem: TNegociacaoItem;
begin
  Result := TObjectList<TNegociacaoItem>.Create(True);
  vQry := TDAOConexao.ObterInstancia.CriarQuery;
  try
    vQry.SQL.Text :=
      'SELECT NI.ID, NI.ID_NEGOCIACAO, NI.ID_PRODUTO, P.NOME AS PRODUTO_NOME, ' +
      '       NI.QUANTIDADE, NI.PRECO_UNITARIO, NI.VALOR_TOTAL ' +
      'FROM NEGOCIACAO_ITEM NI ' +
      'INNER JOIN PRODUTO P ON P.ID = NI.ID_PRODUTO ' +
      'WHERE NI.ID_NEGOCIACAO = :ID_NEGOCIACAO ' +
      'ORDER BY NI.ID';
    vQry.ParamByName('ID_NEGOCIACAO').AsInteger := AIDNegociacao;
    vQry.Open;

    while not vQry.Eof do
    begin
      vItem := TNegociacaoItem.Create;
      vItem.ID := vQry.FieldByName('ID').AsInteger;
      vItem.IDNegociacao := vQry.FieldByName('ID_NEGOCIACAO').AsInteger;
      vItem.IDProduto := vQry.FieldByName('ID_PRODUTO').AsInteger;
      vItem.NomeProduto := vQry.FieldByName('PRODUTO_NOME').AsString;
      vItem.Quantidade := vQry.FieldByName('QUANTIDADE').AsFloat;
      vItem.PrecoUnitario := vQry.FieldByName('PRECO_UNITARIO').AsFloat;
      vItem.ValorTotal := vQry.FieldByName('VALOR_TOTAL').AsFloat;
      Result.Add(vItem);
      vQry.Next;
    end;
  finally
    vQry.Free;
  end;
end;

function TNegociacaoRepository.ObterPorId(const AID: Integer): TNegociacao;
var
  vQry: TFDQuery;
  vItens: TObjectList<TNegociacaoItem>;
  i: Integer;
begin
  Result := nil;
  vQry := TDAOConexao.ObterInstancia.CriarQuery;
  try
    vQry.SQL.Text :=
      'SELECT N.ID, N.ID_PRODUTOR, P.NOME AS PRODUTOR_NOME, P.CPF_CNPJ AS PRODUTOR_DOC, ' +
      '       N.ID_DISTRIBUIDOR, D.NOME AS DISTRIBUIDOR_NOME, D.CNPJ AS DISTRIBUIDOR_DOC, ' +
      '       N.STATUS, N.VALOR_TOTAL, N.DATA_CADASTRO, N.DATA_APROVACAO, ' +
      '       N.DATA_CONCLUSAO, N.DATA_CANCELAMENTO ' +
      'FROM NEGOCIACAO N ' +
      'INNER JOIN PRODUTOR P ON P.ID = N.ID_PRODUTOR ' +
      'INNER JOIN DISTRIBUIDOR D ON D.ID = N.ID_DISTRIBUIDOR ' +
      'WHERE N.ID = :ID';
    vQry.ParamByName('ID').AsInteger := AID;
    vQry.Open;

    if not vQry.IsEmpty then
    begin
      Result := TNegociacao.Create;
      Result.ID := vQry.FieldByName('ID').AsInteger;
      Result.IDProdutor := vQry.FieldByName('ID_PRODUTOR').AsInteger;
      Result.NomeProdutor := vQry.FieldByName('PRODUTOR_NOME').AsString;
      Result.CPFCNPJProdutor := vQry.FieldByName('PRODUTOR_DOC').AsString;
      Result.IDDistribuidor := vQry.FieldByName('ID_DISTRIBUIDOR').AsInteger;
      Result.NomeDistribuidor := vQry.FieldByName('DISTRIBUIDOR_NOME').AsString;
      Result.CNPJDistribuidor := vQry.FieldByName('DISTRIBUIDOR_DOC').AsString;
      Result.Status := StringToStatusNegociacao(vQry.FieldByName('STATUS').AsString);
      Result.ValorTotal := vQry.FieldByName('VALOR_TOTAL').AsFloat;
      Result.DataCadastro := vQry.FieldByName('DATA_CADASTRO').AsDateTime;
      Result.DataAprovacao := vQry.FieldByName('DATA_APROVACAO').AsDateTime;
      Result.DataConclusao := vQry.FieldByName('DATA_CONCLUSAO').AsDateTime;
      Result.DataCancelamento := vQry.FieldByName('DATA_CANCELAMENTO').AsDateTime;

      vItens := ObterItens(AID);
      try
        for i := 0 to vItens.Count - 1 do
          Result.Itens.Add(vItens[i]);
        vItens.OwnsObjects := False;
      finally
        vItens.Free;
      end;
    end;
  finally
    vQry.Free;
  end;
end;

function TNegociacaoRepository.ObterTotalComprometido(const AIDProdutor, AIDDistribuidor: Integer; const AExcluirIdNegociacao: Integer): Double;
var
  vQry: TFDQuery;
begin
  Result := 0.0;
  vQry := TDAOConexao.ObterInstancia.CriarQuery;
  try
    vQry.SQL.Text :=
      'SELECT COALESCE(SUM(VALOR_TOTAL), 0) AS TOTAL_APROVADO ' +
      'FROM NEGOCIACAO ' +
      'WHERE ID_PRODUTOR = :ID_PRODUTOR ' +
      '  AND ID_DISTRIBUIDOR = :ID_DISTRIBUIDOR ' +
      '  AND STATUS IN (''APROVADA'', ''CONCLUIDA'') ';

    if AExcluirIdNegociacao > 0 then
    begin
      vQry.SQL.Add('  AND ID <> :EXCLUIR_ID ');
      vQry.ParamByName('EXCLUIR_ID').AsInteger := AExcluirIdNegociacao;
    end;

    vQry.ParamByName('ID_PRODUTOR').AsInteger := AIDProdutor;
    vQry.ParamByName('ID_DISTRIBUIDOR').AsInteger := AIDDistribuidor;
    vQry.Open;

    if not vQry.IsEmpty then
      Result := vQry.FieldByName('TOTAL_APROVADO').AsFloat;
  finally
    vQry.Free;
  end;
end;

function TNegociacaoRepository.Consultar(const AIDProdutor, AIDDistribuidor: Integer; const AStatus: string; const ADataIni, ADataFim: TDateTime): TObjectList<TNegociacao>;
var
  vQry: TFDQuery;
  vItem: TNegociacao;
begin
  Result := TObjectList<TNegociacao>.Create(True);
  vQry := TDAOConexao.ObterInstancia.CriarQuery;
  try
    vQry.SQL.Text :=
      'SELECT N.ID, N.ID_PRODUTOR, P.NOME AS PRODUTOR_NOME, P.CPF_CNPJ AS PRODUTOR_DOC, ' +
      '       N.ID_DISTRIBUIDOR, D.NOME AS DISTRIBUIDOR_NOME, D.CNPJ AS DISTRIBUIDOR_DOC, ' +
      '       N.STATUS, N.VALOR_TOTAL, N.DATA_CADASTRO, N.DATA_APROVACAO, ' +
      '       N.DATA_CONCLUSAO, N.DATA_CANCELAMENTO ' +
      'FROM NEGOCIACAO N ' +
      'INNER JOIN PRODUTOR P ON P.ID = N.ID_PRODUTOR ' +
      'INNER JOIN DISTRIBUIDOR D ON D.ID = N.ID_DISTRIBUIDOR ' +
      'WHERE 1=1 ';

    if AIDProdutor > 0 then
    begin
      vQry.SQL.Add('  AND N.ID_PRODUTOR = :ID_PRODUTOR ');
      vQry.ParamByName('ID_PRODUTOR').AsInteger := AIDProdutor;
    end;

    if AIDDistribuidor > 0 then
    begin
      vQry.SQL.Add('  AND N.ID_DISTRIBUIDOR = :ID_DISTRIBUIDOR ');
      vQry.ParamByName('ID_DISTRIBUIDOR').AsInteger := AIDDistribuidor;
    end;

    if (Trim(AStatus) <> '') and (AStatus <> 'TODOS') then
    begin
      vQry.SQL.Add('  AND N.STATUS = :STATUS ');
      vQry.ParamByName('STATUS').AsString := AStatus;
    end;

    if ADataIni > 0 then
    begin
      vQry.SQL.Add('  AND N.DATA_CADASTRO >= :DATA_INI ');
      vQry.ParamByName('DATA_INI').AsDateTime := ADataIni;
    end;

    if ADataFim > 0 then
    begin
      vQry.SQL.Add('  AND N.DATA_CADASTRO <= :DATA_FIM ');
      vQry.ParamByName('DATA_FIM').AsDateTime := ADataFim;
    end;

    vQry.SQL.Add('ORDER BY N.ID DESC');
    vQry.Open;

    while not vQry.Eof do
    begin
      vItem := TNegociacao.Create;
      vItem.ID := vQry.FieldByName('ID').AsInteger;
      vItem.IDProdutor := vQry.FieldByName('ID_PRODUTOR').AsInteger;
      vItem.NomeProdutor := vQry.FieldByName('PRODUTOR_NOME').AsString;
      vItem.CPFCNPJProdutor := vQry.FieldByName('PRODUTOR_DOC').AsString;
      vItem.IDDistribuidor := vQry.FieldByName('ID_DISTRIBUIDOR').AsInteger;
      vItem.NomeDistribuidor := vQry.FieldByName('DISTRIBUIDOR_NOME').AsString;
      vItem.CNPJDistribuidor := vQry.FieldByName('DISTRIBUIDOR_DOC').AsString;
      vItem.Status := StringToStatusNegociacao(vQry.FieldByName('STATUS').AsString);
      vItem.ValorTotal := vQry.FieldByName('VALOR_TOTAL').AsFloat;
      vItem.DataCadastro := vQry.FieldByName('DATA_CADASTRO').AsDateTime;
      vItem.DataAprovacao := vQry.FieldByName('DATA_APROVACAO').AsDateTime;
      vItem.DataConclusao := vQry.FieldByName('DATA_CONCLUSAO').AsDateTime;
      vItem.DataCancelamento := vQry.FieldByName('DATA_CANCELAMENTO').AsDateTime;
      Result.Add(vItem);
      vQry.Next;
    end;
  finally
    vQry.Free;
  end;
end;

end.
