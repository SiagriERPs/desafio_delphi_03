program ControleNegociacao;

{ Programa principal do sistema de controle de negociacao }

uses
  System.SysUtils,
  Vcl.Forms,
  Vcl.ExtCtrls,
  FireDAC.DApt,
  FireDAC.Stan.Def,
  FireDAC.VCLUI.Wait,
  FireDAC.Stan.Async,
  frm.ListagemBase in 'View\frm.ListagemBase.pas',
  frm.Main in 'View\frm.Main.pas' {frmMain},
  frm.Produtor in 'View\frm.Produtor.pas' {frmProdutor},
  frm.EditorProdutor in 'View\frm.EditorProdutor.pas' {frmEditorProdutor},
  frm.Distribuidor in 'View\frm.Distribuidor.pas' {frmDistribuidor},
  frm.EditorDistribuidor in 'View\frm.EditorDistribuidor.pas' {frmEditorDistribuidor},
  frm.Produto in 'View\frm.Produto.pas' {frmProduto},
  frm.EditorProduto in 'View\frm.EditorProduto.pas' {frmEditorProduto},
  frm.Negociacao in 'View\frm.Negociacao.pas' {frmNegociacao},
  frm.EditorNegociacao in 'View\frm.EditorNegociacao.pas' {frmEditorNegociacao},
  frm.ManutencaoNegociacao in 'View\frm.ManutencaoNegociacao.pas' {frmManutencaoNegociacao},
  frm.ConsultaNegociacao in 'View\frm.ConsultaNegociacao.pas' {frmConsultaNegociacao},
  Infra.Connection in 'Infra\Infra.Connection.pas',
  Model.Produtor in 'Model\Model.Produtor.pas',
  Model.Distribuidor in 'Model\Model.Distribuidor.pas',
  Model.Produto in 'Model\Model.Produto.pas',
  Model.Negociacao in 'Model\Model.Negociacao.pas',
  Model.ItemNegociacao in 'Model\Model.ItemNegociacao.pas',
  Repository.Base in 'Repository\Repository.Base.pas',
  Repository.Interfaces in 'Repository\Repository.Interfaces.pas',
  Repository.Produtor in 'Repository\Repository.Produtor.pas',
  Repository.Distribuidor in 'Repository\Repository.Distribuidor.pas',
  Repository.Produto in 'Repository\Repository.Produto.pas',
  Repository.Negociacao in 'Repository\Repository.Negociacao.pas',
    Service.Negociacao in 'Service\Service.Negociacao.pas',
    Service.Produtor in 'Service\Service.Produtor.pas',
    Service.Distribuidor in 'Service\Service.Distribuidor.pas',
    Service.RelatorioNegociacao in 'Service\Service.RelatorioNegociacao.pas',
    uConstantes in 'uConstantes.pas',
    uListagemHelper in 'uListagemHelper.pas',
    uMapeador in 'uMapeador.pas',
    uValidacao in 'uValidacao.pas',
    uAtributosORM in 'uAtributosORM.pas',
    uGeradorConsulta in 'uGeradorConsulta.pas',
    uCriptografia in 'uCriptografia.pas',
    frm.Splash in 'View\frm.Splash.pas' {frmSplash},
    Servico.Migracao in 'Migration\Servico.Migracao.pas';

{$R *.res}

begin
  Application.Initialize;
  Application.MainFormOnTaskbar := True;
  try
    with TfrmSplash.Create(nil) do
    try
      Show;
      Application.ProcessMessages;
      if not ExecutarMigrations then
        Exit;
    finally
      Free;
    end;
    Application.CreateForm(TfrmMain, frmMain);
  except
    on E: Exception do
    begin
      Application.ShowException(E);
      Exit;
    end;
  end;
  Application.Run;
end.
