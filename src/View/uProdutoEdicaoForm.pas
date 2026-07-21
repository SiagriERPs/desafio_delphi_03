unit uProdutoEdicaoForm;

interface

uses
  Winapi.Windows, Winapi.Messages, System.SysUtils, System.Variants, System.Classes,
  Vcl.Graphics, Vcl.Controls, Vcl.Forms, Vcl.Dialogs, Vcl.ExtCtrls, Vcl.StdCtrls,
  uProduto, uProdutoService;

type
  TfrmProdutoEdicao = class(TForm)
    lblNome: TLabel;
    edtNome: TEdit;
    lblPrecoVenda: TLabel;
    edtPrecoVenda: TEdit;
    pnlBotoes: TPanel;
    btnGravar: TButton;
    btnCancelar: TButton;
    procedure FormCreate(Sender: TObject);
    procedure FormDestroy(Sender: TObject);
    procedure FormShow(Sender: TObject);
    procedure btnGravarClick(Sender: TObject);
    procedure btnCancelarClick(Sender: TObject);
    procedure edtPrecoVendaChange(Sender: TObject);
  private
    FService: TProdutoService;
    FCodProduto: Integer;
    FFormatandoPrecoVenda: Boolean;
  public
    procedure Carregar(ACodProduto: Integer);
  end;

var
  frmProdutoEdicao: TfrmProdutoEdicao;

implementation

{$R *.dfm}

uses
  uConexao, uProdutoRepository, uNegociacaoExceptions, uValidadores;

procedure TfrmProdutoEdicao.FormCreate(Sender: TObject);
begin
  FService := TProdutoService.Create(TProdutoRepositoryFireDAC.Create(Conexao));
end;

procedure TfrmProdutoEdicao.FormDestroy(Sender: TObject);
begin
  FService.Free;
end;

procedure TfrmProdutoEdicao.Carregar(ACodProduto: Integer);
var
  LProduto: TProduto;
begin
  FCodProduto := ACodProduto;
  edtNome.Text := '';
  edtPrecoVenda.Text := '';

  if FCodProduto = 0 then
    Caption := 'Novo Produto'
  else
  begin
    Caption := 'Editar Produto';
    LProduto := FService.BuscarPorCodigo(FCodProduto);
    try
      if LProduto <> nil then
      begin
        edtNome.Text := LProduto.Nome;
        edtPrecoVenda.Text := FormatarMoeda(LProduto.PrecoVenda);
      end;
    finally
      LProduto.Free;
    end;
  end;
end;

procedure TfrmProdutoEdicao.FormShow(Sender: TObject);
begin
  edtNome.SetFocus;
end;

procedure TfrmProdutoEdicao.edtPrecoVendaChange(Sender: TObject);
var
  LTextoFormatado: string;
  LPosicaoCursor: Integer;
begin
  if FFormatandoPrecoVenda then
    Exit;

  FFormatandoPrecoVenda := True;
  try
    LPosicaoCursor := edtPrecoVenda.SelStart;
    LTextoFormatado := MascararMoeda(edtPrecoVenda.Text);
    if LTextoFormatado <> edtPrecoVenda.Text then
    begin
      Inc(LPosicaoCursor, Length(LTextoFormatado) - Length(edtPrecoVenda.Text));
      edtPrecoVenda.Text := LTextoFormatado;
      if LPosicaoCursor < 0 then
        LPosicaoCursor := 0
      else if LPosicaoCursor > Length(edtPrecoVenda.Text) then
        LPosicaoCursor := Length(edtPrecoVenda.Text);
      edtPrecoVenda.SelStart := LPosicaoCursor;
    end;
  finally
    FFormatandoPrecoVenda := False;
  end;
end;

procedure TfrmProdutoEdicao.btnGravarClick(Sender: TObject);
var
  LProduto: TProduto;
begin
  if Trim(edtPrecoVenda.Text) = '' then
  begin
    MessageDlg('Informe um preço de venda válido.', mtWarning, [mbOK], 0);
    Exit;
  end;

  LProduto := TProduto.Create;
  try
    LProduto.CodProduto := FCodProduto;
    LProduto.Nome := Trim(edtNome.Text);
    LProduto.PrecoVenda := ValorMascaradoParaCurrency(edtPrecoVenda.Text);
    try
      FService.Salvar(LProduto);
      ModalResult := mrOk;
    except
      on E: ENegocioException do
        MessageDlg(E.Message, mtWarning, [mbOK], 0);
    end;
  finally
    LProduto.Free;
  end;
end;

procedure TfrmProdutoEdicao.btnCancelarClick(Sender: TObject);
begin
  ModalResult := mrCancel;
end;

end.
