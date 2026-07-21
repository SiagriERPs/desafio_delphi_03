program ControleXTests;

{$APPTYPE CONSOLE}
{$STRONGLINKTYPES ON}

uses
  System.SysUtils,
  DUnitX.Loggers.Console,
  DUnitX.TestFramework,
  uFakeRepositories in 'uFakeRepositories.pas',
  uNegociacaoServiceTests in 'uNegociacaoServiceTests.pas',
  uValidadoresTests in 'uValidadoresTests.pas',
  uNegociacaoService in '..\Business\uNegociacaoService.pas',
  uNegociacaoExceptions in '..\Common\uNegociacaoExceptions.pas',
  uValidadores in '..\Common\uValidadores.pas',
  uNegociacao in '..\Model\uNegociacao.pas',
  uNegociacaoItem in '..\Model\uNegociacaoItem.pas',
  uNegociacaoResumo in '..\Model\uNegociacaoResumo.pas',
  uStatusNegociacao in '..\Model\uStatusNegociacao.pas',
  uLimiteCredito in '..\Model\uLimiteCredito.pas',
  uNegociacaoRepository in '..\Data\uNegociacaoRepository.pas',
  uLimiteCreditoRepository in '..\Data\uLimiteCreditoRepository.pas';

var
  runner: ITestRunner;
  results: IRunResults;
  logger: ITestLogger;

begin
  ReportMemoryLeaksOnShutdown := True;
  try
    runner := TDUnitX.CreateRunner;
    runner.UseRTTI := True;

    logger := TDUnitXConsoleLogger.Create(True);
    runner.AddLogger(logger);

    results := runner.Execute;

    if not results.AllPassed then
      System.ExitCode := 1;

    {$IFNDEF CI}
    Write('Concluído. Pressione <Enter> para sair.');
    Readln;
    {$ENDIF}
  except
    on E: Exception do
      Writeln(E.ClassName, ': ', E.Message);
  end;
end.
