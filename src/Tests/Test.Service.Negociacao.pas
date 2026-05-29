unit Test.Service.Negociacao;

{ Testes do servico de negociacao: salvar, aprovar, concluir, cancelar com mocks }

interface

uses
  DUnitX.TestFramework,
  System.SysUtils,
  Model.Negociacao,
  Model.ItemNegociacao,
  Service.Negociacao,
  Mock.RepositorioNegociacao,
  Mock.ServicoProdutor,
  Mock.Conexao;

type
  [TestFixture]
  // Testes de TServicoNegociacao com mocks de repositorio e transacao
  TTesteServicoNegociacao = class
  private
    // Retorna o servico com o mock para testes de desconto (sem transacao real)
    function CriarServicoParaDesconto: IServicoNegociacao;
  private
    FMockRepNegociacao: TMockRepositorioNegociacao;
    FMockServicoProdutor: TMockServicoProdutor;
    FServico: IServicoNegociacao;
  public
    [Setup]
    procedure Setup;
    [TearDown]
    procedure TearDown;

    [Test]
    procedure TesteSalvarNovaNegociacaoValida;
    [Test]
    procedure TesteSalvarSemItensDisparaExcecao;
    [Test]
    procedure TesteSalvarNegociacaoEditadaComStatusNaoPendenteDisparaExcecao;
    [Test]
    procedure TesteSalvarNegociacaoCreditoInsuficienteDisparaExcecao;
    [Test]
    procedure TesteAprovarNegociacaoValida;
    [Test]
    procedure TesteAprovarNegociacaoInexistenteDisparaExcecao;
    [Test]
    procedure TesteAprovarNegociacaoCanceladaDisparaExcecao;
    [Test]
    procedure TesteAprovarNegociacaoCreditoInsuficienteDisparaExcecao;
    [Test]
    procedure TesteConcluirNegociacaoValida;
    [Test]
    procedure TesteConcluirNegociacaoPendenteDisparaExcecao;
    [Test]
    procedure TesteCancelarNegociacaoPendente;
    [Test]
    procedure TesteCancelarNegociacaoAprovada;
    [Test]
    procedure TesteCancelarNegociacaoConcluidaDisparaExcecao;
    [Test]
    procedure TesteExcluirNegociacaoPendente;
    [Test]
    procedure TesteExcluirNegociacaoConcluidaDisparaExcecao;
    [Test]
    procedure TesteObterTotalAprovadoIncluiAprovadaEConcluida;
    [Test]
    procedure TesteDescontoPercentualFixo;
    [Test]
    procedure TesteDescontoValorFixoPorItem;
    [Test]
    procedure TesteDescontoProgressivoPorTotal;
    [Test]
    procedure TesteDescontoComCapturaDeVariavel;
  end;

implementation

{ TTesteServicoNegociacao }

procedure TTesteServicoNegociacao.Setup;
begin
  FMockRepNegociacao := TMockRepositorioNegociacao.Create;
  FMockServicoProdutor := TMockServicoProdutor.Create(1000);
  FServico := TServicoNegociacao.Create(FMockRepNegociacao, FMockServicoProdutor, TMockTransacao.Create);
end;

procedure TTesteServicoNegociacao.TearDown;
begin
  FServico := nil;
  FMockRepNegociacao := nil;
  FMockServicoProdutor := nil;
end;

function CriarItem(const AQtd: Double; const APreco: Currency): TItemNegociacao;
begin
  Result := TItemNegociacao.Create;
  Result.Quantidade := AQtd;
  Result.PrecoUnitario := APreco;
  Result.Calcular;
end;

{ TTesteServicoNegociacao }

function TTesteServicoNegociacao.CriarServicoParaDesconto: IServicoNegociacao;
begin
  Result := TServicoNegociacao.Create(
    TMockRepositorioNegociacao.Create,
    TMockServicoProdutor.Create(1000),
    TMockTransacao.Create);
end;

function CriarNegociacaoValida: TNegociacao;
begin
  Result := TNegociacao.Create;
  Result.CodigoProdutor := 1;
  Result.CodigoDistribuidor := 1;
  Result.Itens.Add(CriarItem(2, 50));
  Result.Itens.Add(CriarItem(3, 30));
  Result.RecalcularValorTotal;
end;

{ Testes de Salvar }

