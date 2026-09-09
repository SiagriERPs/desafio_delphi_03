unit view.consultanegociacoes;

interface

uses
  Winapi.Windows, Winapi.Messages, System.SysUtils, System.Variants, System.Classes,
  Vcl.Graphics, Vcl.Controls, Vcl.Forms, Vcl.Dialogs, Vcl.StdCtrls, Vcl.ExtCtrls,
  Vcl.Grids, System.Generics.Collections,
  model.negociacao, model.produtor, model.distribuidor, model.enums,
  repository.interfaces, repository.negociacao, repository.produtor, repository.distribuidor;

type
  TFrmConsultaNegociacoes = class(TForm)
  published
    pnlRodape: TPanel;
    btnAbrirNegociacao: TButton;
    btnImprimirRelatorio: TButton;
    btnFechar: TButton;
    pnlResumo: TPanel;
    lblTotalRegistros: TLabel;
    lblTotalGeral: TLabel;
    pnlFiltros: TPanel;
    lblFiltroProdutor: TLabel;
    cbxFiltroProdutor: TComboBox;
    lblFiltroDistribuidor: TLabel;
    cbxFiltroDistribuidor: TComboBox;
    lblFiltroStatus: TLabel;
    cbxFiltroStatus: TComboBox;
    btnFiltrar: TButton;
    btnLimparFiltros: TButton;
    gridConsulta: TStringGrid;
    procedure FormCreate(Sender: TObject);
    procedure FormDestroy(Sender: TObject);
    procedure FormShow(Sender: TObject);
    procedure btnFiltrarClick(Sender: TObject);
    procedure btnLimparFiltrosClick(Sender: TObject);
    procedure btnAbrirNegociacaoClick(Sender: TObject);
    procedure btnImprimirRelatorioClick(Sender: TObject);
    procedure btnFecharClick(Sender: TObject);
    procedure gridConsultaDblClick(Sender: TObject);
  private
    FNegociacaoRepository: INegociacaoRepository;
    FProdutorRepository: IProdutorRepository;
    FDistribuidorRepository: IDistribuidorRepository;
    FListaResultado: TObjectList<TNegociacao>;
    FModoSelecao: Boolean;
    FIdSelecionado: Integer;

    procedure CarregarCombosFiltro;
    procedure AtualizarGrid;
  public
    constructor CreateWithRepositories(AOwner: TComponent;
                                       ANegociacaoRepository: INegociacaoRepository = nil;
                                       AProdutorRepository: IProdutorRepository = nil;
                                       ADistribuidorRepository: IDistribuidorRepository = nil); reintroduce;
    function Selecionar(out AIdNegociacao: Integer): Boolean;
    property ListaResultado: TObjectList<TNegociacao> read FListaResultado;
  end;

var
  FrmConsultaNegociacoes: TFrmConsultaNegociacoes;

implementation

uses
  view.manutencaonegociacao, view.relatorionegociacoes;

{$R *.dfm}

constructor TFrmConsultaNegociacoes.CreateWithRepositories(AOwner: TComponent;
  ANegociacaoRepository: INegociacaoRepository;
  AProdutorRepository: IProdutorRepository;
  ADistribuidorRepository: IDistribuidorRepository);
begin
  inherited Create(AOwner);
  if Assigned(ANegociacaoRepository) then
    FNegociacaoRepository := ANegociacaoRepository
  else
    FNegociacaoRepository := TNegociacaoRepository.Create;

  if Assigned(AProdutorRepository) then
    FProdutorRepository := AProdutorRepository
  else
    FProdutorRepository := TProdutorRepository.Create;

  if Assigned(ADistribuidorRepository) then
    FDistribuidorRepository := ADistribuidorRepository
  else
    FDistribuidorRepository := TDistribuidorRepository.Create;
end;

