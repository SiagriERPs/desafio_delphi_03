unit testes.status;

interface

procedure ExecutarTestesStatus;

implementation

uses
  System.SysUtils, model.negociacao, model.enums;

procedure ExecutarTestesStatus;
var
  Negociacao: TNegociacao;
  ExcecaoCapturada: Boolean;
begin
  WriteLn('--- Status da negociacao ---');

  Negociacao := TNegociacao.Create;
  try
    if Negociacao.Status <> snPendente then
      raise Exception.Create('Status inicial da negociação deve ser PENDENTE!');

    if not Negociacao.PodeAprovar then
      raise Exception.Create('Negociação pendente deve poder ser aprovada!');

    if not Negociacao.PodeCancelar then
      raise Exception.Create('Negociação pendente deve poder ser cancelada!');

    if not Negociacao.PodeConcluir then
      raise Exception.Create('Negociação pendente deve poder ser concluída diretamente!');

    Negociacao.Aprovar;
    if Negociacao.Status <> snAprovada then
      raise Exception.Create('Status deve ser APROVADA após aprovação!');

    if Negociacao.DataAprovacao <= 0 then
      raise Exception.Create('Data de aprovação deve ser preenchida!');

    if not Negociacao.PodeConcluir then
      raise Exception.Create('Negociação aprovada deve poder ser concluída!');

    Negociacao.Concluir;
    if Negociacao.Status <> snConcluida then
      raise Exception.Create('Status deve ser CONCLUIDA após conclusão!');

    if Negociacao.DataConclusao <= 0 then
      raise Exception.Create('Data de conclusão deve ser preenchida!');

    if Negociacao.PodeAprovar or Negociacao.PodeCancelar then
      raise Exception.Create('Negociação concluída não deve poder ser aprovada ou cancelada!');

  finally
    Negociacao.Free;
  end;

  Negociacao := TNegociacao.Create;
  try
    Negociacao.Concluir;
    if (Negociacao.Status <> snConcluida) or (Negociacao.DataConclusao <= 0) then
      raise Exception.Create('Conclusão direta deve registrar status e data de conclusão!');
    if Negociacao.DataAprovacao <> 0 then
      raise Exception.Create('Conclusão direta não deve registrar uma aprovação inexistente!');

    ExcecaoCapturada := False;
    try
      Negociacao.Concluir;
    except
      on E: Exception do
        ExcecaoCapturada := True;
    end;
    if not ExcecaoCapturada then
      raise Exception.Create('Negociação concluída não pode ser concluída novamente!');
  finally
    Negociacao.Free;
  end;

  Negociacao := TNegociacao.Create;
  try
    Negociacao.Cancelar;
    if Negociacao.Status <> snCancelada then
      raise Exception.Create('Status deve ser CANCELADA após cancelamento!');

    if Negociacao.DataCancelamento <= 0 then
      raise Exception.Create('Data de cancelamento deve ser preenchida!');

    if Negociacao.PodeAprovar or Negociacao.PodeConcluir then
      raise Exception.Create('Negociação cancelada não pode ser aprovada ou concluída!');
  finally
    Negociacao.Free;
  end;

  WriteLn('[OK] Status da negociacao');
end;

end.
