program ControleNegociacaoTests;

{$APPTYPE CONSOLE}

uses
  System.SysUtils,
  FireDAC.DApt,
  utils.excecoes in '..\src\utils\utils.excecoes.pas',
  utils.formatacao in '..\src\utils\utils.formatacao.pas',
  utils.documentos in '..\src\utils\utils.documentos.pas',
  model.enums in '..\src\model\model.enums.pas',
  model.distribuidor in '..\src\model\model.distribuidor.pas',
  model.produto in '..\src\model\model.produto.pas',
  model.produtorlimite in '..\src\model\model.produtorlimite.pas',
  model.produtor in '..\src\model\model.produtor.pas',
  model.negociacaoitem in '..\src\model\model.negociacaoitem.pas',
  model.negociacao in '..\src\model\model.negociacao.pas',
  connection.interfaces in '..\src\connection\connection.interfaces.pas',
  connection.firedac in '..\src\connection\connection.firedac.pas',
  database.config in '..\src\database\database.config.pas',
  database.migrator in '..\src\database\database.migrator.pas',
  repository.interfaces in '..\src\repository\repository.interfaces.pas',
  repository.base in '..\src\repository\repository.base.pas',
  repository.distribuidor in '..\src\repository\repository.distribuidor.pas',
  repository.produto in '..\src\repository\repository.produto.pas',
  repository.produtor in '..\src\repository\repository.produtor.pas',
  repository.negociacao in '..\src\repository\repository.negociacao.pas',
  service.interfaces in '..\src\service\service.interfaces.pas',
  service.credito in '..\src\service\service.credito.pas',
  service.negociacao in '..\src\service\service.negociacao.pas',
  testes.documentos in 'testes.documentos.pas',
  testes.status in 'testes.status.pas',
  testes.calculos in 'testes.calculos.pas',
  testes.credito in 'testes.credito.pas';

begin
  {$IFDEF DEBUG}
  ReportMemoryLeaksOnShutdown := True;
  {$ENDIF}

  try
    WriteLn('--- Iniciando Testes ---');

    ExecutarTestesDocumentos;
    ExecutarTestesStatus;
    ExecutarTestesCalculos;
    ExecutarTestesCredito;

    WriteLn('--- Testes Concluidos ---');
  except
    on E: Exception do
    begin
      WriteLn('FALHA: ' + E.ClassName + ': ' + E.Message);
      ExitCode := 1;
    end;
  end;

  if not FindCmdLineSwitch('nowait') and not FindCmdLineSwitch('batch') then
  begin
    WriteLn;
    WriteLn('Pressione ENTER para fechar o console...');
    ReadLn;
  end;
end.
