unit frm.EditorNegociacao;

{ Editor de negociacao: dados, itens (produto/qtd/preco), total e credito }

interface

uses
  Winapi.Windows,
  System.SysUtils,
  System.Classes,
  System.UITypes,
  Vcl.Graphics,
  Vcl.Controls,
  Vcl.Forms,
  Vcl.Dialogs,
  Vcl.StdCtrls,
  Vcl.Grids,
  Vcl.ExtCtrls,
  Vcl.ComCtrls,
  Model.Negociacao,
  Model.ItemNegociacao,
  Model.Produtor,
  Model.Distribuidor,
  Model.Produto,
  Repository.Interfaces,
  Service.Negociacao,
  Service.Produtor,
  CompositionRoot;

type
  // Formulario modal para cadastro/edicao de negociacao com grade de itens
  TfrmEditorNegociacao = class(TForm)
    pnlTopo: TPanel;
    lblTitulo: TLabel;
    pnlDados: TPanel;
    lblCodigo: TLabel;
    edtCodigo: TEdit;
    lblProdutor: TLabel;
    cbxProdutor: TComboBox;
    lblDistribuidor: TLabel;
    cbxDistribuidor: TComboBox;
    lblStatus: TLabel;
    edtStatus: TEdit;
    lblDataCadastro: TLabel;
    edtDataCadastro: TEdit;
    lblSaldoCredito: TLabel;
    edtSaldoCredito: TEdit;
    pnlItens: TPanel;
    lblItens: TLabel;
    grdItens: TStringGrid;
    pnlAcaoItem: TPanel;
    lblProduto: TLabel;
    cbxProduto: TComboBox;
    lblQuantidade: TLabel;
    edtQuantidade: TEdit;
    lblPrecoUnit: TLabel;
    edtPrecoUnit: TEdit;
    btnAddItem: TButton;
    btnRemItem: TButton;
    pnlRodape: TPanel;
    lblTotal: TLabel;
    edtTotal: TEdit;
    pnlBotoes: TPanel;
    btnSalvar: TButton;
    btnCancelar: TButton;
    procedure FormCreate(Sender: TObject);
    procedure FormDestroy(Sender: TObject);
    procedure btnSalvarClick(Sender: TObject);
    procedure btnCancelarClick(Sender: TObject);
    procedure btnAddItemClick(Sender: TObject);
    procedure btnRemItemClick(Sender: TObject);
    procedure cbxProdutoChange(Sender: TObject);
    procedure cbxProdutorChange(Sender: TObject);
    procedure cbxDistribuidorChange(Sender: TObject);
    procedure FormKeyDown(Sender: TObject; var Key: Word; Shift: TShiftState);
    procedure edtQuantidadeKeyPress(Sender: TObject; var Key: Char);
    procedure edtPrecoUnitKeyPress(Sender: TObject; var Key: Char);
    procedure edtPrecoUnitExit(Sender: TObject);
  private
    FRepositorioNegociacao: IRepositorioNegociacao;
    FRepositorioDistribuidor: IRepositorioDistribuidor;
    FRepositorioProduto: IRepositorioProduto;
    FServicoProdutor: IServicoProdutor;
    FServico: IServicoNegociacao;
    FNegociacao: TNegociacao;
    FModoEdicao: Boolean;
    procedure CarregarProdutores;
    procedure CarregarDistribuidores;
    procedure CarregarProdutos;
    procedure AtualizarGridItens;
    procedure AtualizarTotal;
    procedure AtualizarSaldo;
    procedure LimparForm;
    procedure CarregarNegociacao(const AId: Integer);
    function ValidarCampos: Boolean;
    procedure MarcarCampoInvalido(const AEdit: TEdit);
  public
    constructor Create(AOwner: TComponent); reintroduce; overload;
    // Cria o editor com repositorios e servico injetados (para testes)
    constructor Create(AOwner: TComponent;
      ARepositorioNegociacao: IRepositorioNegociacao;
      ARepositorioDistribuidor: IRepositorioDistribuidor;
      ARepositorioProduto: IRepositorioProduto;
      AServicoProdutor: IServicoProdutor;
      AServico: IServicoNegociacao); reintroduce; overload;
    // Exibe o modal. AIdentificadorNegociacao=0 cria novo, >0 edita existente.
    function Executar(const AIdentificadorNegociacao: Integer = 0): Boolean;
  end;

