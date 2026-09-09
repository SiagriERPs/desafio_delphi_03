unit view.manutencaonegociacao;

interface

uses
  Winapi.Windows, Winapi.Messages, System.SysUtils, System.Variants, System.Classes,
  System.UITypes, Vcl.Graphics, Vcl.Controls, Vcl.Forms, Vcl.Dialogs, Vcl.StdCtrls,
  Vcl.ExtCtrls, Vcl.Grids, System.Generics.Collections,
  model.negociacao, model.negociacaoitem, model.produtor, model.distribuidor,
  model.produto, model.enums,
  repository.interfaces, repository.produtor, repository.distribuidor, repository.produto,
  service.interfaces, service.credito, service.negociacao, utils.excecoes;

type
  TFrmManutencaoNegociacao = class(TForm)
  published
    pnlRodape: TPanel;
    btnNovo: TButton;
    btnSalvar: TButton;
    btnAprovar: TButton;
    btnConcluir: TButton;
    btnCancelarNegociacao: TButton;
    btnExcluir: TButton;
    btnFechar: TButton;
    pnlTotal: TPanel;
    lblTotalRotulo: TLabel;
    lblTotalValor: TLabel;
    pnlCabecalho: TPanel;
    lblCodigo: TLabel;
    edtCodigo: TEdit;
    btnCarregar: TButton;
    btnPesquisar: TButton;
    lblStatusRotulo: TLabel;
    lblAuditoria: TLabel;
    pnlStatus: TPanel;
    lblProdutor: TLabel;
    cbxProdutor: TComboBox;
    lblDistribuidor: TLabel;
    cbxDistribuidor: TComboBox;
    pnlCredito: TPanel;
    lblCreditoTitulo: TLabel;
    lblLimiteTotal: TLabel;
    lblLimiteComprometido: TLabel;
    lblLimiteDisponivel: TLabel;
    grpItens: TGroupBox;
    pnlAdicionarItem: TPanel;
    lblProduto: TLabel;
    cbxProduto: TComboBox;
    lblQuantidade: TLabel;
    edtQuantidade: TEdit;
    lblPreco: TLabel;
    edtPreco: TEdit;
    lblSubtotalItem: TLabel;
    edtSubtotalItem: TEdit;
    btnAdicionarItem: TButton;
    btnRemoverItem: TButton;
    gridItens: TStringGrid;
    procedure FormCreate(Sender: TObject);
    procedure FormDestroy(Sender: TObject);
    procedure FormShow(Sender: TObject);
    procedure btnNovoClick(Sender: TObject);
    procedure btnSalvarClick(Sender: TObject);
    procedure btnAprovarClick(Sender: TObject);
    procedure btnConcluirClick(Sender: TObject);
    procedure btnCancelarNegociacaoClick(Sender: TObject);
    procedure btnExcluirClick(Sender: TObject);
    procedure btnFecharClick(Sender: TObject);
    procedure btnCarregarClick(Sender: TObject);
    procedure btnPesquisarClick(Sender: TObject);
    procedure edtCodigoKeyPress(Sender: TObject; var Key: Char);
    procedure cbxProdutorChange(Sender: TObject);
    procedure cbxDistribuidorChange(Sender: TObject);
    procedure cbxProdutoChange(Sender: TObject);
    procedure edtQuantidadeExit(Sender: TObject);
    procedure edtPrecoExit(Sender: TObject);
    procedure edtQuantidadeKeyPress(Sender: TObject; var Key: Char);
    procedure edtPrecoKeyPress(Sender: TObject; var Key: Char);
    procedure btnAdicionarItemClick(Sender: TObject);
    procedure btnRemoverItemClick(Sender: TObject);
  private
    FNegociacaoService: INegociacaoService;
    FCreditoService: ICreditoService;
    FProdutorRepository: IProdutorRepository;
    FDistribuidorRepository: IDistribuidorRepository;
    FProdutoRepository: IProdutoRepository;

    FListaProdutores: TObjectList<TProdutor>;
    FListaDistribuidores: TObjectList<TDistribuidor>;
    FListaProdutos: TObjectList<TProduto>;

    FNegociacaoAtual: TNegociacao;

    procedure CarregarCombos;
    procedure AtualizarResumoCredito;
    procedure AtualizarGridItens;
    procedure AtualizarVisualizacaoTotal;
    procedure AtualizarStatusVisual;
    procedure LimparTela;
    procedure HabilitarCampos(const AHabilitar: Boolean);
    procedure AtualizarEstadoBotoes;
    procedure RecalcularSubtotalLinhaItem;

  public
    constructor CreateWithDependencies(AOwner: TComponent;
                                       ANegociacaoService: INegociacaoService = nil;
                                       ACreditoService: ICreditoService = nil;
                                       AProdutorRepository: IProdutorRepository = nil;
                                       ADistribuidorRepository: IDistribuidorRepository = nil;
                                       AProdutoRepository: IProdutoRepository = nil); reintroduce;
    procedure AbrirNegociacao(const AID: Integer);
  end;

