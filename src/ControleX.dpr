program ControleX;

uses
  Vcl.Forms,
  uMainForm in 'View\uMainForm.pas' {frmMain},
  uProdutorForm in 'View\uProdutorForm.pas' {frmProdutor},
  uProdutorEdicaoForm in 'View\uProdutorEdicaoForm.pas' {frmProdutorEdicao},
  uDistribuidorForm in 'View\uDistribuidorForm.pas' {frmDistribuidor},
  uDistribuidorEdicaoForm in 'View\uDistribuidorEdicaoForm.pas' {frmDistribuidorEdicao},
  uProdutoForm in 'View\uProdutoForm.pas' {frmProduto},
  uProdutoEdicaoForm in 'View\uProdutoEdicaoForm.pas' {frmProdutoEdicao},
  uNegociacaoEdicaoForm in 'View\uNegociacaoEdicaoForm.pas' {frmNegociacaoEdicao},
  uConsultaNegociacaoForm in 'View\uConsultaNegociacaoForm.pas' {frmConsultaNegociacao},
  uRelatorioPreviewForm in 'View\uRelatorioPreviewForm.pas' {frmRelatorioPreview},
  uProdutor in 'Model\uProdutor.pas',
  uDistribuidor in 'Model\uDistribuidor.pas',
  uProduto in 'Model\uProduto.pas',
  uLimiteCredito in 'Model\uLimiteCredito.pas',
  uNegociacao in 'Model\uNegociacao.pas',
  uNegociacaoItem in 'Model\uNegociacaoItem.pas',
  uNegociacaoResumo in 'Model\uNegociacaoResumo.pas',
  uStatusNegociacao in 'Model\uStatusNegociacao.pas',
  uValidadores in 'Common\uValidadores.pas',
  uNegociacaoExceptions in 'Common\uNegociacaoExceptions.pas',
  uConexao in 'Common\uConexao.pas',
  uProdutorRepository in 'Data\uProdutorRepository.pas',
  uDistribuidorRepository in 'Data\uDistribuidorRepository.pas',
  uProdutoRepository in 'Data\uProdutoRepository.pas',
  uLimiteCreditoRepository in 'Data\uLimiteCreditoRepository.pas',
  uNegociacaoRepository in 'Data\uNegociacaoRepository.pas',
  uNegociacaoService in 'Business\uNegociacaoService.pas',
  uProdutorService in 'Business\uProdutorService.pas',
  uDistribuidorService in 'Business\uDistribuidorService.pas',
  uProdutoService in 'Business\uProdutoService.pas';

{$R *.res}

begin
  Application.Initialize;
  Application.MainFormOnTaskbar := True;
  Application.Title := 'ControleX - Controle de Negociação';
  Application.CreateForm(TfrmMain, frmMain);
  Application.Run;
end.