procedure TFrmConsultaNegociacoes.FormCreate(Sender: TObject);
begin
  if not Assigned(FNegociacaoRepository) then
    FNegociacaoRepository := TNegociacaoRepository.Create;
  if not Assigned(FProdutorRepository) then
    FProdutorRepository := TProdutorRepository.Create;
  if not Assigned(FDistribuidorRepository) then
    FDistribuidorRepository := TDistribuidorRepository.Create;

  FListaResultado := nil;

  gridConsulta.Cells[0, 0] := 'Contrato';
  gridConsulta.Cells[1, 0] := 'Produtor';
  gridConsulta.Cells[2, 0] := 'Distribuidor';
  gridConsulta.Cells[3, 0] := 'Status';
  gridConsulta.Cells[4, 0] := 'Valor Total (R$)';
  gridConsulta.Cells[5, 0] := 'Data Cadastro';
  gridConsulta.Cells[6, 0] := 'Data Aprovação';
  gridConsulta.Cells[7, 0] := 'Data Conclusão';
  gridConsulta.Cells[8, 0] := 'Data Cancelamento';

end;

procedure TFrmConsultaNegociacoes.FormDestroy(Sender: TObject);
begin
  FreeAndNil(FListaResultado);
end;

procedure TFrmConsultaNegociacoes.FormShow(Sender: TObject);
begin
  CarregarCombosFiltro;
  btnFiltrarClick(nil);
end;

procedure TFrmConsultaNegociacoes.CarregarCombosFiltro;
var
  ListaProdutores: TObjectList<TProdutor>;
  ListaDistribuidores: TObjectList<TDistribuidor>;
  Produtor: TProdutor;
  Distribuidor: TDistribuidor;
begin
  while cbxFiltroProdutor.Items.Count > 1 do
    cbxFiltroProdutor.Items.Delete(cbxFiltroProdutor.Items.Count - 1);
  ListaProdutores := FProdutorRepository.ListarTodos;
  try
    for Produtor in ListaProdutores do
      cbxFiltroProdutor.Items.AddObject(Produtor.Nome, TObject(IntPtr(Produtor.ID)));
  finally
    ListaProdutores.Free;
  end;
  cbxFiltroProdutor.ItemIndex := 0;

  while cbxFiltroDistribuidor.Items.Count > 1 do
    cbxFiltroDistribuidor.Items.Delete(cbxFiltroDistribuidor.Items.Count - 1);
  ListaDistribuidores := FDistribuidorRepository.ListarTodos;
  try
    for Distribuidor in ListaDistribuidores do
      cbxFiltroDistribuidor.Items.AddObject(Distribuidor.Nome, TObject(IntPtr(Distribuidor.ID)));
  finally
    ListaDistribuidores.Free;
  end;
  cbxFiltroDistribuidor.ItemIndex := 0;

  cbxFiltroStatus.ItemIndex := 0;
end;

procedure TFrmConsultaNegociacoes.btnFiltrarClick(Sender: TObject);
var
  IdProdutor, IdDistribuidor: Integer;
  Status: string;
begin
  IdProdutor := 0;
  if cbxFiltroProdutor.ItemIndex > 0 then
    IdProdutor := Integer(IntPtr(cbxFiltroProdutor.Items.Objects[cbxFiltroProdutor.ItemIndex]));

  IdDistribuidor := 0;
  if cbxFiltroDistribuidor.ItemIndex > 0 then
    IdDistribuidor := Integer(IntPtr(cbxFiltroDistribuidor.Items.Objects[cbxFiltroDistribuidor.ItemIndex]));

  Status := '';
  if cbxFiltroStatus.ItemIndex > 0 then
    Status := cbxFiltroStatus.Text;

  FreeAndNil(FListaResultado);
  FListaResultado := FNegociacaoRepository.Consultar(IdProdutor, IdDistribuidor, Status);
  AtualizarGrid;
end;

procedure TFrmConsultaNegociacoes.btnLimparFiltrosClick(Sender: TObject);
begin
  cbxFiltroProdutor.ItemIndex := 0;
  cbxFiltroDistribuidor.ItemIndex := 0;
  cbxFiltroStatus.ItemIndex := 0;
  btnFiltrarClick(nil);
end;

procedure TFrmConsultaNegociacoes.AtualizarGrid;
var
  Indice: Integer;
  Negociacao: TNegociacao;
  TotalGeral: Currency;
  function FormataData(const AData: TDateTime): string;
  begin
    if AData > 0 then
      Result := FormatDateTime('dd/mm/yyyy hh:nn', AData)
    else
      Result := '-';
  end;
