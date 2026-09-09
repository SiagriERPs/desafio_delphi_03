unit service.negociacao;

interface

uses
  System.SysUtils, model.negociacao, model.enums,
  repository.interfaces, repository.negociacao,
  service.interfaces, service.credito;

type
  TNegociacaoService = class(TInterfacedObject, INegociacaoService)
  private
    FNegociacaoRepository: INegociacaoRepository;
    FCreditoService: ICreditoService;
  public
    constructor Create(ANegociacaoRepository: INegociacaoRepository = nil;
                       ACreditoService: ICreditoService = nil);

    procedure SalvarNegociacao(ANegociacao: TNegociacao);
    procedure AprovarNegociacao(const AID: Integer);
    procedure ConcluirNegociacao(const AID: Integer);
    procedure CancelarNegociacao(const AID: Integer);
    procedure ExcluirNegociacao(const AID: Integer);

    function ObterPorId(const AID: Integer): TNegociacao;
  end;

implementation

{ TNegociacaoService }

constructor TNegociacaoService.Create(ANegociacaoRepository: INegociacaoRepository;
  ACreditoService: ICreditoService);
begin
  inherited Create;
  if Assigned(ANegociacaoRepository) then
    FNegociacaoRepository := ANegociacaoRepository
  else
    FNegociacaoRepository := TNegociacaoRepository.Create;

  if Assigned(ACreditoService) then
    FCreditoService := ACreditoService
  else
    FCreditoService := TCreditoService.Create(nil, FNegociacaoRepository);
end;

function TNegociacaoService.ObterPorId(const AID: Integer): TNegociacao;
begin
  Result := FNegociacaoRepository.ObterPorId(AID);
end;

procedure TNegociacaoService.SalvarNegociacao(ANegociacao: TNegociacao);
begin
  if not Assigned(ANegociacao) then
    raise Exception.Create('Dados da negociação não informados.');

  if ANegociacao.IDProdutor <= 0 then
    raise Exception.Create('Informe o produtor da negociação.');

  if ANegociacao.IDDistribuidor <= 0 then
    raise Exception.Create('Informe o distribuidor da negociação.');

  if ANegociacao.Itens.Count = 0 then
    raise Exception.Create('A negociação deve conter ao menos um produto/item.');

  ANegociacao.RecalcularTotal;

  if ANegociacao.ValorTotal <= 0 then
    raise Exception.Create('O valor total da negociação deve ser maior que zero.');

  // Validar limite de crédito com o distribuidor
  FCreditoService.ValidarCredito(
    ANegociacao.IDProdutor,
    ANegociacao.IDDistribuidor,
    ANegociacao.ValorTotal,
    ANegociacao.ID
  );

  if ANegociacao.ID <= 0 then
  begin
    ANegociacao.Status := snPendente;
    ANegociacao.DataCadastro := Now;
    FNegociacaoRepository.Inserir(ANegociacao);
  end
  else
  begin
    if ANegociacao.Status in [snConcluida, snCancelada] then
      raise Exception.Create('Não é permitido alterar uma negociação já concluída ou cancelada.');

    FNegociacaoRepository.Atualizar(ANegociacao);
  end;
end;

procedure TNegociacaoService.AprovarNegociacao(const AID: Integer);
var
  Negociacao: TNegociacao;
begin
  Negociacao := FNegociacaoRepository.ObterPorId(AID);
  if not Assigned(Negociacao) then
    raise Exception.CreateFmt('Negociação #%d não encontrada.', [AID]);

  try
    if not Negociacao.PodeAprovar then
      raise Exception.CreateFmt('A negociação #%d está com status "%s" e não pode ser aprovada. Apenas negociações Pendentes podem ser aprovadas.',
        [AID, Negociacao.Status.AsDisplay]);

    // Revalidar crédito antes de aprovar
    FCreditoService.ValidarCredito(
      Negociacao.IDProdutor,
      Negociacao.IDDistribuidor,
      Negociacao.ValorTotal,
      Negociacao.ID
    );

    Negociacao.Aprovar;
    FNegociacaoRepository.AtualizarStatus(Negociacao.ID, Negociacao.Status, Negociacao.DataAprovacao);
  finally
    Negociacao.Free;
  end;
end;

procedure TNegociacaoService.ConcluirNegociacao(const AID: Integer);
var
  Negociacao: TNegociacao;
begin
  Negociacao := FNegociacaoRepository.ObterPorId(AID);
  if not Assigned(Negociacao) then
    raise Exception.CreateFmt('Negociação #%d não encontrada.', [AID]);

  try
    if not Negociacao.PodeConcluir then
      raise Exception.CreateFmt('A negociação #%d está com status "%s". Apenas negociações Pendentes ou Aprovadas podem ser concluídas.',
        [AID, Negociacao.Status.AsDisplay]);

    Negociacao.Concluir;
    FNegociacaoRepository.AtualizarStatus(Negociacao.ID, Negociacao.Status, Negociacao.DataConclusao);
  finally
    Negociacao.Free;
  end;
end;

procedure TNegociacaoService.CancelarNegociacao(const AID: Integer);
var
  Negociacao: TNegociacao;
begin
  Negociacao := FNegociacaoRepository.ObterPorId(AID);
  if not Assigned(Negociacao) then
    raise Exception.CreateFmt('Negociação #%d não encontrada.', [AID]);

  try
    if not Negociacao.PodeCancelar then
      raise Exception.CreateFmt('A negociação #%d está com status "%s" e não pode ser cancelada.',
        [AID, Negociacao.Status.AsDisplay]);

    Negociacao.Cancelar;
    FNegociacaoRepository.AtualizarStatus(Negociacao.ID, Negociacao.Status, Negociacao.DataCancelamento);
  finally
    Negociacao.Free;
  end;
end;

procedure TNegociacaoService.ExcluirNegociacao(const AID: Integer);
var
  Negociacao: TNegociacao;
begin
  Negociacao := FNegociacaoRepository.ObterPorId(AID);
  if not Assigned(Negociacao) then
    raise Exception.CreateFmt('Negociação #%d não encontrada.', [AID]);

  try
    if Negociacao.Status in [snAprovada, snConcluida] then
      raise Exception.Create('Não é permitido excluir negociações que já foram Aprovadas ou Concluídas.');

    FNegociacaoRepository.Excluir(AID);
  finally
    Negociacao.Free;
  end;
end;

end.
