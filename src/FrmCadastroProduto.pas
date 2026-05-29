unit FrmCadastroProduto;

interface

uses
  Winapi.Windows, Winapi.Messages,
  System.SysUtils, System.Variants, System.Classes,
  Vcl.Graphics, Vcl.Controls, Vcl.Forms, Vcl.Dialogs,
  Vcl.StdCtrls, Vcl.Grids, Vcl.ExtCtrls;

type
  TFrmCadastroProduto = class(TForm)
    pnlTop: TPanel;
    lblTitulo: TLabel;
    pnlDados: TPanel;
    lblCodigo: TLabel;
    edtCodigo: TEdit;
    lblNome: TLabel;
    edtNome: TEdit;
    lblPrecoVenda: TLabel;
    edtPrecoVenda: TEdit;
    grdProdutos: TStringGrid;
    pnlBotoes: TPanel;
    btnNovo: TButton;
    btnSalvar: TButton;
    btnExcluir: TButton;
    btnFechar: TButton;
    procedure FormCreate(Sender: TObject);
    procedure FormDestroy(Sender: TObject);
    procedure FormShow(Sender: TObject);
    procedure btnNovoClick(Sender: TObject);
    procedure btnSalvarClick(Sender: TObject);
    procedure btnExcluirClick(Sender: TObject);
    procedure btnFecharClick(Sender: TObject);
    procedure grdProdutosClick(Sender: TObject);
  public
    class procedure Abrir(AOwner: TComponent);
  private
    procedure LimparCampos;
    procedure CarregarGrid;
    function TextoParaMoeda(const ATexto: string; out AValor: Currency): Boolean;
  end;

implementation

{$R *.dfm}

uses
  Conexao,
  FireDAC.Comp.Client,
  FireDAC.Stan.Async,
  FireDAC.DApt;

{ TFrmCadastroProduto }

procedure TFrmCadastroProduto.FormCreate(Sender: TObject);
begin
  grdProdutos.Cells[0, 0] := 'C'#243'digo';
  grdProdutos.Cells[1, 0] := 'Nome';
  grdProdutos.Cells[2, 0] := 'Pre'#231'o de Venda';

  grdProdutos.ColWidths[0] := 80;
  grdProdutos.ColWidths[1] := 280;
  grdProdutos.ColWidths[2] := 160;

  LimparCampos;
end;

procedure TFrmCadastroProduto.FormDestroy(Sender: TObject);
begin
  { nada a liberar }
end;

function TFrmCadastroProduto.TextoParaMoeda(const ATexto: string;
  out AValor: Currency): Boolean;
var
  LTexto: string;
  LDouble: Double;
begin
  LTexto := StringReplace(ATexto, '.', '', [rfReplaceAll]);
  LTexto := StringReplace(LTexto, ',', FormatSettings.DecimalSeparator, [rfReplaceAll]);
  Result := TryStrToFloat(LTexto, LDouble);
  if Result then
    AValor := LDouble;
end;

procedure TFrmCadastroProduto.LimparCampos;
begin
  edtCodigo.Text     := '';
  edtNome.Text       := '';
  edtPrecoVenda.Text := '0,00';
  if Visible then
    edtNome.SetFocus;
end;

procedure TFrmCadastroProduto.FormShow(Sender: TObject);
begin
  CarregarGrid;
  edtNome.SetFocus;
end;

procedure TFrmCadastroProduto.CarregarGrid;
var
  LQry: TFDQuery;
  LRow: Integer;
begin
  grdProdutos.RowCount     := 2;
  grdProdutos.Cells[0, 1] := '';
  grdProdutos.Cells[1, 1] := '';
  grdProdutos.Cells[2, 1] := '';

  if not TConexao.Conectado then
    Exit;

  LQry := TFDQuery.Create(nil);
  try
    LQry.Connection := TConexao.Instancia;
    LQry.SQL.Text   := 'SELECT ID, NOME, PRECO_VENDA FROM PRODUTO ORDER BY NOME';
    LQry.Open;

    grdProdutos.RowCount := LQry.RecordCount + 1;
    if grdProdutos.RowCount < 2 then
      grdProdutos.RowCount := 2;

    LRow := 1;
    while not LQry.Eof do
    begin
      grdProdutos.Cells[0, LRow] := LQry.FieldByName('ID').AsString;
      grdProdutos.Cells[1, LRow] := LQry.FieldByName('NOME').AsString;
      grdProdutos.Cells[2, LRow] := FormatFloat('#,##0.00',
                                      LQry.FieldByName('PRECO_VENDA').AsCurrency);
      Inc(LRow);
      LQry.Next;
    end;
  finally
    LQry.Free;
  end;
