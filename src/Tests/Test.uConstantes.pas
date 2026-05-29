unit Test.uConstantes;

{ Testes das constantes do sistema (cores, dimensoes, indices de coluna) }

interface

uses
  DUnitX.TestFramework,
  uConstantes;

type
  [TestFixture]
  // Testes de validacao das constantes definidas em uConstantes
  TTesteConstantes = class
  public
    [Test]
    procedure TesteCOL_ID_Zero;
  end;

implementation

{ TTesteConstantes }

procedure TTesteConstantes.TesteCOL_ID_Zero;
begin
  Assert.AreEqual(0, COL_ID, 'COL_ID deve ser zero (primeira coluna do grid)');
end;

end.
