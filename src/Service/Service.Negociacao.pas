unit Service.Negociacao;

{ Regras de negocio: aprovacao, conclusao, cancelamento e validacao de credito }

interface

uses
  System.SysUtils,
  Model.Negociacao,
  Repository.Interfaces,
  Service.Produtor,
  Infra.Connection;

type
  // Excecao lancada quando o produtor nao tem credito suficiente
  ELimiteCreditoExcedido = class(Exception);
  // Excecao lancada quando a transicao de status nao e permitida
  ETransicaoStatusInvalida = class(Exception);

  // Strategy de desconto: recebe valor total e quantidade de itens, retorna o valor do desconto
  TEstrategiaDesconto = reference to function(const AValorTotal: Currency;
    const AQuantidadeItens: Integer): Currency;

  // Interface do servico de negociacao
  IServicoNegociacao = interface
    ['{1A2B3C4D-5E6F-7A8B-9C0D-1E2F3A4B5C6D}']
    // Salva nova negociacao ou atualiza existente (valida credito e itens)
    procedure Salvar(const ANegociacao: TNegociacao);
    // Aprova uma negociacao pendente (valida credito)
    procedure Aprovar(const AIdentificadorNegociacao: Integer);
    // Conclui uma negociacao aprovada
    procedure Concluir(const AIdentificadorNegociacao: Integer);
    // Cancela uma negociacao pendente ou aprovada
    procedure Cancelar(const AIdentificadorNegociacao: Integer);
    // Aplica uma estrategia de desconto ao valor total da negociacao
    function CalcularDesconto(const AValorTotal: Currency;
      const AQuantidadeItens: Integer;
      const AEstrategia: TEstrategiaDesconto): Currency;
  end;

  // Implementacao das regras de negocio com suporte a transacao injetada
  TServicoNegociacao = class(TInterfacedObject, IServicoNegociacao)
  private
    FRepositorioNegociacao: IRepositorioNegociacao;
    FServicoProdutor: IServicoProdutor;
    FTransacao: ITransacaoGerenciada;
    // Valida se o produtor tem credito disponivel para a negociacao
    procedure ValidarCredito(const ANegociacao: TNegociacao);
    // Valida se a transicao de status e permitida (Pendente->Aprovada/Cancelada, Aprovada->Concluida)
    procedure ValidarTransicaoStatus(const AStatusAtual, ANovoStatus: TStatusNegociacao);
    // Executa a transicao de status dentro de uma transacao
    procedure ExecutarTransicaoStatus(const AIdentificadorNegociacao: Integer;
      const ANovoStatus: TStatusNegociacao; const AValidarCredito: Boolean);
  public
    // Cria servico com transacao injetada (usado em producao e testes com mock)
    constructor Create(const ARepositorioNegociacao: IRepositorioNegociacao;
      const AServicoProdutor: IServicoProdutor;
      const ATransacao: ITransacaoGerenciada);
    procedure Salvar(const ANegociacao: TNegociacao);
    procedure Aprovar(const AIdentificadorNegociacao: Integer);
    procedure Concluir(const AIdentificadorNegociacao: Integer);
    procedure Cancelar(const AIdentificadorNegociacao: Integer);
    // Aplica uma estrategia de desconto ao valor total da negociacao.
    // AEstrategia recebe (ValorTotal, QuantidadeItens) e retorna o valor do desconto.
    function CalcularDesconto(const AValorTotal: Currency;
      const AQuantidadeItens: Integer;
      const AEstrategia: TEstrategiaDesconto): Currency;
  end;

implementation

{ TServicoNegociacao }

constructor TServicoNegociacao.Create(
  const ARepositorioNegociacao: IRepositorioNegociacao;
  const AServicoProdutor: IServicoProdutor;
  const ATransacao: ITransacaoGerenciada);
begin
  inherited Create;
  FRepositorioNegociacao := ARepositorioNegociacao;
  FServicoProdutor       := AServicoProdutor;
  FTransacao             := ATransacao;
end;

procedure TServicoNegociacao.ValidarCredito(const ANegociacao: TNegociacao);
begin
  // Bloqueia a linha de limite no banco para evitar TOCTOU
  var LSaldo := FServicoProdutor.CalcularSaldoDisponivel(
    ANegociacao.CodigoProdutor, ANegociacao.CodigoDistribuidor, True);

  if LSaldo <= 0 then
    raise ELimiteCreditoExcedido.Create(
      'O produtor nao possui limite de credito disponivel com este distribuidor.');

  if ANegociacao.ValorTotal > LSaldo then
    raise ELimiteCreditoExcedido.CreateFmt(
      'Credito insuficiente!' + sLineBreak +
      'Saldo disponivel: %s' + sLineBreak +
      'Valor da negociacao: %s',
      [
        FormatCurr('R$ #,##0.00', LSaldo),
        FormatCurr('R$ #,##0.00', ANegociacao.ValorTotal)
      ]
    );
