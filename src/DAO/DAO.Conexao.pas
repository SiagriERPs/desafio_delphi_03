unit DAO.Conexao;

interface

uses
  System.SysUtils,
  System.Classes,
  System.IniFiles,
  System.IOUtils,
  FireDAC.Stan.Intf,
  FireDAC.Stan.Option,
  FireDAC.Stan.Error,
  FireDAC.UI.Intf,
  FireDAC.Phys.Intf,
  FireDAC.Stan.Def,
  FireDAC.Stan.Pool,
  FireDAC.Stan.Async,
  FireDAC.Phys,
  FireDAC.Phys.FB,
  FireDAC.Phys.FBDef,
  FireDAC.VCLUI.Wait,
  FireDAC.Comp.UI,
  FireDAC.Comp.Client,
  FireDAC.DApt,
  Data.DB;

type
  TDAOConexao = class
  private
    class var FInstancia: TDAOConexao;
    FConnection: TFDConnection;
    FDriverLink: TFDPhysFBDriverLink;
    FWaitCursor: TFDGUIxWaitCursor;
    procedure ConfigurarConexao;
  public
    constructor Create;
    destructor Destroy; override;
    class function ObterInstancia: TDAOConexao;
    function Conexao: TFDConnection;
    function CriarQuery: TFDQuery;
    procedure IniciarTransacao;
    procedure ConfirmarTransacao;
    procedure CancelarTransacao;
  end;

implementation

{ TDAOConexao }

constructor TDAOConexao.Create;
begin
  inherited Create;
  FDriverLink := TFDPhysFBDriverLink.Create(nil);
  FWaitCursor := TFDGUIxWaitCursor.Create(nil);
  FConnection := TFDConnection.Create(nil);
  ConfigurarConexao;
end;

destructor TDAOConexao.Destroy;
begin
  if FConnection.Connected then
    FConnection.Connected := False;
  FConnection.Free;
  FWaitCursor.Free;
  FDriverLink.Free;
  inherited Destroy;
end;

class function TDAOConexao.ObterInstancia: TDAOConexao;
begin
  if not Assigned(FInstancia) then
    FInstancia := TDAOConexao.Create;
  Result := FInstancia;
end;

procedure TDAOConexao.ConfigurarConexao;
var
  vIniPath: string;
  vIni: TIniFile;
  vAppPath, vDbPath: string;
  vDriverID, vServer, vUser, vPass, vVendorLib: string;
  vCharSet: string;
  vPort: Integer;
begin
  vAppPath := ExtractFilePath(ParamStr(0));
  vIniPath := TPath.Combine(vAppPath, 'app_config.ini');

  // Valores padrão
  vDriverID := 'FB';
  vServer := '127.0.0.1';
  vPort := 3050;
  vUser := 'SYSDBA';
  vPass := 'masterkey';
  vDbPath := TPath.GetFullPath(TPath.Combine(vAppPath, '..\data\NEGOCIACOES.FDB'));
  vVendorLib := 'C:\Program Files (x86)\Firebird\Firebird_2_1\bin\fbclient.dll';
  vCharSet := 'NONE';

  if FileExists(vIniPath) then
  begin
    vIni := TIniFile.Create(vIniPath);
    try
      vDriverID := vIni.ReadString('DATABASE', 'DriverID', vDriverID);
      vServer := vIni.ReadString('DATABASE', 'Server', vServer);
      vPort := vIni.ReadInteger('DATABASE', 'Port', vPort);
      vUser := vIni.ReadString('DATABASE', 'User_Name', vUser);
      vPass := vIni.ReadString('DATABASE', 'Password', vPass);
      vDbPath := vIni.ReadString('DATABASE', 'Database', vDbPath);
      vVendorLib := vIni.ReadString('DATABASE', 'VendorLib', vVendorLib);
      vCharSet := vIni.ReadString('DATABASE', 'CharacterSet', vCharSet);

      if not TPath.IsPathRooted(vDbPath) then
        vDbPath := TPath.GetFullPath(TPath.Combine(vAppPath, vDbPath));
    finally
      vIni.Free;
    end;
  end;

  if (vVendorLib <> '') and (not FileExists(vVendorLib)) and (not TPath.IsPathRooted(vVendorLib)) then
  begin
    if FileExists('C:\Program Files (x86)\Firebird\Firebird_2_1\bin\fbclient.dll') then
      vVendorLib := 'C:\Program Files (x86)\Firebird\Firebird_2_1\bin\fbclient.dll';
  end;

  if FileExists(vVendorLib) or (vVendorLib = 'fbclient.dll') then
    FDriverLink.VendorLib := vVendorLib;

  FConnection.Params.Clear;
  FConnection.Params.DriverID := vDriverID;
  FConnection.Params.Database := vDbPath;
  FConnection.Params.UserName := vUser;
  FConnection.Params.Password := vPass;
  FConnection.Params.Add('Server=' + vServer);
  FConnection.Params.Add('Port=' + IntToStr(vPort));
  FConnection.Params.Add('Protocol=TCPIP');
  FConnection.Params.Add('CharacterSet=' + vCharSet);
  FConnection.LoginPrompt := False;
end;

function TDAOConexao.Conexao: TFDConnection;
begin
  if not FConnection.Connected then
    FConnection.Connected := True;
  Result := FConnection;
end;

function TDAOConexao.CriarQuery: TFDQuery;
begin
  Result := TFDQuery.Create(nil);
  Result.Connection := Conexao;
end;

procedure TDAOConexao.IniciarTransacao;
begin
  if not Conexao.InTransaction then
    Conexao.StartTransaction;
end;

procedure TDAOConexao.ConfirmarTransacao;
begin
  if Conexao.InTransaction then
    Conexao.Commit;
end;

procedure TDAOConexao.CancelarTransacao;
begin
  if Conexao.InTransaction then
    Conexao.Rollback;
end;

initialization

finalization
  if Assigned(TDAOConexao.FInstancia) then
    FreeAndNil(TDAOConexao.FInstancia);

end.
