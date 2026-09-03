unit View.ConsultaNegociacoes;

interface

uses
  Winapi.Windows,
  Winapi.Messages,
  System.SysUtils,
  System.Variants,
  System.Classes,
  System.Generics.Collections,
  Vcl.Graphics,
  Vcl.Controls,
  Vcl.Forms,
  Vcl.Dialogs,
  Vcl.ExtCtrls,
  Vcl.StdCtrls,
  Vcl.Buttons,
  Vcl.Grids,
  Vcl.DBGrids,
  Vcl.ComCtrls,
  Data.DB,
  FireDAC.Comp.Client,
  Controller.Negociacao,
  Controller.Produtor,
  Controller.Distribuidor,
  Model.Entidade.Negociacao,
  Model.Entidade.Produtor,
  Model.Entidade.Distribuidor,
  View.NegociacaoManutencao,
  View.NegociacaoStatus,
  View.RelatorioNegociacoes, FireDAC.Stan.Intf, FireDAC.Stan.Option,
  FireDAC.Stan.Param, FireDAC.Stan.Error, FireDAC.DatS, FireDAC.Phys.Intf,
  FireDAC.DApt.Intf, FireDAC.Comp.DataSet;

type
  TFrmConsultaNegociacoes = class(TForm)
    PnlTop: TPanel;
    LblTitulo: TLabel;
    PnlFiltros: TGroupBox;
    LblProdutor: TLabel;
    CmbProdutor: TComboBox;
    LblDistribuidor: TLabel;
    CmbDistribuidor: TComboBox;
    LblStatus: TLabel;
    CmbStatus: TComboBox;
    LblDataIni: TLabel;
    DtDataIni: TDateTimePicker;
    LblDataFim: TLabel;
    DtDataFim: TDateTimePicker;
    BtnFiltrar: TBitBtn;
    BtnLimparFiltros: TBitBtn;
    ChkFiltrarPeriodo: TCheckBox;
    DBGridNegociacoes: TDBGrid;
    PnlBotoes: TPanel;
    BtnNovaNegociacao: TBitBtn;
    BtnAbrirNegociacao: TBitBtn;
    BtnAlterarStatus: TBitBtn;
    BtnImprimirRelatorio: TBitBtn;
    BtnFechar: TBitBtn;
    DataSourceNegociacoes: TDataSource;
    MemTableNegociacoes: TFDMemTable;
    procedure FormCreate(Sender: TObject);
    procedure FormDestroy(Sender: TObject);
    procedure FormClose(Sender: TObject; var Action: TCloseAction);
    procedure BtnFiltrarClick(Sender: TObject);
    procedure BtnLimparFiltrosClick(Sender: TObject);
    procedure BtnNovaNegociacaoClick(Sender: TObject);
    procedure BtnAbrirNegociacaoClick(Sender: TObject);
    procedure BtnAlterarStatusClick(Sender: TObject);
    procedure BtnImprimirRelatorioClick(Sender: TObject);
    procedure BtnFecharClick(Sender: TObject);
    procedure DBGridNegociacoesDblClick(Sender: TObject);
    procedure ChkFiltrarPeriodoClick(Sender: TObject);
  private
    FController: TControllerNegociacao;
    FControllerProdutor: TControllerProdutor;
    FControllerDistribuidor: TControllerDistribuidor;
    FListaProdutores: TObjectList<TProdutor>;
    FListaDistribuidores: TObjectList<TDistribuidor>;
    FListaResultado: TObjectList<TNegociacao>;
    procedure ConfigurarTextos;
    procedure ConfigurarMemTable;
    procedure CarregarCombosFiltro;
    function ObterIdProdutorFiltro: Integer;
    function ObterIdDistribuidorFiltro: Integer;
    function ObterStatusFiltro: string;
    function ObterDescricaoFiltros: string;
  public
  end;

var
  FrmConsultaNegociacoes: TFrmConsultaNegociacoes;

implementation

{$R *.dfm}

