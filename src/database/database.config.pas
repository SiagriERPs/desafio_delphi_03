unit database.config;

interface

uses
  System.SysUtils, System.Classes, System.IniFiles, System.IOUtils;

type
  TDatabaseConfig = class
  private
    FServer: string;
    FPort: string;
    FDatabase: string;
    FUserName: string;
    FPassword: string;
    FVendorLib: string;
    FCharacterSet: string;
    FConfigFilePath: string;
    function ObterCaminhoBancoPadrao: string;
    function ResolverCaminhoAbsoluto(const ACaminho: string): string;
  public
    constructor Create;
    procedure CarregarOuCriarPadrao;
    procedure Salvar;

    property Server: string read FServer write FServer;
    property Port: string read FPort write FPort;
    property Database: string read FDatabase write FDatabase;
    property UserName: string read FUserName write FUserName;
    property Password: string read FPassword write FPassword;
    property VendorLib: string read FVendorLib write FVendorLib;
    property CharacterSet: string read FCharacterSet write FCharacterSet;
    property ConfigFilePath: string read FConfigFilePath;
  end;

implementation

{ TDatabaseConfig }

constructor TDatabaseConfig.Create;
begin
  inherited Create;
  FConfigFilePath := ExtractFilePath(ParamStr(0)) + 'config.ini';
  CarregarOuCriarPadrao;
end;

function TDatabaseConfig.ObterCaminhoBancoPadrao: string;
var
  DiretorioExecutavel: string;
begin
  DiretorioExecutavel := ExtractFilePath(ParamStr(0));
  // Padrão absoluto a partir da pasta bin: ..\data\NEGOCIACOES.FDB
  Result := TPath.GetFullPath(TPath.Combine(DiretorioExecutavel, '..\data\NEGOCIACOES.FDB'));
end;

function TDatabaseConfig.ResolverCaminhoAbsoluto(const ACaminho: string): string;
var
  DiretorioExecutavel: string;
begin
  if Trim(ACaminho) = '' then
    Exit(ObterCaminhoBancoPadrao);

  if TPath.IsPathRooted(ACaminho) then
    Result := TPath.GetFullPath(ACaminho)
  else
  begin
    DiretorioExecutavel := ExtractFilePath(ParamStr(0));
    Result := TPath.GetFullPath(TPath.Combine(DiretorioExecutavel, ACaminho));
  end;
end;

procedure TDatabaseConfig.CarregarOuCriarPadrao;
var
  ArquivoConfiguracao: TIniFile;
  CaminhoLido: string;
begin
  ArquivoConfiguracao := TIniFile.Create(FConfigFilePath);
  try
    FServer        := ArquivoConfiguracao.ReadString('Database', 'Server', 'localhost');
    FPort          := ArquivoConfiguracao.ReadString('Database', 'Port', '3050');
    CaminhoLido    := ArquivoConfiguracao.ReadString('Database', 'Database', '');
    if Trim(CaminhoLido) = '' then
      CaminhoLido := ObterCaminhoBancoPadrao;

    // Converte SEMPRE para caminho canônico absoluto para que o serviço do Firebird
    // não resolva caminhos relativos a partir do C:\Windows\System32
    FDatabase      := ResolverCaminhoAbsoluto(CaminhoLido);
    FUserName      := ArquivoConfiguracao.ReadString('Database', 'User_Name', 'SYSDBA');
    FPassword      := ArquivoConfiguracao.ReadString('Database', 'Password', 'masterkey');
    FVendorLib     := ArquivoConfiguracao.ReadString('Database', 'VendorLib', 'fbclient.dll');
    FCharacterSet  := ArquivoConfiguracao.ReadString('Database', 'CharacterSet', 'WIN1252');

    // Salva com o caminho absoluto para deixar a configuração transparente
    if (not FileExists(FConfigFilePath)) or (CaminhoLido <> FDatabase) then
      Salvar;
  finally
    ArquivoConfiguracao.Free;
  end;
end;

procedure TDatabaseConfig.Salvar;
var
  ArquivoConfiguracao: TIniFile;
begin
  ArquivoConfiguracao := TIniFile.Create(FConfigFilePath);
  try
    ArquivoConfiguracao.WriteString('Database', 'Server', FServer);
    ArquivoConfiguracao.WriteString('Database', 'Port', FPort);
    ArquivoConfiguracao.WriteString('Database', 'Database', FDatabase);
    ArquivoConfiguracao.WriteString('Database', 'User_Name', FUserName);
    ArquivoConfiguracao.WriteString('Database', 'Password', FPassword);
    ArquivoConfiguracao.WriteString('Database', 'VendorLib', FVendorLib);
    ArquivoConfiguracao.WriteString('Database', 'CharacterSet', FCharacterSet);
  finally
    ArquivoConfiguracao.Free;
  end;
end;

end.
