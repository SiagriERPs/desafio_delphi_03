unit Test.CreditoService;

interface

uses
  DUnitX.TestFramework,
  Model.Service.Credito,
  Test.Mocks;

type
  [TestFixture]
  TTestCreditoService = class
  private
    FProdutorRepoMock: TMockProdutorRepository;
    FNegociacaoRepoMock: TMockNegociacaoRepository;
    FCreditoService: TCreditoService;
  public
    [Setup]
    procedure Setup;
    [TearDown]
    procedure TearDown;
    [Test]
    procedure Teste_CenarioEdital_DevePermitir50k_QuandoLimite60k_SemNegociacoesAprovadas;
    [Test]
    procedure Teste_CenarioEdital_DeveBloquear50k_QuandoLimite60k_Com20kAprovados;
    [Test]
    procedure Teste_DevePermitir40k_QuandoLimite60k_Com20kAprovados;
    [Test]
    procedure Teste_DeveBloquearNovaNegociacao_QuandoSaldoComprometidoIncluiConcluida;
    [Test]
    procedure Teste_DevePermitirNovaNegociacao_QuandoSaldoFoiLiberadoPorCancelamento;
    [Test]
    procedure Teste_DeveBloquear_QuandoProdutorSemLimiteConfigurado;
  end;

implementation

{ TTestCreditoService }

procedure TTestCreditoService.Setup;
begin
  FProdutorRepoMock := TMockProdutorRepository.Create;
  FNegociacaoRepoMock := TMockNegociacaoRepository.Create;
  FCreditoService := TCreditoService.Create(FProdutorRepoMock, FNegociacaoRepoMock);
end;

procedure TTestCreditoService.TearDown;
begin
  FCreditoService.Free;
  // Mocks sao TInterfacedObject, liberados por contagem de referencia pelas interfaces no Service
end;

procedure TTestCreditoService.Teste_CenarioEdital_DevePermitir50k_QuandoLimite60k_SemNegociacoesAprovadas;
var
  vSituacao: TSituacaoCredito;
begin
  // Cenário: Limite de R$ 60.000,00, Aprovadas = 0, Nova = R$ 50.000,00
  FProdutorRepoMock.MockLimiteRetorno := 60000.00;
  FNegociacaoRepoMock.MockTotalComprometidoRetorno := 0.00;

  vSituacao := FCreditoService.ConsultarSituacaoCredito(1, 1, 50000.00);

  Assert.IsTrue(vSituacao.Permitido, 'Deveria permitir negociação de 50k com limite de 60k e sem aprovadas.');
  Assert.AreEqual(60000.00, vSituacao.LimiteTotal, 0.01, 'Limite total deve ser 60k.');
  Assert.AreEqual(0.00, vSituacao.SaldoComprometido, 0.01, 'Saldo comprometido deve ser 0.');
  Assert.AreEqual(60000.00, vSituacao.SaldoDisponivel, 0.01, 'Saldo disponivel deve ser 60k.');
end;

procedure TTestCreditoService.Teste_CenarioEdital_DeveBloquear50k_QuandoLimite60k_Com20kAprovados;
var
  vSituacao: TSituacaoCredito;
begin
  // Cenário do Desafio Oficial: Limite = 60k, Aprovadas = 20k, Nova = 50k -> Bloqueia (70k > 60k)
  FProdutorRepoMock.MockLimiteRetorno := 60000.00;
  FNegociacaoRepoMock.MockTotalComprometidoRetorno := 20000.00;

  vSituacao := FCreditoService.ConsultarSituacaoCredito(1, 1, 50000.00);

  Assert.IsFalse(vSituacao.Permitido, 'Deveria bloquear 50k quando ja existem 20k aprovados e limite de 60k.');
  Assert.AreEqual(40000.00, vSituacao.SaldoDisponivel, 0.01, 'Saldo disponivel antes da operacao deve ser 40k.');

  // Testar lancamento da excecao
  Assert.WillRaise(
    procedure
    begin
      FCreditoService.ValidarCredito(1, 1, 50000.00);
    end,
    ECreditoInsuficienteException,
    'Deve disparar ECreditoInsuficienteException'
  );
end;

procedure TTestCreditoService.Teste_DevePermitir40k_QuandoLimite60k_Com20kAprovados;
var
  vSituacao: TSituacaoCredito;
begin
  // Cenário: Limite = 60k, Aprovadas = 20k, Nova = 40k -> Permite exatamente no limite (60k <= 60k)
  FProdutorRepoMock.MockLimiteRetorno := 60000.00;
  FNegociacaoRepoMock.MockTotalComprometidoRetorno := 20000.00;

  vSituacao := FCreditoService.ConsultarSituacaoCredito(1, 1, 40000.00);

  Assert.IsTrue(vSituacao.Permitido, 'Deveria permitir 40k quando ja existem 20k aprovados e limite de 60k.');
  Assert.AreEqual(40000.00, vSituacao.SaldoDisponivel, 0.01, 'Saldo disponivel deve ser 40k.');
end;

procedure TTestCreditoService.Teste_DeveBloquearNovaNegociacao_QuandoSaldoComprometidoIncluiConcluida;
var
  vSituacao: TSituacaoCredito;
begin
  // O mock representa o total de uma negociação concluida, que continua comprometendo o limite.
  FProdutorRepoMock.MockLimiteRetorno := 60000.00;
  FNegociacaoRepoMock.MockTotalComprometidoRetorno := 20000.00;

  vSituacao := FCreditoService.ConsultarSituacaoCredito(1, 1, 41000.00);

  Assert.IsFalse(vSituacao.Permitido, 'Uma concluida deve continuar comprometendo o credito.');
  Assert.AreEqual(40000.00, vSituacao.SaldoDisponivel, 0.01, 'Saldo disponivel deve considerar a concluida.');
end;

procedure TTestCreditoService.Teste_DevePermitirNovaNegociacao_QuandoSaldoFoiLiberadoPorCancelamento;
var
  vSituacao: TSituacaoCredito;
begin
  // O mock representa o total comprometido apos a negociacao cancelada ser removida do calculo.
  FProdutorRepoMock.MockLimiteRetorno := 60000.00;
  FNegociacaoRepoMock.MockTotalComprometidoRetorno := 0.00;

  vSituacao := FCreditoService.ConsultarSituacaoCredito(1, 1, 50000.00);

  Assert.IsTrue(vSituacao.Permitido, 'Uma cancelada deve liberar o credito utilizado.');
  Assert.AreEqual(60000.00, vSituacao.SaldoDisponivel, 0.01, 'Saldo disponivel deve voltar ao limite total.');
end;

procedure TTestCreditoService.Teste_DeveBloquear_QuandoProdutorSemLimiteConfigurado;
begin
  FProdutorRepoMock.MockLimiteRetorno := 0.00;
  FNegociacaoRepoMock.MockTotalComprometidoRetorno := 0.00;

  Assert.WillRaise(
    procedure
    begin
      FCreditoService.ValidarCredito(1, 1, 1000.00);
    end,
    ELimiteNaoConfiguradoException,
    'Deve disparar ELimiteNaoConfiguradoException para produtor sem limite cadastrado'
  );
end;

initialization
  TDUnitX.RegisterTestFixture(TTestCreditoService);

end.
