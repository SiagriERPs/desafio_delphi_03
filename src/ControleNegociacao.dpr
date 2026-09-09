program ControleNegociacao;

uses
  Vcl.Forms,
  FireDAC.DApt,
  utils.excecoes in 'utils\utils.excecoes.pas',
  utils.formatacao in 'utils\utils.formatacao.pas',
  utils.documentos in 'utils\utils.documentos.pas',
  model.enums in 'model\model.enums.pas',
  model.distribuidor in 'model\model.distribuidor.pas',
  model.produto in 'model\model.produto.pas',
  model.produtorlimite in 'model\model.produtorlimite.pas',
  model.produtor in 'model\model.produtor.pas',
  model.negociacaoitem in 'model\model.negociacaoitem.pas',
  model.negociacao in 'model\model.negociacao.pas',
  connection.interfaces in 'connection\connection.interfaces.pas',
  connection.firedac in 'connection\connection.firedac.pas',
  database.config in 'database\database.config.pas',
  database.migrator in 'database\database.migrator.pas',
  repository.interfaces in 'repository\repository.interfaces.pas',
  repository.base in 'repository\repository.base.pas',
  repository.distribuidor in 'repository\repository.distribuidor.pas',
  repository.produto in 'repository\repository.produto.pas',
  repository.produtor in 'repository\repository.produtor.pas',
  repository.negociacao in 'repository\repository.negociacao.pas',
  service.interfaces in 'service\service.interfaces.pas',
  service.credito in 'service\service.credito.pas',
  service.negociacao in 'service\service.negociacao.pas',
  view.principal in 'view\view.principal.pas' {FrmPrincipal},
  view.distribuidor in 'view\view.distribuidor.pas' {FrmDistribuidor},
  view.produto in 'view\view.produto.pas' {FrmProduto},
  view.produtor in 'view\view.produtor.pas' {FrmProdutor},
  view.manutencaonegociacao in 'view\view.manutencaonegociacao.pas' {FrmManutencaoNegociacao},
  view.consultanegociacoes in 'view\view.consultanegociacoes.pas' {FrmConsultaNegociacoes},
  view.relatorionegociacoes in 'view\view.relatorionegociacoes.pas' {FrmRelatorioNegociacoes};

{$R *.res}

begin
  {$IFDEF DEBUG}
  ReportMemoryLeaksOnShutdown := True;
  {$ENDIF}

  TTratadorExcecaoGlobal.Inicializar;

  Application.Initialize;
  Application.MainFormOnTaskbar := True;
  Application.Title := 'Aliare - Controle de Negociações';
  Application.CreateForm(TFrmPrincipal, FrmPrincipal);
  Application.Run;
end.
