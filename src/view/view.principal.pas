unit view.principal;

interface

uses
  Winapi.Windows, Winapi.Messages, System.SysUtils, System.Variants, System.Classes,
  Vcl.Graphics, Vcl.Controls, Vcl.Forms, Vcl.Dialogs, Vcl.Menus, Vcl.ComCtrls,
  Vcl.ExtCtrls, Vcl.StdCtrls, Vcl.Grids, System.Generics.Collections,
  connection.interfaces, connection.firedac, database.migrator,
  repository.interfaces, repository.negociacao, model.negociacao, model.enums;

type
  TFrmPrincipal = class(TForm)
    MainMenu: TMainMenu;
    menuCadastros: TMenuItem;
    menuProdutores: TMenuItem;
    menuDistribuidores: TMenuItem;
    menuProdutos: TMenuItem;
    N1: TMenuItem;
    menuSair: TMenuItem;
    menuNegociacoes: TMenuItem;
    menuManutencaoNegociacao: TMenuItem;
    menuConsultaNegociacoes: TMenuItem;
    menuAjuda: TMenuItem;
    menuSobre: TMenuItem;
    pnlToolbar: TPanel;
    btnNovaNegociacao: TButton;
    btnConsultarNegociacoes: TButton;
    btnProdutores: TButton;
    btnDistribuidores: TButton;
    btnProdutos: TButton;
    StatusBar: TStatusBar;
    TimerStatus: TTimer;
    procedure FormCreate(Sender: TObject);
    procedure TimerStatusTimer(Sender: TObject);
    procedure menuSairClick(Sender: TObject);
    procedure menuProdutoresClick(Sender: TObject);
    procedure menuDistribuidoresClick(Sender: TObject);
    procedure menuProdutosClick(Sender: TObject);
    procedure menuManutencaoNegociacaoClick(Sender: TObject);
    procedure menuConsultaNegociacoesClick(Sender: TObject);
    procedure menuSobreClick(Sender: TObject);
  private
    FConnection: IConnection;
    FNegociacaoRepository: INegociacaoRepository;
    procedure InicializarBanco;
    procedure AtualizarBarraStatus;
  end;

var
  FrmPrincipal: TFrmPrincipal;

implementation

uses
  view.produtor, view.distribuidor, view.produto,
  view.manutencaonegociacao, view.consultanegociacoes;

{$R *.dfm}

procedure TFrmPrincipal.FormCreate(Sender: TObject);
begin
  FConnection := TFireDACConnection.ObterInstancia;
  FNegociacaoRepository := TNegociacaoRepository.Create(FConnection);
  InicializarBanco;
  AtualizarBarraStatus;
end;

procedure TFrmPrincipal.InicializarBanco;
begin
  try
    TDatabaseMigrator.InicializarBase(FConnection);
  except
    on E: Exception do
      ShowMessage('Aviso na inicialização automática da base de dados: ' + E.Message);
  end;
end;

procedure TFrmPrincipal.AtualizarBarraStatus;
begin
  try
    if Assigned(FConnection) and FConnection.IsConnected then
      StatusBar.Panels[1].Text := 'Banco de Dados: Conectado (Firebird 2.1)'
    else
      StatusBar.Panels[1].Text := 'Banco de Dados: Desconectado';
  except
    on E: Exception do
      StatusBar.Panels[1].Text := 'Banco de Dados: ' + E.Message;
  end;
  StatusBar.Panels[2].Text := FormatDateTime('dd/mm/yyyy hh:nn', Now);
end;

procedure TFrmPrincipal.TimerStatusTimer(Sender: TObject);
begin
  StatusBar.Panels[2].Text := FormatDateTime('dd/mm/yyyy hh:nn', Now);
end;

procedure TFrmPrincipal.menuProdutoresClick(Sender: TObject);
var
  Formulario: TFrmProdutor;
begin
  Formulario := TFrmProdutor.Create(Self);
  try
    Formulario.ShowModal;
  finally
    Formulario.Free;
  end;
end;

procedure TFrmPrincipal.menuDistribuidoresClick(Sender: TObject);
var
  Formulario: TFrmDistribuidor;
begin
  Formulario := TFrmDistribuidor.Create(Self);
  try
    Formulario.ShowModal;
  finally
    Formulario.Free;
  end;
end;

procedure TFrmPrincipal.menuProdutosClick(Sender: TObject);
var
  Formulario: TFrmProduto;
begin
  Formulario := TFrmProduto.Create(Self);
  try
    Formulario.ShowModal;
  finally
    Formulario.Free;
  end;
end;

procedure TFrmPrincipal.menuManutencaoNegociacaoClick(Sender: TObject);
var
  Formulario: TFrmManutencaoNegociacao;
begin
  Formulario := TFrmManutencaoNegociacao.Create(Self);
  try
    Formulario.ShowModal;
  finally
    Formulario.Free;
  end;
end;

procedure TFrmPrincipal.menuConsultaNegociacoesClick(Sender: TObject);
var
  Formulario: TFrmConsultaNegociacoes;
begin
  Formulario := TFrmConsultaNegociacoes.Create(Self);
  try
    Formulario.ShowModal;
  finally
    Formulario.Free;
  end;
end;

procedure TFrmPrincipal.menuSobreClick(Sender: TObject);
begin
  ShowMessage(
    'Aliare - Sistema de Controle de Negociações Agrícolas' + sLineBreak +
    'Versão 1.0 - Delphi VCL & Firebird 2.1' + sLineBreak + sLineBreak +
    'Módulos:' + sLineBreak +
    '- Gestão de Produtores e Limites por Distribuidor' + sLineBreak +
    '- Catálogo de Produtos e Insumos' + sLineBreak +
    '- Controle e Bloqueio de Limite de Crédito em Negociações' + sLineBreak +
    '- Fluxo de Aprovação, Conclusão e Cancelamento' + sLineBreak +
    '- Consulta Parametrizada e Emissão de Relatório'
  );
end;

procedure TFrmPrincipal.menuSairClick(Sender: TObject);
begin
  Close;
end;

end.
