unit Test.Model.ItemNegociacao;

{ Testes unitarios do metodo Calcular de TItemNegociacao }

interface

uses
  DUnitX.TestFramework,
  Model.ItemNegociacao;

type
  [TestFixture]
  // Testes do calculo de ValorTotal = Quantidade * PrecoUnitario
  TTesteItemNegociacao = class
  public
    [Test]
    procedure TesteCalcularQuantidadeZero;
    [Test]
    procedure TesteCalcularPrecoZero;
    [Test]
    procedure TesteCalcularValoresPositivos;
    [Test]
    procedure TesteCalcularValoresDecimais;
  end;

implementation

{ TTesteItemNegociacao }

procedure TTesteItemNegociacao.TesteCalcularQuantidadeZero;
begin
  var LItem := TItemNegociacao.Create;
  try
    LItem.Quantidade := 0;
    LItem.PrecoUnitario := 100;
    LItem.Calcular;
    Assert.AreEqual<Currency>(0, LItem.ValorTotal, 'Qtd=0 deve resultar em 0');
  finally
    LItem.Free;
  end;
end;

procedure TTesteItemNegociacao.TesteCalcularPrecoZero;
begin
  var LItem := TItemNegociacao.Create;
  try
    LItem.Quantidade := 10;
    LItem.PrecoUnitario := 0;
    LItem.Calcular;
    Assert.AreEqual<Currency>(0, LItem.ValorTotal, 'Preco=0 deve resultar em 0');
  finally
    LItem.Free;
  end;
end;

procedure TTesteItemNegociacao.TesteCalcularValoresPositivos;
begin
  var LItem := TItemNegociacao.Create;
  try
    LItem.Quantidade := 5;
    LItem.PrecoUnitario := 20;
    LItem.Calcular;
    Assert.AreEqual<Currency>(100, LItem.ValorTotal, '5 * 20 = 100');
  finally
    LItem.Free;
  end;
end;

procedure TTesteItemNegociacao.TesteCalcularValoresDecimais;
begin
  var LItem := TItemNegociacao.Create;
  try
    LItem.Quantidade := 2.5;
    LItem.PrecoUnitario := 10.50;
    LItem.Calcular;
    Assert.AreEqual<Currency>(26.25, LItem.ValorTotal, '2.5 * 10.50 = 26.25');
  finally
    LItem.Free;
  end;
end;

end.
