unit frmConsultaNegociacao;

interface

uses
  Winapi.Windows, Winapi.Messages,
  System.SysUtils, System.Variants, System.Classes,
  Vcl.Graphics, Vcl.Controls, Vcl.Forms, Vcl.Dialogs,
  Vcl.StdCtrls, Vcl.Grids, Vcl.ExtCtrls;

type
  TfrmConsultaNegociacao = class(TForm)
    pnlTop: TPanel;
    lblTitulo: TLabel;
    gbFiltros: TGroupBox;
    lblFiltroProdutor: TLabel;
    cmbFiltroProdutor: TComboBox;
    lblFiltroDistribuidor: TLabel;
    cmbFiltroDistribuidor: TComboBox;
    lblFiltroStatus: TLabel;
    cmbFiltroStatus: TComboBox;
    btnPesquisar: TButton;
    btnLimpar: TButton;
    grdNegociacoes: TStringGrid;
    pnlBotoes: TPanel;
    btnImprimir: TButton;
    btnFechar: TButton;
    procedure FormCreate(Sender: TObject);
    procedure FormShow(Sender: TObject);
    procedure btnPesquisarClick(Sender: TObject);
    procedure btnLimparClick(Sender: TObject);
    procedure btnFecharClick(Sender: TObject);
  public
    class procedure Abrir(AOwner: TComponent);
  private
    procedure CarregarCombos;
    procedure LimparGrid;
  end;

implementation

{$R *.dfm}

uses
  Conexao,
  FireDAC.Comp.Client,
  FireDAC.Stan.Async,
  FireDAC.DApt;

{ TfrmConsultaNegociacao }

class procedure TfrmConsultaNegociacao.Abrir(AOwner: TComponent);
var
  LFrm: TfrmConsultaNegociacao;
begin
  LFrm := TfrmConsultaNegociacao.Create(AOwner);
  try
    LFrm.ShowModal;
  finally
    LFrm.Free;
  end;
end;

