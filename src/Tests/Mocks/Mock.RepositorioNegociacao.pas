unit Mock.RepositorioNegociacao;

{ Mock de IRepositorioNegociacao para testes unitarios (operacoes em memoria) }

interface

uses
  System.SysUtils,
  System.Generics.Collections,
  Model.Negociacao,
  Model.ItemNegociacao,
  Repository.Interfaces;

type
  // Mock de repositorio de negociacao com lista em memoria e contadores de chamadas
  TMockRepositorioNegociacao = class(TInterfacedObject, IRepositorioNegociacao)
  private
    FLista: TObjectList<TNegociacao>;
    FChamadasSalvar: Integer;
    FChamadasExcluir: Integer;
    FChamadasAlterarStatus: Integer;
    FChamadasObterTotal: Integer;
    FUltimoStatusAlterado: TStatusNegociacao;
  public
    constructor Create;
    destructor Destroy; override;

    // IRepositorioNegociacao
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

    // Metodos auxiliares para configuracao do mock
    // Adiciona negociacao a lista interna (faz clone para evitar double free)
    procedure AdicionarNegociacao(const ANegociacao: TNegociacao);
    // Retorna quantas vezes Salvar foi chamado
    function ChamadasSalvar: Integer;
    // Retorna quantas vezes Excluir foi chamado
    function ChamadasExcluir: Integer;
    // Retorna quantas vezes AlterarStatus foi chamado
    function ChamadasAlterarStatus: Integer;
    // Retorna o ultimo status passado para AlterarStatus
    function UltimoStatusAlterado: TStatusNegociacao;
    // Retorna a lista interna (para verificacao em asserts)
    function Lista: TObjectList<TNegociacao>;
  end;

implementation

{ TMockRepositorioNegociacao }

constructor TMockRepositorioNegociacao.Create;
begin
  FLista := TObjectList<TNegociacao>.Create(True);
  FChamadasSalvar := 0;
  FChamadasExcluir := 0;
  FChamadasAlterarStatus := 0;
  FChamadasObterTotal := 0;
  FUltimoStatusAlterado := stPendente;
end;

destructor TMockRepositorioNegociacao.Destroy;
begin
  FLista.Free;
  inherited;
end;

function TMockRepositorioNegociacao.BuscarPorId(const AIdentificador: Integer): TNegociacao;
begin
  Result := nil;
  for var LNeg in FLista do
    if LNeg.Identificador = AIdentificador then
    begin
      Result := TNegociacao.Create;
      Result.Identificador := LNeg.Identificador;
      Result.CodigoProdutor := LNeg.CodigoProdutor;
      Result.NomeProdutor := LNeg.NomeProdutor;
      Result.CodigoDistribuidor := LNeg.CodigoDistribuidor;
      Result.NomeDistribuidor := LNeg.NomeDistribuidor;
      Result.Status := LNeg.Status;
      Result.DataCadastro := LNeg.DataCadastro;
      Result.DataAprovacao := LNeg.DataAprovacao;
      Result.DataConclusao := LNeg.DataConclusao;
      Result.DataCancelamento := LNeg.DataCancelamento;
      Result.ValorTotal := LNeg.ValorTotal;
      for var LItem in LNeg.Itens do
      begin
        var LClone := TItemNegociacao.Create;
        LClone.Identificador := LItem.Identificador;
        LClone.CodigoNegociacao := LItem.CodigoNegociacao;
        LClone.CodigoProduto := LItem.CodigoProduto;
        LClone.NomeProduto := LItem.NomeProduto;
        LClone.Quantidade := LItem.Quantidade;
        LClone.PrecoUnitario := LItem.PrecoUnitario;
        LClone.ValorTotal := LItem.ValorTotal;
        Result.Itens.Add(LClone);
      end;
      Exit;
    end;
end;

function TMockRepositorioNegociacao.BuscarTodos: TObjectList<TNegociacao>;
begin
  Result := TObjectList<TNegociacao>.Create(True);
  for var LNeg in FLista do
  begin
    Result.Add(TNegociacao.Create);
    Result.Last.Identificador := LNeg.Identificador;
    Result.Last.CodigoProdutor := LNeg.CodigoProdutor;
    Result.Last.NomeProdutor := LNeg.NomeProdutor;
    Result.Last.CodigoDistribuidor := LNeg.CodigoDistribuidor;
    Result.Last.NomeDistribuidor := LNeg.NomeDistribuidor;
    Result.Last.Status := LNeg.Status;
    Result.Last.DataCadastro := LNeg.DataCadastro;
    Result.Last.DataAprovacao := LNeg.DataAprovacao;
    Result.Last.DataConclusao := LNeg.DataConclusao;
    Result.Last.DataCancelamento := LNeg.DataCancelamento;
    Result.Last.ValorTotal := LNeg.ValorTotal;
  end;
end;

function TMockRepositorioNegociacao.BuscarPorFiltro(const ACodigoProdutor,
  ACodigoDistribuidor: Integer; const AStatus: string; const ADataInicio,
  ADataFim: TDate): TObjectList<TNegociacao>;
