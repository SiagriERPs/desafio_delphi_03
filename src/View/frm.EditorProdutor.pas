unit frm.EditorProdutor;

{ Editor de produtor: dados cadastrais + limites de credito por distribuidor }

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
  Vcl.Mask,
  Model.Produtor,
  Model.Distribuidor,
  Repository.Interfaces,
  Service.Produtor,
  CompositionRoot;

type
  // Formulario modal para cadastro/edicao de produtor com abas (dados + limites)
  TfrmEditorProdutor = class(TForm)
    pnlTopo: TPanel;
    lblTitulo: TLabel;
    pnlCentro: TPanel;
    pgcProdutor: TPageControl;
    tabDados: TTabSheet;
    lblNome: TLabel;
    edtNome: TEdit;
    lblCpfCnpj: TLabel;
    edtCpfCnpj: TMaskEdit;
    tabLimites: TTabSheet;
    lblListaLimite: TLabel;
    grdLimite: TStringGrid;
    pnlBotoesLimite: TPanel;
    lblDistribuidor: TLabel;
    cbxDistribuidor: TComboBox;
    lblLimiteValor: TLabel;
    edtLimite: TEdit;
    btnAdicionarLimite: TButton;
    btnRemoverLimite: TButton;
    pnlBotoes: TPanel;
    btnSalvar: TButton;
    btnCancelar: TButton;
    procedure FormCreate(Sender: TObject);
    procedure FormDestroy(Sender: TObject);
    procedure btnSalvarClick(Sender: TObject);
    procedure btnCancelarClick(Sender: TObject);
    procedure btnAdicionarLimiteClick(Sender: TObject);
    procedure btnRemoverLimiteClick(Sender: TObject);
    procedure FormKeyDown(Sender: TObject; var Key: Word; Shift: TShiftState);
    procedure edtCpfCnpjChange(Sender: TObject);
    procedure edtNomeKeyPress(Sender: TObject; var Key: Char);
    procedure edtLimiteKeyPress(Sender: TObject; var Key: Char);
    procedure edtLimiteExit(Sender: TObject);
  private
    FServicoProdutor:         IServicoProdutor;
    FRepositorioDistribuidor: IRepositorioDistribuidor;
    FProdutor:                TProdutor;
    FModoEdicao:              Boolean;
    FAtualizandoCpfCnpj:      Boolean;
    procedure CarregarDistribuidores;
    procedure CarregarLimites;
    procedure LimparForm;
    function ValidarCampos: Boolean;
    procedure MarcarCampoInvalido(const AEdit: TWinControl);
  public
    constructor Create(AOwner: TComponent); reintroduce; overload;
    // Cria o editor com servico e repositorio injetados (para testes)
    constructor Create(AOwner: TComponent;
      AServicoProdutor: IServicoProdutor;
      ARepositorioDistribuidor: IRepositorioDistribuidor); reintroduce; overload;
    // Exibe o modal. AIdentificador=0 cria novo, >0 edita existente.
    function Executar(const AIdentificador: Integer = 0): Boolean;
  end;

implementation

{$R *.dfm}

uses
  uValidacao,
  System.Generics.Collections;

{ TfrmEditorProdutor }

constructor TfrmEditorProdutor.Create(AOwner: TComponent);
begin
  inherited Create(AOwner);
end;

constructor TfrmEditorProdutor.Create(AOwner: TComponent;
  AServicoProdutor: IServicoProdutor;
  ARepositorioDistribuidor: IRepositorioDistribuidor);
begin
  FServicoProdutor := AServicoProdutor;
  FRepositorioDistribuidor := ARepositorioDistribuidor;
  inherited Create(AOwner);
end;

function TfrmEditorProdutor.Executar(const AIdentificador: Integer): Boolean;
begin
  FModoEdicao := AIdentificador > 0;

  if FModoEdicao then
  begin
    FProdutor := FServicoProdutor.BuscarPorId(AIdentificador);
    if not Assigned(FProdutor) then
    begin
      ShowMessage('Produtor nao encontrado.');
      Exit(False);
    end;
    edtNome.Text    := FProdutor.Nome;
    edtCpfCnpj.Text := FProdutor.CpfCnpj;
    CarregarLimites;
    lblTitulo.Caption := 'Editar Produtor';
  end
  else
  begin
    LimparForm;
    lblTitulo.Caption := 'Novo Produtor';
  end;

  Result := ShowModal = mrOk;
