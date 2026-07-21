unit uConsultaNegociacaoForm;

interface

uses
  Winapi.Windows, Winapi.Messages, System.SysUtils, System.Variants, System.Classes,
  System.Generics.Collections,
  Vcl.Graphics, Vcl.Controls, Vcl.Forms, Vcl.Dialogs, Vcl.ExtCtrls, Vcl.StdCtrls,
  Vcl.ComCtrls,
  uNegociacaoResumo, uNegociacaoService, uStatusNegociacao, uProdutor, uDistribuidor,
  uProdutorRepository, uDistribuidorRepository;

type
  TfrmConsultaNegociacao = class(TForm)
    pnlBotoes: TPanel;
    btnNovo: TButton;
    btnEditar: TButton;
    btnAprovar: TButton;
    btnConcluir: TButton;
    btnCancelarNegociacao: TButton;
    pnlFiltros: TPanel;
    lblProdutor: TLabel;
    cbProdutor: TComboBox;
    lblDistribuidor: TLabel;
    cbDistribuidor: TComboBox;
    btnFiltrar: TButton;
    btnImprimir: TButton;
    lvResultado: TListView;
    procedure FormCreate(Sender: TObject);
    procedure FormDestroy(Sender: TObject);
    procedure btnNovoClick(Sender: TObject);
    procedure btnEditarClick(Sender: TObject);
    procedure btnAprovarClick(Sender: TObject);
    procedure btnConcluirClick(Sender: TObject);
    procedure btnCancelarNegociacaoClick(Sender: TObject);
    procedure btnFiltrarClick(Sender: TObject);
    procedure btnImprimirClick(Sender: TObject);
    procedure lvResultadoChange(Sender: TObject; Item: TListItem; Change: TItemChange);
  private
    FService: TNegociacaoService;
    FProdutorRepository: IProdutorRepository;
    FDistribuidorRepository: IDistribuidorRepository;
    FResultadoAtual: TObjectList<TNegociacaoResumo>;
    FNroSelecionado: Integer;
    FStatusSelecionado: TStatusNegociacao;
    procedure CarregarCombos;
    procedure CarregarResultado;
    procedure AtualizarBotoesAcao;
    procedure AbrirEdicao(ANroNegociacao: Integer);
    function ValorSelecionadoNoCombo(ACombo: TComboBox): Integer;
  public
  end;

var
  frmConsultaNegociacao: TfrmConsultaNegociacao;

implementation

{$R *.dfm}

uses
  uConexao, uNegociacaoRepository, uLimiteCreditoRepository, uNegociacaoExceptions,
  uRelatorioPreviewForm, uNegociacaoEdicaoForm;

procedure TfrmConsultaNegociacao.FormCreate(Sender: TObject);
begin
  FService := TNegociacaoService.Create(
    TNegociacaoRepositoryFireDAC.Create(Conexao),
    TLimiteCreditoRepositoryFireDAC.Create(Conexao));
  FProdutorRepository := TProdutorRepositoryFireDAC.Create(Conexao);
  FDistribuidorRepository := TDistribuidorRepositoryFireDAC.Create(Conexao);
  FResultadoAtual := nil;
  CarregarCombos;
  CarregarResultado;
end;

procedure TfrmConsultaNegociacao.FormDestroy(Sender: TObject);
begin
  FResultadoAtual.Free;
  FService.Free;
end;

procedure TfrmConsultaNegociacao.CarregarCombos;
var
  LProdutores: TObjectList<TProdutor>;
  LDistribuidores: TObjectList<TDistribuidor>;
  LProdutorItem: TProdutor;
  LDistribuidorItem: TDistribuidor;
begin
  cbProdutor.Items.Clear;
  cbProdutor.Items.AddObject('Todos os Produtores', TObject(0));
  LProdutores := FProdutorRepository.Listar;
  try
    for LProdutorItem in LProdutores do
      cbProdutor.Items.AddObject(LProdutorItem.Nome, TObject(LProdutorItem.CodProdutor));
  finally
    LProdutores.Free;
  end;
  cbProdutor.ItemIndex := 0;

  cbDistribuidor.Items.Clear;
  cbDistribuidor.Items.AddObject('Todos os Distribuidores', TObject(0));
  LDistribuidores := FDistribuidorRepository.Listar;
  try
    for LDistribuidorItem in LDistribuidores do
      cbDistribuidor.Items.AddObject(LDistribuidorItem.Nome, TObject(LDistribuidorItem.CodDistribuidor));
  finally
    LDistribuidores.Free;
  end;
  cbDistribuidor.ItemIndex := 0;
end;

function TfrmConsultaNegociacao.ValorSelecionadoNoCombo(ACombo: TComboBox): Integer;
begin
  if ACombo.ItemIndex < 0 then
    Result := 0
  else
    Result := Integer(ACombo.Items.Objects[ACombo.ItemIndex]);
end;

procedure TfrmConsultaNegociacao.CarregarResultado;
var
  LResumo: TNegociacaoResumo;
  LItem: TListItem;

  function FormatarData(const AData: TDateTime): string;
  begin
    if AData = 0 then
      Result := '-'
    else
      Result := DateToStr(AData);
  end;

