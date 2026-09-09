unit view.produto;

interface

uses
  Winapi.Windows, Winapi.Messages, System.SysUtils, System.Variants, System.Classes,
  System.UITypes, Vcl.Graphics, Vcl.Controls, Vcl.Forms, Vcl.Dialogs, Vcl.StdCtrls,
  Vcl.ExtCtrls, Vcl.Grids, System.Generics.Collections,
  model.produto, repository.interfaces, repository.produto, utils.excecoes;

type
  TFrmProduto = class(TForm)
  published
    pnlRodape: TPanel;
    btnNovo: TButton;
    btnEditar: TButton;
    btnSalvar: TButton;
    btnCancelar: TButton;
    btnExcluir: TButton;
    btnFechar: TButton;
    pnlLista: TPanel;
    pnlPesquisa: TPanel;
    lblPesquisar: TLabel;
    edtPesquisa: TEdit;
    gridProdutos: TStringGrid;
    splDivisao: TSplitter;
    pnlDados: TPanel;
    grpDados: TGroupBox;
    lblId: TLabel;
    edtId: TEdit;
    lblNome: TLabel;
    edtNome: TEdit;
    lblPrecoVenda: TLabel;
    edtPrecoVenda: TEdit;
    procedure FormCreate(Sender: TObject);
    procedure FormDestroy(Sender: TObject);
    procedure FormShow(Sender: TObject);
    procedure btnNovoClick(Sender: TObject);
    procedure btnEditarClick(Sender: TObject);
    procedure btnSalvarClick(Sender: TObject);
    procedure btnCancelarClick(Sender: TObject);
    procedure btnExcluirClick(Sender: TObject);
    procedure btnFecharClick(Sender: TObject);
    procedure gridProdutosSelectCell(Sender: TObject; ACol, ARow: Longint; var CanSelect: Boolean);
    procedure gridProdutosDblClick(Sender: TObject);
    procedure edtPesquisaChange(Sender: TObject);
    procedure edtPrecoVendaExit(Sender: TObject);
    procedure edtPrecoVendaKeyPress(Sender: TObject; var Key: Char);
  private
    FProdutoRepository: IProdutoRepository;
    FListaProdutos: TObjectList<TProduto>;
    FEditando: Boolean;
    procedure CarregarDados;
    procedure AtualizarGrid;
    procedure LimparCampos;
    procedure HabilitarEdicao(const AHabilitar: Boolean);
    procedure SelecionarRegistroGrid(const ARow: Integer);
  public
    constructor CreateWithRepository(AOwner: TComponent; AProdutoRepository: IProdutoRepository = nil); reintroduce;
  end;

var
  FrmProduto: TFrmProduto;

implementation

uses
  utils.formatacao;

{$R *.dfm}

constructor TFrmProduto.CreateWithRepository(AOwner: TComponent; AProdutoRepository: IProdutoRepository);
begin
  inherited Create(AOwner);
  if Assigned(AProdutoRepository) then
    FProdutoRepository := AProdutoRepository
  else
    FProdutoRepository := TProdutoRepository.Create;
end;

procedure TFrmProduto.FormCreate(Sender: TObject);
begin
  if not Assigned(FProdutoRepository) then
    FProdutoRepository := TProdutoRepository.Create;
  FListaProdutos := nil;
  FEditando := False;

  gridProdutos.Cells[0, 0] := 'ID';
  gridProdutos.Cells[1, 0] := 'Nome do Produto';
  gridProdutos.Cells[2, 0] := 'Preço Venda (R$)';
end;

procedure TFrmProduto.FormDestroy(Sender: TObject);
begin
  FreeAndNil(FListaProdutos);
end;

procedure TFrmProduto.FormShow(Sender: TObject);
begin
  CarregarDados;
  HabilitarEdicao(False);
end;

