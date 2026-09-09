unit connection.firedac;

interface

uses
  System.SysUtils, System.Classes, System.IOUtils,
  FireDAC.Stan.Intf, FireDAC.Stan.Option, FireDAC.Stan.Error,
  FireDAC.UI.Intf, FireDAC.Phys.Intf, FireDAC.Stan.Def, FireDAC.Stan.Pool,
  FireDAC.Stan.Async, FireDAC.Phys, FireDAC.Phys.FB, FireDAC.Phys.FBDef,
  FireDAC.VCLUI.Wait, FireDAC.Comp.UI, FireDAC.Comp.Client, FireDAC.DApt, Data.DB,
  connection.interfaces, database.config;

type
  TFireDACConnection = class(TInterfacedObject, IConnection)
  private
    FFDConnection: TFDConnection;
    FFDTransaction: TFDTransaction;
    FFDDriverLink: TFDPhysFBDriverLink;
    FFDWaitCursor: TFDGUIxWaitCursor;
    FConfiguracaoBanco: TDatabaseConfig;
    procedure ConfigurarParametros;
    procedure RemoverParametro(const ANome: string);
  public
    constructor Create;
    destructor Destroy; override;

    function Connect: Boolean;
    procedure Disconnect;
    function IsConnected: Boolean;
    procedure StartTransaction;
    procedure Commit;
    procedure Rollback;
    function InTransaction: Boolean;
    function CreateQuery: TFDQuery;
    function GetFDConnection: TFDConnection;

    class function ObterInstancia: IConnection; static;
  end;

implementation

var
  FInstanciaUnica: IConnection = nil;

{ TFireDACConnection }

constructor TFireDACConnection.Create;
begin
  inherited Create;
  FConfiguracaoBanco := TDatabaseConfig.Create;

  FFDDriverLink := TFDPhysFBDriverLink.Create(nil);
  FFDWaitCursor := TFDGUIxWaitCursor.Create(nil);
  FFDWaitCursor.Provider := 'Forms';

  FFDConnection := TFDConnection.Create(nil);
  FFDConnection.LoginPrompt := False;

  FFDTransaction := TFDTransaction.Create(nil);
  FFDTransaction.Connection := FFDConnection;
  FFDConnection.Transaction := FFDTransaction;

  ConfigurarParametros;
end;

destructor TFireDACConnection.Destroy;
begin
  Disconnect;
  FFDTransaction.Free;
  FFDConnection.Free;
  FFDWaitCursor.Free;
  FFDDriverLink.Free;
  FConfiguracaoBanco.Free;
  inherited Destroy;
end;

procedure TFireDACConnection.RemoverParametro(const ANome: string);
var
  IndiceParametro: Integer;
begin
  if Assigned(FFDConnection) and Assigned(FFDConnection.Params) then
  begin
    IndiceParametro := FFDConnection.Params.IndexOfName(ANome);
    if IndiceParametro >= 0 then
      FFDConnection.Params.Delete(IndiceParametro);
  end;
end;

procedure TFireDACConnection.ConfigurarParametros;
var
  CaminhoAbsoluto, PastaBanco, CaminhoBiblioteca: string;
