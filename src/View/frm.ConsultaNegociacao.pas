unit frm.ConsultaNegociacao;

{ Consulta de negociacoes com filtros e geracao de relatorio HTML }

interface

uses
  Winapi.Windows,
  Winapi.ShellAPI,
  System.SysUtils,
  System.Classes,
  System.IOUtils,
  System.Generics.Collections,
  Vcl.Controls,
  Vcl.Forms,
  Vcl.Dialogs,
  Vcl.StdCtrls,
  Vcl.Grids,
  Vcl.ExtCtrls,
  Vcl.ComCtrls,
  Model.Negociacao,
  Model.Produtor,
  Model.Distribuidor,
  Repository.Interfaces,
  CompositionRoot,
  Service.RelatorioNegociacao;

type
  // Formulario de consulta com filtros por produtor, distribuidor, status e periodo, com relatorio HTML
  TfrmConsultaNegociacao = class(TForm)
    pnlTopo: TPanel;
    lblTitulo: TLabel;
    pnlFiltros: TPanel;
    lblFiltroProdutor: TLabel;
    cbxProdutor: TComboBox;
    lblFiltroDistribuidor: TLabel;
    cbxDistribuidor: TComboBox;
    lblFiltroStatus: TLabel;
    cbxStatus: TComboBox;
    lblDataInicio: TLabel;
    edtDataInicio: TDateTimePicker;
    lblDataFim: TLabel;
    edtDataFim: TDateTimePicker;
    btnFiltrar: TButton;
    btnLimpar: TButton;
    pnlResultado: TPanel;
    lblResultado: TLabel;
    grdResultado: TStringGrid;
    pnlBotoes: TPanel;
    btnImprimir: TButton;
    btnFechar: TButton;
    procedure FormCreate(Sender: TObject);
    procedure FormDestroy(Sender: TObject);
    procedure FormClose(Sender: TObject; var Action: TCloseAction);
    procedure btnFiltrarClick(Sender: TObject);
    procedure btnLimparClick(Sender: TObject);
    procedure btnImprimirClick(Sender: TObject);
    procedure btnFecharClick(Sender: TObject);
    procedure FormKeyDown(Sender: TObject; var Key: Word; Shift: TShiftState);
  private
    FRepositorioNegociacao: IRepositorioNegociacao;
    FRepositorioProdutor: IRepositorioProdutor;
    FRepositorioDistribuidor: IRepositorioDistribuidor;
    FResultado: TObjectList<TNegociacao>;
    FFechando: Boolean;
    FThread: TThread;

    // Preenche os combos de produtor, distribuidor e status
    procedure CarregarFiltros;
    // Atualiza o grid com o resultado da consulta
    procedure AtualizarGrid;
    // Configura colunas do grid de resultado
    procedure ConfigurarGrid;
  end;

implementation

uses
  uConstantes;

{$R *.dfm}

{ TfrmConsultaNegociacao }

procedure TfrmConsultaNegociacao.FormCreate(Sender: TObject);
begin
  FRepositorioNegociacao := TCompositionRoot.ObterRepositorioNegociacao;
  FRepositorioProdutor := TCompositionRoot.ObterRepositorioProdutor;
  FRepositorioDistribuidor := TCompositionRoot.ObterRepositorioDistribuidor;
  FResultado := TObjectList<TNegociacao>.Create(True);
  FFechando := False;
  FThread := nil;

  edtDataInicio.Date := IncMonth(Date, -1);
  edtDataFim.Date    := Date;

  ConfigurarGrid;
  CarregarFiltros;
end;

procedure TfrmConsultaNegociacao.FormDestroy(Sender: TObject);
begin
  FFechando := True;
  if Assigned(FThread) then
  begin
    FThread.WaitFor;
    FreeAndNil(FThread);
  end;
  FreeAndNil(FResultado);
end;

procedure TfrmConsultaNegociacao.FormClose(Sender: TObject; var Action: TCloseAction);
begin
  Action := caFree;