procedure TFrmProduto.CarregarDados;
begin
  FreeAndNil(FListaProdutos);
  FListaProdutos := FProdutoRepository.ListarTodos;
  AtualizarGrid;
end;

procedure TFrmProduto.AtualizarGrid;
var
  Indice, Linha: Integer;
  Produto: TProduto;
  Filtro: string;
begin
  Filtro := UpperCase(Trim(edtPesquisa.Text));
  gridProdutos.RowCount := 2;
  gridProdutos.Rows[1].Clear;

  if not Assigned(FListaProdutos) or (FListaProdutos.Count = 0) then
    Exit;

  Linha := 1;
  for Indice := 0 to FListaProdutos.Count - 1 do
  begin
    Produto := FListaProdutos[Indice];
    if (Filtro = '') or TFormatacaoUtils.TextoCorrespondeFiltro(Produto.Nome, Filtro) then
    begin
      if Linha >= gridProdutos.RowCount then
        gridProdutos.RowCount := Linha + 1;

      gridProdutos.Cells[0, Linha] := IntToStr(Produto.ID);
      gridProdutos.Cells[1, Linha] := Produto.Nome;
      gridProdutos.Cells[2, Linha] := FormatCurr('R$ #,##0.00', Produto.PrecoVenda);
      Inc(Linha);
    end;
  end;

  if gridProdutos.RowCount > 1 then
    SelecionarRegistroGrid(1);
end;

procedure TFrmProduto.SelecionarRegistroGrid(const ARow: Integer);
var
  Id: Integer;
  Produto: TProduto;
begin
  if (ARow < 1) or (ARow >= gridProdutos.RowCount) or (gridProdutos.Cells[0, ARow] = '') then
    Exit;

  Id := StrToIntDef(gridProdutos.Cells[0, ARow], 0);
  if Id <= 0 then
    Exit;

  for Produto in FListaProdutos do
  begin
    if Produto.ID = Id then
    begin
      edtId.Text := IntToStr(Produto.ID);
      edtNome.Text := Produto.Nome;
      edtPrecoVenda.Text := FormatCurr('#,##0.00', Produto.PrecoVenda);
      btnEditar.Enabled := not FEditando and (edtId.Text <> '');
      btnExcluir.Enabled := not FEditando and (edtId.Text <> '');
      Break;
    end;
  end;
end;

procedure TFrmProduto.LimparCampos;
begin
  edtId.Clear;
  edtNome.Clear;
  edtPrecoVenda.Clear;
  btnEditar.Enabled := False;
  btnExcluir.Enabled := False;
end;

procedure TFrmProduto.HabilitarEdicao(const AHabilitar: Boolean);
begin
  FEditando := AHabilitar;
  edtNome.ReadOnly := not AHabilitar;
  edtPrecoVenda.ReadOnly := not AHabilitar;
  gridProdutos.Enabled := not AHabilitar;
  edtPesquisa.Enabled := not AHabilitar;

  btnNovo.Enabled := not AHabilitar;
  btnEditar.Enabled := not AHabilitar and (edtId.Text <> '');
  btnSalvar.Enabled := AHabilitar;
  btnCancelar.Enabled := AHabilitar;
  btnExcluir.Enabled := not AHabilitar and (edtId.Text <> '');
  btnFechar.Enabled := not AHabilitar;
end;

procedure TFrmProduto.btnNovoClick(Sender: TObject);
begin
  LimparCampos;
  HabilitarEdicao(True);
  edtNome.SetFocus;
end;

procedure TFrmProduto.btnEditarClick(Sender: TObject);
begin
  if StrToIntDef(edtId.Text, 0) <= 0 then
  begin
    ShowMessage('Selecione um produto para editar.');
    Exit;
  end;

  HabilitarEdicao(True);
  edtNome.SetFocus;
end;

procedure TFrmProduto.btnSalvarClick(Sender: TObject);
var
  Produto: TProduto;
  Preco: Currency;
