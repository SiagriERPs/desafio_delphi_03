unit Test.Mocks;

interface

uses
  System.SysUtils,
  System.Generics.Collections,
  Model.Entidade.Produtor,
  Model.Entidade.Distribuidor,
  Model.Entidade.Produto,
  Model.Entidade.Negociacao,
  Model.Entidade.ProdutorLimite,
  Model.Repository.Interfaces;

type
  TMockProdutorRepository = class(TInterfacedObject, IProdutorRepository)
  public
    MockLimiteRetorno: Double;
    function Inserir(AProdutor: TProdutor): Integer;
    procedure Atualizar(AProdutor: TProdutor);
    procedure Excluir(const AID: Integer);
    function ObterPorId(const AID: Integer): TProdutor;
    function Listar(const AFiltroNome: string = ''): TObjectList<TProdutor>;
    procedure GravarLimites(const AIDProdutor: Integer; ALimites: TObjectList<TProdutorLimite>);
    function ObterLimites(const AIDProdutor: Integer): TObjectList<TProdutorLimite>;
    function ObterLimite(const AIDProdutor, AIDDistribuidor: Integer): Double;
  end;

  TMockNegociacaoRepository = class(TInterfacedObject, INegociacaoRepository)
  public
    MockTotalComprometidoRetorno: Double;
    UltimoStatusAlterado: TStatusNegociacao;
    UltimaDataAlterada: TDateTime;
    MockNegociacaoRetorno: TNegociacao;
    function Inserir(ANegociacao: TNegociacao): Integer;
    procedure Atualizar(ANegociacao: TNegociacao);
    procedure AlterarStatus(const AID: Integer; const AStatus: TStatusNegociacao; const AData: TDateTime);
    function ObterPorId(const AID: Integer): TNegociacao;
    function ObterTotalComprometido(const AIDProdutor, AIDDistribuidor: Integer; const AExcluirIdNegociacao: Integer = 0): Double;
    function Consultar(const AIDProdutor, AIDDistribuidor: Integer; const AStatus: string; const ADataIni, ADataFim: TDateTime): TObjectList<TNegociacao>;
  end;

implementation

{ TMockProdutorRepository }

function TMockProdutorRepository.Inserir(AProdutor: TProdutor): Integer;
begin
  Result := 1;
end;

procedure TMockProdutorRepository.Atualizar(AProdutor: TProdutor);
begin
end;

procedure TMockProdutorRepository.Excluir(const AID: Integer);
begin
end;

function TMockProdutorRepository.ObterPorId(const AID: Integer): TProdutor;
begin
  Result := TProdutor.Create;
  Result.ID := AID;
  Result.Nome := 'Produtor Mock';
end;

function TMockProdutorRepository.Listar(const AFiltroNome: string): TObjectList<TProdutor>;
begin
  Result := TObjectList<TProdutor>.Create(True);
end;

procedure TMockProdutorRepository.GravarLimites(const AIDProdutor: Integer; ALimites: TObjectList<TProdutorLimite>);
begin
end;

function TMockProdutorRepository.ObterLimites(const AIDProdutor: Integer): TObjectList<TProdutorLimite>;
begin
  Result := TObjectList<TProdutorLimite>.Create(True);
end;

function TMockProdutorRepository.ObterLimite(const AIDProdutor, AIDDistribuidor: Integer): Double;
begin
  Result := MockLimiteRetorno;
end;

{ TMockNegociacaoRepository }

function TMockNegociacaoRepository.Inserir(ANegociacao: TNegociacao): Integer;
begin
  Result := 1;
end;

procedure TMockNegociacaoRepository.Atualizar(ANegociacao: TNegociacao);
begin
end;

procedure TMockNegociacaoRepository.AlterarStatus(const AID: Integer; const AStatus: TStatusNegociacao; const AData: TDateTime);
begin
  UltimoStatusAlterado := AStatus;
  UltimaDataAlterada := AData;
end;

function TMockNegociacaoRepository.ObterPorId(const AID: Integer): TNegociacao;
begin
  Result := MockNegociacaoRetorno;
end;

function TMockNegociacaoRepository.ObterTotalComprometido(const AIDProdutor, AIDDistribuidor: Integer; const AExcluirIdNegociacao: Integer): Double;
begin
  Result := MockTotalComprometidoRetorno;
end;

function TMockNegociacaoRepository.Consultar(const AIDProdutor, AIDDistribuidor: Integer; const AStatus: string; const ADataIni, ADataFim: TDateTime): TObjectList<TNegociacao>;
begin
  Result := TObjectList<TNegociacao>.Create(True);
end;

end.