procedure TTesteServicoNegociacao.TesteSalvarNovaNegociacaoValida;
begin
  var LNeg := CriarNegociacaoValida;
  try
    FServico.Salvar(LNeg);

    Assert.AreEqual(1, FMockRepNegociacao.ChamadasSalvar, 'Deve chamar Salvar do repositorio');
    Assert.AreEqual(stPendente, LNeg.Status, 'Negociacao nova deve ficar Pendente');
    Assert.IsTrue(LNeg.DataCadastro > 0, 'Data de cadastro deve ser preenchida');
    Assert.AreEqual<Currency>(190, LNeg.ValorTotal, 'Valor total deve ser 2*50 + 3*30 = 190');
  finally
    LNeg.Free;
  end;
end;

procedure TTesteServicoNegociacao.TesteSalvarSemItensDisparaExcecao;
begin
  var LNeg := TNegociacao.Create;
  try
    LNeg.CodigoProdutor := 1;
    LNeg.CodigoDistribuidor := 1;
    Assert.WillRaise(
      procedure
      begin
        FServico.Salvar(LNeg);
      end,
      EArgumentException,
      'Negociacao sem itens deve disparar EArgumentException'
    );
  finally
    LNeg.Free;
  end;
end;

procedure TTesteServicoNegociacao.TesteSalvarNegociacaoEditadaComStatusNaoPendenteDisparaExcecao;
begin
  var LNeg := TNegociacao.Create;
  try
    LNeg.Identificador := 5;
    LNeg.Status := stAprovada;
    LNeg.CodigoProdutor := 1;
    LNeg.CodigoDistribuidor := 1;
    LNeg.Itens.Add(CriarItem(1, 10));

    Assert.WillRaise(
      procedure
      begin
        FServico.Salvar(LNeg);
      end,
      ETransicaoStatusInvalida,
      'Editar negociacao aprovada deve disparar ETransicaoStatusInvalida'
    );
  finally
    LNeg.Free;
  end;
end;

procedure TTesteServicoNegociacao.TesteSalvarNegociacaoCreditoInsuficienteDisparaExcecao;
begin
  FMockServicoProdutor.ConfigurarSaldo(50);

  var LNeg := CriarNegociacaoValida;
  try
    Assert.WillRaise(
      procedure
      begin
        FServico.Salvar(LNeg);
      end,
      ELimiteCreditoExcedido,
      'Credito 50 para valor 190 deve disparar ELimiteCreditoExcedido'
    );
  finally
    LNeg.Free;
  end;
end;

{ Testes de Aprovar }

procedure TTesteServicoNegociacao.TesteAprovarNegociacaoValida;
begin
  var LNeg := CriarNegociacaoValida;
  LNeg.Identificador := 10;
  FMockRepNegociacao.AdicionarNegociacao(LNeg);

  FServico.Aprovar(10);

  Assert.AreEqual(1, FMockRepNegociacao.ChamadasAlterarStatus, 'Deve chamar AlterarStatus');
  Assert.AreEqual(stAprovada, FMockRepNegociacao.UltimoStatusAlterado, 'Status deve ser Aprovada');
end;

procedure TTesteServicoNegociacao.TesteAprovarNegociacaoInexistenteDisparaExcecao;
begin
  Assert.WillRaise(
    procedure
    begin
      FServico.Aprovar(999);
    end,
    EArgumentException,
    'Aprovar negociacao inexistente deve disparar EArgumentException'
  );
end;

procedure TTesteServicoNegociacao.TesteAprovarNegociacaoCanceladaDisparaExcecao;
begin
  var LNeg := CriarNegociacaoValida;
  LNeg.Identificador := 20;
  LNeg.Status := stCancelada;
  FMockRepNegociacao.AdicionarNegociacao(LNeg);

  Assert.WillRaise(
    procedure
    begin
      FServico.Aprovar(20);
    end,
    ETransicaoStatusInvalida,
    'Aprovar negociacao cancelada deve disparar ETransicaoStatusInvalida'
  );
end;

procedure TTesteServicoNegociacao.TesteAprovarNegociacaoCreditoInsuficienteDisparaExcecao;
begin
  var LNeg := CriarNegociacaoValida;
  LNeg.Identificador := 30;
  FMockRepNegociacao.AdicionarNegociacao(LNeg);
  FMockServicoProdutor.ConfigurarSaldo(50);

  Assert.WillRaise(
    procedure
    begin
      FServico.Aprovar(30);
    end,
    ELimiteCreditoExcedido,
    'Credito 50 para negociacao 190 deve disparar ELimiteCreditoExcedido'
  );
