unit uFrmNegociacoes;

interface

uses
  Winapi.Windows, Winapi.Messages, System.SysUtils, System.Variants, System.Classes, Vcl.Graphics,
  Vcl.Controls, Vcl.Forms, Vcl.Dialogs, uFrmCadastroPadrao, Data.DB, Vcl.ComCtrls, Vcl.ToolWin, Vcl.Grids, Vcl.DBGrids,
  Vcl.StdCtrls, Vcl.ExtCtrls, Vcl.Buttons, uControllerNegociacao, uControllerProduto, uControllerProdutor,
  uControllerDistribuidor, uLibGeral, FireDAC.Comp.Client, uControllerProdutosNegociacaoItems,
  uControllerProdutorDistribuidor, ufrmAlterarStatusContrato;

type
  TProdutoHelper = class
  public
    Id: Integer;
    NomeProduto: string;
    PrecoVenda: Currency;
    constructor Create(Aid: Integer; ANomeProduto: String; APrecoVenda: Currency);
  end;

  TfrmNegociacoesContratos = class(TfrmCadastroPadrao)
    gpbDadosGerais: TGroupBox;
    gpbItensNegociacao: TGroupBox;
    pnlNegociacoes: TPanel;
    lblCodigo: TLabel;
    edtCodigo: TEdit;
    edtStatus: TEdit;
    lblStatus: TLabel;
    lblNomeProdutor: TLabel;
    cmbProdutores: TComboBox;
    cmbDistribuidores: TComboBox;
    lblNomeDistribuidor: TLabel;
    pnlTotalNegociacao: TPanel;
    lblTotalNegociacao: TLabel;
    dbGridItens: TDBGrid;
    dsItens: TDataSource;
    lnlProduto: TLabel;
    cmbProdutos: TComboBox;
    lblPrecoVenda: TLabel;
    edtPrecoVenda: TEdit;
    spbRemoverItem: TSpeedButton;
    spbAidiconarItem: TSpeedButton;
    grpInformacoesData: TGroupBox;
    ldlDataCadastro: TLabel;
    edtDataCadastro: TEdit;
    edtDataAprovacao: TEdit;
    lblDataAprovacao: TLabel;
    lblDataConclusao: TLabel;
    edtdataConclusao: TEdit;
    lblDataCancelamento: TLabel;
    edtDataCancelamento: TEdit;
    edtLimiteCredito: TEdit;
    lblLimiteCredito: TLabel;
    ToolButton1: TToolButton;
    Button1: TButton;
    procedure FormCreate(Sender: TObject);
    procedure btnIncluirClick(Sender: TObject);
    procedure btnEditarClick(Sender: TObject);
    procedure btnExcluirClick(Sender: TObject);
    procedure btnGravarClick(Sender: TObject);
    procedure btnCancelarClick(Sender: TObject);
    procedure cmbProdutosEnter(Sender: TObject);
    procedure PageControlChange(Sender: TObject);
    procedure spbRemoverItemClick(Sender: TObject);
    procedure spbAidiconarItemClick(Sender: TObject);
    procedure cmbProdutosSelect(Sender: TObject);
    procedure btnPesquisarClick(Sender: TObject);
    procedure cmbProdutoresSelect(Sender: TObject);
    procedure cmbDistribuidoresSelect(Sender: TObject);
    procedure Button1Click(Sender: TObject);
  private
    FNegociacaoController: INegociacaoController;
    FProdutoController: IProdutoController;
    FProdutorController: IProdutorController;
    FDistruibuidorController: IDistribuidorController;
    FProdutoNegociacaoItemController: IProdNegociacaoItemsController;
    FProdutorDistribuidorController: IProdutorDistribuidoresController;
    FPordutoItem: TProdutoHelper;
    FMemProdutosItem: TFDMemTable;
    procedure CarregarComboBox;
    procedure AtribuirCamposNovoRegistro;
    function RecuperarIdDistribuidorSelecionado: Integer;
    function RecuperarIdProdutordorSelecionado: Integer;
    function RecuperarIdProdutoSelecionado: Integer;
    function RecuperarPrecoVendaProdutoSelecionado: Currency;
    procedure GravarDadosGeraisItemsNegociacao;
    procedure LimparComboProdutos;
    procedure CriarMemProdutoItems;
    procedure AtualizarTotalNegociacao;
    procedure VerificarLimiteCredito;
    procedure LimiteCreditoProdutorDistribuidor;
  public
    property PordutoItem: TProdutoHelper read FPordutoItem write FPordutoItem;
    property MemProdutosItem: TFDMemTable read FMemProdutosItem write FMemProdutosItem;
  protected
    procedure Adicionar; override;
    procedure Editar; override;
    procedure Excluir; override;
    procedure Gravar; override;
    procedure Cancelar; override;
    procedure Pesquisar(ADescricao: string); override;
    procedure LimparCamps; override;
    procedure ValidarCampos; override;
    procedure PopularCampos; override;
  end;

