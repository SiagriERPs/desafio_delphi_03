unit frm.Distribuidor;

{ Listagem de distribuidores com grid, busca, novo/editar/excluir }

interface

uses
  System.SysUtils,
  System.Classes,
  System.Types,
  Vcl.Controls,
  Vcl.Forms,
  Vcl.Dialogs,
  Vcl.Grids,
  uListagemHelper,
  System.Generics.Collections,
  Repository.Interfaces,
  Service.Distribuidor,
  CompositionRoot,
  Model.Distribuidor,
  frm.ListagemBase;

type
  // Listagem de distribuidores herdando de TfrmListagemBase
  TfrmDistribuidor = class(TfrmListagemBase)
    procedure FormCreate(Sender: TObject);
    procedure grdDadosMouseMove(Sender: TObject; Shift: TShiftState; X, Y: Integer);
  private
    FServico: IServicoDistribuidor;
    FPrecisaCorrecao: TArray<Boolean>;
  protected
    function BuscarTodosRepositorio: TObjectList<TObject>; override;
    function FiltrarCondicao(const AIndex: Integer; const AFiltro: string): Boolean; override;
    procedure CarregarDadosGrid(const AIndices: TArray<Integer>); override;
    function NovoRegistro: Boolean; override;
    function EditarRegistro(const AId: Integer): Boolean; override;
    function ExcluirNoRepositorio(const AId: Integer): Boolean; override;
    function MensagemExclusao: string; override;
    procedure ConfigurarColunas; override;
    procedure DesenharLinhaZebrada(Sender: TObject; ACol, ARow: Integer; Rect: TRect; State: TGridDrawState); override;
  end;

implementation

{$R *.dfm}

uses
  uConstantes,
  frm.EditorDistribuidor;

function CnpjEstaCifrado(const ACnpj: string): Boolean;
begin
  Result := (Pos('.', ACnpj) = 0) and (Pos('/', ACnpj) = 0);
end;

{ TfrmDistribuidor }

procedure TfrmDistribuidor.FormCreate(Sender: TObject);
begin
  FServico := TCompositionRoot.ObterServicoDistribuidor;
  inherited;
  grdDados.OnMouseMove := grdDadosMouseMove;
  grdDados.ShowHint := True;
end;

function TfrmDistribuidor.BuscarTodosRepositorio: TObjectList<TObject>;
begin
    Result := TObjectList<TObject>(FServico.BuscarTodos);
end;

function TfrmDistribuidor.FiltrarCondicao(const AIndex: Integer; const AFiltro: string): Boolean;
var
  LE: TDistribuidor;
begin
  LE := TDistribuidor(FListaCompleta[AIndex]);
  Result := (Pos(UpperCase(AFiltro), UpperCase(LE.Nome)) > 0) or
            (Pos(UpperCase(AFiltro), UpperCase(LE.Cnpj)) > 0);
end;

procedure TfrmDistribuidor.CarregarDadosGrid(const AIndices: TArray<Integer>);
var
  I: Integer;
  LE: TDistribuidor;
begin
  SetLength(FPrecisaCorrecao, Length(AIndices) + 1);
  grdDados.RowCount := Length(AIndices) + 1;
  for I := 0 to High(AIndices) do
  begin
    LE := TDistribuidor(FListaCompleta[AIndices[I]]);
    FPrecisaCorrecao[I + 1] := CnpjEstaCifrado(LE.Cnpj);
    if FPrecisaCorrecao[I + 1] then
      grdDados.Cells[0, I + 1] := LE.Identificador.ToString + ' *'
    else
      grdDados.Cells[0, I + 1] := LE.Identificador.ToString;
    grdDados.Cells[1, I + 1] := LE.Nome;
    grdDados.Cells[2, I + 1] := LE.Cnpj;
  end;
end;

procedure TfrmDistribuidor.DesenharLinhaZebrada(Sender: TObject; ACol, ARow: Integer;
  Rect: TRect; State: TGridDrawState);
begin
  if (ARow > 0) and (ARow < Length(FPrecisaCorrecao)) and FPrecisaCorrecao[ARow] then
  begin
    with TStringGrid(Sender).Canvas do
    begin
      Brush.Color := COR_GRID_ERRO;
      FillRect(Rect);
      TextRect(Rect, Rect.Left + 2, Rect.Top + 2, TStringGrid(Sender).Cells[ACol, ARow]);
    end;
    Exit;
  end;
  inherited;
end;

procedure TfrmDistribuidor.grdDadosMouseMove(Sender: TObject; Shift: TShiftState;
  X, Y: Integer);
var
  LCol, LRow: Integer;
begin
  grdDados.MouseToCell(X, Y, LCol, LRow);
  if (LRow > 0) and (LRow < Length(FPrecisaCorrecao)) and FPrecisaCorrecao[LRow] then
    grdDados.Hint := 'CNPJ no formato antigo - abra e salve novamente para corrigir'
  else
    grdDados.Hint := '';
end;

procedure TfrmDistribuidor.ConfigurarColunas;
begin
  lblTitulo.Caption := 'Distribuidores';
  grdDados.ColWidths[0] := LARGURA_COL_ID;
  grdDados.ColWidths[1] := 220;
  grdDados.ColWidths[2] := LARGURA_COL_CPF_CNPJ;
  grdDados.Cells[0, 0] := 'ID';
  grdDados.Cells[1, 0] := 'Nome';
  grdDados.Cells[2, 0] := 'CNPJ';
end;

function TfrmDistribuidor.NovoRegistro: Boolean;
var
  LEditor: TfrmEditorDistribuidor;
begin
  LEditor := TfrmEditorDistribuidor.Create(Self);
  try
    Result := LEditor.Executar;
  finally
    LEditor.Free;
  end;
end;

function TfrmDistribuidor.EditarRegistro(const AId: Integer): Boolean;
var
  LEditor: TfrmEditorDistribuidor;
begin
  LEditor := TfrmEditorDistribuidor.Create(Self);
  try
    Result := LEditor.Executar(AId);
  finally
    LEditor.Free;
  end;
end;

function TfrmDistribuidor.ExcluirNoRepositorio(const AId: Integer): Boolean;
begin
  FServico.Excluir(AId);
  Result := True;
end;

function TfrmDistribuidor.MensagemExclusao: string;
begin
  Result := 'Confirma a exclusao deste distribuidor?';
end;

end.
