unit Test.Model.Negociacao;

{ Testes unitarios da entidade TNegociacao e funcoes de status }

interface

uses
  DUnitX.TestFramework,
  Model.Negociacao,
  Model.ItemNegociacao;

type
  [TestFixture]
  // Testes de criacao, recalculo de valor total e conversao de status
  TTesteNegociacao = class
  public
    [Test]
    procedure TesteCriarNegociacaoIniciaPendente;
    [Test]
    procedure TesteRecalcularValorTotalComItensVazios;
    [Test]
    procedure TesteRecalcularValorTotalComItens;
    [Test]
    procedure TesteParaCaracterePendente;
    [Test]
    procedure TesteParaCaractereAprovada;
    [Test]
    procedure TesteParaCaractereConcluida;
    [Test]
    procedure TesteParaCaractereCancelada;
    [Test]
    procedure TesteParaRotuloPendente;
    [Test]
    procedure TesteParaRotuloAprovada;
    [Test]
    procedure TesteParaRotuloConcluida;
    [Test]
    procedure TesteParaRotuloCancelada;
    [Test]
    procedure TesteDeCaractereP;
    [Test]
    procedure TesteDeCaractereA;
    [Test]
    procedure TesteDeCaractereC;
    [Test]
    procedure TesteDeCaractereX;
    [Test]
    procedure TesteDeCaractereInvalidoRetornaPendente;
  end;

implementation

{ TTesteNegociacao }

procedure TTesteNegociacao.TesteCriarNegociacaoIniciaPendente;
begin
  var LNeg := TNegociacao.Create;
  try
    Assert.AreEqual(stPendente, LNeg.Status, 'Status inicial deve ser Pendente');
    Assert.IsNotNull(LNeg.Itens, 'Lista de itens deve ser criada');
    Assert.AreEqual(0, LNeg.Itens.Count, 'Deve iniciar sem itens');
  finally
    LNeg.Free;
  end;
end;

procedure TTesteNegociacao.TesteRecalcularValorTotalComItensVazios;
begin
  var LNeg := TNegociacao.Create;
  try
    LNeg.RecalcularValorTotal;
    Assert.AreEqual<Currency>(0, LNeg.ValorTotal, 'Valor total sem itens deve ser zero');
  finally
    LNeg.Free;
  end;
end;

procedure TTesteNegociacao.TesteRecalcularValorTotalComItens;
begin
  var LNeg := TNegociacao.Create;
  try
    var LItem1 := TItemNegociacao.Create;
    LItem1.Quantidade := 2;
    LItem1.PrecoUnitario := 50;
    LItem1.Calcular;
    LNeg.Itens.Add(LItem1);

    var LItem2 := TItemNegociacao.Create;
    LItem2.Quantidade := 3;
    LItem2.PrecoUnitario := 30;
    LItem2.Calcular;
    LNeg.Itens.Add(LItem2);

    LNeg.RecalcularValorTotal;
    Assert.AreEqual<Currency>(190, LNeg.ValorTotal, '2*50 + 3*30 = 190');
  finally
    LNeg.Free;
  end;
end;

procedure TTesteNegociacao.TesteParaCaracterePendente;
begin
  Assert.AreEqual('P', StatusParaCaractere(stPendente));
end;

procedure TTesteNegociacao.TesteParaCaractereAprovada;
begin
  Assert.AreEqual('A', StatusParaCaractere(stAprovada));
end;

procedure TTesteNegociacao.TesteParaCaractereConcluida;
begin
  Assert.AreEqual('C', StatusParaCaractere(stConcluida));
end;

procedure TTesteNegociacao.TesteParaCaractereCancelada;
begin
  Assert.AreEqual('X', StatusParaCaractere(stCancelada));
end;

procedure TTesteNegociacao.TesteParaRotuloPendente;
begin
  Assert.AreEqual('Pendente', StatusParaRotulo(stPendente));
end;

procedure TTesteNegociacao.TesteParaRotuloAprovada;
begin
  Assert.AreEqual('Aprovada', StatusParaRotulo(stAprovada));
end;

procedure TTesteNegociacao.TesteParaRotuloConcluida;
begin
  Assert.AreEqual('Concluida', StatusParaRotulo(stConcluida));
end;

procedure TTesteNegociacao.TesteParaRotuloCancelada;
begin
  Assert.AreEqual('Cancelada', StatusParaRotulo(stCancelada));
end;

procedure TTesteNegociacao.TesteDeCaractereP;
begin
  Assert.AreEqual(stPendente, StatusDeCaractere('P'));
end;

procedure TTesteNegociacao.TesteDeCaractereA;
begin
  Assert.AreEqual(stAprovada, StatusDeCaractere('A'));
end;

procedure TTesteNegociacao.TesteDeCaractereC;
begin
  Assert.AreEqual(stConcluida, StatusDeCaractere('C'));
end;

procedure TTesteNegociacao.TesteDeCaractereX;
begin
  Assert.AreEqual(stCancelada, StatusDeCaractere('X'));
end;

procedure TTesteNegociacao.TesteDeCaractereInvalidoRetornaPendente;
begin
  Assert.AreEqual(stPendente, StatusDeCaractere('Z'), 'Caractere invalido deve retornar Pendente');
end;

end.
