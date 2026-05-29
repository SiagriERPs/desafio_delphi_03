unit Test.uCriptografia;

{ Testes de criptografia: roundtrip e casos limite }

interface

uses
  DUnitX.TestFramework,
  uCriptografia;

type
  [TestFixture]
  TTesteCriptografia = class
  public
    [Test]
    procedure TesteCriptografarDescriptografar;
    [Test]
    procedure TesteStringVazia;
    [Test]
    procedure TesteCaracteresEspeciais;
    [Test]
    procedure TesteAcentos;
    [Test]
    procedure TesteValorCifradoDiferenteDoOriginal;
    [Test]
    procedure TesteConsistencia;
    [Test]
    procedure TesteEntradaVaziaNaoCifra;
  end;

implementation

{ TTesteCriptografia }

procedure TTesteCriptografia.TesteCriptografarDescriptografar;
begin
  var LOriginal := '123.456.789-00';
  var LCifrado := TCriptografia.Criptografar(LOriginal);
  var LDecifrado := TCriptografia.Descriptografar(LCifrado);
  Assert.AreEqual(LOriginal, LDecifrado, 'Roundtrip deve restaurar o valor original');
end;

procedure TTesteCriptografia.TesteStringVazia;
begin
  var LCifrado := TCriptografia.Criptografar('');
  var LDecifrado := TCriptografia.Descriptografar(LCifrado);
  Assert.AreEqual('', LDecifrado, 'String vazia deve permanecer vazia apos roundtrip');
end;

procedure TTesteCriptografia.TesteCaracteresEspeciais;
begin
  var LOriginal := '!@#$%&*()_+-=[]{}|;:,.<>?/';
  var LDecifrado := TCriptografia.Descriptografar(TCriptografia.Criptografar(LOriginal));
  Assert.AreEqual(LOriginal, LDecifrado, 'Caracteres especiais devem ser preservados');
end;

procedure TTesteCriptografia.TesteAcentos;
begin
  var LOriginal := 'São João da Barra - CPF: 123.456.789-00';
  var LDecifrado := TCriptografia.Descriptografar(TCriptografia.Criptografar(LOriginal));
  Assert.AreEqual(LOriginal, LDecifrado, 'Acentos e UTF-8 devem ser preservados');
end;

procedure TTesteCriptografia.TesteValorCifradoDiferenteDoOriginal;
begin
  var LOriginal := '123.456.789-00';
  var LCifrado := TCriptografia.Criptografar(LOriginal);
  Assert.AreNotEqual(LOriginal, LCifrado, 'Valor cifrado deve ser diferente do original');
end;

procedure TTesteCriptografia.TesteConsistencia;
begin
  var LOriginal := 'Teste de consistencia';
  var LCifrado1 := TCriptografia.Criptografar(LOriginal);
  var LCifrado2 := TCriptografia.Criptografar(LOriginal);
  Assert.AreEqual(LCifrado1, LCifrado2,
    'AES-256 com IV fixo deve produzir ciphertext identico');
  Assert.AreEqual(TCriptografia.Descriptografar(LCifrado1), LOriginal,
    'Cada cifra deve decifrar corretamente');
end;

procedure TTesteCriptografia.TesteEntradaVaziaNaoCifra;
begin
  Assert.AreEqual('', TCriptografia.Criptografar(''),
    'String vazia deve retornar string vazia');
  Assert.AreEqual('', TCriptografia.Descriptografar(''),
    'String vazia decifrada deve retornar string vazia');
end;

end.
