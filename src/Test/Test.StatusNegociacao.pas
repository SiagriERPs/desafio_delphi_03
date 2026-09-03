unit Test.StatusNegociacao;

interface

uses
  System.SysUtils,
  DUnitX.TestFramework,
  Model.Entidade.Negociacao,
  Model.Entidade.NegociacaoItem,
  Model.Service.Negociacao,
  Model.Service.Credito,
  Test.Mocks;

type
  [TestFixture]
  TTestStatusNegociacao = class
  private
    FProdutorRepoMock: TMockProdutorRepository;
    FNegociacaoRepoMock: TMockNegociacaoRepository;
    FCreditoService: TCreditoService;
    FNegociacaoService: TNegociacaoService;
  public
    [Setup]
    procedure Setup;
    [TearDown]
    procedure TearDown;
    [Test]
    procedure Teste_DeveAprovar_QuandoStatusPendente_E_CreditoValido;
    [Test]
    procedure Teste_DeveGravarPendente_SemValidarCredito;
    [Test]
    procedure Teste_NaoDeveAprovar_QuandoStatusJaAprovada;
    [Test]
    procedure Teste_NaoDeveAprovar_QuandoStatusCancelada;
    [Test]
    procedure Teste_DeveConcluir_QuandoStatusAprovada;
    [Test]
    procedure Teste_NaoDeveConcluir_QuandoStatusPendente;
    [Test]
    procedure Teste_DeveCancelar_QuandoStatusPendenteOuAprovada;
    [Test]
    procedure Teste_NaoDeveCancelar_QuandoJaConcluida;
  end;

implementation

{ TTestStatusNegociacao }

procedure TTestStatusNegociacao.Setup;
begin
  FProdutorRepoMock := TMockProdutorRepository.Create;
  FNegociacaoRepoMock := TMockNegociacaoRepository.Create;
  FCreditoService := TCreditoService.Create(FProdutorRepoMock, FNegociacaoRepoMock);
  FNegociacaoService := TNegociacaoService.Create(FNegociacaoRepoMock, FCreditoService);
end;

procedure TTestStatusNegociacao.TearDown;
begin
  FNegociacaoService.Free;
  FCreditoService.Free;
end;

procedure TTestStatusNegociacao.Teste_DeveAprovar_QuandoStatusPendente_E_CreditoValido;
var
  vNeg: TNegociacao;
begin
  vNeg := TNegociacao.Create;
  vNeg.ID := 1;
  vNeg.IDProdutor := 1;
  vNeg.IDDistribuidor := 1;
  vNeg.Status := snPendente;
  vNeg.ValorTotal := 10000.00;
  FNegociacaoRepoMock.MockNegociacaoRetorno := vNeg;
  FProdutorRepoMock.MockLimiteRetorno := 50000.00;
  FNegociacaoRepoMock.MockTotalComprometidoRetorno := 0.00;

  FNegociacaoService.Aprovar(1);

  Assert.AreEqual(TStatusNegociacao.snAprovada, FNegociacaoRepoMock.UltimoStatusAlterado);
end;

procedure TTestStatusNegociacao.Teste_DeveGravarPendente_SemValidarCredito;
var
  vNegociacao: TNegociacao;
  vItem: TNegociacaoItem;
begin
  vNegociacao := TNegociacao.Create;
  try
    vNegociacao.IDProdutor := 1;
    vNegociacao.IDDistribuidor := 1;

    vItem := TNegociacaoItem.Create;
    vItem.IDProduto := 1;
    vItem.Quantidade := 1;
    vItem.PrecoUnitario := 100000.00;
    vNegociacao.Itens.Add(vItem);

    FProdutorRepoMock.MockLimiteRetorno := 1.00;
    FNegociacaoRepoMock.MockTotalComprometidoRetorno := 0.00;

    FNegociacaoService.Salvar(vNegociacao);

    Assert.AreEqual(TStatusNegociacao.snPendente, vNegociacao.Status,
      'A negociacao deve ser gravada como PENDENTE sem validar o credito.');
  finally
    vNegociacao.Free;
  end;
end;

procedure TTestStatusNegociacao.Teste_NaoDeveAprovar_QuandoStatusJaAprovada;
var
  vNeg: TNegociacao;
begin
  vNeg := TNegociacao.Create;
  vNeg.ID := 1;
  vNeg.Status := snAprovada;
  FNegociacaoRepoMock.MockNegociacaoRetorno := vNeg;

  Assert.WillRaise(
    procedure
    begin
      FNegociacaoService.Aprovar(1);
    end,
    EStatusInvalidoException
  );
end;

procedure TTestStatusNegociacao.Teste_NaoDeveAprovar_QuandoStatusCancelada;
var
  vNeg: TNegociacao;
begin
  vNeg := TNegociacao.Create;
  vNeg.ID := 1;
  vNeg.Status := snCancelada;
  FNegociacaoRepoMock.MockNegociacaoRetorno := vNeg;

  Assert.WillRaise(
    procedure
    begin
      FNegociacaoService.Aprovar(1);
    end,
    EStatusInvalidoException
  );
end;

procedure TTestStatusNegociacao.Teste_DeveConcluir_QuandoStatusAprovada;
var
  vNeg: TNegociacao;
begin
  vNeg := TNegociacao.Create;
  vNeg.ID := 1;
  vNeg.Status := snAprovada;
  FNegociacaoRepoMock.MockNegociacaoRetorno := vNeg;

  FNegociacaoService.Concluir(1);

  Assert.AreEqual(TStatusNegociacao.snConcluida, FNegociacaoRepoMock.UltimoStatusAlterado);
end;

procedure TTestStatusNegociacao.Teste_NaoDeveConcluir_QuandoStatusPendente;
var
  vNeg: TNegociacao;
begin
  vNeg := TNegociacao.Create;
  vNeg.ID := 1;
  vNeg.Status := snPendente;
  FNegociacaoRepoMock.MockNegociacaoRetorno := vNeg;

  Assert.WillRaise(
    procedure
    begin
      FNegociacaoService.Concluir(1);
    end,
    EStatusInvalidoException
  );
end;

procedure TTestStatusNegociacao.Teste_DeveCancelar_QuandoStatusPendenteOuAprovada;
var
  vNeg: TNegociacao;
begin
  vNeg := TNegociacao.Create;
  vNeg.ID := 1;
  vNeg.Status := snPendente;
  FNegociacaoRepoMock.MockNegociacaoRetorno := vNeg;

  FNegociacaoService.Cancelar(1);

  Assert.AreEqual(TStatusNegociacao.snCancelada, FNegociacaoRepoMock.UltimoStatusAlterado);
end;

procedure TTestStatusNegociacao.Teste_NaoDeveCancelar_QuandoJaConcluida;
var
  vNeg: TNegociacao;
begin
  vNeg := TNegociacao.Create;
  vNeg.ID := 1;
  vNeg.Status := snConcluida;
  FNegociacaoRepoMock.MockNegociacaoRetorno := vNeg;

  Assert.WillRaise(
    procedure
    begin
      FNegociacaoService.Cancelar(1);
    end,
    EStatusInvalidoException
  );
end;

initialization
  TDUnitX.RegisterTestFixture(TTestStatusNegociacao);

end.
