unit Conexao;

interface

uses
  FireDAC.Comp.Client;

type
  TConexao = class
  private
    class var FConexao: TFDConnection;
    class function ObterCaminhoBanco: string;
  public
    class function  Instancia: TFDConnection;
    class procedure Conectar;
    class procedure Desconectar;
    class function  Conectado: Boolean;
  end;

implementation

uses
  System.SysUtils,
  Vcl.Forms,
  FireDAC.Stan.Def,
  FireDAC.Stan.Intf,
  FireDAC.Phys.FB,      { Registra o driver Firebird }
  FireDAC.VCLUI.Wait;   { Cursor de espera VCL }

{ TConexao }

class function TConexao.ObterCaminhoBanco: string;
var
  LDir: string;
  I: Integer;
begin
  { Sobe 4 diretorios a partir do executavel, depois entra em Data\data.FDB }
  LDir := ExcludeTrailingPathDelimiter(ExtractFilePath(Application.ExeName));
  for I := 1 to 3 do
    LDir := ExcludeTrailingPathDelimiter(ExtractFilePath(LDir));
  Result := IncludeTrailingPathDelimiter(LDir) + 'data\DATA.FDB';
end;

class function TConexao.Instancia: TFDConnection;
begin
  if not Assigned(FConexao) then
    FConexao := TFDConnection.Create(nil);
  Result := FConexao;
end;

class procedure TConexao.Conectar;
begin
  with Instancia do
  begin
    Close;
    Params.Clear;
    Params.Add('DriverID=FB');
    Params.Add('Database='     + ObterCaminhoBanco);
    Params.Add('User_Name=SYSDBA');
    Params.Add('Password=masterkey');
    Params.Add('CharacterSet=UTF8');
    LoginPrompt := False;
    Open;
  end;
end;

class procedure TConexao.Desconectar;
begin
  if Assigned(FConexao) then
    FConexao.Close;
end;

class function TConexao.Conectado: Boolean;
begin
  Result := Assigned(FConexao) and FConexao.Connected;
end;

initialization

finalization
  if Assigned(TConexao.FConexao) then
    FreeAndNil(TConexao.FConexao);

end.
