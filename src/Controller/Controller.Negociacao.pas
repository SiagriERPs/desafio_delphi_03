unit Controller.Negociacao;

interface

uses
  System.SysUtils,
  System.Generics.Collections,
  Model.Entidade.Negociacao,
  Model.Repository.Interfaces,
  Model.Repository.Produtor,
  Model.Repository.Negociacao,
  Model.Service.Credito,
  Model.Service.Negociacao;

type
  TControllerNegociacao = class
  private
    FProdutorRepo: IProdutorRepository;
    FNegociacaoRepo: INegociacaoRepository;
    FCreditoService: TCreditoService;
    FNegociacaoService: TNegociacaoService;
  public
    constructor Create(AProdutorRepo: IProdutorRepository = nil; ANegociacaoRepo: INegociacaoRepository = nil);
    destructor Destroy; override;
    procedure Salvar(ANegociacao: TNegociacao);
    procedure Aprovar(const AIDNegociacao: Integer);
    procedure Concluir(const AIDNegociacao: Integer);
    procedure Cancelar(const AIDNegociacao: Integer);
    function ObterPorId(const AIDNegociacao: Integer): TNegociacao;
    function Consultar(const AIDProdutor, AIDDistribuidor: Integer; const AStatus: string; const ADataIni, ADataFim: TDateTime): TObjectList<TNegociacao>;
    function ConsultarSituacaoCredito(const AIDProdutor, AIDDistribuidor: Integer; const AValorNegociacao: Double; const AExcluirIdNegociacao: Integer = 0): TSituacaoCredito;
  end;

implementation

{ TControllerNegociacao }

constructor TControllerNegociacao.Create(AProdutorRepo: IProdutorRepository; ANegociacaoRepo: INegociacaoRepository);
begin
  inherited Create;
  if Assigned(AProdutorRepo) then
    FProdutorRepo := AProdutorRepo
  else
    FProdutorRepo := TProdutorRepository.Create;

  if Assigned(ANegociacaoRepo) then
    FNegociacaoRepo := ANegociacaoRepo
  else
    FNegociacaoRepo := TNegociacaoRepository.Create;

  FCreditoService := TCreditoService.Create(FProdutorRepo, FNegociacaoRepo);
  FNegociacaoService := TNegociacaoService.Create(FNegociacaoRepo, FCreditoService);
end;

destructor TControllerNegociacao.Destroy;
begin
  FNegociacaoService.Free;
  FCreditoService.Free;
  inherited Destroy;
end;

procedure TControllerNegociacao.Salvar(ANegociacao: TNegociacao);
begin
  FNegociacaoService.Salvar(ANegociacao);
end;

procedure TControllerNegociacao.Aprovar(const AIDNegociacao: Integer);
begin
  FNegociacaoService.Aprovar(AIDNegociacao);
end;

procedure TControllerNegociacao.Concluir(const AIDNegociacao: Integer);
begin
  FNegociacaoService.Concluir(AIDNegociacao);
end;

procedure TControllerNegociacao.Cancelar(const AIDNegociacao: Integer);
begin
  FNegociacaoService.Cancelar(AIDNegociacao);
end;

function TControllerNegociacao.ObterPorId(const AIDNegociacao: Integer): TNegociacao;
begin
  Result := FNegociacaoService.ObterPorId(AIDNegociacao);
end;

function TControllerNegociacao.Consultar(const AIDProdutor, AIDDistribuidor: Integer; const AStatus: string; const ADataIni, ADataFim: TDateTime): TObjectList<TNegociacao>;
begin
  Result := FNegociacaoService.Consultar(AIDProdutor, AIDDistribuidor, AStatus, ADataIni, ADataFim);
end;

function TControllerNegociacao.ConsultarSituacaoCredito(const AIDProdutor, AIDDistribuidor: Integer; const AValorNegociacao: Double; const AExcluirIdNegociacao: Integer): TSituacaoCredito;
begin
  Result := FCreditoService.ConsultarSituacaoCredito(AIDProdutor, AIDDistribuidor, AValorNegociacao, AExcluirIdNegociacao);
end;

end.
