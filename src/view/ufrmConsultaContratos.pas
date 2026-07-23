unit ufrmConsultaContratos;

interface

uses
  Winapi.Windows, Winapi.Messages, System.SysUtils, System.Variants, System.Classes, Vcl.Graphics,
  Vcl.Controls, Vcl.Forms, Vcl.Dialogs, Data.DB, Vcl.Buttons, Vcl.StdCtrls, Vcl.ComCtrls, Vcl.ToolWin, Vcl.Grids,
  Vcl.DBGrids, Vcl.ExtCtrls, uControllerNegociacao, Vcl.Printers, uLibGeral;

type
  TfrmConsultaContratos = class(TForm)
    pnlConsultaContratos: TPanel;
    DBGrid: TDBGrid;
    dsGrid: TDataSource;
    pnlPesquisar: TPanel;
    gpbPesquisar: TGroupBox;
    spbPesquisar: TSpeedButton;
    cmbPesquisar: TComboBox;
    edtPesquisar: TEdit;
    btnImprimir: TButton;
    procedure FormCreate(Sender: TObject);
    procedure spbPesquisarClick(Sender: TObject);
    procedure btnImprimirClick(Sender: TObject);
    procedure ImprimirContratosPaisagem;
    procedure FormShow(Sender: TObject);
  private
    FNegociacaoController: INegociacaoController;
    procedure Pesquisar;
    procedure Imprimir;
  public
    { Public declarations }
  end;

var
  frmConsultaContratos: TfrmConsultaContratos;

implementation

{$R *.dfm}

procedure TfrmConsultaContratos.btnImprimirClick(Sender: TObject);
begin
  Imprimir;
end;

procedure TfrmConsultaContratos.FormCreate(Sender: TObject);
begin
  FNegociacaoController := TNegociacaoController.New;
end;

procedure TfrmConsultaContratos.FormShow(Sender: TObject);
begin
  edtPesquisar.SetFocus
end;

procedure TfrmConsultaContratos.Imprimir;
begin
  if Assigned(DBGrid.DataSource.DataSet) and (DBGrid.DataSource.DataSet.RecordCount <= 0) then
    Exit;

  ImprimirContratosPaisagem;
end;

procedure TfrmConsultaContratos.ImprimirContratosPaisagem;
var
  x, y: Integer;
  lAlturaLinha: Integer;
  lMargemEsquerda, MargemTopo: Integer;
  lBookmark: TBookmark;
  lDataSet: TDataSet;
begin
  lDataSet := DBGrid.DataSource.DataSet;

  if (not Assigned(lDataSet)) or lDataSet.IsEmpty then
  begin
    ShowMessage('Não há registros para imprimir.');
    Exit;
  end;

  Printer.Orientation := poLandscape;

  Printer.BeginDoc;
  try
    Printer.Canvas.Font.Name := 'Arial';

    lMargemEsquerda := 150;
    MargemTopo := 150;
    lAlturaLinha := 80;
    Y := MargemTopo;

    Printer.Canvas.Font.Size := 14;
    Printer.Canvas.Font.Style := [fsBold];
    Printer.Canvas.TextOut(lMargemEsquerda, Y, 'RELATÓRIO DE CONTRATOS / NEGOCIAÇÕES');

    Inc(Y, lAlturaLinha * 2);

    Printer.Canvas.Font.Size := 9;
    Printer.Canvas.Font.Style := [fsBold];

    Printer.Canvas.TextOut(lMargemEsquerda + 0,    Y, 'PRODUTOR');
    Printer.Canvas.TextOut(lMargemEsquerda + 1000,  Y, 'DISTRIBUIDOR');
    Printer.Canvas.TextOut(lMargemEsquerda + 2000,  Y, 'CÓD. CONTRATO');
    Printer.Canvas.TextOut(lMargemEsquerda + 2800, Y, 'DT. CADASTRO');
    Printer.Canvas.TextOut(lMargemEsquerda + 3600, Y, 'DT. APROVAÇÃO');
    Printer.Canvas.TextOut(lMargemEsquerda + 4400, Y, 'DT. CONCLUSÃO');
    Printer.Canvas.TextOut(lMargemEsquerda + 5200, Y, 'DT. CANCEL.');
    Printer.Canvas.TextOut(lMargemEsquerda + 6000, Y, 'VALOR TOTAL');

    Inc(Y, lAlturaLinha);

    Printer.Canvas.MoveTo(lMargemEsquerda, Y);
    Printer.Canvas.LineTo(Printer.PageWidth - lMargemEsquerda, Y);
    Inc(Y, 30);

    Printer.Canvas.Font.Style := [];

    lBookmark := lDataSet.Bookmark;
    lDataSet.DisableControls;
    try
      lDataSet.First;
      while not lDataSet.Eof do
      begin
        Printer.Canvas.TextOut(lMargemEsquerda + 0,    Y, lDataSet.FieldByName('nome_produtor').AsString);
        Printer.Canvas.TextOut(lMargemEsquerda + 1000,  Y, lDataSet.FieldByName('nome_distribuidor').AsString);
        Printer.Canvas.TextOut(lMargemEsquerda + 2000,  Y, lDataSet.FieldByName('codigo_negociacao').AsString);
        Printer.Canvas.TextOut(lMargemEsquerda + 2800, Y, TUtils.FormatarData('data_cadastro', lDataSet));
        Printer.Canvas.TextOut(lMargemEsquerda + 3600, Y, TUtils.FormatarData('data_aprovacao', lDataSet));
        Printer.Canvas.TextOut(lMargemEsquerda + 4400, Y, TUtils.FormatarData('data_conclusao', lDataSet));
        Printer.Canvas.TextOut(lMargemEsquerda + 5200, Y, TUtils.FormatarData('data_cancelamento', lDataSet));
        Printer.Canvas.TextOut(lMargemEsquerda + 6000, Y, TUtils.FormatarValor('valor_total_negoc', lDataSet));

        Inc(Y, lAlturaLinha);

        if Y > (Printer.PageHeight - 200) then
        begin
          Printer.NewPage;
          Y := MargemTopo;
        end;

        lDataSet.Next;
      end;
    finally
      if lDataSet.BookmarkValid(lBookmark) then
        lDataSet.GotoBookmark(lBookmark);
      lDataSet.FreeBookmark(lBookmark);
      lDataSet.EnableControls;
    end;

  finally
    Printer.EndDoc;
  end;

end;

procedure TfrmConsultaContratos.Pesquisar;
var
  lFiltro: string;
begin
  if cmbPesquisar.ItemIndex = 0 then
    lFiltro := ' pd.nome like ''%' + edtPesquisar.Text + '%'''
  else
    lFiltro := ' d.nome like ''%' + edtPesquisar.Text + '%''';

  DBGrid.DataSource.DataSet := FNegociacaoController.PesquisarFiltro(lFiltro);
end;

procedure TfrmConsultaContratos.spbPesquisarClick(Sender: TObject);
begin
  Pesquisar;
end;

end.
