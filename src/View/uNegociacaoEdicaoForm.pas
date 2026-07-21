unit uNegociacaoEdicaoForm;

interface

uses
  Winapi.Windows, Winapi.Messages, System.SysUtils, System.Variants, System.Classes,
  System.Generics.Collections,
  Vcl.Graphics, Vcl.Controls, Vcl.Forms, Vcl.Dialogs, Vcl.ExtCtrls, Vcl.StdCtrls,
  Vcl.ComCtrls,
  uNegociacao, uNegociacaoItem, uNegociacaoService,
  uProdutor, uDistribuidor, uProduto,
  uProdutorRepository, uDistribuidorRepository, uProdutoRepository;

type
  TfrmNegociacaoEdicao = class(TForm)
    pnlDados: TPanel;
    lblProdutor: TLabel;
    cbProdutor: TComboBox;
    lblDistribuidor: TLabel;
    cbDistribuidor: TComboBox;
    lblValorTotal: TLabel;
    edtValorTotal: TEdit;
    lblStatus: TLabel;
    edtStatus: TEdit;
    pnlItens: TPanel;
    lblItens: TLabel;
    pnlAddItem: TPanel;
    lblProduto: TLabel;
    cbProduto: TComboBox;
    lblQuantidade: TLabel;
    edtQuantidade: TEdit;
    lblPrecoUnitario: TLabel;
    edtPrecoUnitario: TEdit;
    btnAdicionarItem: TButton;
    btnRemoverItem: TButton;
    lvItens: TListView;
    pnlBotoes: TPanel;
    btnGravar: TButton;
    btnCancelar: TButton;
    procedure FormCreate(Sender: TObject);
    procedure FormDestroy(Sender: TObject);
    procedure FormShow(Sender: TObject);
    procedure btnGravarClick(Sender: TObject);
    procedure btnCancelarClick(Sender: TObject);
    procedure btnAdicionarItemClick(Sender: TObject);
    procedure btnRemoverItemClick(Sender: TObject);
    procedure cbProdutoChange(Sender: TObject);
    procedure edtPrecoUnitarioChange(Sender: TObject);
  private
    FService: TNegociacaoService;
    FProdutorRepository: IProdutorRepository;
    FDistribuidorRepository: IDistribuidorRepository;
    FProdutoRepository: IProdutoRepository;
    FNroNegociacao: Integer;
    FFormatandoPrecoUnitario: Boolean;
    FItensAtuais: TObjectList<TNegociacaoItem>;
    FProdutosCache: TObjectList<TProduto>;
    procedure CarregarCombos;
    procedure CarregarLvItens;
    function IndexOfComboPorValor(ACombo: TComboBox; AValor: Integer): Integer;
    function ValorSelecionadoNoCombo(ACombo: TComboBox): Integer;
  public
    procedure Carregar(ANroNegociacao: Integer);
  end;

var
  frmNegociacaoEdicao: TfrmNegociacaoEdicao;

implementation

{$R *.dfm}

uses
  uConexao, uNegociacaoRepository, uLimiteCreditoRepository, uNegociacaoExceptions,
  uValidadores, uStatusNegociacao;

procedure TfrmNegociacaoEdicao.FormCreate(Sender: TObject);
begin
  FService := TNegociacaoService.Create(
    TNegociacaoRepositoryFireDAC.Create(Conexao),
    TLimiteCreditoRepositoryFireDAC.Create(Conexao));
  FProdutorRepository := TProdutorRepositoryFireDAC.Create(Conexao);
  FDistribuidorRepository := TDistribuidorRepositoryFireDAC.Create(Conexao);
  FProdutoRepository := TProdutoRepositoryFireDAC.Create(Conexao);
  FItensAtuais := TObjectList<TNegociacaoItem>.Create(True);
  FProdutosCache := TObjectList<TProduto>.Create(True);
  CarregarCombos;
end;

procedure TfrmNegociacaoEdicao.FormDestroy(Sender: TObject);
begin
  FItensAtuais.Free;
  FProdutosCache.Free;
  FService.Free;
end;

procedure TfrmNegociacaoEdicao.FormShow(Sender: TObject);
begin
  cbProdutor.SetFocus;
end;

procedure TfrmNegociacaoEdicao.CarregarCombos;
var
  LProdutores: TObjectList<TProdutor>;
  LDistribuidores: TObjectList<TDistribuidor>;
  LProdutos: TObjectList<TProduto>;
  LProdutorItem: TProdutor;
  LDistribuidorItem: TDistribuidor;
  LProdutoItem: TProduto;
