unit uProdutoForm;

interface

uses
  Winapi.Windows, Winapi.Messages, System.SysUtils, System.Variants, System.Classes,
  System.Generics.Collections, Vcl.Graphics, Vcl.Controls, Vcl.Forms, Vcl.Dialogs,
  Vcl.ExtCtrls, Vcl.StdCtrls, Vcl.ComCtrls, uProduto, uProdutoService;

type
  TfrmProduto = class(TForm)
    pnlBotoes: TPanel;
    btnNovo: TButton;
    btnEditar: TButton;
    btnExcluir: TButton;
    pnlFiltro: TPanel;
    lblFiltro: TLabel;
    edtFiltro: TEdit;
    btnFiltrar: TButton;
    btnLimparFiltro: TButton;
    lvProdutos: TListView;
    procedure FormCreate(Sender: TObject);
    procedure FormDestroy(Sender: TObject);
    procedure btnNovoClick(Sender: TObject);
    procedure btnEditarClick(Sender: TObject);
    procedure btnExcluirClick(Sender: TObject);
    procedure btnFiltrarClick(Sender: TObject);
    procedure btnLimparFiltroClick(Sender: TObject);
    procedure edtFiltroKeyPress(Sender: TObject; var Key: Char);
    procedure lvProdutosChange(Sender: TObject; Item: TListItem; Change: TItemChange);
  private
    FService: TProdutoService;
    FCodSelecionado: Integer;
    procedure CarregarLista;
    procedure AbrirEdicao(ACodProduto: Integer);
  public
  end;

var
  frmProduto: TfrmProduto;

implementation

{$R *.dfm}

uses
  uConexao, uProdutoRepository, uProdutoEdicaoForm;

procedure TfrmProduto.FormCreate(Sender: TObject);
begin
  FService := TProdutoService.Create(TProdutoRepositoryFireDAC.Create(Conexao));
  FCodSelecionado := 0;
  CarregarLista;
end;

procedure TfrmProduto.FormDestroy(Sender: TObject);
begin
  FService.Free;
end;

procedure TfrmProduto.CarregarLista;
var
  LLista: TObjectList<TProduto>;
  LProduto: TProduto;
  LItem: TListItem;
begin
  lvProdutos.Items.BeginUpdate;
  try
    lvProdutos.Items.Clear;
    LLista := FService.Listar(edtFiltro.Text);
    try
      for LProduto in LLista do
      begin
        LItem := lvProdutos.Items.Add;
        LItem.Caption := IntToStr(LProduto.CodProduto);
        LItem.SubItems.Add(LProduto.Nome);
        LItem.SubItems.Add(FormatFloat('R$ #,##0.00', LProduto.PrecoVenda));
      end;
    finally
      LLista.Free;
    end;
  finally
    lvProdutos.Items.EndUpdate;
  end;

  FCodSelecionado := 0;
  btnEditar.Enabled := False;
  btnExcluir.Enabled := False;
end;

procedure TfrmProduto.AbrirEdicao(ACodProduto: Integer);
var
  LForm: TfrmProdutoEdicao;
begin
  LForm := TfrmProdutoEdicao.Create(Application);
  try
    LForm.Carregar(ACodProduto);
    if LForm.ShowModal = mrOk then
      CarregarLista;
  finally
    LForm.Free;
  end;
end;

procedure TfrmProduto.btnNovoClick(Sender: TObject);
begin
  AbrirEdicao(0);
end;

procedure TfrmProduto.btnEditarClick(Sender: TObject);
begin
  if FCodSelecionado = 0 then
  begin
    MessageDlg('Selecione um produto na lista.', mtInformation, [mbOK], 0);
    Exit;
  end;
  AbrirEdicao(FCodSelecionado);
end;

procedure TfrmProduto.btnExcluirClick(Sender: TObject);
begin
  if FCodSelecionado = 0 then
  begin
    MessageDlg('Selecione um produto na lista.', mtInformation, [mbOK], 0);
    Exit;
  end;

  if MessageDlg('Deseja realmente excluir este produto?', mtConfirmation, [mbYes, mbNo], 0) = mrYes then
  begin
    try
      FService.Excluir(FCodSelecionado);
      CarregarLista;
    except
      on E: Exception do
        MessageDlg('Não foi possível excluir: ' + E.Message, mtError, [mbOK], 0);
    end;
  end;
end;

procedure TfrmProduto.btnFiltrarClick(Sender: TObject);
begin
  CarregarLista;
end;

procedure TfrmProduto.btnLimparFiltroClick(Sender: TObject);
begin
  edtFiltro.Text := '';
  CarregarLista;
end;

procedure TfrmProduto.edtFiltroKeyPress(Sender: TObject; var Key: Char);
begin
  if Key = #13 then
  begin
    Key := #0;
    btnFiltrarClick(Sender);
  end;
end;

procedure TfrmProduto.lvProdutosChange(Sender: TObject; Item: TListItem; Change: TItemChange);
begin
  if lvProdutos.Selected <> nil then
    FCodSelecionado := StrToInt(lvProdutos.Selected.Caption)
  else
    FCodSelecionado := 0;

  btnEditar.Enabled := FCodSelecionado <> 0;
  btnExcluir.Enabled := FCodSelecionado <> 0;
end;

end.