end;

procedure TfrmConsultaNegociacao.FormKeyDown(Sender: TObject; var Key: Word; Shift: TShiftState);
begin
  case Key of
    VK_F5: btnFiltrarClick(Self);
    VK_ESCAPE: Close;
  end;
end;

procedure TfrmConsultaNegociacao.btnFecharClick(Sender: TObject);
begin
  Close;
end;

procedure TfrmConsultaNegociacao.ConfigurarGrid;
begin
  grdResultado.ColCount := 9;
  grdResultado.ColWidths[0] := LARGURA_COL_ID;
  grdResultado.ColWidths[1] := LARGURA_COL_NOME_PRODUTOR;
  grdResultado.ColWidths[2] := LARGURA_COL_NOME_DISTRIBUIDOR;
  grdResultado.ColWidths[3] := LARGURA_COL_STATUS;
  grdResultado.ColWidths[4] := LARGURA_COL_DATA;
  grdResultado.ColWidths[5] := LARGURA_COL_DATA;
  grdResultado.ColWidths[6] := LARGURA_COL_DATA;
  grdResultado.ColWidths[7] := LARGURA_COL_DATA;
  grdResultado.ColWidths[8] := LARGURA_COL_VALOR;
  grdResultado.Cells[0, 0] := 'Cod.';
  grdResultado.Cells[1, 0] := 'Produtor';
  grdResultado.Cells[2, 0] := 'Distribuidor';
  grdResultado.Cells[3, 0] := 'Status';
  grdResultado.Cells[4, 0] := 'Dt. Cadastro';
  grdResultado.Cells[5, 0] := 'Dt. Aprovacao';
  grdResultado.Cells[6, 0] := 'Dt. Conclusao';
  grdResultado.Cells[7, 0] := 'Dt. Cancelamento';
  grdResultado.Cells[8, 0] := 'Total';
end;

procedure TfrmConsultaNegociacao.CarregarFiltros;
var
  LProdutores: TObjectList<TProdutor>;
  LDistribuidores: TObjectList<TDistribuidor>;
  LProd: TProdutor;
  LDist: TDistribuidor;
begin
  cbxProdutor.Clear;
  cbxProdutor.Items.Add('(Todos)');
  cbxProdutor.ItemIndex := 0;
  LProdutores := FRepositorioProdutor.BuscarTodos;
  try
    for LProd in LProdutores do
      cbxProdutor.Items.AddObject(LProd.Nome, TObject(LProd.Identificador));
  finally
    LProdutores.Free;
  end;

  cbxDistribuidor.Clear;
  cbxDistribuidor.Items.Add('(Todos)');
  cbxDistribuidor.ItemIndex := 0;
  LDistribuidores := FRepositorioDistribuidor.BuscarTodos;
  try
    for LDist in LDistribuidores do
      cbxDistribuidor.Items.AddObject(LDist.Nome, TObject(LDist.Identificador));
  finally
    LDistribuidores.Free;
  end;

  cbxStatus.Clear;
  cbxStatus.Items.Add('(Todos)');
  cbxStatus.Items.Add('Pendente');
  cbxStatus.Items.Add('Aprovada');
  cbxStatus.Items.Add('Concluida');
  cbxStatus.Items.Add('Cancelada');
  cbxStatus.ItemIndex := 0;
end;

procedure TfrmConsultaNegociacao.AtualizarGrid;
var
  I: Integer;
  LNeg: TNegociacao;