begin
  cbProdutor.Items.Clear;
  LProdutores := FProdutorRepository.Listar;
  try
    for LProdutorItem in LProdutores do
      cbProdutor.Items.AddObject(LProdutorItem.Nome, TObject(LProdutorItem.CodProdutor));
  finally
    LProdutores.Free;
  end;

  cbDistribuidor.Items.Clear;
  LDistribuidores := FDistribuidorRepository.Listar;
  try
    for LDistribuidorItem in LDistribuidores do
      cbDistribuidor.Items.AddObject(LDistribuidorItem.Nome, TObject(LDistribuidorItem.CodDistribuidor));
  finally
    LDistribuidores.Free;
  end;

  cbProduto.Items.Clear;
  FProdutosCache.Clear;
  LProdutos := FProdutoRepository.Listar;
  LProdutos.OwnsObjects := False;
  try
    for LProdutoItem in LProdutos do
    begin
      FProdutosCache.Add(LProdutoItem);
      cbProduto.Items.AddObject(LProdutoItem.Nome, LProdutoItem);
    end;
  finally
    LProdutos.Free;
  end;
end;

function TfrmNegociacaoEdicao.IndexOfComboPorValor(ACombo: TComboBox; AValor: Integer): Integer;
var
  I: Integer;
begin
  Result := -1;
  for I := 0 to ACombo.Items.Count - 1 do
    if Integer(ACombo.Items.Objects[I]) = AValor then
      Exit(I);
end;

function TfrmNegociacaoEdicao.ValorSelecionadoNoCombo(ACombo: TComboBox): Integer;
begin
  if ACombo.ItemIndex < 0 then
    Result := 0
  else
    Result := Integer(ACombo.Items.Objects[ACombo.ItemIndex]);
end;

procedure TfrmNegociacaoEdicao.CarregarLvItens;
var
  LItem: TNegociacaoItem;
  LListItem: TListItem;
  LTotalGeral: Currency;
begin
  lvItens.Items.BeginUpdate;
  try
    lvItens.Items.Clear;
    LTotalGeral := 0;
    for LItem in FItensAtuais do
    begin
      LListItem := lvItens.Items.Add;
      LListItem.Caption := LItem.NomeProduto;
      LListItem.SubItems.Add(FormatFloat('0.###', LItem.Quantidade));
      LListItem.SubItems.Add(FormatFloat('R$ #,##0.00', LItem.PrecoUnitario));
      LListItem.SubItems.Add(FormatFloat('R$ #,##0.00', LItem.ValorTotalItem));
      LListItem.Data := LItem;
      LTotalGeral := LTotalGeral + LItem.ValorTotalItem;
    end;
  finally
    lvItens.Items.EndUpdate;
  end;
  edtValorTotal.Text := FormatFloat('R$ #,##0.00', LTotalGeral);
end;

procedure TfrmNegociacaoEdicao.Carregar(ANroNegociacao: Integer);
var
  LNegociacao: TNegociacao;
  LItem: TNegociacaoItem;
begin
  FNroNegociacao := ANroNegociacao;
  cbProdutor.ItemIndex := -1;
  cbDistribuidor.ItemIndex := -1;
  cbProduto.ItemIndex := -1;
  edtQuantidade.Text := '';
  edtPrecoUnitario.Text := '';
  FItensAtuais.Clear;

  if FNroNegociacao = 0 then
  begin
    Caption := 'Nova Negociação';
    edtStatus.Text := StatusNegociacaoToDescricao(snPendente);
  end
  else
  begin
    Caption := 'Editar Negociação';
    LNegociacao := FService.BuscarPorNumero(FNroNegociacao);
    if LNegociacao = nil then
    begin
      MessageDlg(Format('Negociação %d não encontrada.', [FNroNegociacao]), mtWarning, [mbOK], 0);
      Exit;
    end;

    try
      cbProdutor.ItemIndex := IndexOfComboPorValor(cbProdutor, LNegociacao.CodProdutor);
      cbDistribuidor.ItemIndex := IndexOfComboPorValor(cbDistribuidor, LNegociacao.CodDistribuidor);
      edtStatus.Text := StatusNegociacaoToDescricao(LNegociacao.Status);

      LNegociacao.Itens.OwnsObjects := False;
      for LItem in LNegociacao.Itens do
        FItensAtuais.Add(LItem);
    finally
      LNegociacao.Free;
    end;
  end;

  CarregarLvItens;
end;

procedure TfrmNegociacaoEdicao.cbProdutoChange(Sender: TObject);
var
  LProduto: TProduto;
begin
  if cbProduto.ItemIndex < 0 then
    Exit;
  LProduto := TProduto(cbProduto.Items.Objects[cbProduto.ItemIndex]);
  edtPrecoUnitario.Text := FormatarMoeda(LProduto.PrecoVenda);