implementation

{$R *.dfm}

uses
  uValidacao,
  System.Generics.Collections;

{ TfrmEditorNegociacao }

constructor TfrmEditorNegociacao.Create(AOwner: TComponent);
begin
  inherited Create(AOwner);
end;

constructor TfrmEditorNegociacao.Create(AOwner: TComponent;
  ARepositorioNegociacao: IRepositorioNegociacao;
  ARepositorioDistribuidor: IRepositorioDistribuidor;
  ARepositorioProduto: IRepositorioProduto;
  AServicoProdutor: IServicoProdutor;
  AServico: IServicoNegociacao);
begin
  FRepositorioNegociacao := ARepositorioNegociacao;
  FRepositorioDistribuidor := ARepositorioDistribuidor;
  FRepositorioProduto := ARepositorioProduto;
  FServicoProdutor := AServicoProdutor;
  FServico := AServico;
  inherited Create(AOwner);
end;

function TfrmEditorNegociacao.Executar(const AIdentificadorNegociacao: Integer): Boolean;
begin
  FModoEdicao := AIdentificadorNegociacao > 0;

  if FModoEdicao then
  begin
    CarregarNegociacao(AIdentificadorNegociacao);
    lblTitulo.Caption := 'Editar Negociacao';
  end
  else
  begin
    LimparForm;
    lblTitulo.Caption := 'Nova Negociacao';
  end;

  Result := ShowModal = mrOk;
end;

procedure TfrmEditorNegociacao.FormCreate(Sender: TObject);
begin
  if not Assigned(FRepositorioNegociacao) then
    FRepositorioNegociacao := TCompositionRoot.ObterRepositorioNegociacao;
  if not Assigned(FRepositorioDistribuidor) then
    FRepositorioDistribuidor := TCompositionRoot.ObterRepositorioDistribuidor;
  if not Assigned(FRepositorioProduto) then
    FRepositorioProduto := TCompositionRoot.ObterRepositorioProduto;
  if not Assigned(FServicoProdutor) then
    FServicoProdutor := TCompositionRoot.ObterServicoProdutor;
  if not Assigned(FServico) then
    FServico := TCompositionRoot.ObterServicoNegociacao;
  FNegociacao             := nil;

  grdItens.Cells[0, 0] := 'ID';
  grdItens.Cells[1, 0] := 'ProdID';
  grdItens.Cells[2, 0] := 'Produto';
  grdItens.Cells[3, 0] := 'Quantidade';
  grdItens.Cells[4, 0] := 'Preco Unit.';
  grdItens.Cells[5, 0] := 'Total';

  edtQuantidade.OnKeyPress := edtQuantidadeKeyPress;
  edtPrecoUnit.OnKeyPress := edtPrecoUnitKeyPress;
  edtPrecoUnit.OnExit := edtPrecoUnitExit;
  CarregarProdutores;
  CarregarDistribuidores;
  CarregarProdutos;
end;

procedure TfrmEditorNegociacao.FormDestroy(Sender: TObject);
begin
  FreeAndNil(FNegociacao);
end;

procedure TfrmEditorNegociacao.CarregarProdutores;
var
  LLista: TObjectList<TProdutor>;
  LItem: TProdutor;
begin
  LLista := FServicoProdutor.BuscarTodos;
  try
    cbxProdutor.Clear;
    for LItem in LLista do
      cbxProdutor.Items.AddObject(LItem.Nome, TObject(LItem.Identificador));
  finally
    LLista.Free;
  end;
end;

procedure TfrmEditorNegociacao.CarregarDistribuidores;
var
  LLista: TObjectList<TDistribuidor>;
  LItem: TDistribuidor;
begin
  LLista := FRepositorioDistribuidor.BuscarTodos;
  try
    cbxDistribuidor.Clear;
    for LItem in LLista do
      cbxDistribuidor.Items.AddObject(LItem.Nome, TObject(LItem.Identificador));
  finally
    LLista.Free;
  end;
