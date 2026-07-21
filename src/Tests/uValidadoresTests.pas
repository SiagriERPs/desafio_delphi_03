unit uValidadoresTests;

interface

uses
  DUnitX.TestFramework;

type
  [TestFixture]
  TValidadoresTests = class
  public
    [Test]
    procedure ValidarCPF_Valido_DeveRetornarTrue;
    [Test]
    procedure ValidarCPF_Invalido_DeveRetornarFalse;
    [Test]
    procedure ValidarCPF_SequenciaRepetida_DeveRetornarFalse;
    [Test]
    procedure ValidarCNPJ_Valido_DeveRetornarTrue;
    [Test]
    procedure ValidarCNPJ_Invalido_DeveRetornarFalse;
    [Test]
    procedure ValidarCpfCnpj_TamanhoInvalido_DeveRetornarFalse;
    [Test]
    procedure ApenasNumeros_DeveRemoverFormatacao;
  end;

implementation

uses
  uValidadores;

{ TValidadoresTests }

procedure TValidadoresTests.ValidarCPF_Valido_DeveRetornarTrue;
begin
  Assert.IsTrue(ValidarCPF('529.982.247-25'));
end;

procedure TValidadoresTests.ValidarCPF_Invalido_DeveRetornarFalse;
begin
  Assert.IsFalse(ValidarCPF('123.456.789-00'));
end;

procedure TValidadoresTests.ValidarCPF_SequenciaRepetida_DeveRetornarFalse;
begin
  Assert.IsFalse(ValidarCPF('111.111.111-11'));
end;

procedure TValidadoresTests.ValidarCNPJ_Valido_DeveRetornarTrue;
begin
  Assert.IsTrue(ValidarCNPJ('11.222.333/0001-81'));
end;

procedure TValidadoresTests.ValidarCNPJ_Invalido_DeveRetornarFalse;
begin
  Assert.IsFalse(ValidarCNPJ('11.222.333/0001-00'));
end;

procedure TValidadoresTests.ValidarCpfCnpj_TamanhoInvalido_DeveRetornarFalse;
begin
  Assert.IsFalse(ValidarCpfCnpj('12345'));
end;

procedure TValidadoresTests.ApenasNumeros_DeveRemoverFormatacao;
begin
  Assert.AreEqual('11222333000181', ApenasNumeros('11.222.333/0001-81'));
end;

initialization
  TDUnitX.RegisterTestFixture(TValidadoresTests);

end.