var
  FrmManutencaoNegociacao: TFrmManutencaoNegociacao;

implementation

uses
  utils.formatacao, view.consultanegociacoes;

{$R *.dfm}

constructor TFrmManutencaoNegociacao.CreateWithDependencies(AOwner: TComponent;
  ANegociacaoService: INegociacaoService;
  ACreditoService: ICreditoService;
  AProdutorRepository: IProdutorRepository;
  ADistribuidorRepository: IDistribuidorRepository;
  AProdutoRepository: IProdutoRepository);
begin
  inherited Create(AOwner);
  if Assigned(ANegociacaoService) then
    FNegociacaoService := ANegociacaoService
  else
    FNegociacaoService := TNegociacaoService.Create;

  if Assigned(ACreditoService) then
    FCreditoService := ACreditoService
  else
    FCreditoService := TCreditoService.Create;

  if Assigned(AProdutorRepository) then
    FProdutorRepository := AProdutorRepository
  else
    FProdutorRepository := TProdutorRepository.Create;

  if Assigned(ADistribuidorRepository) then
    FDistribuidorRepository := ADistribuidorRepository
  else
    FDistribuidorRepository := TDistribuidorRepository.Create;

  if Assigned(AProdutoRepository) then
    FProdutoRepository := AProdutoRepository
  else
    FProdutoRepository := TProdutoRepository.Create;
end;

procedure TFrmManutencaoNegociacao.FormCreate(Sender: TObject);
begin
  if not Assigned(FNegociacaoService) then
    FNegociacaoService := TNegociacaoService.Create;
  if not Assigned(FCreditoService) then
    FCreditoService := TCreditoService.Create;
  if not Assigned(FProdutorRepository) then
    FProdutorRepository := TProdutorRepository.Create;
  if not Assigned(FDistribuidorRepository) then
    FDistribuidorRepository := TDistribuidorRepository.Create;
  if not Assigned(FProdutoRepository) then
    FProdutoRepository := TProdutoRepository.Create;

  FListaProdutores := nil;
  FListaDistribuidores := nil;
  FListaProdutos := nil;

  FNegociacaoAtual := TNegociacao.Create;

  gridItens.Cells[0, 0] := 'Cód. Produto';
  gridItens.Cells[1, 0] := 'Descrição do Produto';
  gridItens.Cells[2, 0] := 'Quantidade';
  gridItens.Cells[3, 0] := 'Preço Unitário (R$)';
  gridItens.Cells[4, 0] := 'Subtotal (R$)';

end;

procedure TFrmManutencaoNegociacao.FormDestroy(Sender: TObject);
begin
  FreeAndNil(FNegociacaoAtual);
  FreeAndNil(FListaProdutores);
  FreeAndNil(FListaDistribuidores);
  FreeAndNil(FListaProdutos);
end;

procedure TFrmManutencaoNegociacao.FormShow(Sender: TObject);
begin
  CarregarCombos;
  if FNegociacaoAtual.ID = 0 then
    btnNovoClick(nil);
end;

procedure TFrmManutencaoNegociacao.CarregarCombos;
var
  Produtor: TProdutor;
  Distribuidor: TDistribuidor;
  Produto: TProduto;
