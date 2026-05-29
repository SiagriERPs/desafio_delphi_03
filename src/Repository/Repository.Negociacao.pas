unit Repository.Negociacao;

{ Repositorio de NEGOCIACAO e ITEM_NEGOCIACAO com acesso FireDAC }

interface

uses
  System.Generics.Collections,
  System.SysUtils,
  FireDAC.Comp.Client,
  Model.Negociacao,
  Model.ItemNegociacao,
  Repository.Interfaces,
  Infra.Connection,
  Vcl.Dialogs;

type
  // Implementacao de IRepositorioNegociacao com FireDAC + Firebird
  TRepositorioNegociacao = class(TInterfacedObject, IRepositorioNegociacao)
  private
    // Carrega os itens de uma negociacao (chamado apos BuscarPorId)
    procedure CarregarItens(const ANegociacao: TNegociacao);
    // Persiste todos os itens (exclui + reinsere)
    procedure SalvarItens(const ANegociacao: TNegociacao);
    // Exclui todos os itens de uma negociacao
    procedure ExcluirItens(const AIdentificadorNegociacao: Integer);
  public
    function BuscarPorId(const AIdentificador: Integer): TNegociacao;
    function BuscarTodos: TObjectList<TNegociacao>;
    function BuscarPorFiltro(const ACodigoProdutor, ACodigoDistribuidor: Integer;
      const AStatus: string; const ADataInicio, ADataFim: TDate): TObjectList<TNegociacao>;
    procedure Salvar(const ANegociacao: TNegociacao);
    procedure Excluir(const AIdentificador: Integer);
    procedure AlterarStatus(const AIdentificador: Integer; const AStatus: TStatusNegociacao;
      const AData: TDate; const AStatusAtual: TStatusNegociacao = stPendente);
    function ObterTotalAprovadoProdutor(const ACodigoProdutor, ACodigoDistribuidor: Integer): Currency;
    function BuscarCodigosNegociacao: TList<Integer>;
  end;

implementation

uses
  FireDAC.Stan.Param,
  uGeradorConsulta,
  uMapeador;

{ TRepositorioNegociacao }

const
  CAMPOS_NEGOCIACAO: array[0..10] of string = (
    'N.ID AS Identificador',
    'N.PRODUTOR_ID AS CodigoProdutor',
    'P.NOME AS NomeProdutor',
    'N.DISTRIBUIDOR_ID AS CodigoDistribuidor',
    'D.NOME AS NomeDistribuidor',
    'N.STATUS AS Status',
    'N.DATA_CADASTRO AS DataCadastro',
    'N.DATA_APROVACAO AS DataAprovacao',
    'N.DATA_CONCLUSAO AS DataConclusao',
    'N.DATA_CANCELAMENTO AS DataCancelamento',
    'N.VALOR_TOTAL AS ValorTotal'
  );

procedure TRepositorioNegociacao.CarregarItens(const ANegociacao: TNegociacao);
begin
  var LLista := TRepositorioORM<TItemNegociacao>.Consulta([
    'I.ID AS Identificador',
    'I.NEGOCIACAO_ID AS CodigoNegociacao',
    'I.PRODUTO_ID AS CodigoProduto',
    'P.NOME AS NomeProduto',
    'I.QUANTIDADE AS Quantidade',
    'I.PRECO_UNITARIO AS PrecoUnitario',
    'I.VALOR_TOTAL AS ValorTotal'
  ], 'I')
    .Join('INNER', 'PRODUTO P', 'I.PRODUTO_ID', 'P.ID')
    .Where('I.NEGOCIACAO_ID = :NEGOCIACAO_ID')
    .Param('NEGOCIACAO_ID', ANegociacao.Identificador)
    .OrderBy('I.ID')
    .ToList;

  ANegociacao.Itens.Clear;
  try
    while LLista.Count > 0 do
    begin
      var LItem := LLista.Extract(LLista.First);
      LItem.Calcular;
      ANegociacao.Itens.Add(LItem);
    end;
  finally
    LLista.Free;
  end;
end;

procedure TRepositorioNegociacao.ExcluirItens(const AIdentificadorNegociacao: Integer);
begin
  TRepositorioORM<TItemNegociacao>.Exclusao
    .Where('NEGOCIACAO_ID = :NEGOCIACAO_ID')
    .Param('NEGOCIACAO_ID', AIdentificadorNegociacao)
    .Executar;
end;

procedure TRepositorioNegociacao.SalvarItens(const ANegociacao: TNegociacao);
begin
  ExcluirItens(ANegociacao.Identificador);
  var LQuery := TFDQuery.Create(nil);
  try
    LQuery.Connection := TConexao.ObterBancoDados;

    for var LItem in ANegociacao.Itens do
    begin
      LItem.Calcular;
      LItem.CodigoNegociacao := ANegociacao.Identificador;
      LQuery.SQL.Text := TGeradorConsulta.GerarInsert<TItemNegociacao>;
      TGeradorConsulta.VincularParametros<TItemNegociacao>(LQuery, LItem, False);
      LQuery.Open;
      LItem.Identificador := LQuery.FieldByName('ID').AsInteger;
    end;
  finally
    LQuery.Free;
  end;
