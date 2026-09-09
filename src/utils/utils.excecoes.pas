unit utils.excecoes;

interface

uses
  System.SysUtils, System.Classes, System.UITypes, Vcl.Forms, Vcl.Dialogs;

type
  TTratadorExcecaoGlobal = class
  private
    class procedure GravarLog(const AClasse, AMensagem: string);
  public
    class procedure TratarExcecao(Sender: TObject; E: Exception);
    class function ObterMensagemAmigavel(E: Exception): string; static;
    class procedure Inicializar;
  end;

implementation

uses
  FireDAC.Stan.Error, Data.DB;

{ TTratadorExcecaoGlobal }

class procedure TTratadorExcecaoGlobal.Inicializar;
begin
  Application.OnException := TTratadorExcecaoGlobal.TratarExcecao;
end;

class function TTratadorExcecaoGlobal.ObterMensagemAmigavel(E: Exception): string;
var
  MsgUpper: string;
begin
  if not Assigned(E) then
    Exit('');

  MsgUpper := UpperCase(E.Message);

  if (Pos('FOREIGN KEY', MsgUpper) > 0) or (Pos('FOREIGN_KEY', MsgUpper) > 0) then
  begin
    if (Pos('FK_NI_PRODUTO', MsgUpper) > 0) or (Pos('FK_ITEM_PRODUTO', MsgUpper) > 0) then
      Exit('Não é possível excluir este produto pois ele já está vinculado a negociações no sistema.');
    if Pos('FK_NEG_DISTRIBUIDOR', MsgUpper) > 0 then
      Exit('Não é possível excluir este distribuidor pois ele possui negociações vinculadas no sistema.');
    if Pos('FK_NEG_PRODUTOR', MsgUpper) > 0 then
      Exit('Não é possível excluir este produtor pois ele possui negociações vinculadas no sistema.');
    if Pos('FK_PDL_DISTRIBUIDOR', MsgUpper) > 0 then
      Exit('Não é possível excluir este distribuidor pois há limites de crédito vinculados a ele.');
    if Pos('FK_PDL_PRODUTOR', MsgUpper) > 0 then
      Exit('Não é possível excluir este produtor pois há limites de crédito vinculados a ele.');
    if (Pos('FK_NI_NEGOCIACAO', MsgUpper) > 0) or (Pos('FK_ITEM_NEGOCIACAO', MsgUpper) > 0) then
      Exit('Não é possível excluir esta negociação pois ela possui itens vinculados.');
    if Pos('NEGOCIACAO_ITEM', MsgUpper) > 0 then
      Exit('Não é possível excluir este registro pois ele possui itens de negociação vinculados.');

    Exit('Não é possível excluir este registro pois existem outros dados vinculados a ele no sistema.');
  end;

  if (Pos('UNIQUE KEY', MsgUpper) > 0) or (Pos('PRIMARY OR UNIQUE', MsgUpper) > 0) then
  begin
    if Pos('UNQ_DISTRIBUIDOR_CNPJ', MsgUpper) > 0 then
      Exit('Já existe um distribuidor cadastrado com este CNPJ.');
    if Pos('UNQ_PRODUTOR_CPF_CNPJ', MsgUpper) > 0 then
      Exit('Já existe um produtor cadastrado com este CPF/CNPJ.');
    if Pos('UNQ_PROD_DIST', MsgUpper) > 0 then
      Exit('Já existe um limite de crédito configurado para este produtor e distribuidor.');

    Exit('Não foi possível gravar: já existe outro registro com os mesmos dados identificadores.');
  end;

  if (Pos('NOT NULL', MsgUpper) > 0) or (Pos('CANNOT BE NULL', MsgUpper) > 0) then
    Exit('Não foi possível gravar: preencha todos os campos obrigatórios.');

  if (Pos('DEADLOCK', MsgUpper) > 0) or (Pos('LOCK CONFLICT', MsgUpper) > 0) then
    Exit('O registro está em uso por outro processo. Tente novamente em instantes.');

  if Pos('CANNOT LOAD VENDOR LIBRARY', MsgUpper) > 0 then
    Exit('Erro ao carregar a biblioteca do Firebird (fbclient.dll). Verifique se o aplicativo foi compilado em 32-bit (Win32).');

  if (Pos('UNABLE TO COMPLETE NETWORK REQUEST', MsgUpper) > 0) or (Pos('FAILED TO ESTABLISH A CONNECTION', MsgUpper) > 0) then
    Exit('Não foi possível conectar ao banco de dados Firebird. Verifique se o serviço está em execução.');

  Result := E.Message;
end;

class procedure TTratadorExcecaoGlobal.GravarLog(const AClasse, AMensagem: string);
var
  CaminhoLog: string;
  Linha: string;
  Arquivo: TextFile;
begin
  try
    CaminhoLog := ExtractFilePath(Application.ExeName) + 'erros.log';
    Linha := Format('[%s] [%s] %s', [FormatDateTime('yyyy-mm-dd hh:nn:ss', Now), AClasse, AMensagem]);

    AssignFile(Arquivo, CaminhoLog);
    if FileExists(CaminhoLog) then
      Append(Arquivo)
    else
      Rewrite(Arquivo);

    WriteLn(Arquivo, Linha);
  finally
    CloseFile(Arquivo);
  end;
end;

class procedure TTratadorExcecaoGlobal.TratarExcecao(Sender: TObject; E: Exception);
var
  MensagemAmigavel: string;
begin
  GravarLog(E.ClassName, E.Message);

  MensagemAmigavel := ObterMensagemAmigavel(E);
  if MensagemAmigavel <> E.Message then
  begin
    MessageDlg(MensagemAmigavel, mtWarning, [mbOK], 0);
    Exit;
  end;

  if E is EFDDBEngineException then
  begin
    MessageDlg('Ocorreu um erro na comunicação com o banco de dados.' + sLineBreak + sLineBreak +
      'Detalhes: ' + E.Message, mtError, [mbOK], 0);
  end
  else if E is EDatabaseError then
  begin
    MessageDlg('Erro de dados ou integridade do sistema.' + sLineBreak + sLineBreak +
      'Detalhes: ' + E.Message, mtError, [mbOK], 0);
  end
  else if (Pos('crédito', LowerCase(E.Message)) > 0) or (Pos('limite', LowerCase(E.Message)) > 0) then
  begin
    MessageDlg(E.Message, mtWarning, [mbOK], 0);
  end
  else
  begin
    MessageDlg('Atenção: ' + E.Message, mtWarning, [mbOK], 0);
  end;
end;

end.
