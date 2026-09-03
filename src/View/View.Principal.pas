unit View.Principal;

interface

uses
  Winapi.Windows,
  Winapi.Messages,
  System.SysUtils,
  System.Variants,
  System.Classes,
  Vcl.Graphics,
  Vcl.Controls,
  Vcl.Forms,
  Vcl.Dialogs,
  Vcl.Menus,
  Vcl.ExtCtrls,
  Vcl.ComCtrls,
  Vcl.StdCtrls,
  Vcl.Buttons,
  View.Produtor,
  View.Distribuidor,
  View.Produto,
  View.NegociacaoManutencao,
  View.NegociacaoStatus,
  View.ConsultaNegociacoes;

type
  TFrmPrincipal = class(TForm)
    MainMenuPrincipal: TMainMenu;
    MenuCadastros: TMenuItem;
    MenuProdutores: TMenuItem;
    MenuDistribuidores: TMenuItem;
    MenuProdutos: TMenuItem;
    N1: TMenuItem;
    MenuSair: TMenuItem;
    MenuNegociacoes: TMenuItem;
    MenuNovaNegociacao: TMenuItem;
    MenuConsultaNegociacoes: TMenuItem;
    MenuStatusNegociacao: TMenuItem;
    MenuSobre: TMenuItem;
    PnlTopBanner: TPanel;
    LblTituloApp: TLabel;
    LblSubtituloApp: TLabel;
    StatusBarPrincipal: TStatusBar;
    PnlAtalhos: TPanel;
    BtnAtalhoNovaNegociacao: TBitBtn;
    BtnAtalhoConsultar: TBitBtn;
    BtnAtalhoStatus: TBitBtn;
    BtnAtalhoProdutores: TBitBtn;
    BtnAtalhoDistribuidores: TBitBtn;
    BtnAtalhoProdutos: TBitBtn;
    PnlCardInfo: TPanel;
    LblInfoTitulo: TLabel;
    LblInfoTexto: TLabel;
    procedure MenuProdutoresClick(Sender: TObject);
    procedure MenuDistribuidoresClick(Sender: TObject);
    procedure MenuProdutosClick(Sender: TObject);
    procedure MenuNovaNegociacaoClick(Sender: TObject);
    procedure MenuConsultaNegociacoesClick(Sender: TObject);
    procedure MenuStatusNegociacaoClick(Sender: TObject);
    procedure MenuSairClick(Sender: TObject);
    procedure MenuSobreClick(Sender: TObject);
  private
  public
  end;

var
  FrmPrincipal: TFrmPrincipal;

implementation

{$R *.dfm}

procedure TFrmPrincipal.MenuProdutoresClick(Sender: TObject);
var
  vFrm: TFrmProdutor;
begin
  vFrm := TFrmProdutor.Create(nil);
  try
    vFrm.ShowModal;
  finally
    vFrm.Free;
  end;
end;

procedure TFrmPrincipal.MenuDistribuidoresClick(Sender: TObject);
var
  vFrm: TFrmDistribuidor;
begin
  vFrm := TFrmDistribuidor.Create(nil);
  try
    vFrm.ShowModal;
  finally
    vFrm.Free;
  end;
end;

procedure TFrmPrincipal.MenuProdutosClick(Sender: TObject);
var
  vFrm: TFrmProduto;
begin
  vFrm := TFrmProduto.Create(nil);
  try
    vFrm.ShowModal;
  finally
    vFrm.Free;
  end;
end;

procedure TFrmPrincipal.MenuNovaNegociacaoClick(Sender: TObject);
var
  vFrm: TFrmNegociacaoManutencao;
begin
  vFrm := TFrmNegociacaoManutencao.Create(nil);
  try
    vFrm.ShowModal;
  finally
    vFrm.Free;
  end;
end;

procedure TFrmPrincipal.MenuConsultaNegociacoesClick(Sender: TObject);
var
  vFrm: TFrmConsultaNegociacoes;
begin
  vFrm := TFrmConsultaNegociacoes.Create(nil);
  try
    vFrm.ShowModal;
  finally
    vFrm.Free;
  end;
end;

procedure TFrmPrincipal.MenuStatusNegociacaoClick(Sender: TObject);
var
  vFrm: TFrmNegociacaoStatus;
begin
  vFrm := TFrmNegociacaoStatus.Create(nil);
  try
    vFrm.ShowModal;
  finally
    vFrm.Free;
  end;
end;

procedure TFrmPrincipal.MenuSairClick(Sender: TObject);
begin
  Close;
end;

procedure TFrmPrincipal.MenuSobreClick(Sender: TObject);
begin
  ShowMessage(
    'Sistema de Controle de Negociações' + sLineBreak +
    'Desafio Técnico Aliare - Delphi Pleno' + sLineBreak + sLineBreak +
    'Desenvolvido com Delphi VCL, FireDAC, Firebird 2.1 e Testes Unitários DUnitX.'
  );
end;

end.
