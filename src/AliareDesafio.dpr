program AliareDesafio;

uses
  Vcl.Forms,
  uFrmMenuPrincipal in 'view\uFrmMenuPrincipal.pas' {frmDesafioAliate},
  uProduto in 'model\uProduto.pas',
  uDistribuidor in 'model\uDistribuidor.pas',
  uProdutor in 'model\uProdutor.pas',
  uFrmCadastroPadrao in 'view\uFrmCadastroPadrao.pas' {frmCadastroPadrao},
  uFrmCadastroProdutos in 'view\uFrmCadastroProdutos.pas' {frmCadastroProdutos},
  uDMConexao in 'datamodule\uDMConexao.pas' {DMConexao: TDataModule},
  uControllerBase in 'controller\uControllerBase.pas',
  uControllerProduto in 'controller\uControllerProduto.pas',
  uFrmCadastroDistribuidores in 'view\uFrmCadastroDistribuidores.pas' {frmCadastroDistribuidores},
  uControllerDistribuidor in 'controller\uControllerDistribuidor.pas',
  uLibGeral in 'utils\uLibGeral.pas',
  uFrmCadastroProdutores in 'view\uFrmCadastroProdutores.pas' {frmCadastroProdutores},
  uControllerProdutor in 'controller\uControllerProdutor.pas',
  uProdutorDistribuidores in 'model\uProdutorDistribuidores.pas',
  uControllerProdutorDistribuidor in 'controller\uControllerProdutorDistribuidor.pas',
  uFrmRelacProdutorDistribuidores in 'view\uFrmRelacProdutorDistribuidores.pas' {frmRelacProdutorDistribuidores},
  uNegociacao in 'model\uNegociacao.pas',
  uControllerNegociacao in 'controller\uControllerNegociacao.pas',
  uFrmNegociacoes in 'view\uFrmNegociacoes.pas' {frmNegociacoesContratos},
  uProdutosNegocicacaoItems in 'model\uProdutosNegocicacaoItems.pas',
  uControllerProdutosNegociacaoItems in 'controller\uControllerProdutosNegociacaoItems.pas',
  ufrmAlterarStatusContrato in 'view\ufrmAlterarStatusContrato.pas' {frmAlterarStatusContrato},
  ufrmConsultaContratos in 'view\ufrmConsultaContratos.pas' {frmConsultaContratos};

{$R *.res}

begin
  ReportMemoryLeaksOnShutdown := true;
  Application.Initialize;
  Application.MainFormOnTaskbar := True;
  Application.CreateForm(TfrmDesafioAliate, frmDesafioAliate);
  Application.Run;
end.
