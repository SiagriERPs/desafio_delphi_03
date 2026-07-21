unit uProdutorForm;

interface

uses
  Winapi.Windows, Winapi.Messages, System.SysUtils, System.Variants, System.Classes,
  System.Generics.Collections, Vcl.Graphics, Vcl.Controls, Vcl.Forms, Vcl.Dialogs,
  Vcl.ExtCtrls, Vcl.StdCtrls, Vcl.ComCtrls, uProdutor, uProdutorService;

type
  TfrmProdutor = class(TForm)
    pnlBotoes: TPanel;
    btnNovo: TButton;
    btnEditar: TButton;
    btnExcluir: TButton;
    pnlFiltro: TPanel;
    lblFiltro: TLabel;
    edtFiltro: TEdit;
    btnFiltrar: TButton;
    btnLimparFiltro: TButton;
    lvProdutores: TListView;
    procedure FormCreate(Sender: TObject);
    procedure FormDestroy(Sender: TObject);
    procedure btnNovoClick(Sender: TObject);
    procedure btnEditarClick(Sender: TObject);
    procedure btnExcluirClick(Sender: TObject);
    procedure btnFiltrarClick(Sender: TObject);
    procedure btnLimparFiltroClick(Sender: TObject);
    procedure edtFiltroKeyPress(Sender: TObject; var Key: Char);
    procedure lvProdutoresChange(Sender: TObject; Item: TListItem; Change: TItemChange);
  private
    FService: TProdutorService;
    FCodSelecionado: Integer;
    procedure CarregarLista;
    procedure AbrirEdicao(ACodProdutor: Integer);
  public
  end;

var
  frmProdutor: TfrmProdutor;

implementation

{$R *.dfm}

uses
  uConexao, uProdutorRepository, uLimiteCreditoRepository, uProdutorEdicaoForm,
  uValidadores;

procedure TfrmProdutor.FormCreate(Sender: TObject);
begin
  FService := TProdutorService.Create(TProdutorRepositoryFireDAC.Create(Conexao), TLimiteCreditoRepositoryFireDAC.Create(Conexao));
  FCodSelecionado := 0;
  CarregarLista;
end;

procedure TfrmProdutor.FormDestroy(Sender: TObject);
begin
  FService.Free;
end;

procedure TfrmProdutor.CarregarLista;
var
  LLista: TObjectList<TProdutor>;
  LProdutor: TProdutor;
  LItem: TListItem;
begin
  lvProdutores.Items.BeginUpdate;
  try
    lvProdutores.Items.Clear;
    LLista := FService.Listar(edtFiltro.Text);
    try
      for LProdutor in LLista do
      begin
        LItem := lvProdutores.Items.Add;
        LItem.Caption := IntToStr(LProdutor.CodProdutor);
        LItem.SubItems.Add(LProdutor.Nome);
        LItem.SubItems.Add(MascararCpfCnpjDinamico(LProdutor.CpfCnpj));
        LItem.SubItems.Add(DateTimeToStr(LProdutor.DataCadastro));
      end;
    finally
      LLista.Free;
    end;
  finally
    lvProdutores.Items.EndUpdate;
  end;

  FCodSelecionado := 0;
  btnEditar.Enabled := False;
  btnExcluir.Enabled := False;
end;

procedure TfrmProdutor.AbrirEdicao(ACodProdutor: Integer);
var
  LForm: TfrmProdutorEdicao;
begin
  LForm := TfrmProdutorEdicao.Create(Application);
  try
    LForm.Carregar(ACodProdutor);
    if LForm.ShowModal = mrOk then
      CarregarLista;
  finally
    LForm.Free;
  end;
end;

procedure TfrmProdutor.btnNovoClick(Sender: TObject);
begin
  AbrirEdicao(0);
end;

procedure TfrmProdutor.btnEditarClick(Sender: TObject);
begin
  if FCodSelecionado = 0 then
  begin
    MessageDlg('Selecione um produtor na lista.', mtInformation, [mbOK], 0);
    Exit;
  end;
  AbrirEdicao(FCodSelecionado);
end;

procedure TfrmProdutor.btnExcluirClick(Sender: TObject);
begin
  if FCodSelecionado = 0 then
  begin
    MessageDlg('Selecione um produtor na lista.', mtInformation, [mbOK], 0);
    Exit;
  end;

  if MessageDlg('Deseja realmente excluir este produtor?', mtConfirmation, [mbYes, mbNo], 0) = mrYes then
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

procedure TfrmProdutor.btnFiltrarClick(Sender: TObject);
begin
  CarregarLista;
end;

procedure TfrmProdutor.btnLimparFiltroClick(Sender: TObject);
begin
  edtFiltro.Text := '';
  CarregarLista;
end;

procedure TfrmProdutor.edtFiltroKeyPress(Sender: TObject; var Key: Char);
begin
  if Key = #13 then
  begin
    Key := #0;
    btnFiltrarClick(Sender);
  end;
end;

procedure TfrmProdutor.lvProdutoresChange(Sender: TObject; Item: TListItem; Change: TItemChange);
begin
  if lvProdutores.Selected <> nil then
    FCodSelecionado := StrToInt(lvProdutores.Selected.Caption)
  else
    FCodSelecionado := 0;

  btnEditar.Enabled := FCodSelecionado <> 0;
  btnExcluir.Enabled := FCodSelecionado <> 0;
end;

end.
