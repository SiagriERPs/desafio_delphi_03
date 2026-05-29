unit Test.uListagemHelper;

{ Testes do metodo FiltrarIndices e ParaCadaLinha de TListagemAjudante }

interface

uses
  DUnitX.TestFramework,
  System.Generics.Collections,
  Vcl.Grids,
  uListagemHelper;

type
  [TestFixture]
  // Testes de filtragem paralela de indices com TParallel.For
  TTesteListagemAjudante = class
  public
    [Test]
    procedure TesteFiltrarIndicesVazio;
    [Test]
    procedure TesteFiltrarIndicesSemFiltroRetornaTodos;
    [Test]
    procedure TesteFiltrarIndicesComFiltro;
    [Test]
    procedure TesteFiltrarIndicesSemMatch;
    [Test]
    procedure TesteFiltrarIndicesOrdemCrescente;
    [Test]
    procedure TesteParaCadaLinhaProcessaTodasAsLinhas;
    [Test]
    procedure TesteParaCadaLinhaInterrompeComFalse;
    [Test]
    procedure TesteParaCadaLinhaCapturaVariavelExterna;
  end;

implementation

uses
  System.SysUtils,
  Vcl.Forms;

{ TTesteListagemAjudante }

procedure TTesteListagemAjudante.TesteFiltrarIndicesVazio;
var
  LIndices: TArray<Integer>;
begin
  LIndices := TListagemAjudante.FiltrarIndices(0, '',
    function(I: Integer): Boolean
    begin
      Result := True;
    end);

  Assert.AreEqual(0, Length(LIndices), 'Lista vazia deve retornar array vazio');
end;

procedure TTesteListagemAjudante.TesteFiltrarIndicesSemFiltroRetornaTodos;
var
  LIndices: TArray<Integer>;
  I: Integer;
begin
  LIndices := TListagemAjudante.FiltrarIndices(5, '',
    function(I: Integer): Boolean
    begin
      Result := True;
    end);

  Assert.AreEqual(5, Length(LIndices), 'Sem filtro deve retornar todos os indices');
  for I := 0 to 4 do
    Assert.AreEqual(I, LIndices[I], 'Indice ' + IntToStr(I) + ' deve estar na posicao ' + IntToStr(I));
end;

procedure TTesteListagemAjudante.TesteFiltrarIndicesComFiltro;
var
  LIndices: TArray<Integer>;
begin
  LIndices := TListagemAjudante.FiltrarIndices(10, 'filtro',
    function(I: Integer): Boolean
    begin
      Result := I mod 2 = 0;
    end);

  Assert.AreEqual(5, Length(LIndices), 'Metade dos numeros de 0..9 sao pares');
  Assert.AreEqual(0, LIndices[0], 'Primeiro par');
  Assert.AreEqual(2, LIndices[1], 'Segundo par');
  Assert.AreEqual(4, LIndices[2], 'Terceiro par');
  Assert.AreEqual(6, LIndices[3], 'Quarto par');
  Assert.AreEqual(8, LIndices[4], 'Quinto par');
end;

procedure TTesteListagemAjudante.TesteFiltrarIndicesSemMatch;
var
  LIndices: TArray<Integer>;
begin
  LIndices := TListagemAjudante.FiltrarIndices(5, 'filtro',
    function(I: Integer): Boolean
    begin
      Result := False;
    end);

  Assert.AreEqual(0, Length(LIndices), 'Sem match deve retornar array vazio');
end;

procedure TTesteListagemAjudante.TesteFiltrarIndicesOrdemCrescente;
var
  LIndices: TArray<Integer>;
begin
  LIndices := TListagemAjudante.FiltrarIndices(10, 'filtro',
    function(I: Integer): Boolean
    begin
      Result := I >= 7;
    end);

  Assert.AreEqual(3, Length(LIndices), 'Indices 7, 8 e 9');
  Assert.AreEqual(7, LIndices[0], 'Primeiro deve ser 7');
  Assert.AreEqual(8, LIndices[1], 'Segundo deve ser 8');
  Assert.AreEqual(9, LIndices[2], 'Terceiro deve ser 9');
end;

{ Testes de ParaCadaLinha com anonymous methods }

function CriarGridComLinhas(const ALinhas: Integer): TStringGrid;
begin
  Result := TStringGrid.Create(nil);
  Result.RowCount := ALinhas + 1; // +1 cabecalho
  Result.ColCount := 2;
  for var I := 0 to ALinhas - 1 do
  begin
    Result.Cells[0, I + 1] := IntToStr(I + 1);
    Result.Cells[1, I + 1] := 'Item ' + IntToStr(I + 1);
  end;
end;

procedure TTesteListagemAjudante.TesteParaCadaLinhaProcessaTodasAsLinhas;
var
  LGrid: TStringGrid;
  LContador: Integer;
begin
  LGrid := CriarGridComLinhas(5);
  try
    LContador := 0;
    TListagemAjudante.ParaCadaLinha(LGrid,
      function(I: Integer): Boolean
      begin
        Inc(LContador);
        Result := True;
      end);
    Assert.AreEqual(5, LContador, 'Deve processar todas as 5 linhas');
  finally
    LGrid.Free;
  end;
end;

procedure TTesteListagemAjudante.TesteParaCadaLinhaInterrompeComFalse;
var
  LGrid: TStringGrid;
  LContador: Integer;
begin
  LGrid := CriarGridComLinhas(10);
  try
    LContador := 0;
    TListagemAjudante.ParaCadaLinha(LGrid,
      function(I: Integer): Boolean
      begin
        Inc(LContador);
        Result := LContador < 3; // interrompe apos 3 iteracoes
      end);
    Assert.AreEqual(3, LContador, 'Deve parar apos 3 iteracoes');
  finally
    LGrid.Free;
  end;
end;

procedure TTesteListagemAjudante.TesteParaCadaLinhaCapturaVariavelExterna;
var
  LGrid: TStringGrid;
  LSoma: Integer;
begin
  LGrid := CriarGridComLinhas(4);
  try
    LSoma := 0;
    // Demonstra captura de variavel externa (closure) pelo anonymous method
    TListagemAjudante.ParaCadaLinha(LGrid,
      function(I: Integer): Boolean
      begin
        LSoma := LSoma + I; // captura LSoma do escopo externo
        Result := True;
      end);
    Assert.AreEqual(10, LSoma, 'Soma dos indices 1+2+3+4 = 10');
  finally
    LGrid.Free;
  end;
end;

end.
