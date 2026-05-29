unit frm.EditorDistribuidor;

{ Editor de distribuidor: nome e CNPJ }

interface

uses
  Winapi.Windows,
  System.SysUtils,
  System.Classes,
  System.UITypes,
  Vcl.Controls,
  Vcl.Forms,
  Vcl.Dialogs,
  Vcl.Graphics,
  Vcl.StdCtrls,
  Vcl.Mask,
  Vcl.ExtCtrls,
  Model.Distribuidor,
  Repository.Interfaces,
  Service.Distribuidor,
  CompositionRoot;

type
  // Formulario modal para cadastro/edicao de distribuidor
  TfrmEditorDistribuidor = class(TForm)
    pnlTopo: TPanel;
    lblTitulo: TLabel;
    pnlCentro: TPanel;
    lblNome: TLabel;
    edtNome: TEdit;
    lblCnpj: TLabel;
    edtCnpj: TMaskEdit;
    pnlBotoes: TPanel;
    btnSalvar: TButton;
    btnCancelar: TButton;
    procedure FormCreate(Sender: TObject);
    procedure FormDestroy(Sender: TObject);
    procedure btnSalvarClick(Sender: TObject);
    procedure btnCancelarClick(Sender: TObject);
    procedure FormKeyDown(Sender: TObject; var Key: Word; Shift: TShiftState);
    procedure edtNomeKeyPress(Sender: TObject; var Key: Char);
    procedure edtCnpjKeyPress(Sender: TObject; var Key: Char);
  private
    FServico: IServicoDistribuidor;
    FDistribuidor: TDistribuidor;
    FModoEdicao: Boolean;
    procedure LimparForm;
    function ValidarCampos: Boolean;
    procedure MarcarCampoInvalido(const AEdit: TWinControl);
  public
    constructor Create(AOwner: TComponent); reintroduce; overload;
    // Cria o editor com servico injetado (para testes)
    constructor Create(AOwner: TComponent; AServico: IServicoDistribuidor); reintroduce; overload;
    // Exibe o modal. AIdentificador=0 cria novo, >0 edita existente.
    function Executar(const AIdentificador: Integer = 0): Boolean;
  end;

implementation

{$R *.dfm}

uses
  uValidacao,
  System.Generics.Collections;

{ TfrmEditorDistribuidor }

constructor TfrmEditorDistribuidor.Create(AOwner: TComponent);
begin
  inherited Create(AOwner);
end;

constructor TfrmEditorDistribuidor.Create(AOwner: TComponent; AServico: IServicoDistribuidor);
begin
  FServico := AServico;
  inherited Create(AOwner);
end;

function TfrmEditorDistribuidor.Executar(const AIdentificador: Integer): Boolean;
begin
  FModoEdicao := AIdentificador > 0;

  if FModoEdicao then
  begin
    FDistribuidor := FServico.BuscarPorId(AIdentificador);
    if not Assigned(FDistribuidor) then
    begin
      ShowMessage('Distribuidor nao encontrado: ' + AIdentificador.ToString);
      Result := False;
      Exit;
    end;

    edtNome.Text := FDistribuidor.Nome;
    if (Pos('.', FDistribuidor.Cnpj) = 0) and (Pos('/', FDistribuidor.Cnpj) = 0) then
    begin
      ShowMessage('Este registro esta no formato antigo. Informe o CNPJ novamente.');
      edtCnpj.Text := '';
    end
    else
      edtCnpj.Text := FDistribuidor.Cnpj;
    lblTitulo.Caption := 'Editar Distribuidor';
  end
  else
  begin
    LimparForm;
    lblTitulo.Caption := 'Novo Distribuidor';
  end;

  Result := ShowModal = mrOk;
end;

procedure TfrmEditorDistribuidor.FormCreate(Sender: TObject);
begin
  if not Assigned(FServico) then
    FServico := TCompositionRoot.ObterServicoDistribuidor;
  FDistribuidor := nil;
  edtNome.OnKeyPress := edtNomeKeyPress;
  edtCnpj.EditMask := '00.000.000/0000-00;1;_';
  edtCnpj.OnKeyPress := edtCnpjKeyPress;
end;

procedure TfrmEditorDistribuidor.FormDestroy(Sender: TObject);
begin
  FreeAndNil(FDistribuidor);
end;

procedure TfrmEditorDistribuidor.LimparForm;
begin
  FreeAndNil(FDistribuidor);
  FDistribuidor := TDistribuidor.Create;

  edtNome.Clear;
  edtCnpj.Clear;
end;

function TfrmEditorDistribuidor.ValidarCampos: Boolean;
begin
  Result := False;

  if Trim(edtNome.Text) = '' then
  begin
    ShowMessage('Informe o nome do distribuidor.');
    MarcarCampoInvalido(edtNome);
    Exit;
  end;

  if not TValidacao.ValidarCpfCnpj(Trim(edtCnpj.Text)) then
  begin
    ShowMessage('Informe um CNPJ valido (##.###.###/####-##).');
    MarcarCampoInvalido(edtCnpj);
    Exit;
  end;

  edtNome.Color := clWindow;
  edtCnpj.Color := clWindow;
  Result := True;
end;

procedure TfrmEditorDistribuidor.MarcarCampoInvalido(const AEdit: TWinControl);
begin
  TValidacao.MarcarCampoInvalido(AEdit);
end;

procedure TfrmEditorDistribuidor.edtNomeKeyPress(Sender: TObject; var Key: Char);
begin
  TValidacao.FiltrarTeclaNome(Key);
end;

procedure TfrmEditorDistribuidor.edtCnpjKeyPress(Sender: TObject; var Key: Char);
begin
  TValidacao.FiltrarTeclaNumerico(Key);
end;

procedure TfrmEditorDistribuidor.FormKeyDown(Sender: TObject; var Key: Word; Shift: TShiftState);
begin
  if (Key = VK_ESCAPE) then
    btnCancelarClick(Self)
  else if (Shift = [ssCtrl]) and (Key = Ord('S')) then
    btnSalvarClick(Self);
end;

procedure TfrmEditorDistribuidor.btnSalvarClick(Sender: TObject);
begin
  if not ValidarCampos then Exit;

  FDistribuidor.Nome := Trim(edtNome.Text);
  FDistribuidor.Cnpj := Trim(edtCnpj.Text);

  try
    FServico.Salvar(FDistribuidor);
    ModalResult := mrOk;
  except
    on E: Exception do
      ShowMessage('Erro ao salvar: ' + E.Message);
  end;
end;

procedure TfrmEditorDistribuidor.btnCancelarClick(Sender: TObject);
begin
  ModalResult := mrCancel;
end;

end.