begin
  cbxProdutor.Items.Clear;
  FreeAndNil(FListaProdutores);
  FListaProdutores := FProdutorRepository.ListarTodos;
  for Produtor in FListaProdutores do
    cbxProdutor.Items.AddObject(Produtor.Nome, TObject(IntPtr(Produtor.ID)));

  cbxDistribuidor.Items.Clear;
  FreeAndNil(FListaDistribuidores);
  FListaDistribuidores := FDistribuidorRepository.ListarTodos;
  for Distribuidor in FListaDistribuidores do
    cbxDistribuidor.Items.AddObject(Distribuidor.Nome, TObject(IntPtr(Distribuidor.ID)));

  cbxProduto.Items.Clear;
  FreeAndNil(FListaProdutos);
  FListaProdutos := FProdutoRepository.ListarTodos;
  for Produto in FListaProdutos do
    cbxProduto.Items.AddObject(Produto.Nome, TObject(IntPtr(Produto.ID)));
end;

procedure TFrmManutencaoNegociacao.AtualizarResumoCredito;
var
  IdProdutor, IdDistribuidor: Integer;
  Resumo: TResumoCredito;
begin
  IdProdutor := 0;
  if cbxProdutor.ItemIndex >= 0 then
    IdProdutor := Integer(IntPtr(cbxProdutor.Items.Objects[cbxProdutor.ItemIndex]));

  IdDistribuidor := 0;
  if cbxDistribuidor.ItemIndex >= 0 then
    IdDistribuidor := Integer(IntPtr(cbxDistribuidor.Items.Objects[cbxDistribuidor.ItemIndex]));

  if (IdProdutor > 0) and (IdDistribuidor > 0) then
  begin
    Resumo := FCreditoService.ObterResumoCredito(IdProdutor, IdDistribuidor, 0);
    lblLimiteTotal.Caption := 'Limite Total: ' + FormatCurr('R$ #,##0.00', Resumo.LimiteTotal);
    lblLimiteComprometido.Caption := 'Aprovadas: ' + FormatCurr('R$ #,##0.00', Resumo.TotalComprometido);
    lblLimiteDisponivel.Caption := 'Disponível: ' + FormatCurr('R$ #,##0.00', Resumo.LimiteDisponivel);

    if Resumo.LimiteDisponivel < FNegociacaoAtual.ValorTotal then
      lblLimiteDisponivel.Font.Color := clRed
    else
      lblLimiteDisponivel.Font.Color := clGreen;
  end
  else
  begin
    lblLimiteTotal.Caption := 'Limite Total: -';
    lblLimiteComprometido.Caption := 'Aprovadas: -';
    lblLimiteDisponivel.Caption := 'Disponível: -';
    lblLimiteDisponivel.Font.Color := clWindowText;
  end;
end;

procedure TFrmManutencaoNegociacao.AtualizarGridItens;
var
  Indice: Integer;
  Item: TNegociacaoItem;
begin
  gridItens.RowCount := 2;
  gridItens.Rows[1].Clear;

  if not Assigned(FNegociacaoAtual) or (FNegociacaoAtual.Itens.Count = 0) then
  begin
    AtualizarVisualizacaoTotal;
    Exit;
  end;

  gridItens.RowCount := FNegociacaoAtual.Itens.Count + 1;
  for Indice := 0 to FNegociacaoAtual.Itens.Count - 1 do
  begin
    Item := FNegociacaoAtual.Itens[Indice];
    gridItens.Cells[0, Indice + 1] := IntToStr(Item.IDProduto);
    gridItens.Cells[1, Indice + 1] := Item.NomeProduto;
    gridItens.Cells[2, Indice + 1] := FormatFloat('#,##0.00', Item.Quantidade);
    gridItens.Cells[3, Indice + 1] := FormatCurr('R$ #,##0.00', Item.PrecoUnitario);
    gridItens.Cells[4, Indice + 1] := FormatCurr('R$ #,##0.00', Item.ValorTotal);
  end;

  AtualizarVisualizacaoTotal;
end;

