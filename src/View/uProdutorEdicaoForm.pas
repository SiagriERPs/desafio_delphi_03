unit uProdutorEdicaoForm;

interface

uses
  Winapi.Windows, Winapi.Messages, System.SysUtils, System.Variants, System.Classes,
  System.Generics.Collections, Vcl.Graphics, Vcl.Controls, Vcl.Forms, Vcl.Dialogs,
  Vcl.ExtCtrls, Vcl.StdCtrls, Vcl.ComCtrls, uProdutor, uLimiteCredito, uProdutorService,
  uDistribuidor, uDistribuidorRepository;

type
  TfrmProdutorEdicao = class(TForm)
    pnlDados: TPanel;
    lblNome: TLabel;
    edtNome: TEdit;
    lblCpfCnpj: TLabel;
    edtCpfCnpj: TEdit;
    pnlLimites: TPanel;
    lblLimites: TLabel;
    pnlAddLimite: TPanel;
    lblDistribuidor: TLabel;
    cbDistribuidor: TComboBox;
    lblValorLimite: TLabel;
    edtValorLimite: TEdit;
    btnAdicionarLimite: TButton;
    btnRemoverLimite: TButton;
    lvLimites: TListView;
    pnlBotoes: TPanel;
    btnGravar: TButton;
    btnCancelar: TButton;
    procedure FormCreate(Sender: TObject);
    procedure FormDestroy(Sender: TObject);
    procedure FormShow(Sender: TObject);
    procedure btnGravarClick(Sender: TObject);
    procedure btnCancelarClick(Sender: TObject);
    procedure btnAdicionarLimiteClick(Sender: TObject);
    procedure btnRemoverLimiteClick(Sender: TObject);
    procedure edtCpfCnpjChange(Sender: TObject);
    procedure edtValorLimiteChange(Sender: TObject);
  private
    FService: TProdutorService;
    FDistribuidorRepository: IDistribuidorRepository;
    FCodProdutor: Integer;
    FFormatandoCpfCnpj: Boolean;
    FFormatandoValorLimite: Boolean;
    FLimitesAtuais: TObjectList<TLimiteCredito>;
    procedure CarregarComboDistribuidores;
    procedure CarregarLvLimites;
  public
    procedure Carregar(ACodProdutor: Integer);
  end;

var
  frmProdutorEdicao: TfrmProdutorEdicao;

implementation

{$R *.dfm}

uses
  uConexao, uProdutorRepository, uLimiteCreditoRepository, uNegociacaoExceptions,
  uValidadores;

procedure TfrmProdutorEdicao.FormCreate(Sender: TObject);
begin
  FService := TProdutorService.Create(TProdutorRepositoryFireDAC.Create(Conexao),
                                      TLimiteCreditoRepositoryFireDAC.Create(Conexao));
  FDistribuidorRepository := TDistribuidorRepositoryFireDAC.Create(Conexao);
  FLimitesAtuais := TObjectList<TLimiteCredito>.Create(True);
  CarregarComboDistribuidores;
end;

procedure TfrmProdutorEdicao.FormDestroy(Sender: TObject);
begin
  FLimitesAtuais.Free;
  FService.Free;
end;

procedure TfrmProdutorEdicao.CarregarComboDistribuidores;
var
  LLista: TObjectList<TDistribuidor>;
  LDistribuidor: TDistribuidor;
begin
  cbDistribuidor.Items.Clear;
  LLista := FDistribuidorRepository.Listar;
  try
    for LDistribuidor in LLista do
      cbDistribuidor.Items.AddObject(LDistribuidor.Nome, TObject(LDistribuidor.CodDistribuidor));
  finally
    LLista.Free;
  end;
end;

procedure TfrmProdutorEdicao.CarregarLvLimites;
var
  LLimite: TLimiteCredito;
  LItem: TListItem;
begin
  lvLimites.Items.BeginUpdate;
  try
    lvLimites.Items.Clear;
    for LLimite in FLimitesAtuais do
    begin
      LItem := lvLimites.Items.Add;
      LItem.Caption := LLimite.NomeDistribuidor;
      LItem.SubItems.Add(FormatFloat('R$ #,##0.00', LLimite.ValorLimite));
      LItem.Data := Pointer(LLimite.CodDistribuidor);
    end;
  finally
    lvLimites.Items.EndUpdate;
  end;
end;

procedure TfrmProdutorEdicao.Carregar(ACodProdutor: Integer);
var
  LProdutor: TProdutor;
  LLimitesCarregados: TObjectList<TLimiteCredito>;
  LLimite: TLimiteCredito;
begin
  FCodProdutor := ACodProdutor;
  edtNome.Text := '';
  edtCpfCnpj.Text := '';
  FLimitesAtuais.Clear;

  if FCodProdutor = 0 then
    Caption := 'Novo Produtor'
  else
  begin
    Caption := 'Editar Produtor';
    LProdutor := FService.BuscarPorCodigo(FCodProdutor);
    try
      if LProdutor <> nil then
      begin
        edtNome.Text := LProdutor.Nome;
        edtCpfCnpj.Text := LProdutor.CpfCnpj;
      end;
    finally
      LProdutor.Free;
    end;

    LLimitesCarregados := FService.ListarLimites(FCodProdutor);
    LLimitesCarregados.OwnsObjects := False;
    try
      for LLimite in LLimitesCarregados do
        FLimitesAtuais.Add(LLimite);
    finally
      LLimitesCarregados.Free;
    end;
  end;

  CarregarLvLimites;
