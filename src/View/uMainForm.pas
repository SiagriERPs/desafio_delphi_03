unit uMainForm;

interface

uses
  Winapi.Windows, Winapi.Messages, System.SysUtils, System.Variants, System.Classes,
  Vcl.Graphics, Vcl.Controls, Vcl.Forms, Vcl.Dialogs, Vcl.ExtCtrls, Vcl.Buttons,
  Vcl.StdCtrls;

type
  TfrmMain = class(TForm)
    pnlSidebar: TPanel;
    lblTitulo: TLabel;
    lblSubtitulo: TLabel;
    btnProdutores: TSpeedButton;
    btnDistribuidores: TSpeedButton;
    btnProdutos: TSpeedButton;
    btnNegociacoes: TSpeedButton;
    btnSair: TSpeedButton;
    procedure btnProdutoresClick(Sender: TObject);
    procedure btnDistribuidoresClick(Sender: TObject);
    procedure btnProdutosClick(Sender: TObject);
    procedure btnNegociacoesClick(Sender: TObject);
    procedure btnSairClick(Sender: TObject);
  private
    procedure AbrirFormMDI(AFormClass: TFormClass);
  public
  end;

var
  frmMain: TfrmMain;

implementation

{$R *.dfm}

uses
  uProdutorForm, uDistribuidorForm, uProdutoForm, uConsultaNegociacaoForm;

procedure TfrmMain.AbrirFormMDI(AFormClass: TFormClass);
var
  I: Integer;
  LForm: TForm;
begin
  for I := 0 to Screen.FormCount - 1 do
    if Screen.Forms[I].ClassType = AFormClass then
    begin
      Screen.Forms[I].BringToFront;
      Exit;
    end;

  LForm := AFormClass.Create(Application);
  LForm.Show;
end;

procedure TfrmMain.btnProdutoresClick(Sender: TObject);
begin
  AbrirFormMDI(TfrmProdutor);
end;

procedure TfrmMain.btnDistribuidoresClick(Sender: TObject);
begin
  AbrirFormMDI(TfrmDistribuidor);
end;

procedure TfrmMain.btnProdutosClick(Sender: TObject);
begin
  AbrirFormMDI(TfrmProduto);
end;

procedure TfrmMain.btnNegociacoesClick(Sender: TObject);
begin
  AbrirFormMDI(TfrmConsultaNegociacao);
end;

procedure TfrmMain.btnSairClick(Sender: TObject);
begin
  Close;
end;

end.