procedure TFrmManutencaoNegociacao.AtualizarVisualizacaoTotal;
begin
  FNegociacaoAtual.RecalcularTotal;
  lblTotalValor.Caption := FormatCurr('R$ #,##0.00', FNegociacaoAtual.ValorTotal);
  AtualizarResumoCredito;
end;

procedure TFrmManutencaoNegociacao.AtualizarStatusVisual;
var
  TextoAuditoria: string;
begin
  pnlStatus.Caption := FNegociacaoAtual.Status.AsDisplay;

  case FNegociacaoAtual.Status of
    snPendente:
    begin
      pnlStatus.Color := $D0F0FD;
      pnlStatus.Font.Color := $004A7F;
    end;
    snAprovada:
    begin
      pnlStatus.Color := $FCE8D5;
      pnlStatus.Font.Color := $8B4513;
    end;
    snConcluida:
    begin
      pnlStatus.Color := $E8F8E8;
      pnlStatus.Font.Color := $1E7E34;
    end;
    snCancelada:
    begin
      pnlStatus.Color := $E6E6FF;
      pnlStatus.Font.Color := $2020D0;
    end;
  end;

  TextoAuditoria := '';
  if FNegociacaoAtual.DataCadastro > 0 then
    TextoAuditoria := 'Cadastro: ' + FormatDateTime('dd/mm/yyyy hh:nn', FNegociacaoAtual.DataCadastro);

  if FNegociacaoAtual.DataAprovacao > 0 then
  begin
    if TextoAuditoria <> '' then
      TextoAuditoria := TextoAuditoria + ' | ';
    TextoAuditoria := TextoAuditoria + 'Aprovação: ' + FormatDateTime('dd/mm/yyyy hh:nn', FNegociacaoAtual.DataAprovacao);
  end;

  if FNegociacaoAtual.DataConclusao > 0 then
  begin
    if TextoAuditoria <> '' then
      TextoAuditoria := TextoAuditoria + ' | ';
    TextoAuditoria := TextoAuditoria + 'Conclusão: ' + FormatDateTime('dd/mm/yyyy hh:nn', FNegociacaoAtual.DataConclusao);
  end;

  if FNegociacaoAtual.DataCancelamento > 0 then
  begin
    if TextoAuditoria <> '' then
      TextoAuditoria := TextoAuditoria + ' | ';
    TextoAuditoria := TextoAuditoria + 'Cancelamento: ' + FormatDateTime('dd/mm/yyyy hh:nn', FNegociacaoAtual.DataCancelamento);
  end;

  lblAuditoria.Caption := TextoAuditoria;
end;

procedure TFrmManutencaoNegociacao.HabilitarCampos(const AHabilitar: Boolean);
begin
  cbxProdutor.Enabled := AHabilitar;
  cbxDistribuidor.Enabled := AHabilitar;
  pnlAdicionarItem.Enabled := AHabilitar;
  btnRemoverItem.Enabled := AHabilitar;
  btnSalvar.Enabled := AHabilitar;
end;

procedure TFrmManutencaoNegociacao.AtualizarEstadoBotoes;
var
  PermiteEditar: Boolean;
begin
  PermiteEditar := (FNegociacaoAtual.ID = 0) or (FNegociacaoAtual.Status = snPendente);
  HabilitarCampos(PermiteEditar);

  btnSalvar.Enabled := PermiteEditar;
  btnAprovar.Enabled := (FNegociacaoAtual.ID > 0) and (FNegociacaoAtual.Status = snPendente);
  btnConcluir.Enabled := (FNegociacaoAtual.ID > 0) and FNegociacaoAtual.PodeConcluir;
  btnCancelarNegociacao.Enabled := (FNegociacaoAtual.ID > 0) and (FNegociacaoAtual.Status in [snPendente, snAprovada]);
  btnExcluir.Enabled := (FNegociacaoAtual.ID > 0) and (FNegociacaoAtual.Status = snPendente);
end;

