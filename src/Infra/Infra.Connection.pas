unit Infra.Connection;

{ Conexao FireDAC por thread (threadvar), gerenciamento de transacoes aninhadas }

interface

uses
  System.SysUtils,
  System.IOUtils,
  System.Generics.Collections,
  FireDAC.Comp.Client,
  FireDAC.Stan.Intf,
  FireDAC.Phys.FB;

type
  // Interface para injecao de transacao (permite mock em testes)
  ITransacaoGerenciada = interface
    ['{F1A2B3C4-D5E6-4F7A-8B9C-0D1E2F3A4B5C}']
    procedure Iniciar;
    procedure Confirmar;
    procedure Reverter;
  end;

// Credenciais do banco de dados via variaveis de ambiente
function ObterUsuarioBanco: string;
function ObterSenhaBanco: string;
function ObterCaminhoBanco: string;

type
  // Status de cada nivel da pilha de transacoes aninhadas
  TStatusPilha = (spAtiva, spRollbackOnly);

  // Conexao Firebird por thread com suporte a transacoes aninhadas
  TConexao = class
  public
    // Retorna a conexao da thread atual (cria sob demanda)
    class function ObterBancoDados: TFDConnection;
    // Inicia transacao na conexao da thread atual
    class procedure IniciarTransacao;
    // Confirma transacao na conexao da thread atual
    class procedure Confirmar;
    // Reverte transacao na conexao da thread atual
    class procedure Reverter;
    // Libera a conexao da thread atual (chamar ao finalizar thread)
    class procedure FinalizarThread;
  end;

  // Implementacao de ITransacaoGerenciada que delega em TConexao
  TConexaoTransacao = class(TInterfacedObject, ITransacaoGerenciada)
    procedure Iniciar;
    procedure Confirmar;
    procedure Reverter;
  end;

implementation

uses
  Vcl.Forms,
  FireDAC.Stan.Option;

threadvar
  FInstancia: TFDConnection;
  FPilhaTransacao: TList<TStatusPilha>;

function ObterUsuarioBanco: string;
begin
  Result := GetEnvironmentVariable('DB_USER');
  if Result = '' then
    Result := 'SYSDBA';
end;

function ObterSenhaBanco: string;
begin
  Result := GetEnvironmentVariable('DB_PASSWORD');
  if Result = '' then
    Result := 'masterkey';
end;

function ObterCaminhoBanco: string;
begin
  Result := TPath.Combine(
    TPath.GetDirectoryName(Application.ExeName),
    '..\data\negociacao.fdb'
  );
  Result := TPath.GetFullPath(Result);
end;

{ TConexao }

class function TConexao.ObterBancoDados: TFDConnection;
begin
  if not Assigned(FInstancia) then
  begin
    FInstancia := TFDConnection.Create(nil);

    FInstancia.Params.Clear;
    FInstancia.Params.Add('DriverID=FB');
    FInstancia.Params.Add('Database=' + ObterCaminhoBanco);
    FInstancia.Params.Add('User_Name=' + ObterUsuarioBanco);
    FInstancia.Params.Add('Password=' + ObterSenhaBanco);
    FInstancia.Params.Add('CharacterSet=UTF8');
    FInstancia.Params.Add('Server=localhost');
    FInstancia.Params.Add('Port=3050');
    FInstancia.Params.Values['VendorLib'] := 'fbclient.dll';
    FInstancia.LoginPrompt := False;
    FInstancia.FetchOptions.Mode := fmOnDemand;
    FInstancia.FetchOptions.RowsetSize := 200;
  end;

  if not FInstancia.Connected then
  begin
    if not TFile.Exists(FInstancia.Params.Database) then
      FInstancia.Params.Add('CreateDatabase=True');
    FInstancia.Open;
  end;

  Result := FInstancia;
end;

class procedure TConexao.IniciarTransacao;
begin
  if FPilhaTransacao = nil then
    FPilhaTransacao := TList<TStatusPilha>.Create;
  if FPilhaTransacao.Count = 0 then
  begin
    if not Assigned(FInstancia) then
      ObterBancoDados;
    if not FInstancia.InTransaction then
      FInstancia.StartTransaction;
  end;
  FPilhaTransacao.Add(spAtiva);
end;

class procedure TConexao.Confirmar;
begin
  if (FPilhaTransacao = nil) or (FPilhaTransacao.Count = 0) then
    Exit;
  var LTop := FPilhaTransacao[FPilhaTransacao.Count - 1];
  FPilhaTransacao.Delete(FPilhaTransacao.Count - 1);
  if FPilhaTransacao.Count = 0 then
  begin
    if LTop = spRollbackOnly then
    begin
      if Assigned(FInstancia) and FInstancia.InTransaction then
        FInstancia.Rollback;
    end
    else if Assigned(FInstancia) and FInstancia.InTransaction then
      FInstancia.Commit;
  end
  else if LTop = spRollbackOnly then
    FPilhaTransacao[FPilhaTransacao.Count - 1] := spRollbackOnly;
end;

class procedure TConexao.Reverter;
begin
  if (FPilhaTransacao = nil) or (FPilhaTransacao.Count = 0) then
    Exit;
  FPilhaTransacao.Delete(FPilhaTransacao.Count - 1);
  if FPilhaTransacao.Count = 0 then
  begin
    if Assigned(FInstancia) and FInstancia.InTransaction then
      FInstancia.Rollback;
  end
  else
    FPilhaTransacao[FPilhaTransacao.Count - 1] := spRollbackOnly;
end;

class procedure TConexao.FinalizarThread;
begin
  FreeAndNil(FPilhaTransacao);
  FreeAndNil(FInstancia);
end;

{ TConexaoTransacao }

procedure TConexaoTransacao.Iniciar;
begin
  TConexao.IniciarTransacao;
end;

procedure TConexaoTransacao.Confirmar;
begin
  TConexao.Confirmar;
end;

procedure TConexaoTransacao.Reverter;
begin
  TConexao.Reverter;
end;

initialization

finalization
  TConexao.FinalizarThread;

end.
