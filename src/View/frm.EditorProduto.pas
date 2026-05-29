unit frm.EditorProduto;

{ Editor de produto: nome e preco de venda }

interface

uses
  Winapi.Windows,
  System.SysUtils,
  System.Classes,
  System.UITypes,
  Vcl.Controls,
  Vcl.Forms,
  Vcl.Dialogs,
  Vcl.StdCtrls,
  Vcl.ExtCtrls,
  Vcl.Graphics,
  Model.Produto,
  Repository.Interfaces,
  CompositionRoot;

type
  // Formulario modal para cadastro/edicao de produto
  TfrmEditorProduto = class(TForm)
    pnlTopo: TPanel;
    lblTitulo: TLabel;
    pnlCentro: TPanel;
    lblNome: TLabel;
    edtNome: TEdit;
    lblPreco: TLabel;
    edtPreco: TEdit;
    pnlBotoes: TPanel;
    btnSalvar: TButton;
    btnCancelar: TButton;
    procedure FormCreate(Sender: TObject);
    procedure FormDestroy(Sender: TObject);
    procedure btnSalvarClick(Sender: TObject);
    procedure btnCancelarClick(Sender: TObject);
    procedure FormKeyDown(Sender: TObject; var Key: Word; Shift: TShiftState);
    procedure edtNomeKeyPress(Sender: TObject; var Key: Char);
    procedure edtPrecoKeyPress(Sender: TObject; var Key: Char);
    procedure edtPrecoExit(Sender: TObject);
  private
    FRepositorio: IRepositorioProduto;
    FProduto: TProduto;
    FModoEdicao: Boolean;
    procedure LimparForm;
    function ValidarCampos: Boolean;
    procedure MarcarCampoInvalido(const AEdit: TEdit);
  public
    constructor Create(AOwner: TComponent); reintroduce; overload;
    constructor Create(AOwner: TComponent; ARepositorio: IRepositorioProduto); reintroduce; overload;
    function Executar(const AIdentificador: Integer = 0): Boolean;
  end;

implementation

{$R *.dfm}

uses
  uValidacao,
  System.Generics.Collections;

function ParseCurrencyLocal(const AText: string): Currency;
begin
  Result := TValidacao.ParseCurrencyBR(AText);
end;

{ TfrmEditorProduto }

constructor TfrmEditorProduto.Create(AOwner: TComponent);
begin
  inherited Create(AOwner);
end;

constructor TfrmEditorProduto.Create(AOwner: TComponent; ARepositorio: IRepositorioProduto);
begin
  FRepositorio := ARepositorio;
  inherited Create(AOwner);
end;

function TfrmEditorProduto.Executar(const AIdentificador: Integer): Boolean;
begin
  FModoEdicao := AIdentificador > 0;

  if FModoEdicao then
  begin
    FreeAndNil(FProduto);
    FProduto := FRepositorio.BuscarPorId(AIdentificador);

    if not Assigned(FProduto) then
    begin
      ShowMessage('Produto nao encontrado: ' + AIdentificador.ToString);
      Result := False;
      Exit;
    end;

    edtNome.Text  := FProduto.Nome;
    edtPreco.Text := FormatCurr('R$ #,##0.00', FProduto.PrecoVenda);
    lblTitulo.Caption := 'Editar Produto';
  end
  else
  begin
    LimparForm;
    lblTitulo.Caption := 'Novo Produto';
  end;

  Result := ShowModal = mrOk;
end;

procedure TfrmEditorProduto.FormCreate(Sender: TObject);
begin
  if not Assigned(FRepositorio) then
    FRepositorio := TCompositionRoot.ObterRepositorioProduto;
  FProduto := nil;
  edtNome.OnKeyPress := edtNomeKeyPress;
  edtPreco.OnKeyPress := edtPrecoKeyPress;
  edtPreco.OnExit := edtPrecoExit;
end;

procedure TfrmEditorProduto.FormDestroy(Sender: TObject);
begin
  FreeAndNil(FProduto);
end;

procedure TfrmEditorProduto.LimparForm;
begin
  FreeAndNil(FProduto);
  FProduto := TProduto.Create;

  edtNome.Clear;
  edtPreco.Clear;
end;

function TfrmEditorProduto.ValidarCampos: Boolean;
begin
  Result := False;

  if Trim(edtNome.Text) = '' then
  begin
    ShowMessage('Informe o nome do produto.');
    MarcarCampoInvalido(edtNome);
    Exit;
  end;

  if ParseCurrencyLocal(edtPreco.Text) <= 0 then
  begin
    ShowMessage('Informe um preco de venda valido.');
    MarcarCampoInvalido(edtPreco);
    Exit;
  end;

  edtNome.Color := clWindow;
  edtPreco.Color := clWindow;
  Result := True;
end;

procedure TfrmEditorProduto.MarcarCampoInvalido(const AEdit: TEdit);
begin
  TValidacao.MarcarCampoInvalido(AEdit);
end;

procedure TfrmEditorProduto.edtNomeKeyPress(Sender: TObject; var Key: Char);
begin
  TValidacao.FiltrarTeclaNome(Key);
end;

procedure TfrmEditorProduto.edtPrecoKeyPress(Sender: TObject; var Key: Char);
begin
  TValidacao.FiltrarTeclaNumerico(Key);
end;

procedure TfrmEditorProduto.edtPrecoExit(Sender: TObject);
var
  LValor: Currency;
begin
  LValor := ParseCurrencyLocal(edtPreco.Text);
  if LValor > 0 then
    edtPreco.Text := FormatCurr('R$ #,##0.00', LValor);
end;

procedure TfrmEditorProduto.FormKeyDown(Sender: TObject; var Key: Word; Shift: TShiftState);
begin
  if (Key = VK_ESCAPE) then
    btnCancelarClick(Self)
  else if (Shift = [ssCtrl]) and (Key = Ord('S')) then
    btnSalvarClick(Self);
end;

procedure TfrmEditorProduto.btnSalvarClick(Sender: TObject);
begin
  if not ValidarCampos then Exit;

  FProduto.Nome       := Trim(edtNome.Text);
  FProduto.PrecoVenda := ParseCurrencyLocal(edtPreco.Text);

  try
    FRepositorio.Salvar(FProduto);
    ModalResult := mrOk;
  except
    on E: Exception do
      ShowMessage('Erro ao salvar: ' + E.Message);
  end;
end;

procedure TfrmEditorProduto.btnCancelarClick(Sender: TObject);
begin
  ModalResult := mrCancel;
end;

end.