procedure TFrmManutencaoNegociacao.LimparTela;
begin
  edtCodigo.Clear;
  if cbxProdutor.Items.Count > 0 then
    cbxProdutor.ItemIndex := -1;
  if cbxDistribuidor.Items.Count > 0 then
    cbxDistribuidor.ItemIndex := -1;
  if cbxProduto.Items.Count > 0 then
    cbxProduto.ItemIndex := -1;

  edtQuantidade.Text := '1';
  edtPreco.Clear;
  edtSubtotalItem.Clear;

  FNegociacaoAtual.ID := 0;
  FNegociacaoAtual.IDProdutor := 0;
  FNegociacaoAtual.NomeProdutor := '';
  FNegociacaoAtual.CPFCnpjProdutor := '';
  FNegociacaoAtual.IDDistribuidor := 0;
  FNegociacaoAtual.NomeDistribuidor := '';
  FNegociacaoAtual.CNPJDistribuidor := '';
  FNegociacaoAtual.Status := snPendente;
  FNegociacaoAtual.ValorTotal := 0;
  FNegociacaoAtual.DataCadastro := Now;
  FNegociacaoAtual.DataAprovacao := 0;
  FNegociacaoAtual.DataConclusao := 0;
  FNegociacaoAtual.DataCancelamento := 0;
  FNegociacaoAtual.Itens.Clear;

  AtualizarGridItens;
  AtualizarStatusVisual;
  AtualizarEstadoBotoes;
end;


procedure TFrmManutencaoNegociacao.RecalcularSubtotalLinhaItem;
var
  Quantidade: Double;
  Preco, Subtotal: Currency;
begin
  Quantidade := StrToFloatDef(StringReplace(edtQuantidade.Text, ',', '.', []), 0);
  if Quantidade <= 0 then
    Quantidade := StrToFloatDef(edtQuantidade.Text, 0);

  Preco := TFormatacaoUtils.ConverterTextoParaMoeda(edtPreco.Text, 0);
  Subtotal := Quantidade * Preco;
  edtSubtotalItem.Text := FormatCurr('R$ #,##0.00', Subtotal);
end;

procedure TFrmManutencaoNegociacao.btnNovoClick(Sender: TObject);
begin
  LimparTela;
  if cbxProdutor.Items.Count > 0 then
    cbxProdutor.ItemIndex := 0;
  if cbxDistribuidor.Items.Count > 0 then
    cbxDistribuidor.ItemIndex := 0;

  AtualizarResumoCredito;
  cbxProdutor.SetFocus;
end;

procedure TFrmManutencaoNegociacao.btnSalvarClick(Sender: TObject);
var
  IdProdutor, IdDistribuidor: Integer;
begin
  if cbxProdutor.ItemIndex < 0 then
  begin
    ShowMessage('Selecione o produtor.');
    cbxProdutor.SetFocus;
    Exit;
  end;

  if cbxDistribuidor.ItemIndex < 0 then
  begin
    ShowMessage('Selecione o distribuidor.');
    cbxDistribuidor.SetFocus;
    Exit;
  end;

  if FNegociacaoAtual.Itens.Count = 0 then
  begin
    ShowMessage('Adicione ao menos um produto na negociação.');
    cbxProduto.SetFocus;
    Exit;
  end;

  IdProdutor := Integer(IntPtr(cbxProdutor.Items.Objects[cbxProdutor.ItemIndex]));
  IdDistribuidor := Integer(IntPtr(cbxDistribuidor.Items.Objects[cbxDistribuidor.ItemIndex]));

  FNegociacaoAtual.IDProdutor := IdProdutor;
  FNegociacaoAtual.NomeProdutor := cbxProdutor.Text;
  FNegociacaoAtual.IDDistribuidor := IdDistribuidor;
  FNegociacaoAtual.NomeDistribuidor := cbxDistribuidor.Text;

  try
    FNegociacaoService.SalvarNegociacao(FNegociacaoAtual);
    edtCodigo.Text := IntToStr(FNegociacaoAtual.ID);
    ShowMessage(Format('Negociação #%d gravada com sucesso! Status: %s',
      [FNegociacaoAtual.ID, FNegociacaoAtual.Status.AsDisplay]));

    AbrirNegociacao(FNegociacaoAtual.ID);
  except
    on E: Exception do
      ShowMessage(TTratadorExcecaoGlobal.ObterMensagemAmigavel(E));
  end;
