unit Model.Service.Negociacao;

interface

uses
  System.SysUtils,
  System.Generics.Collections,
  Model.Entidade.Negociacao,
  Model.Entidade.NegociacaoItem,
  Model.Repository.Interfaces,
  Model.Service.Credito;

type
  ENegociacaoException = class(Exception);
  EStatusInvalidoException = class(ENegociacaoException);
  ENegociacaoSemItensException = class(ENegociacaoException);

  TNegociacaoService = class
  private
    FNegociacaoRepo: INegociacaoRepository;
    FCreditoService: TCreditoService;
  public
    constructor Create(ANegociacaoRepo: INegociacaoRepository; ACreditoService: TCreditoService);
    procedure Salvar(ANegociacao: TNegociacao);
    procedure Aprovar(const AIDNegociacao: Integer);
    procedure Concluir(const AIDNegociacao: Integer);
    procedure Cancelar(const AIDNegociacao: Integer);
    function ObterPorId(const AIDNegociacao: Integer): TNegociacao;
    function Consultar(const AIDProdutor, AIDDistribuidor: Integer; const AStatus: string; const ADataIni, ADataFim: TDateTime): TObjectList<TNegociacao>;
  end;

implementation

{ TNegociacaoService }

constructor TNegociacaoService.Create(ANegociacaoRepo: INegociacaoRepository; ACreditoService: TCreditoService);
begin
  inherited Create;
  FNegociacaoRepo := ANegociacaoRepo;
  FCreditoService := ACreditoService;
end;

procedure TNegociacaoService.Salvar(ANegociacao: TNegociacao);
begin
  if ANegociacao.IDProdutor <= 0 then
    raise ENegociacaoException.Create('Produtor obrigatório para a negociação.');

  if ANegociacao.IDDistribuidor <= 0 then
    raise ENegociacaoException.Create('Distribuidor obrigatório para a negociação.');

  if ANegociacao.Itens.Count = 0 then
    raise ENegociacaoSemItensException.Create('A negociação deve possuir ao menos um item de produto.');

  ANegociacao.RecalcularTotal;

  if ANegociacao.ValorTotal <= 0 then
    raise ENegociacaoException.Create('O valor total da negociação deve ser maior que zero.');

  if ANegociacao.ID = 0 then
  begin
    ANegociacao.Status := snPendente;
    ANegociacao.DataCadastro := Now;
    FNegociacaoRepo.Inserir(ANegociacao);
  end
  else
  begin
    if ANegociacao.Status in [snConcluida, snCancelada] then
      raise EStatusInvalidoException.Create('Negociações concluídas ou canceladas não podem ser alteradas.');

    FNegociacaoRepo.Atualizar(ANegociacao);
  end;
end;

procedure TNegociacaoService.Aprovar(const AIDNegociacao: Integer);
var
  vNegociacao: TNegociacao;
begin
  vNegociacao := FNegociacaoRepo.ObterPorId(AIDNegociacao);
  if not Assigned(vNegociacao) then
    raise ENegociacaoException.CreateFmt('Negociação de código %d não encontrada.', [AIDNegociacao]);

  try
    if not vNegociacao.Status.PodeAprovar then
      raise EStatusInvalidoException.CreateFmt(
        'Apenas negociações com status PENDENTE podem ser aprovadas. Status atual: %s',
        [vNegociacao.Status.ToString]
      );

    // Valida o credito no exato momento da aprovacao
    FCreditoService.ValidarCredito(
      vNegociacao.IDProdutor,
      vNegociacao.IDDistribuidor,
      vNegociacao.ValorTotal,
      vNegociacao.ID
    );

    FNegociacaoRepo.AlterarStatus(AIDNegociacao, snAprovada, Now);
  finally
    vNegociacao.Free;
  end;
end;

procedure TNegociacaoService.Concluir(const AIDNegociacao: Integer);
var
  vNegociacao: TNegociacao;
begin
  vNegociacao := FNegociacaoRepo.ObterPorId(AIDNegociacao);
  if not Assigned(vNegociacao) then
    raise ENegociacaoException.CreateFmt('Negociação de código %d não encontrada.', [AIDNegociacao]);

  try
    if not vNegociacao.Status.PodeConcluir then
      raise EStatusInvalidoException.CreateFmt(
        'Apenas negociações com status APROVADA podem ser concluídas. Status atual: %s',
        [vNegociacao.Status.ToString]
      );

    FNegociacaoRepo.AlterarStatus(AIDNegociacao, snConcluida, Now);
  finally
    vNegociacao.Free;
  end;
end;

procedure TNegociacaoService.Cancelar(const AIDNegociacao: Integer);
var
  vNegociacao: TNegociacao;
begin
  vNegociacao := FNegociacaoRepo.ObterPorId(AIDNegociacao);
  if not Assigned(vNegociacao) then
    raise ENegociacaoException.CreateFmt('Negociação de código %d não encontrada.', [AIDNegociacao]);

  try
    if not vNegociacao.Status.PodeCancelar then
      raise EStatusInvalidoException.CreateFmt(
        'Não é possível cancelar uma negociação com status %s.',
        [vNegociacao.Status.ToString]
      );

    FNegociacaoRepo.AlterarStatus(AIDNegociacao, snCancelada, Now);
  finally
    vNegociacao.Free;
  end;
end;

function TNegociacaoService.ObterPorId(const AIDNegociacao: Integer): TNegociacao;
begin
  Result := FNegociacaoRepo.ObterPorId(AIDNegociacao);
end;

function TNegociacaoService.Consultar(const AIDProdutor, AIDDistribuidor: Integer; const AStatus: string; const ADataIni, ADataFim: TDateTime): TObjectList<TNegociacao>;
begin
  Result := FNegociacaoRepo.Consultar(AIDProdutor, AIDDistribuidor, AStatus, ADataIni, ADataFim);
end;

end.