end;

procedure TfrmEditorNegociacao.CarregarProdutos;
var
  LLista: TObjectList<TProduto>;
  LItem: TProduto;
begin
  LLista := FRepositorioProduto.BuscarTodos;
  try
    cbxProduto.Clear;
    for LItem in LLista do
      cbxProduto.Items.AddObject(
        Format('%s (R$ %s)', [LItem.Nome, FormatCurr('R$ #,##0.00', LItem.PrecoVenda)]),
        TObject(LItem.Identificador)
      );
  finally
    LLista.Free;
  end;
end;

procedure TfrmEditorNegociacao.AtualizarGridItens;
var
  I: Integer;
  LItem: TItemNegociacao;
begin
  if not Assigned(FNegociacao) then Exit;

  grdItens.RowCount := FNegociacao.Itens.Count + 1;
  if FNegociacao.Itens.Count = 0 then
  begin
    grdItens.RowCount := 2;
    for I := 0 to 5 do
      grdItens.Cells[I, 1] := '';
    AtualizarTotal;
    Exit;
  end;

  for I := 0 to FNegociacao.Itens.Count - 1 do
  begin
    LItem := FNegociacao.Itens[I];
    grdItens.Cells[0, I + 1] := LItem.Identificador.ToString;
    grdItens.Cells[1, I + 1] := LItem.CodigoProduto.ToString;
    grdItens.Cells[2, I + 1] := LItem.NomeProduto;
    grdItens.Cells[3, I + 1] := FormatFloat('#,##0.000', LItem.Quantidade);
    grdItens.Cells[4, I + 1] := FormatCurr('R$ #,##0.00', LItem.PrecoUnitario);
    grdItens.Cells[5, I + 1] := FormatCurr('R$ #,##0.00', LItem.ValorTotal);
  end;

  AtualizarTotal;
end;

procedure TfrmEditorNegociacao.AtualizarTotal;
begin
  if Assigned(FNegociacao) then
  begin
    FNegociacao.RecalcularValorTotal;
    edtTotal.Text := FormatCurr('R$ #,##0.00', FNegociacao.ValorTotal);
    AtualizarSaldo;
  end
  else
    edtTotal.Text := 'R$ 0,00';
end;

procedure TfrmEditorNegociacao.AtualizarSaldo;
var
  LProdId, LDistId: Integer;
  LSaldo: Currency;
begin
  if (cbxProdutor.ItemIndex < 0) or (cbxDistribuidor.ItemIndex < 0) then
  begin
    edtSaldoCredito.Text := '-';
    Exit;
  end;

  LProdId := Integer(cbxProdutor.Items.Objects[cbxProdutor.ItemIndex]);
  LDistId := Integer(cbxDistribuidor.Items.Objects[cbxDistribuidor.ItemIndex]);

  LSaldo := FServicoProdutor.CalcularSaldoDisponivel(LProdId, LDistId);

  edtSaldoCredito.Text := FormatCurr('R$ #,##0.00', LSaldo);

  if Assigned(FNegociacao) and (FNegociacao.ValorTotal > LSaldo) then
    edtSaldoCredito.Font.Color := clRed
  else
    edtSaldoCredito.Font.Color := clGreen;
end;

procedure TfrmEditorNegociacao.LimparForm;
begin
  FreeAndNil(FNegociacao);
  FNegociacao := TNegociacao.Create;

  edtCodigo.Clear;
  edtCodigo.Enabled        := False;
  edtStatus.Text           := 'Nova';
  edtDataCadastro.Text     := DateToStr(Date);
  edtSaldoCredito.Text     := '-';
  cbxProdutor.ItemIndex    := -1;
  cbxDistribuidor.ItemIndex := -1;

  cbxProdutor.Enabled      := True;
  cbxDistribuidor.Enabled  := True;
  btnAddItem.Enabled       := True;
  btnRemItem.Enabled       := False;

  AtualizarGridItens;
  AtualizarTotal;
end;

procedure TfrmEditorNegociacao.CarregarNegociacao(const AId: Integer);
var
  LNeg: TNegociacao;
  I: Integer;