begin
  Result := BuscarTodos;
end;

procedure TMockRepositorioNegociacao.Salvar(const ANegociacao: TNegociacao);
begin
  Inc(FChamadasSalvar);
  if ANegociacao.Identificador = 0 then
  begin
    ANegociacao.Identificador := FLista.Count + 1;
    FLista.Add(TNegociacao.Create);
    FLista.Last.Identificador := ANegociacao.Identificador;
    FLista.Last.CodigoProdutor := ANegociacao.CodigoProdutor;
    FLista.Last.CodigoDistribuidor := ANegociacao.CodigoDistribuidor;
    FLista.Last.ValorTotal := ANegociacao.ValorTotal;
    FLista.Last.Status := ANegociacao.Status;
    FLista.Last.DataCadastro := ANegociacao.DataCadastro;
  end
  else
  begin
    // Atualiza na lista interna (modo mock)
  end;
end;

procedure TMockRepositorioNegociacao.Excluir(const AIdentificador: Integer);
var
  I: Integer;
begin
  Inc(FChamadasExcluir);
  for I := 0 to FLista.Count - 1 do
    if FLista[I].Identificador = AIdentificador then
    begin
      if FLista[I].Status = stConcluida then
        raise EArgumentException.Create(
          'Nao e possivel excluir uma negociacao concluida.');
      FLista.Delete(I);
      Exit;
    end;
end;

procedure TMockRepositorioNegociacao.AlterarStatus(const AIdentificador: Integer;
  const AStatus: TStatusNegociacao; const AData: TDate;
  const AStatusAtual: TStatusNegociacao);
begin
  Inc(FChamadasAlterarStatus);
  FUltimoStatusAlterado := AStatus;
  for var LNeg in FLista do
    if LNeg.Identificador = AIdentificador then
    begin
      LNeg.Status := AStatus;
      case AStatus of
        stAprovada: LNeg.DataAprovacao := AData;
        stConcluida: LNeg.DataConclusao := AData;
        stCancelada: LNeg.DataCancelamento := AData;
      end;
      Exit;
    end;
end;

function TMockRepositorioNegociacao.ObterTotalAprovadoProdutor(
  const ACodigoProdutor, ACodigoDistribuidor: Integer): Currency;
begin
  Inc(FChamadasObterTotal);
  Result := 0;
  for var LNeg in FLista do
    if (LNeg.CodigoProdutor = ACodigoProdutor) and
       (LNeg.CodigoDistribuidor = ACodigoDistribuidor) and
       (LNeg.Status in [stAprovada, stConcluida]) then
      Result := Result + LNeg.ValorTotal;
end;

function TMockRepositorioNegociacao.BuscarCodigosNegociacao: TList<Integer>;
begin
  Result := TList<Integer>.Create;
  for var LNeg in FLista do
    Result.Add(LNeg.Identificador);
end;

procedure TMockRepositorioNegociacao.AdicionarNegociacao(const ANegociacao: TNegociacao);
var
  LClone: TNegociacao;
  LItem: TItemNegociacao;
  LItemClone: TItemNegociacao;
begin
  LClone := TNegociacao.Create;
  LClone.Identificador := ANegociacao.Identificador;
  LClone.CodigoProdutor := ANegociacao.CodigoProdutor;
  LClone.CodigoDistribuidor := ANegociacao.CodigoDistribuidor;
  LClone.ValorTotal := ANegociacao.ValorTotal;
  LClone.Status := ANegociacao.Status;
  LClone.DataCadastro := ANegociacao.DataCadastro;
  LClone.DataAprovacao := ANegociacao.DataAprovacao;
  LClone.DataConclusao := ANegociacao.DataConclusao;
  LClone.DataCancelamento := ANegociacao.DataCancelamento;
  for LItem in ANegociacao.Itens do
  begin
    LItemClone := TItemNegociacao.Create;
    LItemClone.Identificador := LItem.Identificador;
    LItemClone.CodigoNegociacao := LItem.CodigoNegociacao;
    LItemClone.CodigoProduto := LItem.CodigoProduto;
    LItemClone.NomeProduto := LItem.NomeProduto;
    LItemClone.Quantidade := LItem.Quantidade;
    LItemClone.PrecoUnitario := LItem.PrecoUnitario;
    LItemClone.ValorTotal := LItem.ValorTotal;
    LClone.Itens.Add(LItemClone);
  end;
  FLista.Add(LClone);
end;

function TMockRepositorioNegociacao.ChamadasSalvar: Integer;
begin
  Result := FChamadasSalvar;
end;

function TMockRepositorioNegociacao.ChamadasExcluir: Integer;
begin
  Result := FChamadasExcluir;
end;

function TMockRepositorioNegociacao.ChamadasAlterarStatus: Integer;
begin
  Result := FChamadasAlterarStatus;
end;

function TMockRepositorioNegociacao.UltimoStatusAlterado: TStatusNegociacao;
begin
  Result := FUltimoStatusAlterado;
end;

function TMockRepositorioNegociacao.Lista: TObjectList<TNegociacao>;
begin
  Result := FLista;
end;

end.