end;

procedure TFrmManutencaoNegociacao.btnAprovarClick(Sender: TObject);
begin
  if FNegociacaoAtual.ID <= 0 then
    Exit;

  if MessageDlg(Format('Deseja realmente APROVAR a negociação #%d?', [FNegociacaoAtual.ID]),
                mtConfirmation, [mbYes, mbNo], 0) = mrYes then
  begin
    try
      FNegociacaoService.AprovarNegociacao(FNegociacaoAtual.ID);
      ShowMessage('Negociação aprovada com sucesso!');
      AbrirNegociacao(FNegociacaoAtual.ID);
    except
      on E: Exception do
        ShowMessage(TTratadorExcecaoGlobal.ObterMensagemAmigavel(E));
    end;
  end;
end;

procedure TFrmManutencaoNegociacao.btnConcluirClick(Sender: TObject);
begin
  if FNegociacaoAtual.ID <= 0 then
    Exit;

  if MessageDlg(Format('Deseja realmente CONCLUIR a negociação #%d?', [FNegociacaoAtual.ID]),
                mtConfirmation, [mbYes, mbNo], 0) = mrYes then
  begin
    try
      FNegociacaoService.ConcluirNegociacao(FNegociacaoAtual.ID);
      ShowMessage('Negociação concluída com sucesso!');
      AbrirNegociacao(FNegociacaoAtual.ID);
    except
      on E: Exception do
        ShowMessage(TTratadorExcecaoGlobal.ObterMensagemAmigavel(E));
    end;
  end;
end;

procedure TFrmManutencaoNegociacao.btnCancelarNegociacaoClick(Sender: TObject);
begin
  if FNegociacaoAtual.ID <= 0 then
    Exit;

  if MessageDlg(Format('Deseja realmente CANCELAR a negociação #%d?', [FNegociacaoAtual.ID]),
                mtConfirmation, [mbYes, mbNo], 0) = mrYes then
  begin
    try
      FNegociacaoService.CancelarNegociacao(FNegociacaoAtual.ID);
      ShowMessage('Negociação cancelada com sucesso!');
      AbrirNegociacao(FNegociacaoAtual.ID);
    except
      on E: Exception do
        ShowMessage(TTratadorExcecaoGlobal.ObterMensagemAmigavel(E));
    end;
  end;
end;

procedure TFrmManutencaoNegociacao.btnExcluirClick(Sender: TObject);
begin
  if FNegociacaoAtual.ID <= 0 then
    Exit;

  if MessageDlg(Format('Deseja realmente excluir a negociação #%d?', [FNegociacaoAtual.ID]),
                mtConfirmation, [mbYes, mbNo], 0) = mrYes then
  begin
    try
      FNegociacaoService.ExcluirNegociacao(FNegociacaoAtual.ID);
      ShowMessage('Negociação excluída com sucesso!');
      btnNovoClick(nil);
    except
      on E: Exception do
        ShowMessage(TTratadorExcecaoGlobal.ObterMensagemAmigavel(E));
    end;
  end;
end;

procedure TFrmManutencaoNegociacao.btnFecharClick(Sender: TObject);
begin
  Close;
end;

procedure TFrmManutencaoNegociacao.btnCarregarClick(Sender: TObject);
var
  Id: Integer;
begin
  Id := StrToIntDef(Trim(edtCodigo.Text), 0);
  if Id <= 0 then
  begin
    ShowMessage('Informe um código de negociação válido.');
    edtCodigo.SetFocus;
    Exit;
  end;

  AbrirNegociacao(Id);
end;

procedure TFrmManutencaoNegociacao.btnPesquisarClick(Sender: TObject);
var
  FrmBusca: TFrmConsultaNegociacoes;
  IdSelecionado: Integer;
begin
  FrmBusca := TFrmConsultaNegociacoes.Create(Self);
  try
    if FrmBusca.Selecionar(IdSelecionado) then
      AbrirNegociacao(IdSelecionado);
  finally
    FrmBusca.Free;
  end;
end;