end;

procedure TfrmEditorProdutor.FormCreate(Sender: TObject);
begin
  if not Assigned(FServicoProdutor) then
    FServicoProdutor := TCompositionRoot.ObterServicoProdutor;
  if not Assigned(FRepositorioDistribuidor) then
    FRepositorioDistribuidor := TCompositionRoot.ObterRepositorioDistribuidor;
  FProdutor                := nil;

  grdLimite.Cells[0, 0] := 'ID';
  grdLimite.Cells[1, 0] := 'Distribuidor';
  grdLimite.Cells[2, 0] := 'Limite (R$)';

  edtNome.OnKeyPress := edtNomeKeyPress;
  edtLimite.OnKeyPress := edtLimiteKeyPress;
  edtLimite.OnExit := edtLimiteExit;
  CarregarDistribuidores;
end;

procedure TfrmEditorProdutor.FormDestroy(Sender: TObject);
begin
  FreeAndNil(FProdutor);
end;

procedure TfrmEditorProdutor.CarregarDistribuidores;
begin
  var LLista := FRepositorioDistribuidor.BuscarTodos;
  try
    cbxDistribuidor.Clear;
    for var LDist in LLista do
      cbxDistribuidor.Items.AddObject(LDist.Nome, TObject(LDist.Identificador));
  finally
    LLista.Free;
  end;
end;

procedure TfrmEditorProdutor.CarregarLimites;
begin
  if not Assigned(FProdutor) then Exit;

  grdLimite.RowCount := FProdutor.Limites.Count + 1;
  if FProdutor.Limites.Count = 0 then
  begin
    grdLimite.RowCount := 2;
    grdLimite.Cells[0, 1] := '';
    grdLimite.Cells[1, 1] := '';
    grdLimite.Cells[2, 1] := '';
    Exit;
  end;

  for var I := 0 to FProdutor.Limites.Count - 1 do
  begin
    grdLimite.Cells[0, I + 1] := FProdutor.Limites[I].Identificador.ToString;
    grdLimite.Cells[1, I + 1] := FProdutor.Limites[I].NomeDistribuidor;
    grdLimite.Cells[2, I + 1] := FormatCurr('R$ #,##0.00', FProdutor.Limites[I].Limite);
  end;
end;

procedure TfrmEditorProdutor.LimparForm;
begin
  FreeAndNil(FProdutor);
  FProdutor := TProdutor.Create;
  edtNome.Clear;
  edtCpfCnpj.Clear;
  grdLimite.RowCount := 2;
  grdLimite.Cells[0, 1] := '';
  grdLimite.Cells[1, 1] := '';
  grdLimite.Cells[2, 1] := '';
  pgcProdutor.ActivePage := tabDados;
end;

function TfrmEditorProdutor.ValidarCampos: Boolean;
begin
  Result := False;

  if Trim(edtNome.Text) = '' then
  begin
    ShowMessage('Informe o nome do produtor.');
    MarcarCampoInvalido(edtNome);
    Exit;
  end;

  if not TValidacao.ValidarCpfCnpj(Trim(edtCpfCnpj.Text)) then
  begin
    ShowMessage('Informe um CPF ou CNPJ valido (###.###.###-## ou ##.###.###/####-##).');
    MarcarCampoInvalido(edtCpfCnpj);
    Exit;
  end;

  edtNome.Color := clWindow;
  edtCpfCnpj.Color := clWindow;
  Result := True;
end;

procedure TfrmEditorProdutor.MarcarCampoInvalido(const AEdit: TWinControl);
begin
  TValidacao.MarcarCampoInvalido(AEdit);
end;

procedure TfrmEditorProdutor.edtCpfCnpjChange(Sender: TObject);
var
  LDigits: string;
  C: Char;
  LNewMask: string;
begin
  if FAtualizandoCpfCnpj then Exit;
  FAtualizandoCpfCnpj := True;
  try
    LDigits := '';
    for C in edtCpfCnpj.Text do
      if CharInSet(C, ['0'..'9']) then
        LDigits := LDigits + C;

    if Length(LDigits) <= 11 then
      LNewMask := '000.000.000-00;1;_'
    else
      LNewMask := '00.000.000/0000-00;1;_';

    if edtCpfCnpj.EditMask <> LNewMask then
    begin
      edtCpfCnpj.EditMask := LNewMask;
      edtCpfCnpj.Text := LDigits;
    end;
  finally
    FAtualizandoCpfCnpj := False;
  end;
