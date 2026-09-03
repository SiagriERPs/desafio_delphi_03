unit Test.Validadores;

interface

uses
  DUnitX.TestFramework,
  Model.Service.Validadores;

type
  [TestFixture]
  TTestValidadores = class
  public
    [Test]
    procedure Teste_ValidarCPF_Valido;
    [Test]
    procedure Teste_ValidarCPF_Invalido;
    [Test]
    procedure Teste_ValidarCNPJ_Valido;
    [Test]
    procedure Teste_ValidarCNPJ_Invalido;
    [Test]
    procedure Teste_FormatarCPFouCNPJ;
  end;

implementation

{ TTestValidadores }

procedure TTestValidadores.Teste_ValidarCPF_Valido;
begin
  // CPF ficticio com digitos validos
  Assert.IsTrue(TValidadores.ValidarCPF('11144477735'));
  Assert.IsTrue(TValidadores.ValidarCPF('52998224725'));
end;

procedure TTestValidadores.Teste_ValidarCPF_Invalido;
begin
  Assert.IsFalse(TValidadores.ValidarCPF('11111111111'));
  Assert.IsFalse(TValidadores.ValidarCPF('12345678900'));
  Assert.IsFalse(TValidadores.ValidarCPF('123'));
end;

procedure TTestValidadores.Teste_ValidarCNPJ_Valido;
begin
  // CNPJ ficticio com digitos validos
  Assert.IsTrue(TValidadores.ValidarCNPJ('11.222.333/0001-81'));
  Assert.IsTrue(TValidadores.ValidarCNPJ('11444777000161'));
end;

procedure TTestValidadores.Teste_ValidarCNPJ_Invalido;
begin
  Assert.IsFalse(TValidadores.ValidarCNPJ('11222333000100'));
  Assert.IsFalse(TValidadores.ValidarCNPJ('00000000000000'));
  Assert.IsFalse(TValidadores.ValidarCNPJ('123'));
end;

procedure TTestValidadores.Teste_FormatarCPFouCNPJ;
begin
  Assert.AreEqual('111.444.777-35', TValidadores.FormatarCPFouCNPJ('11144477735'));
  Assert.AreEqual('11.444.777/0001-61', TValidadores.FormatarCPFouCNPJ('11444777000161'));
end;

initialization
  TDUnitX.RegisterTestFixture(TTestValidadores);

end.