begin
  if Trim(edtNome.Text) = '' then
  begin
    ShowMessage('Informe o nome do produto.');
    edtNome.SetFocus;
    Exit;
  end;

  Preco := TFormatacaoUtils.ConverterTextoParaMoeda(edtPrecoVenda.Text, -1);
  if Preco <= 0 then
  begin
    ShowMessage('Informe um preço de venda válido e maior que zero.');
    edtPrecoVenda.SetFocus;
    Exit;
  end;

  Produto := TProduto.Create;
  try
    Produto.ID := StrToIntDef(edtId.Text, 0);
    Produto.Nome := Trim(edtNome.Text);
    Produto.PrecoVenda := Preco;

    try
      if Produto.ID = 0 then
        FProdutoRepository.Inserir(Produto)
      else
        FProdutoRepository.Atualizar(Produto);

      ShowMessage('Produto gravado com sucesso!');
      HabilitarEdicao(False);
      CarregarDados;
    except
      on E: Exception do
        ShowMessage(TTratadorExcecaoGlobal.ObterMensagemAmigavel(E));
    end;
  finally
    Produto.Free;
  end;
end;

procedure TFrmProduto.btnCancelarClick(Sender: TObject);
begin
  HabilitarEdicao(False);
  if gridProdutos.Row >= 1 then
    SelecionarRegistroGrid(gridProdutos.Row)
  else
    LimparCampos;
end;

procedure TFrmProduto.btnExcluirClick(Sender: TObject);
var
  Id: Integer;
begin
  Id := StrToIntDef(edtId.Text, 0);
  if Id <= 0 then
  begin
    ShowMessage('Selecione um produto para excluir.');
    Exit;
  end;

  if MessageDlg('Deseja realmente excluir este produto?', mtConfirmation, [mbYes, mbNo], 0) = mrYes then
  begin
    try
      FProdutoRepository.Excluir(Id);
      ShowMessage('Produto excluído com sucesso!');
      LimparCampos;
      CarregarDados;
    except
      on E: Exception do
        ShowMessage(TTratadorExcecaoGlobal.ObterMensagemAmigavel(E));
    end;
  end;
end;

procedure TFrmProduto.btnFecharClick(Sender: TObject);
begin
  Close;
end;

procedure TFrmProduto.gridProdutosSelectCell(Sender: TObject; ACol, ARow: Longint;
  var CanSelect: Boolean);
begin
  if not FEditando then
    SelecionarRegistroGrid(ARow);
end;

procedure TFrmProduto.gridProdutosDblClick(Sender: TObject);
begin
  if not FEditando and (edtId.Text <> '') then
    btnEditarClick(nil);
end;

procedure TFrmProduto.edtPesquisaChange(Sender: TObject);
begin
  AtualizarGrid;
end;

procedure TFrmProduto.edtPrecoVendaExit(Sender: TObject);
var
  PrecoVenda: Currency;
begin
  if Trim(edtPrecoVenda.Text) = '' then
    Exit;

  PrecoVenda := TFormatacaoUtils.ConverterTextoParaMoeda(edtPrecoVenda.Text, -1);
  if PrecoVenda <= 0 then
  begin
    ShowMessage('Informe um preço de venda válido e maior que zero.');
    edtPrecoVenda.SetFocus;
    Exit;
  end;

  edtPrecoVenda.Text := FormatCurr('#,##0.00', PrecoVenda);
end;

procedure TFrmProduto.edtPrecoVendaKeyPress(Sender: TObject; var Key: Char);
begin
  if CharInSet(Key, ['.', ',']) then
  begin
    Key := FormatSettings.DecimalSeparator;
    if (Pos(Key, edtPrecoVenda.Text) > 0) and (edtPrecoVenda.SelLength = 0) then
      Key := #0;
  end
  else if not CharInSet(Key, ['0'..'9']) and (Key >= #32) then
    Key := #0;
end;

end.