end;

procedure TfrmProdutorEdicao.FormShow(Sender: TObject);
begin
  edtNome.SetFocus;
end;

procedure TfrmProdutorEdicao.edtCpfCnpjChange(Sender: TObject);
var
  LTextoFormatado: string;
  LPosicaoCursor: Integer;
begin
  if FFormatandoCpfCnpj then
    Exit;

  FFormatandoCpfCnpj := True;
  try
    LPosicaoCursor := edtCpfCnpj.SelStart;
    LTextoFormatado := MascararCpfCnpjDinamico(edtCpfCnpj.Text);
    if LTextoFormatado <> edtCpfCnpj.Text then
    begin
      Inc(LPosicaoCursor, Length(LTextoFormatado) - Length(edtCpfCnpj.Text));
      edtCpfCnpj.Text := LTextoFormatado;
      if LPosicaoCursor < 0 then
        LPosicaoCursor := 0
      else if LPosicaoCursor > Length(edtCpfCnpj.Text) then
        LPosicaoCursor := Length(edtCpfCnpj.Text);
      edtCpfCnpj.SelStart := LPosicaoCursor;
    end;
  finally
    FFormatandoCpfCnpj := False;
  end;
end;

procedure TfrmProdutorEdicao.edtValorLimiteChange(Sender: TObject);
var
  LTextoFormatado: string;
  LPosicaoCursor: Integer;
begin
  if FFormatandoValorLimite then
    Exit;

  FFormatandoValorLimite := True;
  try
    LPosicaoCursor := edtValorLimite.SelStart;
    LTextoFormatado := MascararMoeda(edtValorLimite.Text);
    if LTextoFormatado <> edtValorLimite.Text then
    begin
      Inc(LPosicaoCursor, Length(LTextoFormatado) - Length(edtValorLimite.Text));
      edtValorLimite.Text := LTextoFormatado;
      if LPosicaoCursor < 0 then
        LPosicaoCursor := 0
      else if LPosicaoCursor > Length(edtValorLimite.Text) then
        LPosicaoCursor := Length(edtValorLimite.Text);
      edtValorLimite.SelStart := LPosicaoCursor;
    end;
  finally
    FFormatandoValorLimite := False;
  end;
end;

procedure TfrmProdutorEdicao.btnAdicionarLimiteClick(Sender: TObject);
var
  LCodDistribuidor: Integer;
  LValorLimite: Currency;
  LLimite: TLimiteCredito;
  LExistente: TLimiteCredito;
begin
  if cbDistribuidor.ItemIndex < 0 then
  begin
    MessageDlg('Selecione um distribuidor.', mtWarning, [mbOK], 0);
    Exit;
  end;

  if Trim(edtValorLimite.Text) = '' then
  begin
    MessageDlg('Informe um valor de limite válido.', mtWarning, [mbOK], 0);
    Exit;
  end;

  LValorLimite := ValorMascaradoParaCurrency(edtValorLimite.Text);

  LCodDistribuidor := Integer(cbDistribuidor.Items.Objects[cbDistribuidor.ItemIndex]);

  LExistente := nil;
  for LLimite in FLimitesAtuais do
    if LLimite.CodDistribuidor = LCodDistribuidor then
    begin
      LExistente := LLimite;
      Break;
    end;

  if LExistente <> nil then
    LExistente.ValorLimite := LValorLimite
  else
  begin
    LLimite := TLimiteCredito.Create;
    LLimite.CodDistribuidor := LCodDistribuidor;
    LLimite.NomeDistribuidor := cbDistribuidor.Items[cbDistribuidor.ItemIndex];
    LLimite.ValorLimite := LValorLimite;
    FLimitesAtuais.Add(LLimite);
  end;

  CarregarLvLimites;
  edtValorLimite.Text := '';
end;

procedure TfrmProdutorEdicao.btnRemoverLimiteClick(Sender: TObject);
var
  LCodDistribuidor: Integer;
  I: Integer;
begin
  if lvLimites.Selected = nil then
  begin
    MessageDlg('Selecione um limite na lista.', mtInformation, [mbOK], 0);
    Exit;
  end;

  LCodDistribuidor := Integer(lvLimites.Selected.Data);
  for I := 0 to FLimitesAtuais.Count - 1 do
    if FLimitesAtuais[I].CodDistribuidor = LCodDistribuidor then
    begin
      FLimitesAtuais.Delete(I);
      Break;
    end;

  CarregarLvLimites;
end;

procedure TfrmProdutorEdicao.btnGravarClick(Sender: TObject);
var
  LProdutor: TProdutor;
begin
  LProdutor := TProdutor.Create;
  try
    LProdutor.CodProdutor := FCodProdutor;
    LProdutor.Nome := Trim(edtNome.Text);
    LProdutor.CpfCnpj := edtCpfCnpj.Text;
    try
      FService.Salvar(LProdutor, FLimitesAtuais);
      ModalResult := mrOk;
    except
      on E: ENegocioException do
        MessageDlg(E.Message, mtWarning, [mbOK], 0);
    end;
  finally
    LProdutor.Free;
  end;
end;

procedure TfrmProdutorEdicao.btnCancelarClick(Sender: TObject);
begin
  ModalResult := mrCancel;
end;

end.