end;

{ Testes de Concluir }

procedure TTesteServicoNegociacao.TesteConcluirNegociacaoValida;
begin
  var LNeg := CriarNegociacaoValida;
  LNeg.Identificador := 40;
  LNeg.Status := stAprovada;
  FMockRepNegociacao.AdicionarNegociacao(LNeg);

  FServico.Concluir(40);

  Assert.AreEqual(1, FMockRepNegociacao.ChamadasAlterarStatus);
  Assert.AreEqual(stConcluida, FMockRepNegociacao.UltimoStatusAlterado);
end;

procedure TTesteServicoNegociacao.TesteConcluirNegociacaoPendenteDisparaExcecao;
begin
  var LNeg := CriarNegociacaoValida;
  LNeg.Identificador := 50;
  LNeg.Status := stPendente;
  FMockRepNegociacao.AdicionarNegociacao(LNeg);

  Assert.WillRaise(
    procedure
    begin
      FServico.Concluir(50);
    end,
    ETransicaoStatusInvalida,
    'Concluir negociacao pendente deve disparar ETransicaoStatusInvalida'
  );
end;

{ Testes de Cancelar }

procedure TTesteServicoNegociacao.TesteCancelarNegociacaoPendente;
begin
  var LNeg := CriarNegociacaoValida;
  LNeg.Identificador := 60;
  LNeg.Status := stPendente;
  FMockRepNegociacao.AdicionarNegociacao(LNeg);

  FServico.Cancelar(60);

  Assert.AreEqual(1, FMockRepNegociacao.ChamadasAlterarStatus);
  Assert.AreEqual(stCancelada, FMockRepNegociacao.UltimoStatusAlterado);
end;

procedure TTesteServicoNegociacao.TesteCancelarNegociacaoAprovada;
begin
  var LNeg := CriarNegociacaoValida;
  LNeg.Identificador := 70;
  LNeg.Status := stAprovada;
  FMockRepNegociacao.AdicionarNegociacao(LNeg);

  Assert.WillRaise(
    procedure
    begin
      FServico.Cancelar(70);
    end,
    ETransicaoStatusInvalida,
    'Cancelar negociacao aprovada deve disparar ETransicaoStatusInvalida'
  );
end;

procedure TTesteServicoNegociacao.TesteCancelarNegociacaoConcluidaDisparaExcecao;
begin
  var LNeg := CriarNegociacaoValida;
  LNeg.Identificador := 80;
  LNeg.Status := stConcluida;
  FMockRepNegociacao.AdicionarNegociacao(LNeg);

  Assert.WillRaise(
    procedure
    begin
      FServico.Cancelar(80);
    end,
    ETransicaoStatusInvalida,
    'Cancelar negociacao concluida deve disparar ETransicaoStatusInvalida'
  );
end;

{ Testes de Excluir }

procedure TTesteServicoNegociacao.TesteExcluirNegociacaoPendente;
begin
  var LNeg := CriarNegociacaoValida;
  LNeg.Identificador := 90;
  LNeg.Status := stPendente;
  FMockRepNegociacao.AdicionarNegociacao(LNeg);

  FMockRepNegociacao.Excluir(90);

  Assert.AreEqual(1, FMockRepNegociacao.ChamadasExcluir, 'Deve chamar Excluir');
  var LRemovida := FMockRepNegociacao.BuscarPorId(90);
  Assert.IsNull(LRemovida, 'Negociacao deve ser removida da lista');
  LRemovida.Free;
end;

procedure TTesteServicoNegociacao.TesteExcluirNegociacaoConcluidaDisparaExcecao;
begin
  var LNeg := CriarNegociacaoValida;
  LNeg.Identificador := 95;
  LNeg.Status := stConcluida;
  FMockRepNegociacao.AdicionarNegociacao(LNeg);

  Assert.WillRaise(
    procedure
    begin
      FMockRepNegociacao.Excluir(95);
    end,
    EArgumentException,
    'Excluir negociacao concluida deve disparar EArgumentException'
  );

  var LAindaExiste := FMockRepNegociacao.BuscarPorId(95);
  try
    Assert.IsNotNull(LAindaExiste, 'Negociacao nao deve ser removida');
  finally
    LAindaExiste.Free;
  end;
end;

{ Testes de ObterTotalAprovadoProdutor }