var
  frmNegociacoesContratos: TfrmNegociacoesContratos;

implementation

{$R *.dfm}

procedure TfrmNegociacoesContratos.Adicionar;
begin
  inherited;
  LimparCamps;
  AtribuirCamposNovoRegistro;
end;

procedure TfrmNegociacoesContratos.AtribuirCamposNovoRegistro;
begin
  edtCodigo.Text := IntToStr(FNegociacaoController.BuscarUltimoCodigoNegociacao + 1);
  edtStatus.Text := TUtils.StatusNegociacao(snPendente);
  edtDataCadastro.Text := FormatDateTime('DD/MM/YYYY', Now);
end;

procedure TfrmNegociacoesContratos.btnCancelarClick(Sender: TObject);
begin
  inherited;
  Cancelar;
end;

procedure TfrmNegociacoesContratos.btnEditarClick(Sender: TObject);
begin
  PageControl.ActivePage := tbsManutencao;
  ControlarBotoes(True);
  Editar;
end;

procedure TfrmNegociacoesContratos.btnExcluirClick(Sender: TObject);
begin
  inherited;
  Excluir;
end;

procedure TfrmNegociacoesContratos.btnGravarClick(Sender: TObject);
begin
  inherited;
  Gravar;
  LimparCamps;
  LimparComboProdutos;
  ControlarBotoes(True);
  tbsConsulta.Show;
end;

procedure TfrmNegociacoesContratos.btnIncluirClick(Sender: TObject);
begin
  inherited;
  Adicionar;
end;

procedure TfrmNegociacoesContratos.btnPesquisarClick(Sender: TObject);
begin
  inherited;
  Pesquisar(edtPesquisar.Text);
  ControlarBotoes(True);
end;

procedure TfrmNegociacoesContratos.Button1Click(Sender: TObject);
var
  frmAlterarStatusContrato: TfrmAlterarStatusContrato;
begin
  frmAlterarStatusContrato := TfrmAlterarStatusContrato.Create(nil);
  try
    frmAlterarStatusContrato.ShowModal;
  finally
    frmAlterarStatusContrato.Free;
  end;
end;

procedure TfrmNegociacoesContratos.Cancelar;
begin
  LimparComboProdutos;
  LimparCamps;
  inherited;
  ControlarBotoes(True);

end;

procedure TfrmNegociacoesContratos.CarregarComboBox;
var
  mtProdutores, mtDistribuidores, mtProdutos: TFDMemTable;
