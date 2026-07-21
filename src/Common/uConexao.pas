unit uConexao;

interface

uses
  FireDAC.Comp.Client;

function Conexao: TFDConnection;
function CaminhoBancoDados: string;

implementation

uses
  System.SysUtils, System.IOUtils, FireDAC.Phys.FB, FireDAC.Phys.FBDef, FireDAC.Stan.Intf,
  FireDAC.Stan.Option, FireDAC.Stan.Error, FireDAC.Stan.Def, FireDAC.Stan.Pool,
  FireDAC.Stan.Async, FireDAC.Phys, FireDAC.Phys.Intf, FireDAC.UI.Intf, FireDAC.VCLUI.Wait,
  FireDAC.DApt;

var
  GConexao: TFDConnection;

function CaminhoBancoDados: string;
begin
  Result := TPath.GetFullPath(
    TPath.Combine(ExtractFilePath(ParamStr(0)), '..' + PathDelim + 'data' + PathDelim + 'CONTROLEX_DB'));
end;

function Conexao: TFDConnection;
begin
  if GConexao = nil then
  begin
    GConexao := TFDConnection.Create(nil);
    GConexao.Params.Clear;
    GConexao.Params.Add('DriverID=FB');
    GConexao.Params.Add('Protocol=Local');
    GConexao.Params.Add('Database=' + CaminhoBancoDados);
    GConexao.Params.Add('User_Name=SYSDBA');
    GConexao.Params.Add('Password=masterkey');
    GConexao.Params.Add('CharacterSet=UTF8');
    GConexao.LoginPrompt := False;
  end;

  if not GConexao.Connected then
    GConexao.Connected := True;

  Result := GConexao;
end;

initialization

finalization
  FreeAndNil(GConexao);

end.
