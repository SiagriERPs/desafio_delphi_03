unit Repository.Produtor;

{ Repositorio de PRODUTOR e LIMITE_CREDITO com acesso FireDAC }

interface

uses
  System.Generics.Collections,
  FireDAC.Comp.Client,
  Model.Produtor,
  Repository.Interfaces,
  Repository.Base,
  Infra.Connection;

type
  // Implementacao de IRepositorioProdutor com FireDAC + Firebird
  TRepositorioProdutor = class(TRepositorioBase<TProdutor>, IRepositorioProdutor)
  private
    // Carrega os limites de credito do produtor (chamado apos BuscarPorId/BuscarPorCpfCnpj)
    procedure CarregarLimites(const AProdutor: TProdutor);
  protected
    function ObterOrdenacao: string; override;
    procedure AposBuscarPorId(const AEntidade: TProdutor); override;
  public
    function BuscarPorCpfCnpj(const ACpfCnpj: string): TProdutor;
    procedure SalvarLimiteCredito(const AProdutor: TProdutor; const ALimite: TLimiteCredito);
    procedure ExcluirLimiteCredito(const AIdentificadorLimite: Integer);
    function ObterLimite(const ACodigoProdutor, ACodigoDistribuidor: Integer;
      const ABloquear: Boolean = False): Currency;
  end;

implementation

uses
  System.SysUtils,
  FireDAC.Stan.Param,
  uGeradorConsulta;

{ TRepositorioProdutor }

function TRepositorioProdutor.ObterOrdenacao: string;
begin
  Result := 'NOME';
end;

procedure TRepositorioProdutor.AposBuscarPorId(const AEntidade: TProdutor);
begin
  CarregarLimites(AEntidade);
end;

procedure TRepositorioProdutor.CarregarLimites(const AProdutor: TProdutor);
begin
  var LLista := TRepositorioORM<TLimiteCredito>.Consulta([
    'LC.ID AS Identificador',
    'LC.PRODUTOR_ID AS CodigoProdutor',
    'LC.DISTRIBUIDOR_ID AS CodigoDistribuidor',
    'D.NOME AS NomeDistribuidor',
    'LC.LIMITE AS Limite'
  ], 'LC')
    .Join('INNER', 'DISTRIBUIDOR D', 'LC.DISTRIBUIDOR_ID', 'D.ID')
    .Where('LC.PRODUTOR_ID = :PRODUTOR_ID')
    .Param('PRODUTOR_ID', AProdutor.Identificador)
    .OrderBy('D.NOME')
    .ToList;

  AProdutor.Limites.Clear;
  try
    while LLista.Count > 0 do
      AProdutor.Limites.Add(LLista.Extract(LLista.First));
  finally
    LLista.Free;
  end;
end;

function TRepositorioProdutor.BuscarPorCpfCnpj(const ACpfCnpj: string): TProdutor;
begin
  Result := TRepositorioORM<TProdutor>.Consulta
    .Where('CPF_CNPJ = :CPF_CNPJ')
    .Param('CPF_CNPJ', ACpfCnpj)
    .ToOne;

  if Assigned(Result) then
    CarregarLimites(Result);
end;

procedure TRepositorioProdutor.SalvarLimiteCredito(const AProdutor: TProdutor;
  const ALimite: TLimiteCredito);
begin
  ALimite.CodigoProdutor := AProdutor.Identificador;

  TConexao.IniciarTransacao;
  try
    var LExistente := TRepositorioORM<TLimiteCredito>.Consulta(['ID AS Identificador'])
      .Where('PRODUTOR_ID = :PRODUTOR_ID AND DISTRIBUIDOR_ID = :DISTRIBUIDOR_ID')
      .Param('PRODUTOR_ID', ALimite.CodigoProdutor)
      .Param('DISTRIBUIDOR_ID', ALimite.CodigoDistribuidor)
      .ToOne;

    if Assigned(LExistente) then
    begin
      ALimite.Identificador := LExistente.Identificador;
      var LQuery := TFDQuery.Create(nil);
      try
        LQuery.Connection := TConexao.ObterBancoDados;
        TRepositorioORM<TLimiteCredito>.Atualizacao
          .SetField('LIMITE', ALimite.Limite)
          .Where('ID = :ID')
          .Param('ID', ALimite.Identificador)
          .Preparar(LQuery);
        LQuery.ExecSQL;
      finally
        LQuery.Free;
      end;
      LExistente.Free;
    end
    else
    begin
      var LQuery := TFDQuery.Create(nil);
      try
        LQuery.Connection := TConexao.ObterBancoDados;
        LQuery.SQL.Text := TGeradorConsulta.GerarInsert<TLimiteCredito>;
        TGeradorConsulta.VincularParametros<TLimiteCredito>(LQuery, ALimite, False);
        LQuery.Open;
        ALimite.Identificador := TGeradorConsulta.LerIdGerado(LQuery);
      finally
        LQuery.Free;
      end;
    end;

    TConexao.Confirmar;
  except
    TConexao.Reverter;
    raise;
  end;
end;

procedure TRepositorioProdutor.ExcluirLimiteCredito(const AIdentificadorLimite: Integer);
begin
  var LQuery := TFDQuery.Create(nil);
  try
    LQuery.Connection := TConexao.ObterBancoDados;
    TRepositorioORM<TLimiteCredito>.Exclusao
      .Where('ID = :ID')
      .Param('ID', AIdentificadorLimite)
      .Preparar(LQuery);

    TConexao.IniciarTransacao;
    try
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

function TRepositorioProdutor.ObterLimite(const ACodigoProdutor,
  ACodigoDistribuidor: Integer; const ABloquear: Boolean): Currency;
begin
  Result := 0;
  var LQuery := TFDQuery.Create(nil);
  try
    LQuery.Connection := TConexao.ObterBancoDados;

    var LBuilder := TRepositorioORM<TLimiteCredito>.Consulta(['LIMITE'])
      .Where('PRODUTOR_ID = :PRODUTOR_ID AND DISTRIBUIDOR_ID = :DISTRIBUIDOR_ID')
      .Param('PRODUTOR_ID', ACodigoProdutor)
      .Param('DISTRIBUIDOR_ID', ACodigoDistribuidor);

    if ABloquear then
      LBuilder.ForUpdate;

    LBuilder.Open(LQuery);
    LQuery.Open;

    if not LQuery.EOF then
      Result := LQuery.FieldByName('LIMITE').AsCurrency;
  finally
    LQuery.Free;
  end;
end;

end.