begin
  gridConsulta.RowCount := 2;
  gridConsulta.Rows[1].Clear;
  TotalGeral := 0;

  if not Assigned(FListaResultado) or (FListaResultado.Count = 0) then
  begin
    lblTotalRegistros.Caption := 'Nenhuma negociação encontrada.';
    lblTotalGeral.Caption := 'Total: R$ 0,00';
    Exit;
  end;

  gridConsulta.RowCount := FListaResultado.Count + 1;
  for Indice := 0 to FListaResultado.Count - 1 do
  begin
    Negociacao := FListaResultado[Indice];
    TotalGeral := TotalGeral + Negociacao.ValorTotal;

    gridConsulta.Cells[0, Indice + 1] := IntToStr(Negociacao.ID);
    gridConsulta.Cells[1, Indice + 1] := Negociacao.NomeProdutor;
    gridConsulta.Cells[2, Indice + 1] := Negociacao.NomeDistribuidor;
    gridConsulta.Cells[3, Indice + 1] := Negociacao.Status.AsDisplay;
    gridConsulta.Cells[4, Indice + 1] := FormatCurr('R$ #,##0.00', Negociacao.ValorTotal);
    gridConsulta.Cells[5, Indice + 1] := FormataData(Negociacao.DataCadastro);
    gridConsulta.Cells[6, Indice + 1] := FormataData(Negociacao.DataAprovacao);
    gridConsulta.Cells[7, Indice + 1] := FormataData(Negociacao.DataConclusao);
    gridConsulta.Cells[8, Indice + 1] := FormataData(Negociacao.DataCancelamento);
  end;

  lblTotalRegistros.Caption := Format('Total de Negociações: %d', [FListaResultado.Count]);
  lblTotalGeral.Caption := Format('Valor Total: %s', [FormatCurr('R$ #,##0.00', TotalGeral)]);
end;

function TFrmConsultaNegociacoes.Selecionar(out AIdNegociacao: Integer): Boolean;
begin
  FModoSelecao := True;
  btnAbrirNegociacao.Caption := '&Selecionar';
  Result := (ShowModal = mrOk) and (FIdSelecionado > 0);
  if Result then
    AIdNegociacao := FIdSelecionado
  else
    AIdNegociacao := 0;
end;

procedure TFrmConsultaNegociacoes.btnAbrirNegociacaoClick(Sender: TObject);
var
  LinhaSelecionada, Id: Integer;
  FrmManutencao: TFrmManutencaoNegociacao;
begin
  LinhaSelecionada := gridConsulta.Row;
  if (LinhaSelecionada < 1) or (gridConsulta.Cells[0, LinhaSelecionada] = '') then
  begin
    ShowMessage('Selecione uma negociação na grade.');
    Exit;
  end;

  Id := StrToIntDef(gridConsulta.Cells[0, LinhaSelecionada], 0);
  if Id <= 0 then
    Exit;

  if FModoSelecao then
  begin
    FIdSelecionado := Id;
    ModalResult := mrOk;
    Exit;
  end;

  FrmManutencao := TFrmManutencaoNegociacao.Create(Self);
  try
    FrmManutencao.AbrirNegociacao(Id);
    FrmManutencao.ShowModal;
  finally
    FrmManutencao.Free;
  end;
  btnFiltrarClick(nil);
end;

procedure TFrmConsultaNegociacoes.gridConsultaDblClick(Sender: TObject);
begin
  btnAbrirNegociacaoClick(nil);
end;

procedure TFrmConsultaNegociacoes.btnImprimirRelatorioClick(Sender: TObject);
var
  FormularioRelatorio: TFrmRelatorioNegociacoes;
  DescricaoFiltros: string;
begin
  btnFiltrarClick(nil); // Garante que a lista bate com os filtros visuais

  if not Assigned(FListaResultado) or (FListaResultado.Count = 0) then
  begin
    ShowMessage('Não há registros para emitir o relatório.');
    Exit;
  end;

  DescricaoFiltros := Format('Produtor: %s | Distribuidor: %s | Status: %s',
    [cbxFiltroProdutor.Text, cbxFiltroDistribuidor.Text, cbxFiltroStatus.Text]);

  FormularioRelatorio := TFrmRelatorioNegociacoes.Create(Self);
  try
    FormularioRelatorio.ExibirRelatorio(FListaResultado, DescricaoFiltros);
    FormularioRelatorio.ShowModal;
  finally
    FormularioRelatorio.Free;
  end;
end;

procedure TFrmConsultaNegociacoes.btnFecharClick(Sender: TObject);
begin
  Close;
end;

end.
