unit uFrmCadastroProdutores;

interface

uses
  Winapi.Windows, Winapi.Messages, System.SysUtils, System.Variants, System.Classes, Vcl.Graphics,
  Vcl.Controls, Vcl.Forms, Vcl.Dialogs, uFrmCadastroPadrao, Data.DB, Vcl.ComCtrls, Vcl.ToolWin, Vcl.Grids, Vcl.DBGrids,
  Vcl.StdCtrls, Vcl.ExtCtrls, Vcl.Buttons, uControllerProdutor, uControllerDistribuidor, ufrmRelacProdutorDistribuidores;

type
  TfrmCadastroProdutores = class(TfrmCadastroPadrao)
    gpbDadosProdutor: TGroupBox;
    lblCodigo: TLabel;
    edtCodigo: TEdit;
    lblCPFCNPJ: TLabel;
    edtCPFCNPJ: TEdit;
    lblNome: TLabel;
    edtNomeProdutor: TEdit;
    ToolButton1: TToolButton;
    btnRelacDistribuidor: TButton;
    procedure FormCreate(Sender: TObject);
    procedure btnIncluirClick(Sender: TObject);
    procedure btnEditarClick(Sender: TObject);
    procedure btnExcluirClick(Sender: TObject);
    procedure btnGravarClick(Sender: TObject);
    procedure btnCancelarClick(Sender: TObject);
    procedure edtCPFCNPJExit(Sender: TObject);
    procedure btnRelacDistribuidorClick(Sender: TObject);
    procedure btnPesquisarClick(Sender: TObject);
  private
    FControllerProdutor: IProdutorController;
    procedure ControlarBtnRelacDistribuidor;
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
  frmCadastroProdutores: TfrmCadastroProdutores;

implementation

uses
  uLibGeral;

{$R *.dfm}

procedure TfrmCadastroProdutores.FormatarValidarCPFCNPJ(ACNPJ: string);
begin
  edtCPFCNPJ.Text := TUtils.ValidarFormatarCPFCNPJ(ACNPJ);
end;

procedure TfrmCadastroProdutores.FormCreate(Sender: TObject);
begin
  inherited;
  FControllerProdutor := TProdutorController.New;
  edtCodigo.Enabled := False;
end;

procedure TfrmCadastroProdutores.Adicionar;
begin
  inherited;
  ControlarBtnRelacDistribuidor;
  LimparCamps;
end;

procedure TfrmCadastroProdutores.btnCancelarClick(Sender: TObject);
begin
  inherited;
  LimparCamps;
  PageControl.ActivePage := tbsConsulta;
  ControlarBotoes(True);
  ControlarBtnRelacDistribuidor;
end;

procedure TfrmCadastroProdutores.btnEditarClick(Sender: TObject);
begin
  inherited;
  Editar;
  ControlarBtnRelacDistribuidor;
end;

procedure TfrmCadastroProdutores.btnExcluirClick(Sender: TObject);
begin
  inherited;
  Excluir;
end;

procedure TfrmCadastroProdutores.btnGravarClick(Sender: TObject);
begin
  inherited;
  Gravar;
  LimparCamps;
  tbsConsulta.Show;
  ControlarBotoes(True);
  ControlarBtnRelacDistribuidor;
end;

procedure TfrmCadastroProdutores.btnIncluirClick(Sender: TObject);
begin
  inherited;
  Adicionar;
end;

procedure TfrmCadastroProdutores.btnPesquisarClick(Sender: TObject);
begin
  inherited;
  Pesquisar(edtPesquisar.Text);
  ControlarBotoes(True);
end;

procedure TfrmCadastroProdutores.btnRelacDistribuidorClick(Sender: TObject);
var
  frmRelacProdutorDistribuidores: TfrmRelacProdutorDistribuidores;