procedure TFrmConsultaNegociacoes.FormCreate(Sender: TObject);
begin
  FController := TControllerNegociacao.Create;
  FControllerProdutor := TControllerProdutor.Create;
  FControllerDistribuidor := TControllerDistribuidor.Create;

  DtDataIni.Date := IncMonth(Date, -1);
  DtDataFim.Date := Date;
  ChkFiltrarPeriodo.Checked := False;
  DtDataIni.Enabled := False;
  DtDataFim.Enabled := False;

  ConfigurarTextos;
  ConfigurarMemTable;
  CarregarCombosFiltro;
  BtnFiltrarClick(Self);
end;

procedure TFrmConsultaNegociacoes.ConfigurarTextos;
begin
  Caption := 'Consulta de Negociações';
  LblTitulo.Caption := 'Consulta de Negociações';
  PnlFiltros.Caption := ' Filtros de Pesquisa ';
  LblProdutor.Caption := 'Produtor:';
  LblDistribuidor.Caption := 'Distribuidor:';
  LblStatus.Caption := 'Status:';
  ChkFiltrarPeriodo.Caption := 'Filtrar Período';
  LblDataIni.Caption := 'A partir:';
  LblDataFim.Caption := 'Até:';
  BtnFiltrar.Caption := 'Pesquisar';
  BtnLimparFiltros.Caption := 'Limpar';

  BtnNovaNegociacao.Caption := '+ Nova Negociação';
  BtnAbrirNegociacao.Caption := 'Visualizar/Editar';
  BtnAlterarStatus.Caption := 'Alterar Status';
  BtnImprimirRelatorio.Caption := 'Imprimir Relatório';
  BtnFechar.Caption := 'Fechar';

  DBGridNegociacoes.Columns[0].Title.Caption := 'Contrato';
  DBGridNegociacoes.Columns[1].Title.Caption := 'Produtor';
  DBGridNegociacoes.Columns[2].Title.Caption := 'Distribuidor';
  DBGridNegociacoes.Columns[3].Title.Caption := 'Status';
  DBGridNegociacoes.Columns[4].Title.Caption := 'Valor Total';
  DBGridNegociacoes.Columns[5].Title.Caption := 'Data Cadastro';
end;

procedure TFrmConsultaNegociacoes.FormDestroy(Sender: TObject);
begin
  if Assigned(FListaResultado) then
    FListaResultado.Free;
  if Assigned(FListaDistribuidores) then
    FListaDistribuidores.Free;
  if Assigned(FListaProdutores) then
    FListaProdutores.Free;

  FControllerDistribuidor.Free;
  FControllerProdutor.Free;
  FController.Free;
end;

procedure TFrmConsultaNegociacoes.FormClose(Sender: TObject; var Action: TCloseAction);
begin
  Action := caFree;
end;

procedure TFrmConsultaNegociacoes.ConfigurarMemTable;
begin
  MemTableNegociacoes.FieldDefs.Clear;
  MemTableNegociacoes.FieldDefs.Add('ID', ftInteger);
  MemTableNegociacoes.FieldDefs.Add('PRODUTOR_NOME', ftString, 100);
  MemTableNegociacoes.FieldDefs.Add('DISTRIBUIDOR_NOME', ftString, 100);
  MemTableNegociacoes.FieldDefs.Add('STATUS', ftString, 20);
  MemTableNegociacoes.FieldDefs.Add('VALOR_TOTAL', ftFloat);
  MemTableNegociacoes.FieldDefs.Add('DATA_CADASTRO', ftDateTime);
  MemTableNegociacoes.CreateDataSet;

  (MemTableNegociacoes.FieldByName('VALOR_TOTAL') as TFloatField).DisplayFormat := 'R$ #,##0.00';
end;

procedure TFrmConsultaNegociacoes.CarregarCombosFiltro;
var
  i: Integer;