begin
  inherited;

  cmbProdutores.Items.Clear;
  cmbDistribuidores.Items.Clear;

  mtProdutores := TFDMemTable.Create(nil);
  try
    mtProdutores.Data := FProdutorController.Pesquisar('');

    mtProdutores.First;
    while not mtProdutores.Eof do
    begin
      cmbProdutores.Items.AddObject(
        mtProdutores.FieldByName('nome').AsString,
        TObject(mtProdutores.FieldByName('id').AsInteger)
      );

      mtProdutores.Next;
    end;
  finally
    mtProdutores.Free;
  end;

  mtDistribuidores := TFDMemTable.Create(nil);
  try
    mtDistribuidores.Data := FDistruibuidorController.Pesquisar('');

    mtDistribuidores.First;
    while not mtDistribuidores.Eof do
    begin
      cmbDistribuidores.Items.AddObject(
        mtProdutores.FieldByName('nome').AsString,
        TObject(mtDistribuidores.FieldByName('id').AsInteger)
      );

      mtDistribuidores.Next;
    end;
  finally
    mtDistribuidores.Free;
  end;

  mtProdutos := TFDMemTable.Create(nil);
  try
    mtProdutos.Data := FProdutoController.Pesquisar('');

    { TODO :
    Nao consegui utilizar o produto controller por causa do tipo que o AddObject aceita
    entao, fiz essa gambiarra e criei esse objeto TProdutoHelper [dos inferno que não libera da memoria
    nem no destroy ou no close do form] esse fpordutoItem utilizo em outros lugares e aí
    não daria para dar free nesse arromabado.
    Com pc emprestado, fico sem tempo para ficar corrigindo bug, preciso entregar esse projeto ...
     }
    mtProdutos.First;
    while not mtProdutos.Eof do
    begin
      FPordutoItem := TProdutoHelper.Create(
        mtProdutos.FieldByName('id').AsInteger,
        mtProdutos.FieldByName('nome_produto').AsString,
        mtProdutos.FieldByName('preco_venda').AsCurrency
      );

      cmbProdutos.Items.AddObject(
        mtProdutos.FieldByName('nome_produto').AsString,
        FPordutoItem
      );

      mtProdutos.Next;
    end;
  finally
    mtProdutos.Free;
  end;
end;

procedure TfrmNegociacoesContratos.cmbDistribuidoresSelect(Sender: TObject);
begin
  inherited;
  LimiteCreditoProdutorDistribuidor;
end;

procedure TfrmNegociacoesContratos.cmbProdutoresSelect(Sender: TObject);
begin
  inherited;
  LimiteCreditoProdutorDistribuidor;
end;

procedure TfrmNegociacoesContratos.cmbProdutosEnter(Sender: TObject);
begin
  inherited;
  edtPrecoVenda.Text := '';
end;

procedure TfrmNegociacoesContratos.cmbProdutosSelect(Sender: TObject);
begin
  inherited;
    RecuperarPrecoVendaProdutoSelecionado;
end;

procedure TfrmNegociacoesContratos.CriarMemProdutoItems;
begin
  FMemProdutosItem.FieldDefs.Add('id', ftInteger);
  FMemProdutosItem.FieldDefs.Add('nome', ftString);
  FMemProdutosItem.FieldDefs.Add('preco_venda', ftCurrency);
  FMemProdutosItem.FieldDefs.Add('id_negociacao', ftInteger);
  FMemProdutosItem.CreateDataSet;

  dsItens.DataSet := FMemProdutosItem;
end;

procedure TfrmNegociacoesContratos.Editar;
begin
  inherited;
  PopularCampos;
end;

procedure TfrmNegociacoesContratos.Excluir;
begin
  inherited;
    if MessageDlg('Deseja excluir este produto?', mtConfirmation, [mbYes, mbNo], 0) = mrYes then
  begin
    FNegociacaoController.Model.Id := DBGrid.DataSource.DataSet.FieldByName('id').AsInteger;
    FNegociacaoController.Excluir;
    Pesquisar('');
  end;
end;

procedure TfrmNegociacoesContratos.FormCreate(Sender: TObject);
begin
  inherited;
  FNegociacaoController := TNegociacaoController.New;
  FProdutoController := TProdutoController.New;
  FProdutorController := TProdutorController.New;
  FDistruibuidorController := TDistribuidorController.New;
  FMemProdutosItem := TFDMemTable.Create(self);
  FProdutoNegociacaoItemController := TProdNegociacaoController.New;
  FProdutorDistribuidorController := TProdutorDistribuidoresController.New;
  CarregarComboBox;
  CriarMemProdutoItems;
end;

