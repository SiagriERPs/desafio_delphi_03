program ControleNegociacoes;

uses
  Vcl.Forms,
  DAO.Conexao in 'DAO\DAO.Conexao.pas',
  Model.Entidade.Produtor in 'Model\Entidades\Model.Entidade.Produtor.pas',
  Model.Entidade.Distribuidor in 'Model\Entidades\Model.Entidade.Distribuidor.pas',
  Model.Entidade.Produto in 'Model\Entidades\Model.Entidade.Produto.pas',
  Model.Entidade.Negociacao in 'Model\Entidades\Model.Entidade.Negociacao.pas',
  Model.Entidade.NegociacaoItem in 'Model\Entidades\Model.Entidade.NegociacaoItem.pas',
  Model.Entidade.ProdutorLimite in 'Model\Entidades\Model.Entidade.ProdutorLimite.pas',
  Model.Repository.Interfaces in 'Model\Repository\Model.Repository.Interfaces.pas',
  Model.Repository.Produtor in 'Model\Repository\Model.Repository.Produtor.pas',
  Model.Repository.Distribuidor in 'Model\Repository\Model.Repository.Distribuidor.pas',
  Model.Repository.Produto in 'Model\Repository\Model.Repository.Produto.pas',
  Model.Repository.Negociacao in 'Model\Repository\Model.Repository.Negociacao.pas',
  Model.Service.Validadores in 'Model\Service\Model.Service.Validadores.pas',
  Model.Service.Credito in 'Model\Service\Model.Service.Credito.pas',
  Model.Service.Negociacao in 'Model\Service\Model.Service.Negociacao.pas',
  Controller.Produtor in 'Controller\Controller.Produtor.pas',
  Controller.Distribuidor in 'Controller\Controller.Distribuidor.pas',
  Controller.Produto in 'Controller\Controller.Produto.pas',
  Controller.Negociacao in 'Controller\Controller.Negociacao.pas',
  View.BaseCadastro in 'View\View.BaseCadastro.pas' {FrmBaseCadastro},
  View.Produtor in 'View\View.Produtor.pas' {FrmProdutor},
  View.Distribuidor in 'View\View.Distribuidor.pas' {FrmDistribuidor},
  View.Produto in 'View\View.Produto.pas' {FrmProduto},
  View.NegociacaoManutencao in 'View\View.NegociacaoManutencao.pas' {FrmNegociacaoManutencao},
  View.NegociacaoStatus in 'View\View.NegociacaoStatus.pas' {FrmNegociacaoStatus},
  View.ConsultaNegociacoes in 'View\View.ConsultaNegociacoes.pas' {FrmConsultaNegociacoes},
  View.RelatorioNegociacoes in 'View\View.RelatorioNegociacoes.pas' {FrmRelatorioNegociacoes},
  View.Principal in 'View\View.Principal.pas' {FrmPrincipal};

{$R *.res}

begin
  Application.Initialize;
  Application.MainFormOnTaskbar := True;
  Application.Title := 'Controle de Negociações - Aliare';
  Application.CreateForm(TFrmPrincipal, FrmPrincipal);
  Application.Run;
end.
