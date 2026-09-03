program ControleNegociacoesTests;

{$IFNDEF TESTINSIGHT}
{$APPTYPE CONSOLE}
{$ENDIF}
{$STRONGLINKTYPES ON}
uses
  System.SysUtils,
  {$IFDEF TESTINSIGHT}
  TestInsight.DUnitX,
  {$ENDIF }
  DUnitX.Loggers.Console,
  DUnitX.Loggers.Xml.NUnit,
  DUnitX.TestFramework,
  Model.Entidade.Produtor in 'Model\Entidades\Model.Entidade.Produtor.pas',
  Model.Entidade.Distribuidor in 'Model\Entidades\Model.Entidade.Distribuidor.pas',
  Model.Entidade.Produto in 'Model\Entidades\Model.Entidade.Produto.pas',
  Model.Entidade.Negociacao in 'Model\Entidades\Model.Entidade.Negociacao.pas',
  Model.Entidade.NegociacaoItem in 'Model\Entidades\Model.Entidade.NegociacaoItem.pas',
  Model.Entidade.ProdutorLimite in 'Model\Entidades\Model.Entidade.ProdutorLimite.pas',
  Model.Repository.Interfaces in 'Model\Repository\Model.Repository.Interfaces.pas',
  Model.Service.Validadores in 'Model\Service\Model.Service.Validadores.pas',
  Model.Service.Credito in 'Model\Service\Model.Service.Credito.pas',
  Model.Service.Negociacao in 'Model\Service\Model.Service.Negociacao.pas',
  Test.Mocks in 'Test\Test.Mocks.pas',
  Test.CreditoService in 'Test\Test.CreditoService.pas',
  Test.StatusNegociacao in 'Test\Test.StatusNegociacao.pas',
  Test.Validadores in 'Test\Test.Validadores.pas';

var
  runner: ITestRunner;
  results: IRunResults;
  logger: ITestLogger;
  nunitLogger: ITestLogger;
begin
{$IFDEF TESTINSIGHT}
  TestInsight.DUnitX.RunRegisteredTests;
  exit;
{$ENDIF}
  try
    // Verifica parâmetros da linha de comando
    Writeln('=====================================================');
    Writeln(' EXECUTANDO SUITE DE TESTES UNITARIOS - ALIARE');
    Writeln('=====================================================');

    runner := TDUnitX.CreateRunner;
    runner.UseRTTI := True;

    logger := TDUnitXConsoleLogger.Create(True);
    runner.AddLogger(logger);

    nunitLogger := TDUnitXXMLNUnitFileLogger.Create(TDUnitX.Options.XMLOutputFile);
    runner.AddLogger(nunitLogger);

    runner.FailsOnNoAsserts := False;

    results := runner.Execute;
    if not results.AllPassed then
      System.ExitCode := EXIT_ERRORS;

    {$IFNDEF CI}
    if TDUnitX.Options.ExitBehavior = TDUnitXExitBehavior.Pause then
    begin
      System.Write('Pressione <Enter> para sair...');
      System.Readln;
    end;
    {$ENDIF}
  except
    on E: Exception do
      System.Writeln(E.ClassName, ': ', E.Message);
  end;
end.