begin
  FConfiguracaoBanco.CarregarOuCriarPadrao;

  // Garante que o caminho seja rigorosamente absoluto em disco
  CaminhoAbsoluto := FConfiguracaoBanco.Database;
  if not TPath.IsPathRooted(CaminhoAbsoluto) then
    CaminhoAbsoluto := TPath.GetFullPath(TPath.Combine(ExtractFilePath(ParamStr(0)), CaminhoAbsoluto));

  // Garante que a pasta destino (ex: data\) existe no sistema de arquivos
  PastaBanco := ExtractFilePath(CaminhoAbsoluto);
  if (PastaBanco <> '') and not DirectoryExists(PastaBanco) then
    ForceDirectories(PastaBanco);

  FFDConnection.Params.Clear;
  FFDConnection.Params.DriverID := 'FB';
  // Envia sempre o caminho absoluto para que o servico Firebird nao tente resolver em C:\Windows\System32
  FFDConnection.Params.Database := CaminhoAbsoluto;
  FFDConnection.Params.UserName := FConfiguracaoBanco.UserName;
  FFDConnection.Params.Password := FConfiguracaoBanco.Password;
  FFDConnection.Params.Values['CharacterSet'] := FConfiguracaoBanco.CharacterSet;
  FFDConnection.Params.Values['Server'] := FConfiguracaoBanco.Server;
  if FConfiguracaoBanco.Port <> '' then
    FFDConnection.Params.Values['Port'] := FConfiguracaoBanco.Port;

  // Se o arquivo .FDB ainda nao existe no disco, instrui o Firebird a cria-lo
  if not FileExists(CaminhoAbsoluto) then
  begin
    FFDConnection.Params.Values['CreateDatabase'] := 'Yes';
    FFDConnection.Params.Values['PageSize'] := '8192';
  end
  else
  begin
    RemoverParametro('CreateDatabase');
    RemoverParametro('PageSize');
  end;

  // Localizacao da fbclient.dll
  if (FConfiguracaoBanco.VendorLib <> '') and FileExists(FConfiguracaoBanco.VendorLib) then
    FFDDriverLink.VendorLib := FConfiguracaoBanco.VendorLib
  else
  begin
    CaminhoBiblioteca := ExtractFilePath(ParamStr(0)) + 'fbclient.dll';
    if FileExists(CaminhoBiblioteca) then
      FFDDriverLink.VendorLib := CaminhoBiblioteca
    else if FileExists('C:\Program Files (x86)\Firebird\Firebird_2_1\bin\fbclient.dll') then
      FFDDriverLink.VendorLib := 'C:\Program Files (x86)\Firebird\Firebird_2_1\bin\fbclient.dll'
    else if FileExists('C:\Program Files\Firebird\Firebird_2_1\bin\fbclient.dll') then
      FFDDriverLink.VendorLib := 'C:\Program Files\Firebird\Firebird_2_1\bin\fbclient.dll';
  end;
end;

function TFireDACConnection.Connect: Boolean;
begin
  try
    if not FFDConnection.Connected then
    begin
      ConfigurarParametros;
      FFDConnection.Connected := True;

      // Importante: remove CreateDatabase apos conectar para nao dar conflito em reconexoes futuras
      RemoverParametro('CreateDatabase');
      RemoverParametro('PageSize');
    end;
    Result := True;
  except
    on E: Exception do
      raise Exception.CreateFmt('Erro ao conectar ao banco de dados (%s): %s',
        [FFDConnection.Params.Database, E.Message]);
  end;
end;

procedure TFireDACConnection.Disconnect;
begin
  if Assigned(FFDConnection) and FFDConnection.Connected then
    FFDConnection.Connected := False;
end;

function TFireDACConnection.IsConnected: Boolean;
begin
  Result := Assigned(FFDConnection) and FFDConnection.Connected;
end;

procedure TFireDACConnection.StartTransaction;
begin
  Connect;
  if not FFDConnection.InTransaction then
    FFDConnection.StartTransaction;
end;

procedure TFireDACConnection.Commit;
begin
  if FFDConnection.InTransaction then
    FFDConnection.Commit;
end;

procedure TFireDACConnection.Rollback;
begin
  if FFDConnection.InTransaction then
    FFDConnection.Rollback;
end;

function TFireDACConnection.InTransaction: Boolean;
begin
  Result := Assigned(FFDConnection) and FFDConnection.InTransaction;
end;

function TFireDACConnection.CreateQuery: TFDQuery;
begin
  Connect;
  Result := TFDQuery.Create(nil);
  Result.Connection := FFDConnection;
end;

function TFireDACConnection.GetFDConnection: TFDConnection;
begin
  Connect;
  Result := FFDConnection;
end;

class function TFireDACConnection.ObterInstancia: IConnection;
begin
  if not Assigned(FInstanciaUnica) then
    FInstanciaUnica := TFireDACConnection.Create;
  Result := FInstanciaUnica;
end;

initialization

finalization
  FInstanciaUnica := nil;

end.
