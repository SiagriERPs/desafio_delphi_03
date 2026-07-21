unit uNegociacaoServiceTests;

interface

uses
  DUnitX.TestFramework,
  uNegociacao,
  uNegociacaoItem,
  uNegociacaoService,
  uStatusNegociacao,
  uFakeRepositories;

type
  [TestFixture]
  TNegociacaoServiceTests = class
  private
    FNegociacaoRepo: TFakeNegociacaoRepository;
    FLimiteRepo: TFakeLimiteCreditoRepository;
    FService: TNegociacaoService;
    function CriarNegociacao(ACodProdutor, ACodDistribuidor: Integer; AValorTotal: Currency): TNegociacao;
  public
    [Setup]
    procedure Setup;
    [TearDown]
    procedure TearDown;

    [Test]
    procedure CreditoDisponivel_SemNegociacoesComprometidas_IgualAoLimite;

    [Test]
    procedure CreditoDisponivel_ComNegociacoesComprometidas_DescontaDoLimite;

    [Test]
    procedure Salvar_DentroDoLimite_DeveInserirComoPendente;

    [Test]
    procedure Salvar_SegundaNegociacaoPendenteMesmoParUltrapassandoLimite_DeveBloquear;

    [Test]
    procedure Salvar_AcimaDoLimite_DeveLancarCreditoInsuficiente;

    [Test]
    procedure Salvar_ExemploDoDesafio_50milDentroDe60mil_DevePermitir;

    [Test]
    procedure Salvar_ExemploDoDesafio_50milCom20milAprovado_DeveBloquear;

    [Test]
    procedure Aprovar_NegociacaoPendente_DeveMudarParaAprovada;

    [Test]
    procedure Aprovar_NegociacaoJaAprovada_DeveLancarTransicaoInvalida;

    [Test]
    procedure Concluir_SemAprovarAntes_DeveLancarTransicaoInvalida;

    [Test]
    procedure Concluir_NegociacaoAprovada_DeveMudarParaConcluida;

    [Test]
    procedure Cancelar_NegociacaoPendente_DeveMudarParaCancelada;

    [Test]
    procedure Cancelar_NegociacaoConcluida_DeveLancarTransicaoInvalida;

    [Test]
    procedure Aprovar_CreditoConsumidoDesdeOCadastro_DeveBloquearNaAprovacao;
  end;

implementation

uses
  System.SysUtils,
  uNegociacaoExceptions;

function TNegociacaoServiceTests.CriarNegociacao(ACodProdutor, ACodDistribuidor: Integer; AValorTotal: Currency): TNegociacao;
var
  LItem: TNegociacaoItem;
begin
  Result := TNegociacao.Create;
  Result.CodProdutor := ACodProdutor;
  Result.CodDistribuidor := ACodDistribuidor;
  LItem := TNegociacaoItem.Create;
  LItem.Quantidade := 1;
  LItem.PrecoUnitario := AValorTotal;
  Result.Itens.Add(LItem);
end;

procedure TNegociacaoServiceTests.Setup;
begin
  FNegociacaoRepo := TFakeNegociacaoRepository.Create;
  FLimiteRepo := TFakeLimiteCreditoRepository.Create(60000);
  FService := TNegociacaoService.Create(FNegociacaoRepo, FLimiteRepo);
end;

procedure TNegociacaoServiceTests.TearDown;
begin
  FService.Free;
end;

procedure TNegociacaoServiceTests.CreditoDisponivel_SemNegociacoesComprometidas_IgualAoLimite;
begin
  FNegociacaoRepo.SomaComprometidaOverride := 0;
  Assert.AreEqual(Currency(60000), FService.CreditoDisponivel(1, 1));
end;

procedure TNegociacaoServiceTests.CreditoDisponivel_ComNegociacoesComprometidas_DescontaDoLimite;
begin
  FNegociacaoRepo.SomaComprometidaOverride := 20000;
  Assert.AreEqual(Currency(40000), FService.CreditoDisponivel(1, 1));
end;

procedure TNegociacaoServiceTests.Salvar_DentroDoLimite_DeveInserirComoPendente;
var
  LNegociacao: TNegociacao;
  LNro: Integer;
begin
  FNegociacaoRepo.SomaComprometidaOverride := 0;
  LNegociacao := CriarNegociacao(1, 1, 50000);
  try
    LNro := FService.Salvar(LNegociacao);
    Assert.IsTrue(LNro > 0);
  finally
    LNegociacao.Free;
  end;
end;

procedure TNegociacaoServiceTests.Salvar_SegundaNegociacaoPendenteMesmoParUltrapassandoLimite_DeveBloquear;
var
  LNegociacao: TNegociacao;
begin
  FNegociacaoRepo.SomaComprometidaOverride := 60000;

  LNegociacao := CriarNegociacao(1, 1, 1);
  try
    Assert.WillRaise(
      procedure
      begin
        FService.Salvar(LNegociacao);
      end,
      ECreditoInsuficienteException);
  finally
    LNegociacao.Free;
  end;
end;

procedure TNegociacaoServiceTests.Salvar_AcimaDoLimite_DeveLancarCreditoInsuficiente;
var
  LNegociacao: TNegociacao;
begin
  FNegociacaoRepo.SomaComprometidaOverride := 0;
  LNegociacao := CriarNegociacao(1, 1, 70000);
  try
    Assert.WillRaise(
      procedure
      begin
        FService.Salvar(LNegociacao);
      end,
      ECreditoInsuficienteException);
  finally
    LNegociacao.Free;
  end;
end;

procedure TNegociacaoServiceTests.Salvar_ExemploDoDesafio_50milDentroDe60mil_DevePermitir;
var
  LNegociacao: TNegociacao;