procedure TfrmNegociacoesContratos.Gravar;
begin
  inherited;
  ValidarCampos;
  GravarDadosGeraisItemsNegociacao;;
end;

procedure TfrmNegociacoesContratos.GravarDadosGeraisItemsNegociacao;
var
  lIdNegociacao: Integer;
begin
  { TODO :
  Ficando assim para Gravar em 2 partes..
  por enquanto eu nao sei fazer de outra forma quando faço nessa estrutura do projeto sem utilizar
  os componentes firedac visuais.
  entao, aqui depois de recuperar o id da tab negociacao, eu do um rolê no memodata
  para ir fazendo insert em cada registro na tabela produtos_negociacao_items
  com esse id da tab negociacoes }

  FNegociacaoController.Model.IdProduto := RecuperarIdProdutoSelecionado;
  FNegociacaoController.Model.IdProdutor := RecuperarIdProdutordorSelecionado;
  FNegociacaoController.Model.IdDistribuidor := RecuperarIdDistribuidorSelecionado;
  FNegociacaoController.Model.CodigoNegociacao := StrToInt(edtCodigo.Text);
  FNegociacaoController.Model.Status := edtStatus.Text;
  FNegociacaoController.Model.DataCadastro := StrToDateDef(edtDataCadastro.Text, 0);
  FNegociacaoController.Model.DataConclusao := StrToDateDef(edtdataConclusao.Text, 0);
  FNegociacaoController.Model.DataAprovacao := StrToDateDef(edtDataAprovacao.Text, 0);
  FNegociacaoController.Model.DataCancelamento := StrToDateDef(edtDataCancelamento.Text, 0);

  lIdNegociacao := FNegociacaoController.GravarRecuperarID;
  MemProdutosItem.First;
  while not MemProdutosItem.Eof do
  begin
    FProdutoNegociacaoItemController.Model.IdNegociacao := lIdNegociacao;
    FProdutoNegociacaoItemController.Model.IdProduto := FNegociacaoController.Model.IdProduto;
    FProdutoNegociacaoItemController.Gravar;

    MemProdutosItem.Next;
  end;
end;

procedure TfrmNegociacoesContratos.LimiteCreditoProdutorDistribuidor;
var
  lIdProdutor, lIdDistribuidor: Integer;
  lQry: TFDQuery;
begin
    { TODO :
    Incluir regra para somente incluir uma negociação quando
    existir uma relacao de Produtor e Distribuidores na tela de
    Produtores > Relac. Distribuidores }

   lIdProdutor := RecuperarIdProdutordorSelecionado;
   lIdDistribuidor := RecuperarIdDistribuidorSelecionado;

   if (lIdProdutor > 0) and (lIdDistribuidor > 0) then
   begin
     lQry := FProdutorDistribuidorController.PesquisarID(lIdProdutor);
     edtLimiteCredito.Text := FormatFloat('#,##0.00' ,lQry.FieldByName('limite_credito').AsCurrency);
   end;
end;

procedure TfrmNegociacoesContratos.LimparCamps;
begin
  inherited;
  edtCodigo.Text := '';
  edtStatus.Text := '';
  edtDataCadastro.Text := '';
  edtdataConclusao.Text := '';
  edtDataAprovacao.Text := '';
  edtDataCancelamento.Text := '';
  edtPrecoVenda.Text := '';
  edtPesquisar.Text := '';
  cmbProdutores.ItemIndex := -1;
  cmbDistribuidores.ItemIndex := -1;
  cmbProdutos.ItemIndex := -1;
  edtLimiteCredito.Text := '';
end;

procedure TfrmNegociacoesContratos.LimparComboProdutos;
var
  I: Integer;
begin
  for I := 0 to cmbProdutos.Items.Count -1 do
  begin
    if Assigned(cmbProdutos.Items.Objects[I]) then
      TProdutoHelper(cmbProdutos.Items.Objects[I]).Free;
  end;

end;

procedure TfrmNegociacoesContratos.PageControlChange(Sender: TObject);
begin
  LimparComboProdutos;
  inherited;

