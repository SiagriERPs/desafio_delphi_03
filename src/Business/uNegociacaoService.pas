unit uNegociacaoService;

interface

uses
  System.SysUtils, System.Generics.Collections, uNegociacao, uNegociacaoResumo,
  uStatusNegociacao, uNegociacaoRepository, uLimiteCreditoRepository;

type
  TNegociacaoService = class
  private
    FNegociacaoRepository: INegociacaoRepository;
    FLimiteCreditoRepository: ILimiteCreditoRepository;
    procedure ValidarTransicao(AAtual, ADestino: TStatusNegociacao);
  public
    constructor Create(ANegociacaoRepository: INegociacaoRepository; ALimiteCreditoRepository: ILimiteCreditoRepository);
    function CreditoDisponivel(ACodProdutor, ACodDistribuidor: Integer; ANroNegociacaoIgnorar: Integer = 0): Currency;
    procedure ValidarCredito(ANegociacao: TNegociacao);
    function Salvar(ANegociacao: TNegociacao): Integer;
    function BuscarPorNumero(ANroNegociacao: Integer): TNegociacao;
    function Consultar(ACodProdutor: Integer = 0; ACodDistribuidor: Integer = 0): TObjectList<TNegociacaoResumo>;
    procedure Aprovar(ANroNegociacao: Integer);
    procedure Concluir(ANroNegociacao: Integer);
    procedure Cancelar(ANroNegociacao: Integer);
  end;

implementation

uses
  uNegociacaoExceptions;

{ TNegociacaoService }

constructor TNegociacaoService.Create(ANegociacaoRepository: INegociacaoRepository;
  ALimiteCreditoRepository: ILimiteCreditoRepository);
begin
  inherited Create;
  FNegociacaoRepository := ANegociacaoRepository;
  FLimiteCreditoRepository := ALimiteCreditoRepository;
end;

function TNegociacaoService.CreditoDisponivel(ACodProdutor, ACodDistribuidor: Integer;
  ANroNegociacaoIgnorar: Integer): Currency;
var
  LLimite, LComprometido: Currency;
begin
  LLimite := FLimiteCreditoRepository.ObterValorLimite(ACodProdutor, ACodDistribuidor);
  LComprometido := FNegociacaoRepository.SomaComprometida(ACodProdutor, ACodDistribuidor, ANroNegociacaoIgnorar);
  Result := LLimite - LComprometido;
end;

procedure TNegociacaoService.ValidarCredito(ANegociacao: TNegociacao);
var
  LCreditoDisponivel: Currency;
begin
  LCreditoDisponivel := CreditoDisponivel(ANegociacao.CodProdutor, ANegociacao.CodDistribuidor, ANegociacao.NroNegociacao);
  if ANegociacao.ValorTotal > LCreditoDisponivel then
    raise ECreditoInsuficienteException.Create(ANegociacao.ValorTotal, LCreditoDisponivel);
end;

procedure TNegociacaoService.ValidarTransicao(AAtual, ADestino: TStatusNegociacao);
var
  LValida: Boolean;
begin
  LValida := False;
  case AAtual of
    snPendente:  LValida := ADestino in [snAprovada, snCancelada];
    snAprovada:  LValida := ADestino in [snConcluida, snCancelada];
    snConcluida, snCancelada: LValida := False;
  end;

  if not LValida then
    raise ETransicaoStatusInvalidaException.Create(
      StatusNegociacaoToDescricao(AAtual), StatusNegociacaoToDescricao(ADestino));
end;

function TNegociacaoService.Salvar(ANegociacao: TNegociacao): Integer;
var
  LExistente: TNegociacao;
begin
  if ANegociacao.Itens.Count = 0 then
    raise EValidacaoException.Create('Informe ao menos um item na negociação.');

  if ANegociacao.NroNegociacao = 0 then
  begin
    ANegociacao.Status := snPendente;
    ValidarCredito(ANegociacao);
    Result := FNegociacaoRepository.Inserir(ANegociacao);
  end
  else
  begin
    LExistente := FNegociacaoRepository.BuscarPorNumero(ANegociacao.NroNegociacao);
    try
      if LExistente = nil then
        raise EValidacaoException.CreateFmt('Negociação %d não encontrada.', [ANegociacao.NroNegociacao]);
      if LExistente.Status <> snPendente then
        raise EValidacaoException.Create('Só é possível alterar os dados de uma negociação enquanto ela estiver Pendente.');
    finally
      LExistente.Free;
    end;

    ValidarCredito(ANegociacao);
    FNegociacaoRepository.Atualizar(ANegociacao);
    Result := ANegociacao.NroNegociacao;
  end;
end;

function TNegociacaoService.BuscarPorNumero(ANroNegociacao: Integer): TNegociacao;
begin
  Result := FNegociacaoRepository.BuscarPorNumero(ANroNegociacao);
end;

function TNegociacaoService.Consultar(ACodProdutor: Integer; ACodDistribuidor: Integer): TObjectList<TNegociacaoResumo>;
begin
  Result := FNegociacaoRepository.Consultar(ACodProdutor, ACodDistribuidor);
end;

procedure TNegociacaoService.Aprovar(ANroNegociacao: Integer);
var
  LNegociacao: TNegociacao;
begin
  LNegociacao := FNegociacaoRepository.BuscarPorNumero(ANroNegociacao);
  try
    if LNegociacao = nil then
      raise EValidacaoException.CreateFmt('Negociação %d não encontrada.', [ANroNegociacao]);

    ValidarTransicao(LNegociacao.Status, snAprovada);
    ValidarCredito(LNegociacao);

    FNegociacaoRepository.AtualizarStatus(ANroNegociacao, snAprovada, Now);
  finally
    LNegociacao.Free;
  end;
end;

procedure TNegociacaoService.Concluir(ANroNegociacao: Integer);
var
  LNegociacao: TNegociacao;
begin
  LNegociacao := FNegociacaoRepository.BuscarPorNumero(ANroNegociacao);
  try
    if LNegociacao = nil then
      raise EValidacaoException.CreateFmt('Negociação %d não encontrada.', [ANroNegociacao]);

    ValidarTransicao(LNegociacao.Status, snConcluida);
    FNegociacaoRepository.AtualizarStatus(ANroNegociacao, snConcluida, Now);
  finally
    LNegociacao.Free;
  end;
end;

procedure TNegociacaoService.Cancelar(ANroNegociacao: Integer);
var
  LNegociacao: TNegociacao;
begin
  LNegociacao := FNegociacaoRepository.BuscarPorNumero(ANroNegociacao);
  try
    if LNegociacao = nil then
      raise EValidacaoException.CreateFmt('Negociação %d não encontrada.', [ANroNegociacao]);

    ValidarTransicao(LNegociacao.Status, snCancelada);
    FNegociacaoRepository.AtualizarStatus(ANroNegociacao, snCancelada, Now);
  finally
    LNegociacao.Free;
  end;
end;

end.