procedure TFrmManutencaoNegociacao.edtCodigoKeyPress(Sender: TObject; var Key: Char);
begin
  if Key = #13 then
  begin
    Key := #0;
    btnCarregarClick(nil);
  end;
end;

procedure TFrmManutencaoNegociacao.AbrirNegociacao(const AID: Integer);
var
  Negociacao: TNegociacao;
  Indice: Integer;
  ItemNovo: TNegociacaoItem;
begin
  Negociacao := FNegociacaoService.ObterPorId(AID);
  if not Assigned(Negociacao) then
  begin
    ShowMessage(Format('Negociação #%d não foi encontrada.', [AID]));
    Exit;
  end;

  try
    FNegociacaoAtual.ID := Negociacao.ID;
    FNegociacaoAtual.IDProdutor := Negociacao.IDProdutor;
    FNegociacaoAtual.NomeProdutor := Negociacao.NomeProdutor;
    FNegociacaoAtual.CPFCnpjProdutor := Negociacao.CPFCnpjProdutor;
    FNegociacaoAtual.IDDistribuidor := Negociacao.IDDistribuidor;
    FNegociacaoAtual.NomeDistribuidor := Negociacao.NomeDistribuidor;
    FNegociacaoAtual.CNPJDistribuidor := Negociacao.CNPJDistribuidor;
    FNegociacaoAtual.Status := Negociacao.Status;
    FNegociacaoAtual.ValorTotal := Negociacao.ValorTotal;
    FNegociacaoAtual.DataCadastro := Negociacao.DataCadastro;
    FNegociacaoAtual.DataAprovacao := Negociacao.DataAprovacao;
    FNegociacaoAtual.DataConclusao := Negociacao.DataConclusao;
    FNegociacaoAtual.DataCancelamento := Negociacao.DataCancelamento;

    FNegociacaoAtual.Itens.Clear;
    for Indice := 0 to Negociacao.Itens.Count - 1 do
    begin
      ItemNovo := TNegociacaoItem.Create;
      ItemNovo.ID := Negociacao.Itens[Indice].ID;
      ItemNovo.IDNegociacao := Negociacao.Itens[Indice].IDNegociacao;
      ItemNovo.IDProduto := Negociacao.Itens[Indice].IDProduto;
      ItemNovo.NomeProduto := Negociacao.Itens[Indice].NomeProduto;
      ItemNovo.Quantidade := Negociacao.Itens[Indice].Quantidade;
      ItemNovo.PrecoUnitario := Negociacao.Itens[Indice].PrecoUnitario;
      ItemNovo.ValorTotal := Negociacao.Itens[Indice].ValorTotal;
      FNegociacaoAtual.Itens.Add(ItemNovo);
    end;

    edtCodigo.Text := IntToStr(Negociacao.ID);

    for Indice := 0 to cbxProdutor.Items.Count - 1 do
    begin
      if Integer(IntPtr(cbxProdutor.Items.Objects[Indice])) = Negociacao.IDProdutor then
      begin
        cbxProdutor.ItemIndex := Indice;
        Break;
      end;
    end;

    for Indice := 0 to cbxDistribuidor.Items.Count - 1 do
    begin
      if Integer(IntPtr(cbxDistribuidor.Items.Objects[Indice])) = Negociacao.IDDistribuidor then
      begin
        cbxDistribuidor.ItemIndex := Indice;
        Break;
      end;
    end;

    AtualizarGridItens;
    AtualizarStatusVisual;
    AtualizarEstadoBotoes;
    AtualizarResumoCredito;
  finally
    Negociacao.Free;
  end;
end;

procedure TFrmManutencaoNegociacao.cbxProdutorChange(Sender: TObject);
begin
  AtualizarResumoCredito;
end;

procedure TFrmManutencaoNegociacao.cbxDistribuidorChange(Sender: TObject);
begin
  AtualizarResumoCredito;
end;

procedure TFrmManutencaoNegociacao.cbxProdutoChange(Sender: TObject);
var
  IdProduto, Indice: Integer;
