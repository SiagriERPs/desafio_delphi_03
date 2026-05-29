unit frm.Negociacao;

{ Listagem de negociacoes com grid, busca, novo/editar/excluir }

interface

uses
  System.SysUtils,
  System.Classes,
  Vcl.Controls,
  Vcl.Forms,
  Vcl.Dialogs,
  uListagemHelper,
  System.Generics.Collections,
  Model.Negociacao,
  Repository.Interfaces,
  CompositionRoot,
  frm.ListagemBase;

type
  // Listagem de negociacoes herdando de TfrmListagemBase
  TfrmNegociacao = class(TfrmListagemBase)
    procedure FormCreate(Sender: TObject);
  private
    FRepositorio: IRepositorioNegociacao;
  protected
    function BuscarTodosRepositorio: TObjectList<TObject>; override;
    function FiltrarCondicao(const AIndex: Integer; const AFiltro: string): Boolean; override;
    procedure CarregarDadosGrid(const AIndices: TArray<Integer>); override;
    function NovoRegistro: Boolean; override;
    function EditarRegistro(const AId: Integer): Boolean; override;
    function ExcluirNoRepositorio(const AId: Integer): Boolean; override;
    function MensagemExclusao: string; override;
    procedure ConfigurarColunas; override;
  end;

implementation

{$R *.dfm}

uses
  uConstantes,
  frm.EditorNegociacao;

{ TfrmNegociacao }

procedure TfrmNegociacao.FormCreate(Sender: TObject);
begin
  FRepositorio := TCompositionRoot.ObterRepositorioNegociacao;
  inherited;
end;

function TfrmNegociacao.BuscarTodosRepositorio: TObjectList<TObject>;
begin
  Result := TObjectList<TObject>(FRepositorio.BuscarTodos);
end;

function TfrmNegociacao.FiltrarCondicao(const AIndex: Integer; const AFiltro: string): Boolean;
var
  LE: TNegociacao;
begin
  LE := TNegociacao(FListaCompleta[AIndex]);
  Result := (Pos(UpperCase(AFiltro), UpperCase(LE.NomeProdutor)) > 0) or
            (Pos(UpperCase(AFiltro), UpperCase(LE.NomeDistribuidor)) > 0);
end;

procedure TfrmNegociacao.CarregarDadosGrid(const AIndices: TArray<Integer>);
var
  I: Integer;
  LE: TNegociacao;
begin
  grdDados.RowCount := Length(AIndices) + 1;
  for I := 0 to High(AIndices) do
  begin
    LE := TNegociacao(FListaCompleta[AIndices[I]]);
    grdDados.Cells[0, I + 1] := LE.Identificador.ToString;
    grdDados.Cells[1, I + 1] := LE.NomeProdutor;
    grdDados.Cells[2, I + 1] := LE.NomeDistribuidor;
    grdDados.Cells[3, I + 1] := StatusParaRotulo(LE.Status);
    grdDados.Cells[4, I + 1] := DateToStr(LE.DataCadastro);
    if LE.DataAprovacao > 0 then
      grdDados.Cells[5, I + 1] := DateToStr(LE.DataAprovacao);
    if LE.DataConclusao > 0 then
      grdDados.Cells[6, I + 1] := DateToStr(LE.DataConclusao);
    if LE.DataCancelamento > 0 then
      grdDados.Cells[7, I + 1] := DateToStr(LE.DataCancelamento);
    grdDados.Cells[8, I + 1] := FormatCurr('R$ #,##0.00', LE.ValorTotal);
  end;
end;

procedure TfrmNegociacao.ConfigurarColunas;
begin
  lblTitulo.Caption := 'Negociacoes';
  grdDados.ColCount := 9;
  grdDados.ColWidths[0] := LARGURA_COL_ID;
  grdDados.ColWidths[1] := LARGURA_COL_NOME_PRODUTOR;
  grdDados.ColWidths[2] := LARGURA_COL_NOME_DISTRIBUIDOR;
  grdDados.ColWidths[3] := LARGURA_COL_STATUS;
  grdDados.ColWidths[4] := LARGURA_COL_DATA;
  grdDados.ColWidths[5] := LARGURA_COL_DATA;
  grdDados.ColWidths[6] := LARGURA_COL_DATA;
  grdDados.ColWidths[7] := LARGURA_COL_DATA;
  grdDados.ColWidths[8] := LARGURA_COL_VALOR;
  grdDados.Cells[0, 0] := 'Cod.';
  grdDados.Cells[1, 0] := 'Produtor';
  grdDados.Cells[2, 0] := 'Distribuidor';
  grdDados.Cells[3, 0] := 'Status';
  grdDados.Cells[4, 0] := 'Dt. Cadastro';
  grdDados.Cells[5, 0] := 'Dt. Aprovacao';
  grdDados.Cells[6, 0] := 'Dt. Conclusao';
  grdDados.Cells[7, 0] := 'Dt. Cancelamento';
  grdDados.Cells[8, 0] := 'Total';
end;

function TfrmNegociacao.NovoRegistro: Boolean;
var
  LEditor: TfrmEditorNegociacao;
begin
  LEditor := TfrmEditorNegociacao.Create(Self);
  try
    Result := LEditor.Executar;
  finally
    LEditor.Free;
  end;
end;

function TfrmNegociacao.EditarRegistro(const AId: Integer): Boolean;
var
  LEditor: TfrmEditorNegociacao;
  I: Integer;
  LNeg: TNegociacao;
begin
  for I := 0 to FListaCompleta.Count - 1 do
  begin
    LNeg := TNegociacao(FListaCompleta[I]);
    if LNeg.Identificador = AId then
    begin
      if LNeg.Status = stConcluida then
      begin
        ShowMessage('Nao e possivel editar uma negociacao concluida.');
        Exit(False);
      end;
      Break;
    end;
  end;

  LEditor := TfrmEditorNegociacao.Create(Self);
  try
    Result := LEditor.Executar(AId);
  finally
    LEditor.Free;
  end;
end;

function TfrmNegociacao.ExcluirNoRepositorio(const AId: Integer): Boolean;
begin
  FRepositorio.Excluir(AId);
  Result := True;
end;

function TfrmNegociacao.MensagemExclusao: string;
begin
  Result := 'Confirma a exclusao desta negociacao?';
end;

end.
