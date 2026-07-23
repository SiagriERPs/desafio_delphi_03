unit uFrmMenuPrincipal;

interface

uses
  Winapi.Windows, Winapi.Messages, System.SysUtils, System.Variants, System.Classes, Vcl.Graphics,
  Vcl.Controls, Vcl.Forms, Vcl.Dialogs, Vcl.Menus, Vcl.ExtCtrls, uFrmCadastroPadrao, uFrmCadastroProdutos,
  uFrmCadastroDistribuidores, uFrmCadastroProdutores, uFrmNegociacoes, ufrmConsultaContratos;

type
  TfrmDesafioAliate = class(TForm)
    pnlMenu: TPanel;
    mmMenuPrincipal: TMainMenu;
    mmArquivo: TMenuItem;
    mmCadastros: TMenuItem;
    mmNegociacoes: TMenuItem;
    Consultas1: TMenuItem;
    mmDistribuidor: TMenuItem;
    mmProdutos: TMenuItem;
    mmProdutores: TMenuItem;
    mmManutDeNegociacao: TMenuItem;
    mmConsultaDeNegociacao: TMenuItem;
    mmFechar: TMenuItem;
    procedure mmProdutosClick(Sender: TObject);
    procedure mmDistribuidorClick(Sender: TObject);
    procedure mmProdutoresClick(Sender: TObject);
    procedure mmManutDeNegociacaoClick(Sender: TObject);
    procedure mmConsultaDeNegociacaoClick(Sender: TObject);
    procedure mmFecharClick(Sender: TObject);
  private
    { Private declarations }
  public
    { Public declarations }
  end;

var
  frmDesafioAliate: TfrmDesafioAliate;

implementation

{$R *.dfm}

procedure TfrmDesafioAliate.mmConsultaDeNegociacaoClick(Sender: TObject);
var
  frmConsultaContratos: TfrmConsultaContratos;
begin
  frmConsultaContratos := TfrmConsultaContratos.Create(Self);
  try
    frmConsultaContratos.ShowModal;
  finally
    frmConsultaContratos.Free;
  end;

end;

procedure TfrmDesafioAliate.mmDistribuidorClick(Sender: TObject);
var
  FrmCadastroDistribuidores: TFrmCadastroDistribuidores;
begin
  FrmCadastroDistribuidores := TFrmCadastroDistribuidores.Create(Self);
  try
    FrmCadastroDistribuidores.ShowModal;
  finally
    FrmCadastroDistribuidores.Free;
  end;
end;

procedure TfrmDesafioAliate.mmFecharClick(Sender: TObject);
begin
  Close;
end;

procedure TfrmDesafioAliate.mmManutDeNegociacaoClick(Sender: TObject);
var
  FrmNegociacoesContratos: TFrmNegociacoesContratos;
begin
  FrmNegociacoesContratos := TFrmNegociacoesContratos.Create(Self);
  try
    FrmNegociacoesContratos.ShowModal;
  finally
    FrmNegociacoesContratos.Free;
  end;

end;

procedure TfrmDesafioAliate.mmProdutoresClick(Sender: TObject);
var
  FrmCadastroProdutores: TFrmCadastroProdutores;
begin
  FrmCadastroProdutores := TFrmCadastroProdutores.Create(Self);
  try
    FrmCadastroProdutores.ShowModal;
  finally
    FrmCadastroProdutores.Free;
  end;

end;

procedure TfrmDesafioAliate.mmProdutosClick(Sender: TObject);
var
  FrmCadastroProdutos: TFrmCadastroProdutos;
begin
  FrmCadastroProdutos := TFrmCadastroProdutos.Create(Self);
  try
    FrmCadastroProdutos.ShowModal;
  finally
    FrmCadastroProdutos.Free;
  end;
end;

end.