begin
  if cbxProduto.ItemIndex < 0 then
    Exit;

  IdProduto := Integer(IntPtr(cbxProduto.Items.Objects[cbxProduto.ItemIndex]));
  if Assigned(FListaProdutos) then
  begin
    for Indice := 0 to FListaProdutos.Count - 1 do
    begin
      if FListaProdutos[Indice].ID = IdProduto then
      begin
        edtPreco.Text := FormatCurr('#,##0.00', FListaProdutos[Indice].PrecoVenda);
        RecalcularSubtotalLinhaItem;
        Break;
      end;
    end;
  end;
end;

procedure TFrmManutencaoNegociacao.edtQuantidadeExit(Sender: TObject);
begin
  RecalcularSubtotalLinhaItem;
end;

procedure TFrmManutencaoNegociacao.edtPrecoExit(Sender: TObject);
begin
  RecalcularSubtotalLinhaItem;
end;

procedure TFrmManutencaoNegociacao.btnAdicionarItemClick(Sender: TObject);
var
  IdProduto: Integer;
  NomeProduto: string;
  Quantidade: Double;
  Preco: Currency;
  Item: TNegociacaoItem;
begin
  if cbxProduto.ItemIndex < 0 then
  begin
    ShowMessage('Selecione o produto a ser adicionado.');
    cbxProduto.SetFocus;
    Exit;
  end;

  Quantidade := StrToFloatDef(StringReplace(edtQuantidade.Text, ',', '.', []), 0);
  if Quantidade <= 0 then
    Quantidade := StrToFloatDef(edtQuantidade.Text, 0);

  if Quantidade <= 0 then
  begin
    ShowMessage('Informe uma quantidade maior que zero.');
    edtQuantidade.SetFocus;
    Exit;
  end;

  Preco := TFormatacaoUtils.ConverterTextoParaMoeda(edtPreco.Text, -1);
  if Preco <= 0 then
  begin
    ShowMessage('Informe um preço unitário válido.');
    edtPreco.SetFocus;
    Exit;
  end;

  IdProduto := Integer(IntPtr(cbxProduto.Items.Objects[cbxProduto.ItemIndex]));
  NomeProduto := cbxProduto.Text;

  Item := TNegociacaoItem.Create;
  Item.IDProduto := IdProduto;
  Item.NomeProduto := NomeProduto;
  Item.Quantidade := Quantidade;
  Item.PrecoUnitario := Preco;
  Item.ValorTotal := Quantidade * Preco;
  FNegociacaoAtual.Itens.Add(Item);

  AtualizarGridItens;

  edtQuantidade.Text := '1';
  edtPreco.Clear;
  edtSubtotalItem.Clear;
  cbxProduto.SetFocus;
end;

procedure TFrmManutencaoNegociacao.btnRemoverItemClick(Sender: TObject);
var
  LinhaSelecionada: Integer;
begin
  LinhaSelecionada := gridItens.Row;
  if (LinhaSelecionada < 1) or (LinhaSelecionada > FNegociacaoAtual.Itens.Count) then
  begin
    ShowMessage('Selecione o item que deseja remover.');
    Exit;
  end;

  FNegociacaoAtual.Itens.Delete(LinhaSelecionada - 1);
  AtualizarGridItens;
end;

procedure TFrmManutencaoNegociacao.edtQuantidadeKeyPress(Sender: TObject; var Key: Char);
begin
  if CharInSet(Key, ['.', ',']) then
  begin
    Key := FormatSettings.DecimalSeparator;
    if (Pos(Key, edtQuantidade.Text) > 0) and (edtQuantidade.SelLength = 0) then
      Key := #0;
  end
  else if not CharInSet(Key, ['0'..'9']) and (Key >= #32) then
    Key := #0;
end;

procedure TFrmManutencaoNegociacao.edtPrecoKeyPress(Sender: TObject; var Key: Char);
begin
  if CharInSet(Key, ['.', ',']) then
  begin
    Key := FormatSettings.DecimalSeparator;
    if (Pos(Key, edtPreco.Text) > 0) and (edtPreco.SelLength = 0) then
      Key := #0;
  end
  else if not CharInSet(Key, ['0'..'9']) and (Key >= #32) then
    Key := #0;
end;

end.