begin
  LNeg := FRepositorioNegociacao.BuscarPorId(AId);
  if not Assigned(LNeg) then
  begin
    ShowMessage('Negociacao nao encontrada: ' + AId.ToString);
    Exit;
  end;

  FreeAndNil(FNegociacao);
  FNegociacao := LNeg;

  edtCodigo.Text         := FNegociacao.Identificador.ToString;
  edtCodigo.Enabled      := True;
  edtStatus.Text         := StatusParaRotulo(FNegociacao.Status);
  edtDataCadastro.Text   := DateToStr(FNegociacao.DataCadastro);

  for I := 0 to cbxProdutor.Items.Count - 1 do
    if Integer(cbxProdutor.Items.Objects[I]) = FNegociacao.CodigoProdutor then
    begin
      cbxProdutor.ItemIndex := I;
      Break;
    end;

  for I := 0 to cbxDistribuidor.Items.Count - 1 do
    if Integer(cbxDistribuidor.Items.Objects[I]) = FNegociacao.CodigoDistribuidor then
    begin
      cbxDistribuidor.ItemIndex := I;
      Break;
    end;

  if FNegociacao.Status <> stPendente then
  begin
    cbxProdutor.Enabled      := False;
    cbxDistribuidor.Enabled  := False;
    btnAddItem.Enabled       := False;
    btnRemItem.Enabled       := False;
    btnSalvar.Enabled        := False;
  end
  else
  begin
    cbxProdutor.Enabled      := True;
    cbxDistribuidor.Enabled  := True;
    btnAddItem.Enabled       := True;
    btnRemItem.Enabled       := True;
    btnSalvar.Enabled        := True;
  end;

  AtualizarGridItens;
end;

function TfrmEditorNegociacao.ValidarCampos: Boolean;
begin
  Result := False;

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

  if FNegociacao.Itens.Count = 0 then
  begin
    ShowMessage('Adicione ao menos um item a negociacao.');
    Exit;
  end;

  Result := True;
end;

procedure TfrmEditorNegociacao.MarcarCampoInvalido(const AEdit: TEdit);
begin
  TValidacao.MarcarCampoInvalido(AEdit);
end;

procedure TfrmEditorNegociacao.edtQuantidadeKeyPress(Sender: TObject; var Key: Char);
begin
  TValidacao.FiltrarTeclaNumerico(Key);
end;

procedure TfrmEditorNegociacao.edtPrecoUnitKeyPress(Sender: TObject; var Key: Char);
begin
  TValidacao.FiltrarTeclaNumerico(Key);
end;

procedure TfrmEditorNegociacao.edtPrecoUnitExit(Sender: TObject);
var
  LValor: Currency;
begin
  LValor := TValidacao.ParseCurrencyBR(edtPrecoUnit.Text);
  if LValor > 0 then
    edtPrecoUnit.Text := FormatCurr('R$ #,##0.00', LValor);
end;

procedure TfrmEditorNegociacao.FormKeyDown(Sender: TObject; var Key: Word; Shift: TShiftState);
begin
  if (Key = VK_ESCAPE) then
    btnCancelarClick(Self)
  else if (Shift = [ssCtrl]) and (Key = Ord('S')) then
    btnSalvarClick(Self);
end;

procedure TfrmEditorNegociacao.cbxProdutorChange(Sender: TObject);
begin
  if Assigned(FNegociacao) then
  begin
    if cbxProdutor.ItemIndex >= 0 then
      FNegociacao.CodigoProdutor := Integer(cbxProdutor.Items.Objects[cbxProdutor.ItemIndex]);
    AtualizarSaldo;
  end;
end;

procedure TfrmEditorNegociacao.cbxDistribuidorChange(Sender: TObject);
begin
  if Assigned(FNegociacao) then
  begin
    if cbxDistribuidor.ItemIndex >= 0 then
      FNegociacao.CodigoDistribuidor := Integer(cbxDistribuidor.Items.Objects[cbxDistribuidor.ItemIndex]);
    AtualizarSaldo;
  end;
end;

