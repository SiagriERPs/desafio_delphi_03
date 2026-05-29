unit frm.Main;

interface

uses
  Winapi.Windows, Winapi.Messages, System.SysUtils, System.Classes,
  Vcl.Graphics, Vcl.Controls, Vcl.Forms, Vcl.ComCtrls,
  Vcl.ExtCtrls, Vcl.StdCtrls;

type
  TfrmMain = class(TForm)
    sbStatus: TStatusBar;
    pnlSidebar: TPanel;
    pnlLogo: TPanel;
    lblAppName: TLabel;
    pnlMenuItems: TPanel;

    ItemCadastros: TPanel;
    lbIconCadastros: TLabel;
    lbTextCadastros: TLabel;
    lbArrowCadastros: TLabel;
    pnlBodyCadastros: TPanel;

    ItemProdutor: TPanel;
    lbIconProdutor: TLabel;
    lbTextProdutor: TLabel;

    ItemDistribuidor: TPanel;
    lbIconDistribuidor: TLabel;
    lbTextDistribuidor: TLabel;

    ItemProduto: TPanel;
    lbIconProduto: TLabel;
    lbTextProduto: TLabel;

    ItemNegociacoes: TPanel;
    lbIconNegociacoes: TLabel;
    lbTextNegociacoes: TLabel;
    lbArrowNegociacoes: TLabel;
    pnlBodyNegociacoes: TPanel;

    ItemNovaNegociacao: TPanel;
    lbIconNovaNegociacao: TLabel;
    lbTextNovaNegociacao: TLabel;

    ItemAprovacao: TPanel;
    lbIconAprovacao: TLabel;
    lbTextAprovacao: TLabel;

    ItemConsulta: TPanel;
    lbIconConsulta: TLabel;
    lbTextConsulta: TLabel;

    ItemSair: TPanel;
    lbIconSair: TLabel;
    lbTextSair: TLabel;

    pnlContent: TPanel;
    GridContent: TGridPanel;
    pnlCenter: TPanel;
    lblWelcome: TLabel;
    lblWelcomeSub: TLabel;

    procedure mnuProdutorClick(Sender: TObject);
    procedure mnuDistribuidorClick(Sender: TObject);
    procedure mnuProdutoClick(Sender: TObject);
    procedure mnuNovaNegociacaoClick(Sender: TObject);
    procedure mnuManutencaoClick(Sender: TObject);
    procedure mnuConsultaClick(Sender: TObject);
    procedure mnuSairClick(Sender: TObject);
    procedure FormKeyDown(Sender: TObject; var Key: Word; Shift: TShiftState);
    procedure ItemCadastrosClick(Sender: TObject);
    procedure ItemNegociacoesClick(Sender: TObject);
    procedure ItemProdutorClick(Sender: TObject);
    procedure ItemDistribuidorClick(Sender: TObject);
    procedure ItemProdutoClick(Sender: TObject);
    procedure ItemNovaNegociacaoClick(Sender: TObject);
    procedure ItemAprovacaoClick(Sender: TObject);
    procedure ItemConsultaClick(Sender: TObject);
    procedure ItemSairClick(Sender: TObject);
  end;

var
  frmMain: TfrmMain;

implementation

{$R *.dfm}

uses
  frm.Produtor, frm.Distribuidor, frm.Produto, frm.Negociacao,
  frm.ManutencaoNegociacao, frm.ConsultaNegociacao;

procedure TfrmMain.FormKeyDown(Sender: TObject; var Key: Word; Shift: TShiftState);
begin
  if (Key = VK_ESCAPE) then
    Close;
end;

procedure TfrmMain.ItemCadastrosClick(Sender: TObject);
begin
  pnlBodyCadastros.Visible := not pnlBodyCadastros.Visible;
  if pnlBodyCadastros.Visible then
    lbArrowCadastros.Caption := #$25BC
  else
    lbArrowCadastros.Caption := #$25B6;
end;

procedure TfrmMain.ItemNegociacoesClick(Sender: TObject);
begin
  pnlBodyNegociacoes.Visible := not pnlBodyNegociacoes.Visible;
  if pnlBodyNegociacoes.Visible then
    lbArrowNegociacoes.Caption := #$25BC
  else
    lbArrowNegociacoes.Caption := #$25B6;
end;

procedure TfrmMain.ItemProdutorClick(Sender: TObject);
begin
  mnuProdutorClick(nil);
end;

procedure TfrmMain.ItemDistribuidorClick(Sender: TObject);
begin
  mnuDistribuidorClick(nil);
end;

procedure TfrmMain.ItemProdutoClick(Sender: TObject);
begin
  mnuProdutoClick(nil);
end;

procedure TfrmMain.ItemNovaNegociacaoClick(Sender: TObject);
begin
  mnuNovaNegociacaoClick(nil);
end;

procedure TfrmMain.ItemAprovacaoClick(Sender: TObject);
begin
  mnuManutencaoClick(nil);
end;

procedure TfrmMain.ItemConsultaClick(Sender: TObject);
begin
  mnuConsultaClick(nil);
end;

procedure TfrmMain.ItemSairClick(Sender: TObject);
begin
  Close;
end;

procedure TfrmMain.mnuProdutorClick(Sender: TObject);
begin
  TfrmProdutor.Create(Application).Show;
end;

procedure TfrmMain.mnuDistribuidorClick(Sender: TObject);
begin
  TfrmDistribuidor.Create(Application).Show;
end;

procedure TfrmMain.mnuProdutoClick(Sender: TObject);
begin
  TfrmProduto.Create(Application).Show;
end;

procedure TfrmMain.mnuNovaNegociacaoClick(Sender: TObject);
begin
  TfrmNegociacao.Create(Application).Show;
end;

procedure TfrmMain.mnuManutencaoClick(Sender: TObject);
begin
  TfrmManutencaoNegociacao.Create(Application).Show;
end;

procedure TfrmMain.mnuConsultaClick(Sender: TObject);
begin
  TfrmConsultaNegociacao.Create(Application).Show;
end;

procedure TfrmMain.mnuSairClick(Sender: TObject);
begin
  Close;
end;

end.