end;

procedure TfrmNegociacoesContratos.Pesquisar(ADescricao: string);
begin
  inherited;
  DBGrid.DataSource.DataSet := FNegociacaoController.Pesquisar(ADescricao);
end;

procedure TfrmNegociacoesContratos.PopularCampos;
var
  lQry: TFDQuery;
  lIdNegociacao: Integer;
begin
  inherited;
  MemProdutosItem.EmptyDataSet;

  edtCodigo.Text := DBGrid.DataSource.DataSet.FieldByName('codigo_negociacao').AsString;
  edtStatus.Text := dbGrid.DataSource.DataSet.FieldByName('status').AsString;
  edtDataCadastro.Text := dbGrid.DataSource.DataSet.FieldByName('data_cadastro').AsString;
  edtDataAprovacao.Text := DBGrid.DataSource.DataSet.FieldByName('data_aprovacao').AsString;
  edtdataConclusao.Text := DBGrid.DataSource.DataSet.FieldByName('data_conclusao').AsString;
  edtDataCancelamento.Text := DBGrid.DataSource.DataSet.FieldByName('data_cancelamento').AsString;

  cmbProdutores.ItemIndex := DBGrid.DataSource.DataSet.FieldByName('id_produtor').AsInteger;
  cmbDistribuidores.ItemIndex := DBGrid.DataSource.DataSet.FieldByName('id_distribuidor').AsInteger;

  lIdNegociacao := DBGrid.DataSource.DataSet.FieldByName('id').AsInteger;
  lQry := FNegociacaoController.PesquisarID(lIdNegociacao);
  lQry.First;
  while not lQry.Eof do
  begin
    MemProdutosItem.Append;
    MemProdutosItem.FieldByName('id').AsInteger := lQry.FieldByName('id').AsInteger;
    MemProdutosItem.FieldByName('nome').AsString := lQry.FieldByName('nome_produto').AsString;
    MemProdutosItem.FieldByName('preco_venda').AsCurrency := lQry.FieldByName('preco_venda').AsCurrency;
    MemProdutosItem.Post;

    lQry.Next;
  end;

  DBGrid.DataSource.DataSet := MemProdutosItem;

  AtualizarTotalNegociacao;
end;

function TfrmNegociacoesContratos.RecuperarIdDistribuidorSelecionado: Integer;
begin
  Result := 0;

  if cmbDistribuidores.ItemIndex >= 0 then
    Result := Integer(cmbDistribuidores.Items.Objects[cmbDistribuidores.ItemIndex]);
end;

function TfrmNegociacoesContratos.RecuperarIdProdutordorSelecionado: Integer;
begin
  Result := 0;

  if cmbProdutores.ItemIndex >= 0 then
    Result := Integer(cmbProdutores.Items.Objects[cmbProdutores.ItemIndex]);
end;

function TfrmNegociacoesContratos.RecuperarIdProdutoSelecionado: Integer;
begin
  Result := 0;

  if cmbProdutos.ItemIndex >= 0 then
    Result := TProdutoHelper(cmbProdutos.Items.Objects[cmbProdutos.ItemIndex]).Id;
end;

function TfrmNegociacoesContratos.RecuperarPrecoVendaProdutoSelecionado: Currency;
begin
  Result := 0;

  FPordutoItem := TProdutoHelper(cmbProdutos.Items.Objects[cmbProdutos.ItemIndex]);

  if Assigned(FPordutoItem) then
    edtPrecoVenda.Text := FormatFloat('#,##0.00', FPordutoItem.PrecoVenda);
end;

