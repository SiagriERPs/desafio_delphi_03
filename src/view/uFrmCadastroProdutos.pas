unit uFrmCadastroProdutos;

interface

uses
  Winapi.Messages, System.SysUtils, System.Variants, Vcl.Graphics, System.UITypes,
  Vcl.Controls, Vcl.Forms, Vcl.Dialogs, uFrmCadastroPadrao, Data.DB, FireDAC.Stan.Intf, FireDAC.Stan.Option,
  FireDAC.Stan.Param, FireDAC.Stan.Error, FireDAC.DatS, FireDAC.Phys.Intf, FireDAC.DApt.Intf, FireDAC.Stan.Async,
  FireDAC.DApt, FireDAC.Comp.DataSet, FireDAC.Comp.Client, Vcl.ComCtrls, Vcl.ToolWin, Vcl.Grids, Vcl.DBGrids,
  Vcl.StdCtrls, Vcl.ExtCtrls, Vcl.Mask, Vcl.DBCtrls, uControllerProduto, System.Classes;

type
  TfrmCadastroProdutos = class(TfrmCadastroPadrao)
    gpbProduto: TGroupBox;
    lblNome: TLabel;
    lblPrecoVenda: TLabel;
    edtDescricao: TEdit;
    edtPrecoVenda: TEdit;
    lblCodigo: TLabel;
    edtCodigo: TEdit;
    procedure btnIncluirClick(Sender: TObject);
    procedure edtPrecoVendaKeyPress(Sender: TObject; var Key: Char);
    procedure btnPesquisarClick(Sender: TObject);
    procedure FormCreate(Sender: TObject);
    procedure btnGravarClick(Sender: TObject);
    procedure btnEditarClick(Sender: TObject);
    procedure btnExcluirClick(Sender: TObject);
    procedure btnCancelarClick(Sender: TObject);
  private
    FController: IProdutoController;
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
  frmCadastroProdutos: TfrmCadastroProdutos;

implementation

{$R *.dfm}

procedure TfrmCadastroProdutos.Adicionar;
begin
  inherited;
  LimparCamps;
end;

procedure TfrmCadastroProdutos.btnCancelarClick(Sender: TObject);
begin
  inherited;
  LimparCamps;
  PageControl.ActivePage := tbsConsulta;
  ControlarBotoes(True);
end;

procedure TfrmCadastroProdutos.btnEditarClick(Sender: TObject);
begin
  inherited;
  Editar;
end;

procedure TfrmCadastroProdutos.btnExcluirClick(Sender: TObject);
begin
  inherited;
  Excluir;
end;

procedure TfrmCadastroProdutos.btnGravarClick(Sender: TObject);
begin
  inherited;
  Gravar;
  LimparCamps;
  tbsConsulta.Show;
  ControlarBotoes(True);
end;

procedure TfrmCadastroProdutos.btnIncluirClick(Sender: TObject);
begin
  inherited;
  Adicionar;
end;

procedure TfrmCadastroProdutos.btnPesquisarClick(Sender: TObject);
begin
  inherited;
  Pesquisar(edtPesquisar.Text);
  ControlarBotoes(True);
end;

procedure TfrmCadastroProdutos.Cancelar;
begin
  LimparCamps;
  inherited;
end;

procedure TfrmCadastroProdutos.Editar;
begin
  inherited;
  PopularCampos;
end;

procedure TfrmCadastroProdutos.edtPrecoVendaKeyPress(Sender: TObject; var Key: Char);
begin
  inherited;
  if not(key in ['0'..'9']) then
    key := #0;
end;

procedure TfrmCadastroProdutos.Excluir;
begin
  inherited;
  if MessageDlg('Deseja excluir este produto?', mtConfirmation, [mbYes, mbNo], 0) = mrYes then
  begin
    FController.Model.Id := DBGrid.DataSource.DataSet.FieldByName('id').AsInteger;
    FController.Excluir;
    Pesquisar('');
  end;
end;

procedure TfrmCadastroProdutos.FormCreate(Sender: TObject);
begin
  inherited;
  FController := TProdutoController.New;
  edtCodigo.Enabled := False;
end;

procedure TfrmCadastroProdutos.Gravar;
begin
  inherited;
  ValidarCampos;
  FController.Model.Nome := edtDescricao.Text;
  FController.Model.PrecoVenda := StrToCurr(edtPrecoVenda.Text);

  if FController.Model.Id = 0 then
    FController.Gravar
  else
    Fcontroller.Atualizar;
end;

procedure TfrmCadastroProdutos.LimparCamps;
begin
  edtCodigo.Text := '';
  edtDescricao.Text := '';
  edtPrecoVenda.Text := '0,00';

  FController.Model.Id := 0;
  FController.Model.Nome := '';
  FController.Model.PrecoVenda := 0;
end;

procedure TfrmCadastroProdutos.Pesquisar(ADescricao: string);
begin
  inherited;
  DBGrid.DataSource.DataSet := FController.Pesquisar(edtPesquisar.Text);
end;

procedure TfrmCadastroProdutos.PopularCampos;
begin
  inherited;
  FController.Model.Id := DBGrid.DataSource.DataSet.FieldByName('id').AsInteger;
  FController.Model.Nome := DBGrid.DataSource.DataSet.FieldByName('nome_produto').AsString;
  FController.Model.PrecoVenda := DBGrid.DataSource.DataSet.FieldByName('preco_venda').AsFloat;

  edtCodigo.Text := IntToStr(FController.Model.Id);
  edtDescricao.Text := FController.Model.Nome;
  edtPrecoVenda.Text := FloatToStr(FController.Model.PrecoVenda);
end;

procedure TfrmCadastroProdutos.ValidarCampos;
begin
  if Trim(edtDescricao.Text) = '' then
  begin
    edtDescricao.SetFocus;
    raise Exception.Create('É preciso preencher o campo Descrição');
  end;

  if Trim(edtPrecoVenda.Text) = '' then
  begin
     edtPrecoVenda.SetFocus;
     raise Exception.Create('É preciso preencher o campo Preço de Venda');
  end;
end;

end.