begin
  FNegociacaoRepo.SomaComprometidaOverride := 0;

  LNegociacao := CriarNegociacao(1, 1, 50000);
  try
    Assert.IsTrue(FService.Salvar(LNegociacao) > 0);
  finally
    LNegociacao.Free;
  end;
end;

procedure TNegociacaoServiceTests.Salvar_ExemploDoDesafio_50milCom20milAprovado_DeveBloquear;
var
  LNegociacao: TNegociacao;
begin
  FNegociacaoRepo.SomaComprometidaOverride := 20000;

  LNegociacao := CriarNegociacao(1, 1, 50000);
  try
    Assert.WillRaise(
      procedure
      begin
        FService.Salvar(LNegociacao);
      end,
      ECreditoInsuficienteException);
  finally
    LNegociacao.Free;
  end;
end;

procedure TNegociacaoServiceTests.Aprovar_NegociacaoPendente_DeveMudarParaAprovada;
var
  LNegociacao: TNegociacao;
  LNro: Integer;
  LRecarregada: TNegociacao;
begin
  FNegociacaoRepo.SomaComprometidaOverride := 0;
  LNegociacao := CriarNegociacao(1, 1, 10000);
  try
    LNro := FService.Salvar(LNegociacao);
  finally
    LNegociacao.Free;
  end;

  FService.Aprovar(LNro);

  LRecarregada := FService.BuscarPorNumero(LNro);
  try
    Assert.AreEqual(Ord(snAprovada), Ord(LRecarregada.Status));
  finally
    LRecarregada.Free;
  end;
end;

procedure TNegociacaoServiceTests.Aprovar_NegociacaoJaAprovada_DeveLancarTransicaoInvalida;
var
  LNegociacao: TNegociacao;
  LNro: Integer;
begin
  FNegociacaoRepo.SomaComprometidaOverride := 0;
  LNegociacao := CriarNegociacao(1, 1, 10000);
  try
    LNro := FService.Salvar(LNegociacao);
  finally
    LNegociacao.Free;
  end;

  FService.Aprovar(LNro);

  Assert.WillRaise(
    procedure
    begin
      FService.Aprovar(LNro);
    end,
    ETransicaoStatusInvalidaException);
end;

procedure TNegociacaoServiceTests.Concluir_SemAprovarAntes_DeveLancarTransicaoInvalida;
var
  LNegociacao: TNegociacao;
  LNro: Integer;
begin
  FNegociacaoRepo.SomaComprometidaOverride := 0;
  LNegociacao := CriarNegociacao(1, 1, 10000);
  try
    LNro := FService.Salvar(LNegociacao);
  finally
    LNegociacao.Free;
  end;

  Assert.WillRaise(
    procedure
    begin
      FService.Concluir(LNro);
    end,
    ETransicaoStatusInvalidaException);
end;

procedure TNegociacaoServiceTests.Concluir_NegociacaoAprovada_DeveMudarParaConcluida;
var
  LNegociacao: TNegociacao;
  LNro: Integer;
  LRecarregada: TNegociacao;
begin
  FNegociacaoRepo.SomaComprometidaOverride := 0;
  LNegociacao := CriarNegociacao(1, 1, 10000);
  try
    LNro := FService.Salvar(LNegociacao);
  finally
    LNegociacao.Free;
  end;

  FService.Aprovar(LNro);
  FService.Concluir(LNro);

  LRecarregada := FService.BuscarPorNumero(LNro);
  try
    Assert.AreEqual(Ord(snConcluida), Ord(LRecarregada.Status));
  finally
    LRecarregada.Free;
  end;
end;

procedure TNegociacaoServiceTests.Cancelar_NegociacaoPendente_DeveMudarParaCancelada;
var
  LNegociacao: TNegociacao;
  LNro: Integer;
  LRecarregada: TNegociacao;
begin
  FNegociacaoRepo.SomaComprometidaOverride := 0;
  LNegociacao := CriarNegociacao(1, 1, 10000);
  try
    LNro := FService.Salvar(LNegociacao);
  finally
    LNegociacao.Free;
  end;

  FService.Cancelar(LNro);

  LRecarregada := FService.BuscarPorNumero(LNro);
  try
    Assert.AreEqual(Ord(snCancelada), Ord(LRecarregada.Status));
  finally
    LRecarregada.Free;
  end;
end;

procedure TNegociacaoServiceTests.Cancelar_NegociacaoConcluida_DeveLancarTransicaoInvalida;
var
  LNegociacao: TNegociacao;
  LNro: Integer;
begin
  FNegociacaoRepo.SomaComprometidaOverride := 0;
  LNegociacao := CriarNegociacao(1, 1, 10000);
  try
    LNro := FService.Salvar(LNegociacao);
  finally
    LNegociacao.Free;
  end;

  FService.Aprovar(LNro);
  FService.Concluir(LNro);

  Assert.WillRaise(
    procedure
    begin
      FService.Cancelar(LNro);
    end,
    ETransicaoStatusInvalidaException);
end;

procedure TNegociacaoServiceTests.Aprovar_CreditoConsumidoDesdeOCadastro_DeveBloquearNaAprovacao;
var
  LNegociacao: TNegociacao;
  LNro: Integer;
begin
  FNegociacaoRepo.SomaComprometidaOverride := 0;
  LNegociacao := CriarNegociacao(1, 1, 50000);
  try
    LNro := FService.Salvar(LNegociacao);
  finally
    LNegociacao.Free;
  end;

  FNegociacaoRepo.SomaComprometidaOverride := 20000;

  Assert.WillRaise(
    procedure
    begin
      FService.Aprovar(LNro);
    end,
    ECreditoInsuficienteException);
end;

initialization
  TDUnitX.RegisterTestFixture(TNegociacaoServiceTests);

end.
