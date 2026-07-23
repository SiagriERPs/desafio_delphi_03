unit uFrmCadastroDistribuidores;

interface

uses
  Winapi.Windows, Winapi.Messages, System.SysUtils, System.Variants, System.Classes, Vcl.Graphics,
  Vcl.Controls, Vcl.Forms, Vcl.Dialogs, uFrmCadastroPadrao, Data.DB, Vcl.ComCtrls, Vcl.ToolWin, Vcl.Grids, Vcl.DBGrids,
  Vcl.StdCtrls, Vcl.ExtCtrls, System.UITypes, uControllerDistribuidor;

type
  TfrmCadastroDistribuidores = class(TfrmCadastroPadrao)
    grpDadosDistribuidor: TGroupBox;
    edtCNPJ: TEdit;
    lblCNPJ: TLabel;
    edtNomeRazaoSocial: TEdit;
    lblNomeRazaoSocial: TLabel;
    edtCodigo: TEdit;
    lblCodigo: TLabel;
    procedure FormCreate(Sender: TObject);
    procedure btnGravarClick(Sender: TObject);
    procedure btnCancelarClick(Sender: TObject);
    procedure btnEditarClick(Sender: TObject);
    procedure btnExcluirClick(Sender: TObject);
    procedure btnIncluirClick(Sender: TObject);
    procedure btnPesquisarClick(Sender: TObject);
    procedure edtCNPJExit(Sender: TObject);
  private
    FController: IDistribuidorController;
    procedure FormatarValidarCPFCNPJ(ACNPJ: string);
  public
    { Public declarations }
  protected
    procedure Adicionar; override;
    procedure Editar; override;
    procedure Excluir; override;
    procedure Gravar; override;
    procedure Cancelar; override;
    procedure Pesquisar(ADescricao: string); override;
    procedure LimparCamps; override;
    procedure ValidarCampos; override;
    procedure PopularCampos; override;
  end;

var
  frmCadastroDistribuidores: TfrmCadastroDistribuidores;

implementation

uses
  uLibGeral;

{$R *.dfm}

procedure TfrmCadastroDistribuidores.Adicionar;
begin
  inherited;
  LimparCamps;
end;

procedure TfrmCadastroDistribuidores.btnCancelarClick(Sender: TObject);
begin
  inherited;
  LimparCamps;
  PageControl.ActivePage := tbsConsulta;
  ControlarBotoes(True);
end;

procedure TfrmCadastroDistribuidores.btnEditarClick(Sender: TObject);
begin
  inherited;
  Editar;
end;

procedure TfrmCadastroDistribuidores.btnExcluirClick(Sender: TObject);
begin
  inherited;
  Excluir;
end;

procedure TfrmCadastroDistribuidores.btnGravarClick(Sender: TObject);
begin
  inherited;
  Gravar;
  Pesquisar(edtNomeRazaoSocial.Text);
  LimparCamps;
  tbsConsulta.Show;
  ControlarBotoes(True);
end;

procedure TfrmCadastroDistribuidores.btnIncluirClick(Sender: TObject);
begin
  inherited;
  Adicionar;
end;

procedure TfrmCadastroDistribuidores.btnPesquisarClick(Sender: TObject);
begin
  inherited;
  Pesquisar(edtPesquisar.Text);
  ControlarBotoes(True);
end;

procedure TfrmCadastroDistribuidores.Cancelar;
begin
  LimparCamps;
  inherited;
end;

procedure TfrmCadastroDistribuidores.Editar;
begin
  inherited;
  PopularCampos;
end;

procedure TfrmCadastroDistribuidores.edtCNPJExit(Sender: TObject);
var
  I: Integer;
begin
  inherited;

  for I := 1 to Length(edtCNPJ.Text) do
  begin
    if not (edtCNPJ.Text[I] in ['9'..'0']) then
    begin
      edtCNPJ.SetFocus;
      edtCNPJ.Text := '';
      raise Exception.Create('O campo CNPJ aceita apenas números!');
    end;
  end;

  FormatarValidarCPFCNPJ(edtCNPJ.Text);
end;

procedure TfrmCadastroDistribuidores.Excluir;
begin
  inherited;

  if MessageDlg('Deseja excluir o Distribuidor?', mtConfirmation, [mbYes, mbNo], 0) = mrYes then
  begin
    FController.Model.Id := DBGrid.DataSource.DataSet.FieldByName('id').AsInteger;
    FController.Excluir;
    Pesquisar('');
  end;
end;

procedure TfrmCadastroDistribuidores.FormatarValidarCPFCNPJ(ACNPJ: string);
begin
  edtCNPJ.Text := TUtils.ValidarFormatarCPFCNPJ(ACNPJ);
end;

procedure TfrmCadastroDistribuidores.FormCreate(Sender: TObject);
begin
  inherited;
  FController := TDistribuidorController.New;
  edtCodigo.Enabled := False;
end;

procedure TfrmCadastroDistribuidores.Gravar;
begin
  inherited;

  ValidarCampos;
  FController.Model.Nome := edtNomeRazaoSocial.Text;
  FController.Model.CNPJ := edtCNPJ.Text;

  if FController.Model.Id = 0 then
    FController.Gravar
  else
    Fcontroller.Atualizar;
end;

procedure TfrmCadastroDistribuidores.LimparCamps;
begin
  inherited;
  edtCodigo.Text := '';
  edtNomeRazaoSocial.Text := '';
  edtCNPJ.Text := '';

  FController.Model.Id := 0;
  FController.Model.Nome := '';
  FController.Model.CNPJ := '';
end;

procedure TfrmCadastroDistribuidores.Pesquisar(ADescricao: string);
begin
  inherited;
  DBGrid.DataSource.DataSet := FController.Pesquisar(ADescricao);
end;

procedure TfrmCadastroDistribuidores.PopularCampos;
begin
  inherited;

  FController.Model.Id := DBGrid.DataSource.DataSet.FieldByName('id').AsInteger;
  FController.Model.Nome := DBGrid.DataSource.DataSet.FieldByName('nome').AsString;
  FController.Model.CNPJ := DBGrid.DataSource.DataSet.FieldByName('cnpj').AsString;

  edtCodigo.Text := IntToStr(FController.Model.Id);
  edtNomeRazaoSocial.Text := FController.Model.Nome;
  edtCNPJ.Text := FController.Model.CNPJ;
end;

procedure TfrmCadastroDistribuidores.ValidarCampos;
begin
  inherited;

  if Trim(edtNomeRazaoSocial.Text) = '' then
  begin
    edtNomeRazaoSocial.SetFocus;
    raise Exception.Create('É preciso preencher o campo Nome / Razão Social');
  end;

  if Trim(edtCNPJ.Text) = '' then
  begin
     edtCNPJ.SetFocus;
     raise Exception.Create('É preciso preencher o campo CNPJ');
  end;
end;

end.