begin
  inherited;

  frmRelacProdutorDistribuidores := TfrmRelacProdutorDistribuidores.Create(nil);
  try
    frmRelacProdutorDistribuidores.ShowModal;
  finally
    frmRelacProdutorDistribuidores.Free;
  end;

end;

procedure TfrmCadastroProdutores.Cancelar;
begin
  LimparCamps;
  inherited;
end;

procedure TfrmCadastroProdutores.ControlarBtnRelacDistribuidor;
begin
  if PageControl.ActivePage = tbsManutencao then
    btnRelacDistribuidor.Enabled := False
  else
     btnRelacDistribuidor.Enabled := True;
end;

procedure TfrmCadastroProdutores.Editar;
begin
  inherited;
  PopularCampos;
end;

procedure TfrmCadastroProdutores.edtCPFCNPJExit(Sender: TObject);
var
  I: Integer;
begin
  inherited;

  for I := 1 to Length(edtCPFCNPJ.Text) do
  begin
    if not (edtCPFCNPJ.Text[I] in ['0'..'9']) then
    begin
      edtCPFCNPJ.SetFocus;
      edtCPFCNPJ.Text := '';
      raise Exception.Create('O campo CNPJ aceita apenas números!');
    end;
  end;

  FormatarValidarCPFCNPJ(edtCPFCNPJ.Text);
end;

procedure TfrmCadastroProdutores.Excluir;
begin
  inherited;
  if MessageDlg('Deseja excluir este produto?', mtConfirmation, [mbYes, mbNo], 0) = mrYes then
  begin
    FControllerProdutor.Model.Id := DBGrid.DataSource.DataSet.FieldByName('id').AsInteger;
    FControllerProdutor.Excluir;
    Pesquisar('');
  end;
end;

procedure TfrmCadastroProdutores.Gravar;
begin
  inherited;
  ValidarCampos;
  FControllerProdutor.Model.Nome := edtNomeProdutor.Text;
  FControllerProdutor.Model.CPF_CNPJ := edtCPFCNPJ.Text;

  if FControllerProdutor.Model.Id = 0 then
    FControllerProdutor.Gravar
  else
    FControllerProdutor.Atualizar;
end;

procedure TfrmCadastroProdutores.LimparCamps;
begin
  inherited;
  edtCodigo.Text := '';
  edtCPFCNPJ.Text := '';
  edtNomeProdutor.Text := '';

  FControllerProdutor.Model.Id := 0;
  FControllerProdutor.Model.Nome := '';
  FControllerProdutor.Model.CPF_CNPJ := '';
end;

procedure TfrmCadastroProdutores.Pesquisar(ADescricao: string);
begin
  inherited;
  DBGrid.DataSource.DataSet := FControllerProdutor.Pesquisar(ADescricao);
end;

procedure TfrmCadastroProdutores.PopularCampos;
begin
  inherited;
  FControllerProdutor.Model.Id := DBGrid.DataSource.DataSet.FieldByName('id').AsInteger;
  FControllerProdutor.Model.Nome := DBGrid.DataSource.DataSet.FieldByName('nome').AsString;
  FControllerProdutor.Model.CPF_CNPJ := DBGrid.DataSource.DataSet.FieldByName('cpf_cnpj').AsString;

  edtCodigo.Text := IntToStr(FControllerProdutor.Model.Id);
  edtNomeProdutor.Text := FControllerProdutor.Model.Nome;
  edtCPFCNPJ.Text := FControllerProdutor.Model.CPF_CNPJ;
end;

procedure TfrmCadastroProdutores.ValidarCampos;
begin
  inherited;
  if Trim(edtNomeProdutor.Text) = '' then
  begin
    edtNomeProdutor.SetFocus;
    raise Exception.Create('É preciso preencher o Nome do Produtor.');
  end;

  if Trim(edtCPFCNPJ.Text) = '' then
  begin
     edtCPFCNPJ.SetFocus;
     raise Exception.Create('É preciso preencher o campo CPF / CNPJ');
  end;
end;

end.