end;

procedure TServicoNegociacao.ValidarTransicaoStatus(
  const AStatusAtual, ANovoStatus: TStatusNegociacao);
begin
  var LPermitida := False;
  case AStatusAtual of
    stPendente:
      LPermitida := ANovoStatus in [stAprovada, stCancelada];
    stAprovada:
      LPermitida := ANovoStatus in [stConcluida];
  end;

  if not LPermitida then
    raise ETransicaoStatusInvalida.CreateFmt(
      'Nao e possivel alterar o status de "%s" para "%s".',
      [StatusParaRotulo(AStatusAtual), StatusParaRotulo(ANovoStatus)]
    );
end;

procedure TServicoNegociacao.Salvar(const ANegociacao: TNegociacao);
begin
  FTransacao.Iniciar;
  try
    if (ANegociacao.Identificador > 0) and (ANegociacao.Status <> stPendente) then
      raise ETransicaoStatusInvalida.Create(
        'Somente negociacoes com status Pendente podem ser editadas.'
      );

    if ANegociacao.Itens.Count = 0 then
      raise EArgumentException.Create(
        'A negociacao deve ter ao menos um item.'
      );

    ANegociacao.RecalcularValorTotal;
    ValidarCredito(ANegociacao);

    if ANegociacao.Identificador = 0 then
    begin
      ANegociacao.Status       := stPendente;
      ANegociacao.DataCadastro := Date;
    end;

    FRepositorioNegociacao.Salvar(ANegociacao);
    FTransacao.Confirmar;
  except
    FTransacao.Reverter;
    raise;
  end;
end;

procedure TServicoNegociacao.ExecutarTransicaoStatus(
  const AIdentificadorNegociacao: Integer; const ANovoStatus: TStatusNegociacao;
  const AValidarCredito: Boolean);
begin
  FTransacao.Iniciar;
  try
    var LNegociacao := FRepositorioNegociacao.BuscarPorId(AIdentificadorNegociacao);
    if not Assigned(LNegociacao) then
      raise EArgumentException.CreateFmt(
        'Negociacao %d nao encontrada.', [AIdentificadorNegociacao]
      );

    try
      ValidarTransicaoStatus(LNegociacao.Status, ANovoStatus);
      if AValidarCredito then
      begin
        // Le com bloqueio para evitar TOCTOU entre creditos concorrentes
        var LLimite := FServicoProdutor.ObterLimite(
          LNegociacao.CodigoProdutor, LNegociacao.CodigoDistribuidor, True);
        var LTotalAprovado := FRepositorioNegociacao.ObterTotalAprovadoProdutor(
          LNegociacao.CodigoProdutor, LNegociacao.CodigoDistribuidor);
        var LSaldo := LLimite - LTotalAprovado;
        if (LSaldo <= 0) or (LNegociacao.ValorTotal > LSaldo) then
          raise ELimiteCreditoExcedido.CreateFmt(
            'Credito insuficiente!' + sLineBreak +
            'Saldo disponivel: %s' + sLineBreak +
            'Valor da negociacao: %s',
            [
              FormatCurr('R$ #,##0.00', LSaldo),
              FormatCurr('R$ #,##0.00', LNegociacao.ValorTotal)
            ]
          );
      end;
      FRepositorioNegociacao.AlterarStatus(AIdentificadorNegociacao, ANovoStatus, Date,
        LNegociacao.Status);
    finally
      LNegociacao.Free;
    end;
    FTransacao.Confirmar;
  except
    FTransacao.Reverter;
    raise;
  end;
end;

procedure TServicoNegociacao.Aprovar(const AIdentificadorNegociacao: Integer);
begin
  ExecutarTransicaoStatus(AIdentificadorNegociacao, stAprovada, True);
end;

procedure TServicoNegociacao.Concluir(const AIdentificadorNegociacao: Integer);
begin
  ExecutarTransicaoStatus(AIdentificadorNegociacao, stConcluida, False);
end;

procedure TServicoNegociacao.Cancelar(const AIdentificadorNegociacao: Integer);
begin
  ExecutarTransicaoStatus(AIdentificadorNegociacao, stCancelada, False);
end;

function TServicoNegociacao.CalcularDesconto(const AValorTotal: Currency;
  const AQuantidadeItens: Integer;
  const AEstrategia: TEstrategiaDesconto): Currency;
begin
  Result := AEstrategia(AValorTotal, AQuantidadeItens);
end;

end.
