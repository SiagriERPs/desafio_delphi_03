unit Repository.Base;

{ Repositorio generico base com CRUD via ORM para qualquer entidade }

interface

uses
  System.SysUtils,
  System.Generics.Collections,
  Infra.Connection;

type
  TRepositorioBase<T: class, constructor> = class(TInterfacedObject)
  public
    function BuscarPorId(const AIdentificador: Integer): T; virtual;
    function BuscarTodos: TObjectList<T>; virtual;
    procedure Salvar(const AEntidade: T); virtual;
    procedure Excluir(const AIdentificador: Integer); virtual;
    // Itera sobre todos os registros chamando AAccao para cada um.
    // Se AAccao retornar False, a iteracao e interrompida.
    // Retorna a quantidade de registros processados.
    function ParaCada(const AAccao: TFunc<T, Boolean>): Integer; virtual;
  protected
    function ObterOrdenacao: string; virtual;
    procedure AntesExcluir(const AIdentificador: Integer); virtual;
    procedure AposBuscarPorId(const AEntidade: T); virtual;
  private
    class function ObterId(const AEntidade: T): Integer;
    procedure DefinirId(const AEntidade: T; const AId: Integer);
  end;

implementation

uses
  System.Rtti,
  FireDAC.Comp.Client,
  FireDAC.Stan.Param,
  uGeradorConsulta,
  uMapeador,
  uAtributosORM;

{ TRepositorioBase<T> }

class function TRepositorioBase<T>.ObterId(const AEntidade: T): Integer;
var
  LContext: TRttiContext;
  LProp: TRttiProperty;
begin
  for LProp in LContext.GetType(T).GetProperties do
    if LProp.GetAttribute<ChaveAttribute> <> nil then
      Exit(LProp.GetValue(Pointer(AEntidade)).AsInteger);
  Result := 0;
end;

procedure TRepositorioBase<T>.DefinirId(const AEntidade: T; const AId: Integer);
var
  LContext: TRttiContext;
  LProp: TRttiProperty;
begin
  for LProp in LContext.GetType(T).GetProperties do
    if LProp.GetAttribute<ChaveAttribute> <> nil then
    begin
      LProp.SetValue(Pointer(AEntidade), TValue.From<Integer>(AId));
      Exit;
    end;
end;

function TRepositorioBase<T>.BuscarPorId(const AIdentificador: Integer): T;
begin
  Result := nil;
  var LQuery := TFDQuery.Create(nil);
  try
    LQuery.Connection := TConexao.ObterBancoDados;
    LQuery.SQL.Text   := TGeradorConsulta.GerarSelectPorId<T>;
    TGeradorConsulta.VincularParametroId<T>(LQuery, AIdentificador);
    LQuery.Open;

    if not LQuery.EOF then
    begin
      Result := TMapeador.MapearDoBanco<T>(LQuery);
      AposBuscarPorId(Result);
    end;
  finally
    LQuery.Free;
  end;
end;

function TRepositorioBase<T>.BuscarTodos: TObjectList<T>;
begin
  Result := TRepositorioORM<T>.Consulta
    .OrderBy(ObterOrdenacao)
    .ToList;
end;

procedure TRepositorioBase<T>.Salvar(const AEntidade: T);
begin
  var LQuery := TFDQuery.Create(nil);
  try
    LQuery.Connection := TConexao.ObterBancoDados;

    TConexao.IniciarTransacao;
    try
      if ObterId(AEntidade) = 0 then
      begin
        LQuery.SQL.Text := TGeradorConsulta.GerarInsert<T>;
        TGeradorConsulta.VincularParametros<T>(LQuery, AEntidade, False);
        LQuery.Open;
        DefinirId(AEntidade, TGeradorConsulta.LerIdGerado(LQuery));
      end
      else
      begin
        LQuery.SQL.Text := TGeradorConsulta.GerarUpdate<T>;
        TGeradorConsulta.VincularParametros<T>(LQuery, AEntidade, True);
        LQuery.ExecSQL;
      end;

      TConexao.Confirmar;
    except
      TConexao.Reverter;
      raise;
    end;
  finally
    LQuery.Free;
  end;
end;

procedure TRepositorioBase<T>.Excluir(const AIdentificador: Integer);
begin
  var LColunaChave := TGeradorConsulta.ObterColunaChave<T>;
  if LColunaChave = '' then Exit;

  var LQuery := TFDQuery.Create(nil);
  try
    LQuery.Connection := TConexao.ObterBancoDados;

    TRepositorioORM<T>.Exclusao
      .Where(LColunaChave + ' = :' + LColunaChave)
      .Param(LColunaChave, AIdentificador)
      .Preparar(LQuery);

    TConexao.IniciarTransacao;
    try
      AntesExcluir(AIdentificador);
      LQuery.ExecSQL;
      TConexao.Confirmar;
    except
      TConexao.Reverter;
      raise;
    end;
  finally
    LQuery.Free;
  end;
end;

function TRepositorioBase<T>.ObterOrdenacao: string;
begin
  Result := '';
end;

procedure TRepositorioBase<T>.AntesExcluir(const AIdentificador: Integer);
begin
end;

procedure TRepositorioBase<T>.AposBuscarPorId(const AEntidade: T);
begin
end;

function TRepositorioBase<T>.ParaCada(const AAccao: TFunc<T, Boolean>): Integer;
begin
  Result := 0;
  var LLista := BuscarTodos;
  try
    for var LItem in LLista do
    begin
      if not AAccao(LItem) then
        Break;
      Inc(Result);
    end;
  finally
    LLista.Free;
  end;
end;

end.