end;

procedure TFrmCadastroProduto.btnNovoClick(Sender: TObject);
begin
  LimparCampos;
end;

procedure TFrmCadastroProduto.btnSalvarClick(Sender: TObject);
var
  LQry: TFDQuery;
  LId: Integer;
  LPreco: Currency;
begin
  if Trim(edtNome.Text) = '' then
  begin
    ShowMessage('Informe o nome do produto.');
    edtNome.SetFocus;
    Exit;
  end;

  if not TextoParaMoeda(edtPrecoVenda.Text, LPreco) then
  begin
    ShowMessage('Pre'#231'o de venda inv'#225'lido.');
    edtPrecoVenda.SetFocus;
    Exit;
  end;

  if not TConexao.Conectado then
  begin
    ShowMessage('Sem conex'#227'o com o banco de dados.');
    Exit;
  end;

  LQry := TFDQuery.Create(nil);
  try
    LQry.Connection := TConexao.Instancia;
    LId := StrToIntDef(edtCodigo.Text, 0);

    if LId > 0 then
    begin
      { Edi'#231#227'o }
      LQry.SQL.Text :=
        'UPDATE PRODUTO SET NOME = :NOME, PRECO_VENDA = :PRECO WHERE ID = :ID';
      LQry.ParamByName('NOME').AsString    := Trim(edtNome.Text);
      LQry.ParamByName('PRECO').AsCurrency := LPreco;
      LQry.ParamByName('ID').AsInteger     := LId;
      LQry.ExecSQL;
    end
    else
    begin
      { Inser'#231#227'o ? trigger GEN_PRODUTO atribui o ID }
      LQry.SQL.Text :=
        'INSERT INTO PRODUTO (NOME, PRECO_VENDA) VALUES (:NOME, :PRECO)';
      LQry.ParamByName('NOME').AsString    := Trim(edtNome.Text);
      LQry.ParamByName('PRECO').AsCurrency := LPreco;
      LQry.ExecSQL;
    end;

    CarregarGrid;
    LimparCampos;
  finally
    LQry.Free;
  end;
end;

procedure TFrmCadastroProduto.btnExcluirClick(Sender: TObject);
var
  LQry: TFDQuery;
  LId: Integer;
begin
  LId := StrToIntDef(edtCodigo.Text, 0);
  if LId <= 0 then
  begin
    ShowMessage('Selecione um produto na lista para excluir.');
    Exit;
  end;

  if not TConexao.Conectado then
  begin
    ShowMessage('Sem conex'#227'o com o banco de dados.');
    Exit;
  end;

  if MessageDlg('Confirmar exclus'#227'o do produto?',
    mtConfirmation, [mbYes, mbNo], 0) = mrYes then
  begin
    LQry := TFDQuery.Create(nil);
    try
      LQry.Connection := TConexao.Instancia;
      LQry.SQL.Text   := 'DELETE FROM PRODUTO WHERE ID = :ID';
      LQry.ParamByName('ID').AsInteger := LId;
      LQry.ExecSQL;
    finally
      LQry.Free;
    end;
    CarregarGrid;
    LimparCampos;
  end;
end;

procedure TFrmCadastroProduto.btnFecharClick(Sender: TObject);
begin
  Close;
end;

class procedure TFrmCadastroProduto.Abrir(AOwner: TComponent);
var
  LFrm: TFrmCadastroProduto;
begin
  LFrm := TFrmCadastroProduto.Create(AOwner);
  try
    LFrm.ShowModal;
  finally
    LFrm.Free;
  end;
end;

procedure TFrmCadastroProduto.grdProdutosClick(Sender: TObject);
var
  LLinha: Integer;
begin
  LLinha := grdProdutos.Row;
  if LLinha < 1 then
    Exit;

  if grdProdutos.Cells[0, LLinha] = '' then
    Exit;

  edtCodigo.Text     := grdProdutos.Cells[0, LLinha];
  edtNome.Text       := grdProdutos.Cells[1, LLinha];
  edtPrecoVenda.Text := grdProdutos.Cells[2, LLinha];
end;

end.