begin
  // Produtores
  CmbProdutor.Items.Clear;
  CmbProdutor.Items.AddObject('(TODOS OS PRODUTORES)', TObject(IntPtr(0)));
  if Assigned(FListaProdutores) then
    FListaProdutores.Free;
  FListaProdutores := FControllerProdutor.Listar;
  for i := 0 to FListaProdutores.Count - 1 do
    CmbProdutor.Items.AddObject(FListaProdutores[i].Nome, TObject(IntPtr(FListaProdutores[i].ID)));
  CmbProdutor.ItemIndex := 0;

  // Distribuidores
  CmbDistribuidor.Items.Clear;
  CmbDistribuidor.Items.AddObject('(TODOS OS DISTRIBUIDORES)', TObject(IntPtr(0)));
  if Assigned(FListaDistribuidores) then
    FListaDistribuidores.Free;
  FListaDistribuidores := FControllerDistribuidor.Listar;
  for i := 0 to FListaDistribuidores.Count - 1 do
    CmbDistribuidor.Items.AddObject(FListaDistribuidores[i].Nome, TObject(IntPtr(FListaDistribuidores[i].ID)));
  CmbDistribuidor.ItemIndex := 0;

  // Status
  CmbStatus.Items.Clear;
  CmbStatus.Items.Add('TODOS');
  CmbStatus.Items.Add('PENDENTE');
  CmbStatus.Items.Add('APROVADA');
  CmbStatus.Items.Add('CONCLUIDA');
  CmbStatus.Items.Add('CANCELADA');
  CmbStatus.ItemIndex := 0;
end;

function TFrmConsultaNegociacoes.ObterIdProdutorFiltro: Integer;
begin
  Result := 0;
  if CmbProdutor.ItemIndex > 0 then
    Result := Integer(IntPtr(CmbProdutor.Items.Objects[CmbProdutor.ItemIndex]));
end;

function TFrmConsultaNegociacoes.ObterIdDistribuidorFiltro: Integer;
begin
  Result := 0;
  if CmbDistribuidor.ItemIndex > 0 then
    Result := Integer(IntPtr(CmbDistribuidor.Items.Objects[CmbDistribuidor.ItemIndex]));
end;

function TFrmConsultaNegociacoes.ObterStatusFiltro: string;
begin
  if CmbStatus.ItemIndex > 0 then
    Result := CmbStatus.Text
  else
    Result := 'TODOS';
end;

function TFrmConsultaNegociacoes.ObterDescricaoFiltros: string;
var
  vTxt: string;
begin
  vTxt := '';
  if CmbProdutor.ItemIndex > 0 then
    vTxt := vTxt + 'Produtor: ' + CmbProdutor.Text + ' | '
  else
    vTxt := vTxt + 'Produtor: Todos | ';

  if CmbDistribuidor.ItemIndex > 0 then
    vTxt := vTxt + 'Distribuidor: ' + CmbDistribuidor.Text + ' | '
  else
    vTxt := vTxt + 'Distribuidor: Todos | ';

  vTxt := vTxt + 'Status: ' + ObterStatusFiltro;

  if ChkFiltrarPeriodo.Checked then
    vTxt := vTxt + Format(' | Período: %s até %s', [DateToStr(DtDataIni.Date), DateToStr(DtDataFim.Date)]);

  Result := vTxt;
end;

procedure TFrmConsultaNegociacoes.ChkFiltrarPeriodoClick(Sender: TObject);
begin
  DtDataIni.Enabled := ChkFiltrarPeriodo.Checked;
  DtDataFim.Enabled := ChkFiltrarPeriodo.Checked;
end;

procedure TFrmConsultaNegociacoes.BtnFiltrarClick(Sender: TObject);
var
  vDtIni, vDtFim: TDateTime;
  i: Integer;