end;

function TRepositorioNegociacao.BuscarPorId(const AIdentificador: Integer): TNegociacao;
var
  LQuery: TFDQuery;
begin
  LQuery := TFDQuery.Create(nil);
  try
    LQuery.Connection := TConexao.ObterBancoDados;
    TRepositorioORM<TNegociacao>.Consulta(CAMPOS_NEGOCIACAO, 'N')
      .Join('INNER', 'PRODUTOR P', 'N.PRODUTOR_ID', 'P.ID')
      .Join('INNER', 'DISTRIBUIDOR D', 'N.DISTRIBUIDOR_ID', 'D.ID')
      .Where('N.ID = :ID')
      .Param('ID', AIdentificador)
      .Open(LQuery);
    LQuery.Open;
    if LQuery.EOF then
      Exit(nil);
    Result := TMapeador.MapearDoBanco<TNegociacao>(LQuery);
    Result.Status := StatusDeCaractere(LQuery.FieldByName('STATUS').AsString[1]);
    CarregarItens(Result);
  finally
    LQuery.Free;
  end;
end;

function TRepositorioNegociacao.BuscarTodos: TObjectList<TNegociacao>;
var
  LQuery: TFDQuery;
begin
  Result := TObjectList<TNegociacao>.Create(True);
  LQuery := TFDQuery.Create(nil);
  try
    LQuery.Connection := TConexao.ObterBancoDados;
    TRepositorioORM<TNegociacao>.Consulta(CAMPOS_NEGOCIACAO, 'N')
      .Join('INNER', 'PRODUTOR P', 'N.PRODUTOR_ID', 'P.ID')
      .Join('INNER', 'DISTRIBUIDOR D', 'N.DISTRIBUIDOR_ID', 'D.ID')
      .OrderBy('N.DATA_CADASTRO DESC, N.ID DESC')
      .Open(LQuery);
    LQuery.Open;

    while not LQuery.EOF do
    begin
      var LNeg := TMapeador.MapearDoBanco<TNegociacao>(LQuery);
      LNeg.Status := StatusDeCaractere(LQuery.FieldByName('STATUS').AsString[1]);
      Result.Add(LNeg);
      LQuery.Next;
    end;
  finally
    LQuery.Free;
  end;
end;

function TRepositorioNegociacao.BuscarPorFiltro(const ACodigoProdutor, ACodigoDistribuidor: Integer;
  const AStatus: string; const ADataInicio, ADataFim: TDate): TObjectList<TNegociacao>;
var
  LQuery: TFDQuery;
begin
  Result := TObjectList<TNegociacao>.Create(True);
  LQuery := TFDQuery.Create(nil);
  try
    LQuery.Connection := TConexao.ObterBancoDados;
    var LBuilder := TRepositorioORM<TNegociacao>.Consulta(CAMPOS_NEGOCIACAO, 'N')
      .Join('INNER', 'PRODUTOR P', 'N.PRODUTOR_ID', 'P.ID')
      .Join('INNER', 'DISTRIBUIDOR D', 'N.DISTRIBUIDOR_ID', 'D.ID');

    if ACodigoProdutor > 0 then
      LBuilder.Where('N.PRODUTOR_ID = :PRODUTOR_ID').Param('PRODUTOR_ID', ACodigoProdutor);
    if ACodigoDistribuidor > 0 then
      LBuilder.Where('N.DISTRIBUIDOR_ID = :DISTRIBUIDOR_ID').Param('DISTRIBUIDOR_ID', ACodigoDistribuidor);
    if AStatus <> '' then
      LBuilder.Where('N.STATUS = :STATUS').Param('STATUS', AStatus);
    if ADataInicio > 0 then
      LBuilder.Where('N.DATA_CADASTRO >= :DATA_INICIO').Param('DATA_INICIO', ADataInicio);
    if ADataFim > 0 then
      LBuilder.Where('N.DATA_CADASTRO <= :DATA_FIM').Param('DATA_FIM', ADataFim);

    LBuilder.OrderBy('N.DATA_CADASTRO DESC, N.ID DESC').Open(LQuery);
    LQuery.Open;

    while not LQuery.EOF do
    begin
      var LNeg := TMapeador.MapearDoBanco<TNegociacao>(LQuery);
      LNeg.Status := StatusDeCaractere(LQuery.FieldByName('STATUS').AsString[1]);
      Result.Add(LNeg);
      LQuery.Next;
    end;
  finally
    LQuery.Free;
  end;
end;