procedure TfrmNegociacoesContratos.spbAidiconarItemClick(Sender: TObject);
begin
  inherited;
  FPordutoItem := TProdutoHelper(cmbProdutos.Items.Objects[cmbProdutos.ItemIndex]);

  if Assigned(FPordutoItem) then
  begin
    FMemProdutosItem.Append;
    FMemProdutosItem.FieldByName('id').AsInteger := FPordutoItem.Id;

    { TODO :
      Debugando notei que o FProdutoItem.Nome vem com valor no Adicionar, mas não está atribuindo ao nome do memdata...
      permancendo vazio o nome no memdata}
    FMemProdutosItem.FieldByName('nome').AsString := FPordutoItem.NomeProduto;
    FMemProdutosItem.FieldByName('preco_venda').AsCurrency := FPordutoItem.PrecoVenda;

    if FMemProdutosItem.FindField('preco_venda') <> nil then
      TFloatField(FMemProdutosItem.FieldByName('preco_venda')).DisplayFormat := '#,##0.00';

    FMemProdutosItem.Post;

    AtualizarTotalNegociacao;
    VerificarLimiteCredito;
  end;
end;

procedure TfrmNegociacoesContratos.spbRemoverItemClick(Sender: TObject);
begin
  inherited;
  if not FMemProdutosItem.Eof then
  begin
    FMemProdutosItem.Delete;
    AtualizarTotalNegociacao;
  end;
end;

procedure TfrmNegociacoesContratos.AtualizarTotalNegociacao;
var
  lValorTotal: Currency;
  lBookMark: TBookMark;

begin
  lValorTotal := 0;
  FNegociacaoController.Model.ValorTotalNegoc := 0;

  lBookMark := dsItens.DataSet.GetBookmark;
  dsItens.DataSet.DisableControls;
  try
    dsItens.DataSet.First;
    while not dsItens.DataSet.Eof do
    begin
      lValorTotal := lValorTotal + dsItens.DataSet.FieldByName('preco_venda').AsCurrency;

      dsItens.DataSet.Next;
    end;
  finally
    if dsItens.DataSet.BookmarkValid(lBookMark) then
      dsItens.DataSet.GotoBookmark(lBookMark);

    dsItens.DataSet.FreeBookmark(lBookMark);
    dsItens.DataSet.EnableControls;
  end;

  FNegociacaoController.Model.ValorTotalNegoc := lValorTotal;
  lblTotalNegociacao.Caption := 'Valor Total da Negociação (R$): ' + FormatFloat('#,##0.00', lValorTotal);
end;

procedure TfrmNegociacoesContratos.ValidarCampos;
begin
  inherited;
  if cmbProdutores.ItemIndex = -1 then
  begin
    cmbProdutores.SetFocus;
    raise Exception.Create('É preciso selecionar um Produtor.');
  end;

  if cmbDistribuidores.ItemIndex = -1 then
  begin
    cmbProdutores.SetFocus;
    raise Exception.Create('É preciso selecionar um Distribuidor.');
  end;

end;

procedure TfrmNegociacoesContratos.VerificarLimiteCredito;
var
  lQry: TFDQuery;
  lSomaPrecoVenda: Currency;
  lIdProdutor: Integer;
begin
  lSomaPrecoVenda := 0;
  lIdProdutor := RecuperarIdProdutordorSelecionado;

  lQry := FProdutorDistribuidorController.PesquisarID(lIdProdutor);

  dbGridItens.DataSource.DataSet.First;
  while not dbGridItens.DataSource.DataSet.Eof do
  begin
    lSomaPrecoVenda := lSomaPrecoVenda + dbGridItens.DataSource.DataSet.FieldByName('preco_venda').AsCurrency;

    dbGridItens.DataSource.DataSet.Next;
  end;

  if lSomaPrecoVenda > lQry.FieldByName('limite_credito').AsCurrency then
  begin
    MessageDlg('A somatória dos items execedeu os R$ '+ edtLimiteCredito.Text +' do Limite de Crédito com o Distribuidor.', mtWarning, [mbOk], 0);
    lblTotalNegociacao.Font.Color := clRed;
  end
  else
    lblTotalNegociacao.Font.Color := clBlack;

end;

{ TProdutoHelper }

constructor TProdutoHelper.Create(Aid: Integer; ANomeProduto: string; APrecoVenda: Currency);
begin
  Id := AId;
  ANomeProduto := ANomeProduto;
  PrecoVenda := APrecoVenda;
end;

end.
