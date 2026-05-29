program SistemaNegociacoes;

uses
  Vcl.Forms,
  Main in 'Main.pas' {Form1},
  Produtor in 'Produtor.pas',
  Distribuidor in 'Distribuidor.pas',
  Credito in 'Credito.pas',
  Negociacao in 'Negociacao.pas',
  GerenciadorDeSQL in 'GerenciadorDeSQL.pas',
  Produto in 'Produto.pas',
  FrmCadastroProduto in 'FrmCadastroProduto.pas' {FrmCadastroProduto},
  Conexao in 'Conexao.pas',
  frmCadDistribuidor in 'frmCadDistribuidor.pas' {frmCadDistribuidor},
  frmCadProdutor in 'frmCadProdutor.pas' {frmCadProdutor},
  frmNegociacao in 'frmNegociacao.pas' {frmNegociacao},
  frmNegociacaoStatus in 'frmNegociacaoStatus.pas' {frmNegociacaoStatus},
  frmConsultaNegociacao in 'frmConsultaNegociacao.pas' {frmConsultaNegociacao},
  frmRelatorioNegociacoes in 'frmRelatorioNegociacoes.pas' {frmRelatorioNegociacoes};

{$R *.res}

begin
  Application.Initialize;
  Application.MainFormOnTaskbar := True;
  Application.CreateForm(TForm1, Form1);
  Application.Run;
end.