procedure TRepositorioNegociacao.Salvar(const ANegociacao: TNegociacao);
begin
  var LQuery := TFDQuery.Create(nil);
  try
    LQuery.Connection := TConexao.ObterBancoDados;

    TConexao.IniciarTransacao;
    try
      if ANegociacao.Identificador = 0 then
      begin
        LQuery.SQL.Text := TGeradorConsulta.GerarInsert<TNegociacao>;
        TGeradorConsulta.VincularParametros<TNegociacao>(LQuery, ANegociacao, False);
        LQuery.Open;
        ANegociacao.Identificador := TGeradorConsulta.LerIdGerado(LQuery);
      end
      else
      begin
        TRepositorioORM<TNegociacao>.Atualizacao
          .SetField('PRODUTOR_ID', ANegociacao.CodigoProdutor)
          .SetField('DISTRIBUIDOR_ID', ANegociacao.CodigoDistribuidor)
          .SetField('VALOR_TOTAL', ANegociacao.ValorTotal)
          .Where('ID = :ID')
          .Param('ID', ANegociacao.Identificador)
          .Preparar(LQuery);
        LQuery.ExecSQL;
      end;

      SalvarItens(ANegociacao);
      TConexao.Confirmar;
    except
      TConexao.Reverter;
      raise;
    end;
  finally
    LQuery.Free;
  end;
end;

procedure TRepositorioNegociacao.Excluir(const AIdentificador: Integer);
begin
  var LQuery := TFDQuery.Create(nil);
  try
    LQuery.Connection := TConexao.ObterBancoDados;

    TRepositorioORM<TNegociacao>.Consulta(['STATUS'], '')
      .Where('ID = :ID')
      .Param('ID', AIdentificador)
      .Open(LQuery);
    LQuery.Open;
    if not LQuery.EOF then
      if StatusDeCaractere(LQuery.FieldByName('STATUS').AsString[1]) = stConcluida then
        raise EArgumentException.Create(
          'Nao e possivel excluir uma negociacao concluida.');

    LQuery.Close;
    TRepositorioORM<TNegociacao>.Exclusao
      .Where('ID = :ID')
      .Param('ID', AIdentificador)
      .Preparar(LQuery);

    TConexao.IniciarTransacao;
    try
      ExcluirItens(AIdentificador);

      LQuery.ExecSQL;

      TConexao.Confirmar;
    except
      TConexao.Reverter;
      raise;
    end;
  finally
    LQuery.Free;
  end;
end;

procedure TRepositorioNegociacao.AlterarStatus(const AIdentificador: Integer;
  const AStatus: TStatusNegociacao; const AData: TDate;
  const AStatusAtual: TStatusNegociacao);
begin
  var LBuilder := TRepositorioORM<TNegociacao>.Atualizacao
    .SetField('STATUS', StatusParaCaractere(AStatus))
    .Where('ID = :ID AND STATUS = :STATUS_ATUAL')
    .Param('ID', AIdentificador)
    .Param('STATUS_ATUAL', StatusParaCaractere(AStatusAtual));

  if AData > 0 then
    case AStatus of
      stAprovada:  LBuilder.SetField('DATA_APROVACAO', AData);
      stConcluida: LBuilder.SetField('DATA_CONCLUSAO', AData);
      stCancelada: LBuilder.SetField('DATA_CANCELAMENTO', AData);
    end;

  var LQuery := TFDQuery.Create(nil);
  try
    LQuery.Connection := TConexao.ObterBancoDados;
    LBuilder.Preparar(LQuery);

    TConexao.IniciarTransacao;
    try
      LQuery.ExecSQL;
      if LQuery.RowsAffected = 0 then
        raise Exception.Create(
          'A negociacao foi modificada por outro usuario. Atualize e tente novamente.');
      TConexao.Confirmar;
    except
      TConexao.Reverter;
      raise;
    end;
  finally
    LQuery.Free;
  end;
end;

function TRepositorioNegociacao.BuscarCodigosNegociacao: TList<Integer>;
begin
  Result := TList<Integer>.Create;
  var LQuery := TFDQuery.Create(nil);
  try
    LQuery.Connection := TConexao.ObterBancoDados;
    TRepositorioORM<TNegociacao>.Consulta(['N.ID'], 'N')
      .OrderBy('N.ID')
      .Open(LQuery);
    LQuery.Open;
    while not LQuery.EOF do
    begin
      Result.Add(LQuery.FieldByName('ID').AsInteger);
      LQuery.Next;
    end;
  finally
    LQuery.Free;
  end;
end;

function TRepositorioNegociacao.ObterTotalAprovadoProdutor(
  const ACodigoProdutor, ACodigoDistribuidor: Integer): Currency;
begin
  Result := 0;
  var LQuery := TFDQuery.Create(nil);
  try
    LQuery.Connection := TConexao.ObterBancoDados;

    TRepositorioORM<TNegociacao>.Consulta(['COALESCE(SUM(VALOR_TOTAL), 0) AS TOTAL'])
      .Where('PRODUTOR_ID = :PRODUTOR_ID AND DISTRIBUIDOR_ID = :DISTRIBUIDOR_ID AND STATUS IN (:STATUS1, :STATUS2)')
      .Param('PRODUTOR_ID', ACodigoProdutor)
      .Param('DISTRIBUIDOR_ID', ACodigoDistribuidor)
      .Param('STATUS1', 'A')
      .Param('STATUS2', 'C')
      .Open(LQuery);

    LQuery.Open;

    if not LQuery.EOF then
      Result := LQuery.FieldByName('TOTAL').AsCurrency;
  finally
    LQuery.Free;
  end;
end;

end.
