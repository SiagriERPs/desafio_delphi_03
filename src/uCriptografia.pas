unit uCriptografia;

{ Criptografia AES-256-CBC via advapi32.dll para dados sensiveis }

interface

uses
  System.SysUtils;

type
  TCriptografia = class
  public
    class function Criptografar(const AValor: string): string;
    class function Descriptografar(const AValor: string): string;
  end;

implementation

uses
  System.NetEncoding,
  System.Hash,
  Winapi.Windows,
  System.IniFiles;

const
  CALG_AES_256     = $00006610;
  AES_BLOCK_SIZE   = 16;
  PLAINTEXTKEYBLOB = 8;
  CUR_BLOB_VERSION = 2;
  KP_IV            = 1;
function ObterSenhaCriptografia: string;
var
  LIni: TIniFile;
begin
  LIni := TIniFile.Create(ChangeFileExt(GetModuleName(HInstance), '.ini'));
  try
    Result := LIni.ReadString('Criptografia', 'Senha', '');
    if Result = '' then
      Result := GetEnvironmentVariable('NEGOCIACAO_CRYPTO_SENHA');
    if Result = '' then
      Result := 'ControleNegociacao.Aliare.2026';
  finally
    LIni.Free;
  end;
end;

type
  HCRYPTPROV = type NativeUInt;
  HCRYPTKEY  = type NativeUInt;
  HCRYPTHASH = type NativeUInt;
  ALG_ID     = DWORD;

  BLOBHEADER = packed record
    bType: Byte;
    bVersion: Byte;
    reserved: Word;
    aiKeyAlg: ALG_ID;
  end;

  PLAINTEXTKEYBLOB_256 = packed record
    hdr: BLOBHEADER;
    dwKeySize: DWORD;
    rgbKeyData: array[0..31] of Byte;
  end;

function CryptAcquireContextW(out phProv: HCRYPTPROV; pszContainer: PWideChar;
  pszProvider: PWideChar; dwProvType: DWORD; dwFlags: DWORD): BOOL; stdcall; external 'advapi32.dll';

function CryptImportKey(hProv: HCRYPTPROV; pbData: PByte; dwDataLen: DWORD;
  hPubKey: HCRYPTKEY; dwFlags: DWORD; out phKey: HCRYPTKEY): BOOL; stdcall; external 'advapi32.dll';

function CryptSetKeyParam(hKey: HCRYPTKEY; dwParam: DWORD; pbData: PByte;
  dwFlags: DWORD): BOOL; stdcall; external 'advapi32.dll';

function CryptEncrypt(hKey: HCRYPTKEY; hHash: HCRYPTHASH; Final: BOOL;
  dwFlags: DWORD; pbData: PByte; var pdwDataLen: DWORD; dwBufLen: DWORD): BOOL; stdcall; external 'advapi32.dll';

function CryptDecrypt(hKey: HCRYPTKEY; hHash: HCRYPTHASH; Final: BOOL;
  dwFlags: DWORD; pbData: PByte; var pdwDataLen: DWORD): BOOL; stdcall; external 'advapi32.dll';

function CryptDestroyKey(hKey: HCRYPTKEY): BOOL; stdcall; external 'advapi32.dll';
function CryptReleaseContext(hProv: HCRYPTPROV; dwFlags: DWORD): BOOL; stdcall; external 'advapi32.dll';