procedure TTesteServicoNegociacao.TesteObterTotalAprovadoIncluiAprovadaEConcluida;
begin
  var LNeg1 := CriarNegociacaoValida; // ValorTotal = 190
  LNeg1.Identificador := 1;
  LNeg1.CodigoProdutor := 1;
  LNeg1.CodigoDistribuidor := 1;
  LNeg1.Status := stAprovada;
  FMockRepNegociacao.AdicionarNegociacao(LNeg1);

  var LNeg2 := CriarNegociacaoValida; // ValorTotal = 190
  LNeg2.Identificador := 2;
  LNeg2.CodigoProdutor := 1;
  LNeg2.CodigoDistribuidor := 1;
  LNeg2.Status := stConcluida;
  FMockRepNegociacao.AdicionarNegociacao(LNeg2);

  var LNeg3 := CriarNegociacaoValida; // ValorTotal = 190
  LNeg3.Identificador := 3;
  LNeg3.CodigoProdutor := 1;
  LNeg3.CodigoDistribuidor := 1;
  LNeg3.Status := stPendente;
  FMockRepNegociacao.AdicionarNegociacao(LNeg3);

  var LTotal := FMockRepNegociacao.ObterTotalAprovadoProdutor(1, 1);

  Assert.AreEqual<Currency>(380, LTotal,
    'Total deve somar apenas Aprovada(190) + Concluida(190) = 380, ignorando Pendente');
end;

{ Testes de CalcularDesconto com estrategias como anonymous methods }

procedure TTesteServicoNegociacao.TesteDescontoPercentualFixo;
var
  LServico: IServicoNegociacao;
  LDesconto: Currency;
begin
  LServico := CriarServicoParaDesconto;
  // Estrategia: 10% de desconto sobre o valor total
  LDesconto := LServico.CalcularDesconto(1000, 5,
    function(const AValorTotal: Currency; const AQuantidadeItens: Integer): Currency
    begin
      Result := AValorTotal * 0.10;
    end);
  Assert.AreEqual<Currency>(100, LDesconto, '10% de 1000 = 100');
end;

procedure TTesteServicoNegociacao.TesteDescontoValorFixoPorItem;
var
  LServico: IServicoNegociacao;
  LDesconto: Currency;
begin
  LServico := CriarServicoParaDesconto;
  // Estrategia: desconto de R$ 5,00 por item
  LDesconto := LServico.CalcularDesconto(1000, 8,
    function(const AValorTotal: Currency; const AQuantidadeItens: Integer): Currency
    begin
      Result := AQuantidadeItens * 5;
    end);
  Assert.AreEqual<Currency>(40, LDesconto, '8 itens x R$5 = R$40');
end;

procedure TTesteServicoNegociacao.TesteDescontoProgressivoPorTotal;
var
  LServico: IServicoNegociacao;
  LDesconto: Currency;
begin
  LServico := CriarServicoParaDesconto;
  // Estrategia: 5% para valores ate 500, 10% para valores acima
  LDesconto := LServico.CalcularDesconto(1000, 3,
    function(const AValorTotal: Currency; const AQuantidadeItens: Integer): Currency
    begin
      if AValorTotal > 500 then
        Result := AValorTotal * 0.10
      else
        Result := AValorTotal * 0.05;
    end);
  Assert.AreEqual<Currency>(100, LDesconto, '10% de 1000 = 100 (acima de 500)');

  LDesconto := LServico.CalcularDesconto(300, 2,
    function(const AValorTotal: Currency; const AQuantidadeItens: Integer): Currency
    begin
      if AValorTotal > 500 then
        Result := AValorTotal * 0.10
      else
        Result := AValorTotal * 0.05;
    end);
  Assert.AreEqual<Currency>(15, LDesconto, '5% de 300 = 15 (ate 500)');
end;

procedure TTesteServicoNegociacao.TesteDescontoComCapturaDeVariavel;
var
  LServico: IServicoNegociacao;
  LDesconto: Currency;
  LPercentualCustomizado: Double;
begin
  LServico := CriarServicoParaDesconto;
  // Demonstra captura de variavel externa (closure)
  LPercentualCustomizado := 7.5;
  LDesconto := LServico.CalcularDesconto(2000, 10,
    function(const AValorTotal: Currency; const AQuantidadeItens: Integer): Currency
    begin
      Result := AValorTotal * (LPercentualCustomizado / 100); // captura LPercentualCustomizado
    end);
  Assert.AreEqual<Currency>(150, LDesconto, '7.5% de 2000 = 150');
end;

end.
