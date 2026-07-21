unit uDistribuidorForm;

interface

uses
  Winapi.Windows, Winapi.Messages, System.SysUtils, System.Variants, System.Classes,
  System.Generics.Collections, Vcl.Graphics, Vcl.Controls, Vcl.Forms, Vcl.Dialogs,
  Vcl.ExtCtrls, Vcl.StdCtrls, Vcl.ComCtrls, uDistribuidor, uDistribuidorService;

type
  TfrmDistribuidor = class(TForm)
    pnlBotoes: TPanel;
    btnNovo: TButton;
    btnEditar: TButton;
    btnExcluir: TButton;
    pnlFiltro: TPanel;
    lblFiltro: TLabel;
    edtFiltro: TEdit;
    btnFiltrar: TButton;
    btnLimparFiltro: TButton;
    lvDistribuidores: TListView;
    procedure FormCreate(Sender: TObject);
    procedure FormDestroy(Sender: TObject);
    procedure btnNovoClick(Sender: TObject);
    procedure btnEditarClick(Sender: TObject);
    procedure btnExcluirClick(Sender: TObject);
    procedure btnFiltrarClick(Sender: TObject);
    procedure btnLimparFiltroClick(Sender: TObject);
    procedure edtFiltroKeyPress(Sender: TObject; var Key: Char);
    procedure lvDistribuidoresChange(Sender: TObject; Item: TListItem; Change: TItemChange);
  private
    FService: TDistribuidorService;
    FCodSelecionado: Integer;
    procedure CarregarLista;
    procedure AbrirEdicao(ACodDistribuidor: Integer);
  public
  end;

var
  frmDistribuidor: TfrmDistribuidor;

implementation

{$R *.dfm}

uses
  uConexao, uDistribuidorRepository, uDistribuidorEdicaoForm, uValidadores;

procedure TfrmDistribuidor.FormCreate(Sender: TObject);
begin
  FService := TDistribuidorService.Create(TDistribuidorRepositoryFireDAC.Create(Conexao));
  FCodSelecionado := 0;
  CarregarLista;
end;

procedure TfrmDistribuidor.FormDestroy(Sender: TObject);
begin
  FService.Free;
end;

procedure TfrmDistribuidor.CarregarLista;
var
  LLista: TObjectList<TDistribuidor>;
  LDistribuidor: TDistribuidor;
  LItem: TListItem;
begin
  lvDistribuidores.Items.BeginUpdate;
  try
    lvDistribuidores.Items.Clear;
    LLista := FService.Listar(edtFiltro.Text);
    try
      for LDistribuidor in LLista do
      begin
        LItem := lvDistribuidores.Items.Add;
        LItem.Caption := IntToStr(LDistribuidor.CodDistribuidor);
        LItem.SubItems.Add(LDistribuidor.Nome);
        LItem.SubItems.Add(MascararCnpjProgressivo(LDistribuidor.Cnpj));
        LItem.SubItems.Add(DateTimeToStr(LDistribuidor.DataCadastro));
      end;
    finally
      LLista.Free;
    end;
  finally
    lvDistribuidores.Items.EndUpdate;
  end;

  FCodSelecionado := 0;
  btnEditar.Enabled := False;
  btnExcluir.Enabled := False;
end;

procedure TfrmDistribuidor.AbrirEdicao(ACodDistribuidor: Integer);
var
  LForm: TfrmDistribuidorEdicao;
begin
  LForm := TfrmDistribuidorEdicao.Create(Application);
  try
    LForm.Carregar(ACodDistribuidor);
    if LForm.ShowModal = mrOk then
      CarregarLista;
  finally
    LForm.Free;
  end;
end;

procedure TfrmDistribuidor.btnNovoClick(Sender: TObject);
begin
  AbrirEdicao(0);
end;

procedure TfrmDistribuidor.btnEditarClick(Sender: TObject);
begin
  if FCodSelecionado = 0 then
  begin
    MessageDlg('Selecione um distribuidor na lista.', mtInformation, [mbOK], 0);
    Exit;
  end;
  AbrirEdicao(FCodSelecionado);
end;

procedure TfrmDistribuidor.btnExcluirClick(Sender: TObject);
begin
  if FCodSelecionado = 0 then
  begin
    MessageDlg('Selecione um distribuidor na lista.', mtInformation, [mbOK], 0);
    Exit;
  end;

  if MessageDlg('Deseja realmente excluir este distribuidor?', mtConfirmation, [mbYes, mbNo], 0) = mrYes then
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

procedure TfrmDistribuidor.btnFiltrarClick(Sender: TObject);
begin
  CarregarLista;
end;

procedure TfrmDistribuidor.btnLimparFiltroClick(Sender: TObject);
begin
  edtFiltro.Text := '';
  CarregarLista;
end;

procedure TfrmDistribuidor.edtFiltroKeyPress(Sender: TObject; var Key: Char);
begin
  if Key = #13 then
  begin
    Key := #0;
    btnFiltrarClick(Sender);
  end;
end;

procedure TfrmDistribuidor.lvDistribuidoresChange(Sender: TObject; Item: TListItem; Change: TItemChange);
begin
  if lvDistribuidores.Selected <> nil then
    FCodSelecionado := StrToInt(lvDistribuidores.Selected.Caption)
  else
    FCodSelecionado := 0;

  btnEditar.Enabled := FCodSelecionado <> 0;
  btnExcluir.Enabled := FCodSelecionado <> 0;
end;

end.
