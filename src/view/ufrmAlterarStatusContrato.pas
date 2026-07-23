unit ufrmAlterarStatusContrato;

interface

uses
  Winapi.Windows, Winapi.Messages, System.SysUtils, System.Variants, System.Classes, Vcl.Graphics,
  Vcl.Controls, Vcl.Forms, Vcl.Dialogs, Vcl.ExtCtrls, Data.DB, Vcl.StdCtrls, Vcl.Grids, Vcl.DBGrids, Vcl.Buttons,
  uControllerNegociacao, FireDAC.Comp.Client;

type
  TfrmAlterarStatusContrato = class(TForm)
    pnlStatus: TPanel;
    DBGrid: TDBGrid;
    DataSource: TDataSource;
    pnlgrid: TPanel;
    lblCodigo: TLabel;
    edtCodigoContrato: TEdit;
    lblAlterarStatus: TLabel;
    spbPesquisar: TSpeedButton;
    btnCancelar: TButton;
    btnAprovar: TButton;
    btnConcluir: TButton;
    procedure FormCreate(Sender: TObject);
    procedure spbPesquisarClick(Sender: TObject);
    procedure btnCancelarClick(Sender: TObject);
    procedure btnAprovarClick(Sender: TObject);
    procedure btnConcluirClick(Sender: TObject);
    procedure FormShow(Sender: TObject);
  private
    FNegociacaoController: INegociacaoController;
    procedure Pesquisar;
    procedure GravarStatus;
  public
  end;

var
  frmAlterarStatusContrato: TfrmAlterarStatusContrato;

implementation

uses
  uLibGeral;

{$R *.dfm}

procedure TfrmAlterarStatusContrato.FormCreate(Sender: TObject);
begin
  FNegociacaoController := TNegociacaoController.New;
end;

procedure TfrmAlterarStatusContrato.FormShow(Sender: TObject);
begin
  edtCodigoContrato.SetFocus;;
end;

procedure TfrmAlterarStatusContrato.GravarStatus;
begin
  FNegociacaoController.Model.id := DBGrid.DataSource.DataSet.FieldByName('id').AsInteger;
  FNegociacaoController.AlterarStatusContratos;
  Pesquisar;
end;

procedure TfrmAlterarStatusContrato.btnAprovarClick(Sender: TObject);
begin
  FNegociacaoController.Model.Status := TUtils.StatusNegociacao(snAprovado);
  GravarStatus;
end;

procedure TfrmAlterarStatusContrato.btnCancelarClick(Sender: TObject);
begin
  FNegociacaoController.Model.Status := TUtils.StatusNegociacao(snCancelado);
  GravarStatus;
end;

procedure TfrmAlterarStatusContrato.btnConcluirClick(Sender: TObject);
begin
  FNegociacaoController.Model.Status := TUtils.StatusNegociacao(snConcluido);
  GravarStatus;
end;

procedure TfrmAlterarStatusContrato.Pesquisar;
var
  lQry: TFDQuery;
begin
  if edtCodigoContrato.Text = '' then
    Exit;

  DBGrid.DataSource.DataSet := FNegociacaoController.PesquisarNegociacao(StrToInt(edtCodigoContrato.Text));
end;

procedure TfrmAlterarStatusContrato.spbPesquisarClick(Sender: TObject);
begin
  Pesquisar;
end;

end.
