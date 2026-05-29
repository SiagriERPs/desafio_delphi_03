unit Main;

interface

uses
  Winapi.Windows, Winapi.Messages, System.SysUtils, System.Variants, System.Classes, Vcl.Graphics,
  Vcl.Controls, Vcl.Forms, Vcl.Dialogs, Vcl.StdCtrls, Vcl.ExtCtrls,
  System.ImageList, Vcl.ImgList, Vcl.Buttons, Vcl.Imaging.pngimage;

type
  TForm1 = class(TForm)
    pnlTop: TPanel;
    lblTitulo: TLabel;
    lblSubtitulo: TLabel;
    pnlMenu: TPanel;
    btnProdutor: TSpeedButton;
    btnDistribuidor: TSpeedButton;
    btnProduto: TSpeedButton;
    btnNegociacao: TSpeedButton;
    btnNegociacaoStatus: TSpeedButton;
    btnConsulta: TSpeedButton;
    imgListMenu: TImageList;
    pnlStatus: TPanel;
    lblStatus: TLabel;
    procedure FormCreate(Sender: TObject);
    procedure btnProdutoClick(Sender: TObject);
    procedure btnProdutorClick(Sender: TObject);
    procedure btnDistribuidorClick(Sender: TObject);
    procedure btnNegociacaoClick(Sender: TObject);
    procedure btnNegociacaoStatusClick(Sender: TObject);
    procedure btnConsultaClick(Sender: TObject);
  private
    procedure CarregarIcone(AButton: TSpeedButton; const ACaminho: string);
  public
    { Public declarations }
  end;

var
  Form1: TForm1;

implementation

{$R *.dfm}

uses FrmCadastroProduto, Conexao,
     frmCadProdutor, frmCadDistribuidor,
     frmNegociacao, frmNegociacaoStatus,
     frmConsultaNegociacao, frmRelatorioNegociacoes;

procedure TForm1.CarregarIcone(AButton: TSpeedButton; const ACaminho: string);
const
  ICON_SIZE = 64;
var
  LPng:   TPngImage;
  LBmp:   TBitmap;
  LSrc:   TBitmap;
begin
  if not FileExists(ACaminho) then
    Exit;

  LPng := TPngImage.Create;
  LSrc := TBitmap.Create;
  LBmp := TBitmap.Create;
  try
    LPng.LoadFromFile(ACaminho);
    LSrc.Assign(LPng);

    { Redimensiona para ICON_SIZE x ICON_SIZE mantendo fundo transparente }
    LBmp.PixelFormat := pf32bit;
    LBmp.SetSize(ICON_SIZE, ICON_SIZE);
    LBmp.Canvas.StretchDraw(Rect(0, 0, ICON_SIZE, ICON_SIZE), LSrc);

    AButton.Glyph.Assign(LBmp);
    AButton.NumGlyphs := 1;
  finally
    LBmp.Free;
    LSrc.Free;
    LPng.Free;
  end;
end;

procedure TForm1.FormCreate(Sender: TObject);
var
  LAssets: string;
begin
  LAssets := IncludeTrailingPathDelimiter(
    ExpandFileName(ExtractFilePath(Application.ExeName) + '..\..\assets'));

  CarregarIcone(btnProdutor,         LAssets + 'Produtores.png');
  CarregarIcone(btnDistribuidor,     LAssets + 'Distribuidor.png');
  CarregarIcone(btnProduto,          LAssets + 'Produto.png');
  CarregarIcone(btnNegociacao,       LAssets + 'Negociacao.png');
  CarregarIcone(btnNegociacaoStatus, LAssets + 'StatusNegociacao.png');
  CarregarIcone(btnConsulta,         LAssets + 'Relatorio.png');

  try
    TConexao.Conectar;
    lblStatus.Caption    := 'Banco de dados: Conectado  (' + ExtractFileName(TConexao.Instancia.Params.Values['Database']) + ')';
    lblStatus.Font.Color := clGreen;
  except
    on E: Exception do
    begin
      lblStatus.Caption    := 'Banco de dados: Desconectado  (' + E.Message + ')';
      lblStatus.Font.Color := clRed;
    end;
  end;
end;

procedure TForm1.btnProdutoClick(Sender: TObject);
var
  LFrm: TFrmCadastroProduto;
begin
  LFrm := TFrmCadastroProduto.Create(Self);
  try
    LFrm.ShowModal;
  finally
    LFrm.Free;
  end;
end;

procedure TForm1.btnProdutorClick(Sender: TObject);
begin
  TfrmCadProdutor.Abrir(Self);
end;

procedure TForm1.btnDistribuidorClick(Sender: TObject);
begin
  TfrmCadDistribuidor.Abrir(Self);
end;

procedure TForm1.btnNegociacaoClick(Sender: TObject);
begin
  TfrmNegociacao.Abrir(Self);
end;

procedure TForm1.btnNegociacaoStatusClick(Sender: TObject);
begin
  TfrmNegociacaoStatus.Abrir(Self);
end;

procedure TForm1.btnConsultaClick(Sender: TObject);
begin
  TfrmRelatorioNegociacoes.Abrir(Self);
end;

end.