begin
  if not Assigned(FResultado) then
  begin
    lblResultado.Caption := 'Nenhuma negociacao encontrada.';
    grdResultado.RowCount := 2;
    grdResultado.Cells[0, 1] := '';
    Exit;
  end;

  lblResultado.Caption := Format('%d negociacao(oes) encontrada(s)', [FResultado.Count]);

  grdResultado.RowCount := FResultado.Count + 1;
  for I := 0 to FResultado.Count - 1 do
  begin
    LNeg := FResultado[I];
    grdResultado.Cells[0, I + 1] := LNeg.Identificador.ToString;
    grdResultado.Cells[1, I + 1] := LNeg.NomeProdutor;
    grdResultado.Cells[2, I + 1] := LNeg.NomeDistribuidor;
    grdResultado.Cells[3, I + 1] := StatusParaRotulo(LNeg.Status);
    grdResultado.Cells[4, I + 1] := DateToStr(LNeg.DataCadastro);
    if LNeg.DataAprovacao > 0 then
      grdResultado.Cells[5, I + 1] := DateToStr(LNeg.DataAprovacao);
    if LNeg.DataConclusao > 0 then
      grdResultado.Cells[6, I + 1] := DateToStr(LNeg.DataConclusao);
    if LNeg.DataCancelamento > 0 then
      grdResultado.Cells[7, I + 1] := DateToStr(LNeg.DataCancelamento);
    grdResultado.Cells[8, I + 1] := FormatCurr('R$ #,##0.00', LNeg.ValorTotal);
  end;
end;

procedure TfrmConsultaNegociacao.btnFiltrarClick(Sender: TObject);
var
  LCodigoProdutor, LCodigoDistribuidor: Integer;
  LStatus: string;
  LDataInicio, LDataFim: TDate;
begin
  if cbxProdutor.ItemIndex > 0 then
    LCodigoProdutor := Integer(cbxProdutor.Items.Objects[cbxProdutor.ItemIndex])
  else
    LCodigoProdutor := 0;

  if cbxDistribuidor.ItemIndex > 0 then
    LCodigoDistribuidor := Integer(cbxDistribuidor.Items.Objects[cbxDistribuidor.ItemIndex])
  else
    LCodigoDistribuidor := 0;

  case cbxStatus.ItemIndex of
    1: LStatus := 'P';
    2: LStatus := 'A';
    3: LStatus := 'C';
    4: LStatus := 'X';
  else
    LStatus := '';
  end;

  LDataInicio := Trunc(edtDataInicio.Date);
  LDataFim := Trunc(edtDataFim.Date);

  FreeAndNil(FResultado);
  FResultado := FRepositorioNegociacao.BuscarPorFiltro(
    LCodigoProdutor, LCodigoDistribuidor, LStatus, LDataInicio, LDataFim);

  AtualizarGrid;
end;

procedure TfrmConsultaNegociacao.btnLimparClick(Sender: TObject);
begin
  cbxProdutor.ItemIndex := 0;
  cbxDistribuidor.ItemIndex := 0;
  cbxStatus.ItemIndex := 0;
  edtDataInicio.Date := Date;
  edtDataFim.Date := Date;
  FreeAndNil(FResultado);
  AtualizarGrid;
end;

procedure TfrmConsultaNegociacao.btnImprimirClick(Sender: TObject);
begin
  if FFechando then Exit;
  if not Assigned(FResultado) or (FResultado.Count = 0) then
  begin
    ShowMessage('Nao ha dados para gerar relatorio.');
    Exit;
  end;

  var LHtmlStr := TRelatorioNegociacao.GerarHtml(FResultado);

  FThread := TThread.CreateAnonymousThread(
    procedure
    var
      LArquivo: string;
    begin
      var LHtml := TStringList.Create;
      try
        LHtml.Text := LHtmlStr;

        LArquivo := TPath.GetTempFileName;
        LArquivo := ChangeFileExt(LArquivo, '.html');
        LHtml.SaveToFile(LArquivo, TEncoding.UTF8);

        TThread.Queue(nil,
          procedure
          begin
            ShellExecute(0, 'open', PChar(LArquivo), nil, nil, SW_SHOWNORMAL);
          end);
      finally
        LHtml.Free;
      end;
    end);
  FThread.FreeOnTerminate := False;
  FThread.Start;
end;

end.
