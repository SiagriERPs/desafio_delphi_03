unit Test.Service.Produtor;

{ Testes do servico de produtor: CRUD e criptografia de CPF_CNPJ }

interface

uses
  DUnitX.TestFramework,
  System.SysUtils,
  Model.Produtor,
  Service.Produtor,
  Mock.RepositorioProdutor,
  Mock.RepositorioNegociacao,
  Mock.Conexao;

type
  [TestFixture]
  TTesteServicoProdutor = class
  private
    FMockRepProdutor: TMockRepositorioProdutor;
    FMockRepNegociacao: TMockRepositorioNegociacao;
    FServico: IServicoProdutor;
  public
    [Setup]
    procedure Setup;
    [TearDown]
    procedure TearDown;

    [Test]
    procedure TesteSalvarNovoProdutor;
    [Test]
    procedure TesteSalvarChamaRepositorio;
    [Test]
    procedure TesteSalvarCpfCnpjCriptografado;
    [Test]
    procedure TesteBuscarPorIdDecifraCpfCnpj;
    [Test]
    procedure TesteBuscarTodosDecifraCpfCnpj;
    [Test]
    procedure TesteBuscarPorCpfCnpj;
    [Test]
    procedure TesteExcluir;
  end;

implementation

{ TTesteServicoProdutor }

procedure TTesteServicoProdutor.Setup;
begin
  FMockRepProdutor := TMockRepositorioProdutor.Create;
  FMockRepNegociacao := TMockRepositorioNegociacao.Create;
  FServico := TServicoProdutor.Create(FMockRepProdutor, FMockRepNegociacao, TMockTransacao.Create);
end;

procedure TTesteServicoProdutor.TearDown;
begin
  FServico := nil;
  FMockRepProdutor := nil;
  FMockRepNegociacao := nil;
end;

procedure TTesteServicoProdutor.TesteSalvarNovoProdutor;
begin
  var LProd := TProdutor.Create;
  try
    LProd.Nome := 'Produtor Teste';
    LProd.CpfCnpj := '123.456.789-00';
    FServico.Salvar(LProd);

    Assert.IsTrue(LProd.Identificador > 0, 'Deve atribuir ID ao salvar');
  finally
    LProd.Free;
  end;
end;

procedure TTesteServicoProdutor.TesteSalvarChamaRepositorio;
begin
  var LProd := TProdutor.Create;
  try
    LProd.Nome := 'Produtor Teste';
    LProd.CpfCnpj := '123.456.789-00';
    FServico.Salvar(LProd);

    Assert.AreEqual(1, FMockRepProdutor.ChamadasSalvar, 'Deve chamar Salvar do repositorio');
  finally
    LProd.Free;
  end;
end;

procedure TTesteServicoProdutor.TesteSalvarCpfCnpjCriptografado;
begin
  var LProd := TProdutor.Create;
  try
    LProd.Nome := 'Produtor Teste';
    LProd.CpfCnpj := '123.456.789-00';
    FServico.Salvar(LProd);

    // Busca o produtor diretamente no repositorio (sem passar pelo servico)
    var LProdBanco := FMockRepProdutor.BuscarPorId(LProd.Identificador);
    try
      Assert.IsNotNull(LProdBanco, 'Produtor deve existir no repositorio');
      Assert.AreNotEqual('123.456.789-00', LProdBanco.CpfCnpj,
        'CPF_CNPJ no repositorio deve estar cifrado');
    finally
      LProdBanco.Free;
    end;
  finally
    LProd.Free;
  end;
end;

procedure TTesteServicoProdutor.TesteBuscarPorIdDecifraCpfCnpj;
begin
  var LProd := TProdutor.Create;
  try
    LProd.Nome := 'Produtor Teste';
    LProd.CpfCnpj := '123.456.789-00';
    FServico.Salvar(LProd);

    var LResultado := FServico.BuscarPorId(LProd.Identificador);
    try
      Assert.IsNotNull(LResultado, 'Deve encontrar o produtor');
      Assert.AreEqual('123.456.789-00', LResultado.CpfCnpj,
        'CPF_CNPJ deve ser decifrado ao buscar');
    finally
      LResultado.Free;
    end;
  finally
    LProd.Free;
  end;
end;

procedure TTesteServicoProdutor.TesteBuscarTodosDecifraCpfCnpj;
begin
  var LProd := TProdutor.Create;
  try
    LProd.Nome := 'Produtor Teste';
    LProd.CpfCnpj := '999.888.777-66';
    FServico.Salvar(LProd);

    var LLista := FServico.BuscarTodos;
    try
      Assert.AreEqual(1, LLista.Count, 'Deve retornar um produtor');
      Assert.AreEqual('999.888.777-66', LLista[0].CpfCnpj,
        'CPF_CNPJ deve ser decifrado em BuscarTodos');
    finally
      LLista.Free;
    end;
  finally
    LProd.Free;
  end;
end;

procedure TTesteServicoProdutor.TesteBuscarPorCpfCnpj;
begin
  var LProd := TProdutor.Create;
  try
    LProd.Nome := 'Produtor Teste';
    LProd.CpfCnpj := '111.222.333-44';
    FServico.Salvar(LProd);

    var LResultado := FServico.BuscarPorCpfCnpj('111.222.333-44');
    try
      Assert.IsNotNull(LResultado, 'Deve encontrar por CPF/CNPJ');
      Assert.AreEqual('Produtor Teste', LResultado.Nome);
    finally
      LResultado.Free;
    end;
  finally
    LProd.Free;
  end;
end;

procedure TTesteServicoProdutor.TesteExcluir;
begin
  var LProd := TProdutor.Create;
  try
    LProd.Nome := 'Produtor Excluir';
    LProd.CpfCnpj := '000.000.000-00';
    FServico.Salvar(LProd);

    var LId := LProd.Identificador;
    FServico.Excluir(LId);

    var LResultado := FServico.BuscarPorId(LId);
    try
      Assert.IsNull(LResultado, 'Produtor excluido nao deve ser encontrado');
    finally
      LResultado.Free;
    end;
  finally
    LProd.Free;
  end;
end;

end.