class function TCriptografia.Criptografar(const AValor: string): string;
begin
  Result := '';
  if AValor = '' then Exit;

  var LPlainBytes := TEncoding.UTF8.GetBytes(AValor);
  var LPlainLen := Length(LPlainBytes);
  var LPadLen := AES_BLOCK_SIZE - (LPlainLen mod AES_BLOCK_SIZE);
  if LPadLen = 0 then LPadLen := AES_BLOCK_SIZE;
  var LBufLen := LPlainLen + LPadLen;
  SetLength(LPlainBytes, LBufLen + AES_BLOCK_SIZE);
  for var I := LPlainLen to LBufLen - 1 do
    LPlainBytes[I] := Byte(LPadLen);

  var hProv: HCRYPTPROV;
  if not CryptAcquireContextW(hProv, nil, nil, 24, $F0000000) then
    raise Exception.Create('Erro ao adquirir contexto: ' + SysErrorMessage(GetLastError));
  try
    var LKeyBlob: PLAINTEXTKEYBLOB_256;
    LKeyBlob.hdr.bType := PLAINTEXTKEYBLOB;
    LKeyBlob.hdr.bVersion := CUR_BLOB_VERSION;
    LKeyBlob.hdr.reserved := 0;
    LKeyBlob.hdr.aiKeyAlg := CALG_AES_256;
    LKeyBlob.dwKeySize := 32;

    var LSenha := ObterSenhaCriptografia;
    var LKeyBytes := THashSHA2.GetHashBytes(LSenha);
    Move(LKeyBytes[0], LKeyBlob.rgbKeyData[0], 32);

    var hKey: HCRYPTKEY;
    if not CryptImportKey(hProv, @LKeyBlob, SizeOf(LKeyBlob), 0, 0, hKey) then
      raise Exception.Create('Erro ao importar chave: ' + SysErrorMessage(GetLastError));
    try
      var LIVBytes := THashSHA2.GetHashBytes(LSenha + 'IV');
      if not CryptSetKeyParam(hKey, KP_IV, @LIVBytes[0], 0) then
        raise Exception.Create('Erro ao definir IV: ' + SysErrorMessage(GetLastError));

      var dwBufLen: DWORD := LBufLen + AES_BLOCK_SIZE;
      var dwDataLen: DWORD := LBufLen;
      if not CryptEncrypt(hKey, 0, True, 0, @LPlainBytes[0], dwDataLen, dwBufLen) then
        raise Exception.Create('Erro ao criptografar: ' + SysErrorMessage(GetLastError));

      SetLength(LPlainBytes, dwDataLen);
      Result := TNetEncoding.Base64.EncodeBytesToString(LPlainBytes);
    finally
      CryptDestroyKey(hKey);
    end;
  finally
    CryptReleaseContext(hProv, 0);
  end;
end;

class function TCriptografia.Descriptografar(const AValor: string): string;
begin
  Result := '';
  if AValor = '' then Exit;

  var LBytes := TNetEncoding.Base64.DecodeStringToBytes(AValor);

  var hProv: HCRYPTPROV;
  if not CryptAcquireContextW(hProv, nil, nil, 24, $F0000000) then
    raise Exception.Create('Erro ao adquirir contexto: ' + SysErrorMessage(GetLastError));
  try
    var LKeyBlob: PLAINTEXTKEYBLOB_256;
    LKeyBlob.hdr.bType := PLAINTEXTKEYBLOB;
    LKeyBlob.hdr.bVersion := CUR_BLOB_VERSION;
    LKeyBlob.hdr.reserved := 0;
    LKeyBlob.hdr.aiKeyAlg := CALG_AES_256;
    LKeyBlob.dwKeySize := 32;

    var LSenha := ObterSenhaCriptografia;
    var LKeyBytes := THashSHA2.GetHashBytes(LSenha);
    Move(LKeyBytes[0], LKeyBlob.rgbKeyData[0], 32);

    var hKey: HCRYPTKEY;
    if not CryptImportKey(hProv, @LKeyBlob, SizeOf(LKeyBlob), 0, 0, hKey) then
      raise Exception.Create('Erro ao importar chave: ' + SysErrorMessage(GetLastError));
    try
      var LIVBytes := THashSHA2.GetHashBytes(LSenha + 'IV');
      if not CryptSetKeyParam(hKey, KP_IV, @LIVBytes[0], 0) then
        raise Exception.Create('Erro ao definir IV: ' + SysErrorMessage(GetLastError));

      var dwDataLen: DWORD := Length(LBytes);
      if not CryptDecrypt(hKey, 0, True, 0, @LBytes[0], dwDataLen) then
        raise Exception.Create('Erro ao descriptografar: ' + SysErrorMessage(GetLastError));

      SetLength(LBytes, dwDataLen);
      if dwDataLen > 0 then
      begin
        var LPadLen := LBytes[dwDataLen - 1];
        if LPadLen <= AES_BLOCK_SIZE then
          SetLength(LBytes, dwDataLen - LPadLen);
      end;

      Result := TEncoding.UTF8.GetString(LBytes);
    finally
      CryptDestroyKey(hKey);
    end;
  finally
    CryptReleaseContext(hProv, 0);
  end;
end;

end.
