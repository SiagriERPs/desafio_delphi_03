unit uListagemHelper;

{ Helpers para TStringGrid: zebrado, botoes, filtro paralelo }

interface

uses
  System.SysUtils,
  System.Types,
  System.Classes,
  System.Generics.Collections,
  Vcl.Grids,
  Vcl.StdCtrls,
  Vcl.Controls,
  Vcl.Graphics;

type
  // Metodos auxiliares para formularios de listagem com TStringGrid
  TListagemAjudante = class
    // Desenha linhas com cores alternadas (zebrado) e destaca a selecionada
    class procedure DesenharLinhaZebrada(Sender: TObject; ACol, ARow: Integer;
      Rect: TRect; State: TGridDrawState);
    // Retorna o ID (coluna 0) da linha selecionada no grid
    class function IdentificadorSelecionado(const AGrid: TStringGrid): Integer;
    // Habilita/desabilita botoes conforme haja linha selecionada
    class procedure AtualizarBotoes(const AGrid: TStringGrid;
      ABtnEditar, ABtnExcluir: TButton);
    // Cria campo de busca (TEdit + TLabel) acima do grid
    class function CriarCampoBusca(const AParent: TWinControl;
      AOnChange: TNotifyEvent): TEdit;
    // Filtra indices em paralelo com TParallel.For e TInterlocked
    class function FiltrarIndices(const ACount: Integer;
      const AFiltro: string;
      const ACondicao: TFunc<Integer, Boolean>): TArray<Integer>;
    // Executa AAccao para cada linha visivel do grid (exceto cabecalho).
    // AAccao recebe o indice da linha; retorna False para interromper.
    class procedure ParaCadaLinha(const AGrid: TStringGrid;
      const AAccao: TFunc<Integer, Boolean>);
  end;

implementation

uses
  uConstantes,
  System.Threading;

{ TListagemAjudante }

class procedure TListagemAjudante.DesenharLinhaZebrada(Sender: TObject; ACol,
  ARow: Integer; Rect: TRect; State: TGridDrawState);
var
  LGrid: TStringGrid;
  LRect: TRect;
begin
  LGrid := Sender as TStringGrid;

  if ARow = 0 then
  begin
    LGrid.Canvas.Brush.Color := LGrid.FixedColor;
    LGrid.Canvas.FillRect(Rect);
    LGrid.Canvas.Font.Style := [fsBold];
    LGrid.Canvas.TextRect(Rect, Rect.Left + 2, Rect.Top + 2,
      LGrid.Cells[ACol, ARow]);
    Exit;
  end;

  if (ARow = LGrid.Row) and (LGrid.Row > 0) then
    LGrid.Canvas.Brush.Color := COR_GRID_SELECAO
  else if ARow mod 2 = 0 then
    LGrid.Canvas.Brush.Color := COR_GRID_LINHA_IMPAR
  else
    LGrid.Canvas.Brush.Color := COR_GRID_LINHA_PAR;

  LRect := Rect;
  LGrid.Canvas.FillRect(LRect);
  LGrid.Canvas.TextRect(LRect, LRect.Left + 2, LRect.Top + 2,
    LGrid.Cells[ACol, ARow]);
end;

class function TListagemAjudante.IdentificadorSelecionado(
  const AGrid: TStringGrid): Integer;
var
  LRow: Integer;
begin
  LRow := AGrid.Row;
  if (LRow > 0) and (AGrid.Cells[COL_ID, LRow] <> '') then
    Result := StrToIntDef(AGrid.Cells[COL_ID, LRow], 0)
  else
    Result := 0;
end;

class procedure TListagemAjudante.AtualizarBotoes(
  const AGrid: TStringGrid; ABtnEditar, ABtnExcluir: TButton);
var
  LTemSelecao: Boolean;
begin
  LTemSelecao := IdentificadorSelecionado(AGrid) > 0;
  ABtnEditar.Enabled := LTemSelecao;
  ABtnExcluir.Enabled := LTemSelecao;
end;

class function TListagemAjudante.CriarCampoBusca(
  const AParent: TWinControl; AOnChange: TNotifyEvent): TEdit;
var
  LLabel: TLabel;
begin
  LLabel := TLabel.Create(AParent.Owner);
  LLabel.Parent := AParent;
  LLabel.Left := 10;
  LLabel.Top := 10;
  LLabel.Caption := 'Buscar:';

  Result := TEdit.Create(AParent.Owner);
  Result.Parent := AParent;
  Result.Left := 60;
  Result.Top := 8;
  Result.Width := 250;
  Result.Anchors := [akLeft, akTop, akRight];
  Result.Text := '';
  Result.OnChange := AOnChange;
end;

class function TListagemAjudante.FiltrarIndices(const ACount: Integer;
  const AFiltro: string;
  const ACondicao: TFunc<Integer, Boolean>): TArray<Integer>;
begin
  if AFiltro = '' then
  begin
    SetLength(Result, ACount);
    for var I := 0 to ACount - 1 do
      Result[I] := I;
    Exit;
  end;

  var LFlags: TArray<Boolean>;
  SetLength(LFlags, ACount);

  TParallel.For(0, ACount - 1, procedure(I: Integer)
  begin
    LFlags[I] := ACondicao(I);
  end);

  var LCount := 0;
  for var I := 0 to ACount - 1 do
    if LFlags[I] then
      Inc(LCount);

  SetLength(Result, LCount);
  LCount := 0;
  for var I := 0 to ACount - 1 do
    if LFlags[I] then
    begin
      Result[LCount] := I;
      Inc(LCount);
    end;
end;

class procedure TListagemAjudante.ParaCadaLinha(const AGrid: TStringGrid;
  const AAccao: TFunc<Integer, Boolean>);
begin
  for var I := 1 to AGrid.RowCount - 1 do
    if not AAccao(I) then
      Break;
end;

end.