procedure TfrmConsultaNegociacao.FormCreate(Sender: TObject);
begin
  grdNegociacoes.Cells[0, 0] := 'C'#243'd.';
  grdNegociacoes.Cells[1, 0] := 'Produtor';
  grdNegociacoes.Cells[2, 0] := 'Distribuidor';
  grdNegociacoes.Cells[3, 0] := 'Data';
  grdNegociacoes.Cells[4, 0] := 'Total (R$)';
  grdNegociacoes.Cells[5, 0] := 'Status';
  grdNegociacoes.Cells[6, 0] := 'N'#186' Itens';
  grdNegociacoes.Cells[7, 0] := '';

  grdNegociacoes.ColWidths[0] := 50;
  grdNegociacoes.ColWidths[1] := 200;
  grdNegociacoes.ColWidths[2] := 200;
  grdNegociacoes.ColWidths[3] := 90;
  grdNegociacoes.ColWidths[4] := 100;
  grdNegociacoes.ColWidths[5] := 90;
  grdNegociacoes.ColWidths[6] := 70;
  grdNegociacoes.ColWidths[7] := 0;

  cmbFiltroStatus.Items.Clear;
  cmbFiltroStatus.Items.Add('(todos)');
  cmbFiltroStatus.Items.AddObject('Pendente',  TObject(Ord('P')));
  cmbFiltroStatus.Items.AddObject('Aprovada',  TObject(Ord('A')));
  cmbFiltroStatus.Items.AddObject('Conclu'#237'da', TObject(Ord('C')));
  cmbFiltroStatus.Items.AddObject('Cancelada', TObject(Ord('X')));
  cmbFiltroStatus.ItemIndex := 0;
end;

procedure TfrmConsultaNegociacao.FormShow(Sender: TObject);
begin
  CarregarCombos;
end;

procedure TfrmConsultaNegociacao.CarregarCombos;
var
  LQry: TFDQuery;
begin
  cmbFiltroProdutor.Items.Clear;
  cmbFiltroProdutor.Items.Add('(todos)');
  cmbFiltroDistribuidor.Items.Clear;
  cmbFiltroDistribuidor.Items.Add('(todos)');

  if not TConexao.Conectado then
    Exit;

  LQry := TFDQuery.Create(nil);
  try
    LQry.Connection := TConexao.Instancia;

    LQry.SQL.Text := 'SELECT ID, NOME FROM PRODUTOR ORDER BY NOME';
    LQry.Open;
    while not LQry.Eof do
    begin
      cmbFiltroProdutor.Items.AddObject(
        LQry.FieldByName('NOME').AsString,
        TObject(LQry.FieldByName('ID').AsInteger));
      LQry.Next;
    end;

    LQry.Close;
    LQry.SQL.Text := 'SELECT ID, NOME FROM DISTRIBUIDOR ORDER BY NOME';
    LQry.Open;
    while not LQry.Eof do
    begin
      cmbFiltroDistribuidor.Items.AddObject(
        LQry.FieldByName('NOME').AsString,
        TObject(LQry.FieldByName('ID').AsInteger));
      LQry.Next;
    end;
  finally
    LQry.Free;
  end;

  cmbFiltroProdutor.ItemIndex    := 0;
  cmbFiltroDistribuidor.ItemIndex := 0;
end;

procedure TfrmConsultaNegociacao.LimparGrid;
begin
  grdNegociacoes.RowCount     := 2;
  grdNegociacoes.Cells[0, 1] := '';
  grdNegociacoes.Cells[1, 1] := '';
  grdNegociacoes.Cells[2, 1] := '';
  grdNegociacoes.Cells[3, 1] := '';
  grdNegociacoes.Cells[4, 1] := '';
  grdNegociacoes.Cells[5, 1] := '';
  grdNegociacoes.Cells[6, 1] := '';
end;

procedure TfrmConsultaNegociacao.btnPesquisarClick(Sender: TObject);
var
  LQry: TFDQuery;
  LSQL: string;
  LRow: Integer;
  LStatus: string;
begin
  LimparGrid;

  if not TConexao.Conectado then
  begin
    ShowMessage('Sem conex'#227'o com o banco de dados.');
    Exit;
  end;

  LSQL :=
    'SELECT N.ID, P.NOME AS PRODUTOR, D.NOME AS DISTRIBUIDOR, ' +
    '       N.TOTAL, N.STATUS, ' +
    '       (SELECT COUNT(*) FROM ITEM_NEGOCIACAO I WHERE I.ID_NEGOCIACAO = N.ID) AS NITENS ' +
    'FROM NEGOCIACAO N ' +
    'JOIN PRODUTOR P ON P.ID = N.ID_PRODUTOR ' +
    'JOIN DISTRIBUIDOR D ON D.ID = N.ID_DISTRIBUIDOR ' +
    'WHERE 1=1 ';

  if (cmbFiltroProdutor.ItemIndex > 0) then
    LSQL := LSQL + 'AND N.ID_PRODUTOR = ' +
      IntToStr(Integer(cmbFiltroProdutor.Items.Objects[cmbFiltroProdutor.ItemIndex])) + ' ';

  if (cmbFiltroDistribuidor.ItemIndex > 0) then
    LSQL := LSQL + 'AND N.ID_DISTRIBUIDOR = ' +
      IntToStr(Integer(cmbFiltroDistribuidor.Items.Objects[cmbFiltroDistribuidor.ItemIndex])) + ' ';

  if (cmbFiltroStatus.ItemIndex > 0) then
    LSQL := LSQL + 'AND N.STATUS = ''' +
      Char(Integer(cmbFiltroStatus.Items.Objects[cmbFiltroStatus.ItemIndex])) + ''' ';

  LSQL := LSQL + 'ORDER BY N.ID DESC';

  LQry := TFDQuery.Create(nil);
  try
    LQry.Connection := TConexao.Instancia;
    LQry.SQL.Text   := LSQL;
    LQry.Open;

    grdNegociacoes.RowCount := LQry.RecordCount + 1;
    if grdNegociacoes.RowCount < 2 then
      grdNegociacoes.RowCount := 2;

    LRow := 1;
    while not LQry.Eof do
    begin
      case LQry.FieldByName('STATUS').AsString[1] of
        'P': LStatus := 'Pendente';
        'A': LStatus := 'Aprovada';
        'C': LStatus := 'Conclu'#237'da';
        'X': LStatus := 'Cancelada';
      else  LStatus := LQry.FieldByName('STATUS').AsString;
      end;

      grdNegociacoes.Cells[0, LRow] := LQry.FieldByName('ID').AsString;
      grdNegociacoes.Cells[1, LRow] := LQry.FieldByName('PRODUTOR').AsString;
      grdNegociacoes.Cells[2, LRow] := LQry.FieldByName('DISTRIBUIDOR').AsString;
      grdNegociacoes.Cells[3, LRow] := '';
      grdNegociacoes.Cells[4, LRow] := FormatFloat('#,##0.00', LQry.FieldByName('TOTAL').AsCurrency);
      grdNegociacoes.Cells[5, LRow] := LStatus;
      grdNegociacoes.Cells[6, LRow] := LQry.FieldByName('NITENS').AsString;
      Inc(LRow);
      LQry.Next;
    end;
  finally
    LQry.Free;
  end;
end;

procedure TfrmConsultaNegociacao.btnLimparClick(Sender: TObject);
begin
  cmbFiltroProdutor.ItemIndex    := 0;
  cmbFiltroDistribuidor.ItemIndex := 0;
  cmbFiltroStatus.ItemIndex      := 0;
  LimparGrid;
end;

procedure TfrmConsultaNegociacao.btnFecharClick(Sender: TObject);
begin
  Close;
end;

end.