procedure TfrmEditorNegociacao.cbxProdutoChange(Sender: TObject);
var
  LProdId: Integer;
  LProduto: TProduto;
begin
  if cbxProduto.ItemIndex < 0 then Exit;

  LProdId  := Integer(cbxProduto.Items.Objects[cbxProduto.ItemIndex]);
  LProduto := FRepositorioProduto.BuscarPorId(LProdId);
  if Assigned(LProduto) then
  try
    edtPrecoUnit.Text := FormatCurr('R$ #,##0.00', LProduto.PrecoVenda);
  finally
    LProduto.Free;
  end;
end;

procedure TfrmEditorNegociacao.btnAddItemClick(Sender: TObject);
var
  LItem: TItemNegociacao;
  LProdId: Integer;
  LProduto: TProduto;
  LQtd: Double;
  LPreco: Currency;
begin
  if cbxProduto.ItemIndex < 0 then
  begin
    ShowMessage('Selecione um produto.');
    Exit;
  end;

  LQtd := StrToFloatDef(StringReplace(edtQuantidade.Text, ',', '.', [rfReplaceAll]), 0);
  if LQtd <= 0 then
  begin
    ShowMessage('Informe uma quantidade valida.');
    MarcarCampoInvalido(edtQuantidade);
    Exit;
  end;

  LPreco := TValidacao.ParseCurrencyBR(edtPrecoUnit.Text);
  if LPreco <= 0 then
  begin
    ShowMessage('Informe um preco unitario valido.');
    MarcarCampoInvalido(edtPrecoUnit);
    Exit;
  end;

  edtQuantidade.Color := clWindow;
  edtPrecoUnit.Color := clWindow;

  LProdId  := Integer(cbxProduto.Items.Objects[cbxProduto.ItemIndex]);
  LProduto := FRepositorioProduto.BuscarPorId(LProdId);
  if not Assigned(LProduto) then
  begin
    ShowMessage('Produto nao encontrado. Pode ter sido excluido.');
    Exit;
  end;
  try
    LItem := TItemNegociacao.Create;
    LItem.CodigoProduto := LProdId;
    LItem.NomeProduto   := LProduto.Nome;
    LItem.Quantidade    := LQtd;
    LItem.PrecoUnitario := LPreco;
    LItem.Calcular;

    FNegociacao.Itens.Add(LItem);
    btnRemItem.Enabled := True;
  finally
    LProduto.Free;
  end;

  edtQuantidade.Clear;
  cbxProduto.ItemIndex := -1;
  edtPrecoUnit.Clear;

  AtualizarGridItens;
end;

procedure TfrmEditorNegociacao.btnRemItemClick(Sender: TObject);
var
  LRow: Integer;
begin
  LRow := grdItens.Row;
  if (LRow > 0) and (LRow <= FNegociacao.Itens.Count) then
  begin
    FNegociacao.Itens.Delete(LRow - 1);
    btnRemItem.Enabled := FNegociacao.Itens.Count > 0;
    AtualizarGridItens;
  end
  else
    ShowMessage('Selecione um item para remover.');
end;

procedure TfrmEditorNegociacao.btnSalvarClick(Sender: TObject);
begin
  if not ValidarCampos then Exit;

  FNegociacao.CodigoProdutor     := Integer(cbxProdutor.Items.Objects[cbxProdutor.ItemIndex]);
  FNegociacao.CodigoDistribuidor := Integer(cbxDistribuidor.Items.Objects[cbxDistribuidor.ItemIndex]);
  FNegociacao.NomeProdutor       := cbxProdutor.Text;
  FNegociacao.NomeDistribuidor   := cbxDistribuidor.Text;

  try
    FServico.Salvar(FNegociacao);
    edtCodigo.Text := FNegociacao.Identificador.ToString;
    ModalResult := mrOk;
  except
    on E: ELimiteCreditoExcedido do
      MessageDlg(E.Message, mtWarning, [mbOK], 0);
    on E: Exception do
      ShowMessage('Erro ao salvar: ' + E.Message);
  end;
end;

procedure TfrmEditorNegociacao.btnCancelarClick(Sender: TObject);
begin
  ModalResult := mrCancel;
end;

end.