begin
  FreeAndNil(FResultadoAtual);
  FResultadoAtual := FService.Consultar(ValorSelecionadoNoCombo(cbProdutor), ValorSelecionadoNoCombo(cbDistribuidor));

  lvResultado.Items.BeginUpdate;
  try
    lvResultado.Items.Clear;
    for LResumo in FResultadoAtual do
    begin
      LItem := lvResultado.Items.Add;
      LItem.Caption := IntToStr(LResumo.NroNegociacao);
      LItem.SubItems.Add(LResumo.NomeProdutor);
      LItem.SubItems.Add(LResumo.NomeDistribuidor);
      LItem.SubItems.Add(StatusNegociacaoToDescricao(LResumo.Status));
      LItem.SubItems.Add(FormatarData(LResumo.DataCadastro));
      LItem.SubItems.Add(FormatarData(LResumo.DataAprovacao));
      LItem.SubItems.Add(FormatarData(LResumo.DataConclusao));
      LItem.SubItems.Add(FormatarData(LResumo.DataCancelamento));
      LItem.SubItems.Add(FormatFloat('R$ #,##0.00', LResumo.ValorTotal));
      LItem.Data := Pointer(Ord(LResumo.Status));
    end;
  finally
    lvResultado.Items.EndUpdate;
  end;

  FNroSelecionado := 0;
  AtualizarBotoesAcao;
end;

procedure TfrmConsultaNegociacao.AtualizarBotoesAcao;
var
  LPendente, LAprovada: Boolean;
begin
  LPendente := (FNroSelecionado <> 0) and (FStatusSelecionado = snPendente);
  LAprovada := (FNroSelecionado <> 0) and (FStatusSelecionado = snAprovada);

  btnEditar.Enabled := LPendente;
  btnAprovar.Enabled := LPendente;
  btnConcluir.Enabled := LAprovada;
  btnCancelarNegociacao.Enabled := LPendente or LAprovada;
end;

procedure TfrmConsultaNegociacao.lvResultadoChange(Sender: TObject; Item: TListItem; Change: TItemChange);
begin
  if lvResultado.Selected <> nil then
  begin
    FNroSelecionado := StrToInt(lvResultado.Selected.Caption);
    FStatusSelecionado := TStatusNegociacao(Integer(lvResultado.Selected.Data));
  end
  else
    FNroSelecionado := 0;

  AtualizarBotoesAcao;
end;

procedure TfrmConsultaNegociacao.AbrirEdicao(ANroNegociacao: Integer);
var
  LForm: TfrmNegociacaoEdicao;
begin
  LForm := TfrmNegociacaoEdicao.Create(Application);
  try
    LForm.Carregar(ANroNegociacao);
    if LForm.ShowModal = mrOk then
      CarregarResultado;
  finally
    LForm.Free;
  end;
end;

procedure TfrmConsultaNegociacao.btnNovoClick(Sender: TObject);
begin
  AbrirEdicao(0);
end;

procedure TfrmConsultaNegociacao.btnEditarClick(Sender: TObject);
begin
  if FNroSelecionado = 0 then
  begin
    MessageDlg('Selecione uma negociação na lista.', mtInformation, [mbOK], 0);
    Exit;
  end;
  AbrirEdicao(FNroSelecionado);
end;

procedure TfrmConsultaNegociacao.btnAprovarClick(Sender: TObject);
begin
  try
    FService.Aprovar(FNroSelecionado);
    CarregarResultado;
  except
    on E: ENegocioException do
      MessageDlg(E.Message, mtWarning, [mbOK], 0);
  end;
end;

procedure TfrmConsultaNegociacao.btnConcluirClick(Sender: TObject);
begin
  try
    FService.Concluir(FNroSelecionado);
    CarregarResultado;
  except
    on E: ENegocioException do
      MessageDlg(E.Message, mtWarning, [mbOK], 0);
  end;
end;

procedure TfrmConsultaNegociacao.btnCancelarNegociacaoClick(Sender: TObject);
begin
  if MessageDlg('Deseja realmente cancelar esta negociação?', mtConfirmation, [mbYes, mbNo], 0) <> mrYes then
    Exit;
  try
    FService.Cancelar(FNroSelecionado);
    CarregarResultado;
  except
    on E: ENegocioException do
      MessageDlg(E.Message, mtWarning, [mbOK], 0);
  end;
end;

procedure TfrmConsultaNegociacao.btnFiltrarClick(Sender: TObject);
begin
  CarregarResultado;
end;

procedure TfrmConsultaNegociacao.btnImprimirClick(Sender: TObject);
var
  LFormRelatorio: TfrmRelatorioPreview;
begin
  if (FResultadoAtual = nil) or (FResultadoAtual.Count = 0) then
  begin
    MessageDlg('Não há negociações para imprimir com os filtros atuais.', mtInformation, [mbOK], 0);
    Exit;
  end;

  LFormRelatorio := TfrmRelatorioPreview.Create(Application);
  try
    LFormRelatorio.Carregar(FResultadoAtual);
    LFormRelatorio.ShowModal;
  finally
    LFormRelatorio.Free;
  end;
end;

end.