end;

procedure TfrmNegociacaoEdicao.edtPrecoUnitarioChange(Sender: TObject);
var
  LTextoFormatado: string;
  LPosicaoCursor: Integer;
begin
  if FFormatandoPrecoUnitario then
    Exit;

  FFormatandoPrecoUnitario := True;
  try
    LPosicaoCursor := edtPrecoUnitario.SelStart;
    LTextoFormatado := MascararMoeda(edtPrecoUnitario.Text);
    if LTextoFormatado <> edtPrecoUnitario.Text then
    begin
      Inc(LPosicaoCursor, Length(LTextoFormatado) - Length(edtPrecoUnitario.Text));
      edtPrecoUnitario.Text := LTextoFormatado;
      if LPosicaoCursor < 0 then
        LPosicaoCursor := 0
      else if LPosicaoCursor > Length(edtPrecoUnitario.Text) then
        LPosicaoCursor := Length(edtPrecoUnitario.Text);
      edtPrecoUnitario.SelStart := LPosicaoCursor;
    end;
  finally
    FFormatandoPrecoUnitario := False;
  end;
end;

procedure TfrmNegociacaoEdicao.btnAdicionarItemClick(Sender: TObject);
var
  LProduto: TProduto;
  LQuantidade: Double;
  LItem: TNegociacaoItem;
begin
  if cbProduto.ItemIndex < 0 then
  begin
    MessageDlg('Selecione um produto.', mtWarning, [mbOK], 0);
    Exit;
  end;

  if not TryStrToFloat(edtQuantidade.Text, LQuantidade) or (LQuantidade <= 0) then
  begin
    MessageDlg('Informe uma quantidade válida (maior que zero).', mtWarning, [mbOK], 0);
    Exit;
  end;

  if Trim(edtPrecoUnitario.Text) = '' then
  begin
    MessageDlg('Informe um preço unitário válido.', mtWarning, [mbOK], 0);
    Exit;
  end;

  LProduto := TProduto(cbProduto.Items.Objects[cbProduto.ItemIndex]);

  LItem := TNegociacaoItem.Create;
  LItem.CodProduto := LProduto.CodProduto;
  LItem.NomeProduto := LProduto.Nome;
  LItem.Quantidade := LQuantidade;
  LItem.PrecoUnitario := ValorMascaradoParaCurrency(edtPrecoUnitario.Text);
  FItensAtuais.Add(LItem);

  CarregarLvItens;
  cbProduto.ItemIndex := -1;
  edtQuantidade.Text := '';
  edtPrecoUnitario.Text := '';
end;

procedure TfrmNegociacaoEdicao.btnRemoverItemClick(Sender: TObject);
var
  LItem: TNegociacaoItem;
begin
  if lvItens.Selected = nil then
  begin
    MessageDlg('Selecione um item na lista.', mtInformation, [mbOK], 0);
    Exit;
  end;

  LItem := TNegociacaoItem(lvItens.Selected.Data);
  FItensAtuais.Remove(LItem);
  CarregarLvItens;
end;

procedure TfrmNegociacaoEdicao.btnGravarClick(Sender: TObject);
var
  LNegociacao: TNegociacao;
  LItemAtual: TNegociacaoItem;
begin
  if ValorSelecionadoNoCombo(cbProdutor) = 0 then
  begin
    MessageDlg('Selecione o produtor.', mtWarning, [mbOK], 0);
    Exit;
  end;
  if ValorSelecionadoNoCombo(cbDistribuidor) = 0 then
  begin
    MessageDlg('Selecione o distribuidor.', mtWarning, [mbOK], 0);
    Exit;
  end;
  if FItensAtuais.Count = 0 then
  begin
    MessageDlg('Adicione ao menos um item à negociação.', mtWarning, [mbOK], 0);
    Exit;
  end;

  LNegociacao := TNegociacao.Create;
  try
    LNegociacao.NroNegociacao := FNroNegociacao;
    LNegociacao.CodProdutor := ValorSelecionadoNoCombo(cbProdutor);
    LNegociacao.CodDistribuidor := ValorSelecionadoNoCombo(cbDistribuidor);
    for LItemAtual in FItensAtuais do
      LNegociacao.Itens.Add(LItemAtual);
    LNegociacao.Itens.OwnsObjects := False;

    try
      FService.Salvar(LNegociacao);
      ModalResult := mrOk;
    except
      on E: ENegocioException do
        MessageDlg(E.Message, mtWarning, [mbOK], 0);
    end;
  finally
    LNegociacao.Free;
  end;
end;

procedure TfrmNegociacaoEdicao.btnCancelarClick(Sender: TObject);
begin
  ModalResult := mrCancel;
end;

end.