begin
  if ChkFiltrarPeriodo.Checked then
  begin
    vDtIni := Trunc(DtDataIni.Date);
    vDtFim := Trunc(DtDataFim.Date) + EncodeTime(23, 59, 59, 999);
  end
  else
  begin
    vDtIni := 0;
    vDtFim := 0;
  end;

  if Assigned(FListaResultado) then
    FreeAndNil(FListaResultado);

  FListaResultado := FController.Consultar(
    ObterIdProdutorFiltro,
    ObterIdDistribuidorFiltro,
    ObterStatusFiltro,
    vDtIni,
    vDtFim
  );

  MemTableNegociacoes.EmptyDataSet;
  for i := 0 to FListaResultado.Count - 1 do
  begin
    MemTableNegociacoes.Append;
    MemTableNegociacoes.FieldByName('ID').AsInteger := FListaResultado[i].ID;
    MemTableNegociacoes.FieldByName('PRODUTOR_NOME').AsString := FListaResultado[i].NomeProdutor;
    MemTableNegociacoes.FieldByName('DISTRIBUIDOR_NOME').AsString := FListaResultado[i].NomeDistribuidor;
    MemTableNegociacoes.FieldByName('STATUS').AsString := FListaResultado[i].Status.ToString;
    MemTableNegociacoes.FieldByName('VALOR_TOTAL').AsFloat := FListaResultado[i].ValorTotal;
    MemTableNegociacoes.FieldByName('DATA_CADASTRO').AsDateTime := FListaResultado[i].DataCadastro;
    MemTableNegociacoes.Post;
  end;
end;

procedure TFrmConsultaNegociacoes.BtnLimparFiltrosClick(Sender: TObject);
begin
  CmbProdutor.ItemIndex := 0;
  CmbDistribuidor.ItemIndex := 0;
  CmbStatus.ItemIndex := 0;
  ChkFiltrarPeriodo.Checked := False;
  ChkFiltrarPeriodoClick(Self);
  BtnFiltrarClick(Self);
end;

procedure TFrmConsultaNegociacoes.BtnNovaNegociacaoClick(Sender: TObject);
var
  vFrm: TFrmNegociacaoManutencao;
begin
  vFrm := TFrmNegociacaoManutencao.Create(nil);
  try
    vFrm.ShowModal;
  finally
    vFrm.Free;
  end;
  BtnFiltrarClick(Self);
end;

procedure TFrmConsultaNegociacoes.BtnAbrirNegociacaoClick(Sender: TObject);
var
  vId: Integer;
  vFrm: TFrmNegociacaoManutencao;
begin
  if MemTableNegociacoes.IsEmpty then Exit;
  vId := MemTableNegociacoes.FieldByName('ID').AsInteger;

  vFrm := TFrmNegociacaoManutencao.Create(nil);
  try
    vFrm.CarregarNegociacaoPorId(vId);
    vFrm.ShowModal;
  finally
    vFrm.Free;
  end;
  BtnFiltrarClick(Self);
end;

procedure TFrmConsultaNegociacoes.BtnAlterarStatusClick(Sender: TObject);
var
  vFrm: TFrmNegociacaoStatus;
begin
  vFrm := TFrmNegociacaoStatus.Create(nil);
  try
    if not MemTableNegociacoes.IsEmpty then
    begin
      vFrm.EdtCodigo.Text := MemTableNegociacoes.FieldByName('ID').AsString;
      vFrm.BtnBuscarClick(vFrm);
    end;
    vFrm.ShowModal;
  finally
    vFrm.Free;
  end;
  BtnFiltrarClick(Self);
end;

procedure TFrmConsultaNegociacoes.BtnImprimirRelatorioClick(Sender: TObject);
var
  vFrm: TFrmRelatorioNegociacoes;
begin
  vFrm := TFrmRelatorioNegociacoes.Create(nil);
  try
    vFrm.ExibirRelatorio(FListaResultado, ObterDescricaoFiltros);
  finally
    vFrm.Free;
  end;
end;

procedure TFrmConsultaNegociacoes.DBGridNegociacoesDblClick(Sender: TObject);
begin
  BtnAbrirNegociacaoClick(Self);
end;

procedure TFrmConsultaNegociacoes.BtnFecharClick(Sender: TObject);
begin
  Close;
end;

end.
