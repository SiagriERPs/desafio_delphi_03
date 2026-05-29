program TesteControleNegociacao;

{ Projeto de teste DUnitX com execucao pelo terminal (cmd). }

{$APPTYPE CONSOLE}

uses
  System.SysUtils,
  DUnitX.TestFramework,
  DUnitX.Loggers.Console,
  Test.Model.Negociacao in 'Test.Model.Negociacao.pas',
  Test.Model.ItemNegociacao in 'Test.Model.ItemNegociacao.pas',
  Test.Service.Negociacao in 'Test.Service.Negociacao.pas',
  Test.uListagemHelper in 'Test.uListagemHelper.pas',
  Test.uConstantes in 'Test.uConstantes.pas',
  Test.uCriptografia in 'Test.uCriptografia.pas',
  Test.Service.Produtor in 'Test.Service.Produtor.pas',
  Mock.RepositorioNegociacao in 'Mocks\Mock.RepositorioNegociacao.pas',
  Mock.RepositorioProdutor in 'Mocks\Mock.RepositorioProdutor.pas',
  Mock.ServicoProdutor in 'Mocks\Mock.ServicoProdutor.pas',
  Mock.Conexao in 'Mocks\Mock.Conexao.pas';

var
  LRunner: ITestRunner;
  LResults: IRunResults;
begin
  TDUnitX.RegisterTestFixture(TTesteNegociacao);
  TDUnitX.RegisterTestFixture(TTesteItemNegociacao);
  TDUnitX.RegisterTestFixture(TTesteServicoNegociacao);
  TDUnitX.RegisterTestFixture(TTesteServicoProdutor);
  TDUnitX.RegisterTestFixture(TTesteListagemAjudante);
  TDUnitX.RegisterTestFixture(TTesteConstantes);
  TDUnitX.RegisterTestFixture(TTesteCriptografia);

  LRunner := TDUnitX.CreateRunner;
  LRunner.UseRTTI := True;
  LRunner.FailsOnNoAsserts := False;
  LRunner.AddLogger(TDUnitXConsoleLogger.Create);

  LResults := LRunner.Execute;

  WriteLn;
  WriteLn(Format(
    'Total: %d | Passed: %d | Failed: %d | Errors: %d | Ignored: %d | AllPassed: %s',
    [LResults.TestCount, LResults.PassCount, LResults.FailureCount,
     LResults.ErrorCount, LResults.IgnoredCount,
     BoolToStr(LResults.AllPassed, True)]));

  if not LResults.AllPassed then
  begin
    WriteLn;
    for var LTestResult in LResults.GetAllTestResults do
      if LTestResult.ResultType in [TTestResultType.Failure, TTestResultType.Error] then
        WriteLn(Format('  %s.%s: %s',
          [LTestResult.Test.Fixture.Name, LTestResult.Test.Name, LTestResult.Message]));
  end;
  WriteLn;
  WriteLn('Pressione ENTER para sair...');
  ReadLn;
end.