end;

procedure TfrmEditorProdutor.edtNomeKeyPress(Sender: TObject; var Key: Char);
begin
  TValidacao.FiltrarTeclaNome(Key);
end;

procedure TfrmEditorProdutor.edtLimiteKeyPress(Sender: TObject; var Key: Char);
begin
  TValidacao.FiltrarTeclaNumerico(Key);
end;

procedure TfrmEditorProdutor.edtLimiteExit(Sender: TObject);
var
  LValor: Currency;
begin
  LValor := TValidacao.ParseCurrencyBR(edtLimite.Text);
  if LValor > 0 then
    edtLimite.Text := FormatCurr('R$ #,##0.00', LValor);
end;

procedure TfrmEditorProdutor.FormKeyDown(Sender: TObject; var Key: Word; Shift: TShiftState);
begin
  if (Key = VK_ESCAPE) then
    btnCancelarClick(Self)
  else if (Shift = [ssCtrl]) and (Key = Ord('S')) then
    btnSalvarClick(Self);
end;

procedure TfrmEditorProdutor.btnSalvarClick(Sender: TObject);
begin
  if not ValidarCampos then Exit;

  if not Assigned(FProdutor) then
    FProdutor := TProdutor.Create;

  FProdutor.Nome    := Trim(edtNome.Text);
  FProdutor.CpfCnpj := Trim(edtCpfCnpj.Text);

  try
    FServicoProdutor.Salvar(FProdutor);
    ModalResult := mrOk;
  except
    on E: Exception do
      ShowMessage('Erro ao salvar: ' + E.Message);
  end;
end;

procedure TfrmEditorProdutor.btnCancelarClick(Sender: TObject);
begin
  ModalResult := mrCancel;
end;

procedure TfrmEditorProdutor.btnAdicionarLimiteClick(Sender: TObject);
begin
  if not Assigned(FProdutor) or (FProdutor.Identificador = 0) then
  begin
    ShowMessage('Salve o produtor antes de adicionar limites de credito.');
    Exit;
  end;

  if cbxDistribuidor.ItemIndex < 0 then
  begin
    ShowMessage('Selecione um distribuidor.');
    Exit;
  end;

  var LValor := TValidacao.ParseCurrencyBR(edtLimite.Text);
  if LValor <= 0 then
  begin
    ShowMessage('Informe um valor de limite valido.');
    edtLimite.SetFocus;
    Exit;
  end;

  var LCodigoDistribuidor := Integer(cbxDistribuidor.Items.Objects[cbxDistribuidor.ItemIndex]);

  var LLimite := TLimiteCredito.Create;
  LLimite.CodigoDistribuidor := LCodigoDistribuidor;
  LLimite.Limite             := LValor;

  var LId := FProdutor.Identificador;
  try
    FServicoProdutor.SalvarLimiteCredito(FProdutor, LLimite);
    FreeAndNil(FProdutor);
    FProdutor := FServicoProdutor.BuscarPorId(LId);
    CarregarLimites;
    edtLimite.Clear;
  except
    on E: Exception do
      ShowMessage('Erro ao salvar limite: ' + E.Message);
  end;
  LLimite.Free;
end;

procedure TfrmEditorProdutor.btnRemoverLimiteClick(Sender: TObject);
begin
  var LRow := grdLimite.Row;
  if (LRow > 0) and (grdLimite.Cells[0, LRow] <> '') then
  begin
    var LId := StrToIntDef(grdLimite.Cells[0, LRow], 0);
    if (LId > 0) and
      (MessageDlg('Confirma a remocao deste limite de credito?',
       mtConfirmation, [mbYes, mbNo], 0) = mrYes) then
    begin
      var LIdProdutor := FProdutor.Identificador;
      try
        FServicoProdutor.ExcluirLimiteCredito(LId);
        FreeAndNil(FProdutor);
        FProdutor := FServicoProdutor.BuscarPorId(LIdProdutor);
        CarregarLimites;
      except
        on E: Exception do
          ShowMessage('Erro ao remover: ' + E.Message);
      end;
    end;
  end
  else
    ShowMessage('Selecione um limite para remover.');
end;

end.
