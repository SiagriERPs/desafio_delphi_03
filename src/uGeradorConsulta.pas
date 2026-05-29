unit uGeradorConsulta;

{ Gerador de consultas SQL a partir de atributos ORM (Tabela, Coluna, Chave, Ignorar) }

interface

uses
  System.Rtti,
  System.Generics.Collections,
  FireDAC.Comp.Client,
  FireDAC.Stan.Param;

type
  TGeradorConsulta = class
    class function ObterTabela<T: class>: string;

    class function ObterColunaChave<T: class>: string;

    class function GerarColunas<T: class>: string;
    class function GerarSelect<T: class>: string;
    class function GerarSelectPorId<T: class>: string;
    class function GerarInsert<T: class>: string;
    class function GerarUpdate<T: class>: string;
    class function GerarDelete<T: class>: string;

    class procedure VincularParametros<T: class>(const AQuery: TFDQuery; const AEntidade: T; const AIncluirChave: Boolean = True);
    class procedure VincularParametroId<T: class>(const AQuery: TFDQuery; const AId: Integer);
    class function LerIdGerado(const AQuery: TFDQuery): Integer;
  end;

  TCondicaoJoin = record
    Tipo: string;
    Tabela: string;
    ColunaOrigem: string;
    ColunaDestino: string;
  end;

  TQueryBuilder<T: class, constructor> = class
  private
    FCampos: TArray<string>;
    FTemCampos: Boolean;
    FJoins: TArray<TCondicaoJoin>;
    FClausulaWhere: string;
    FClausulaOrderBy: string;
    FFlagBloqueio: Boolean;
    FParametros: TArray<TPair<string, TValue>>;
    FAliasTabela: string;
    function GerarSQL: string;
    function AdicionarParametro(const ANome: string; const AValor: TValue): TQueryBuilder<T>;
  public
    class function Criar(const AAlias: string = ''): TQueryBuilder<T>; overload;
    class function Criar(const ACampos: array of string; const AAlias: string = ''): TQueryBuilder<T>; overload;
    function Join(const ATipo, ATabela, AColunaOrigem, AColunaDestino: string): TQueryBuilder<T>;
    function Where(const ACondicao: string): TQueryBuilder<T>;
    function &Param(const ANome: string; const AValor: Integer): TQueryBuilder<T>; overload;
    function &Param(const ANome: string; const AValor: string): TQueryBuilder<T>; overload;
    function &Param(const ANome: string; const AValor: Currency): TQueryBuilder<T>; overload;
    function &Param(const ANome: string; const AValor: TDate): TQueryBuilder<T>; overload;
    function &Param(const ANome: string; const AValor: Double): TQueryBuilder<T>; overload;
    function OrderBy(const ACampo: string): TQueryBuilder<T>;
    function ToList: TObjectList<T>;
    function ToOne: T;
    procedure Open(const AQuery: TFDQuery);
    function ForUpdate: TQueryBuilder<T>;
  end;

  TUpdateBuilder<T: class, constructor> = class
  private
    FValores: TArray<TPair<string, TValue>>;
    FClausulaWhere: string;
    FParametros: TArray<TPair<string, TValue>>;
    function GerarSQL: string;
    procedure VincularParametro(const AQuery: TFDQuery; const ANome: string; const AValor: TValue);
  public
    class function Criar: TUpdateBuilder<T>;
    function SetField(const ANome: string; const AValor: Integer): TUpdateBuilder<T>; overload;
    function SetField(const ANome: string; const AValor: string): TUpdateBuilder<T>; overload;
    function SetField(const ANome: string; const AValor: Currency): TUpdateBuilder<T>; overload;
    function SetField(const ANome: string; const AValor: TDate): TUpdateBuilder<T>; overload;
    function SetField(const ANome: string; const AValor: Double): TUpdateBuilder<T>; overload;
    function Where(const ACondicao: string): TUpdateBuilder<T>;
    function &Param(const ANome: string; const AValor: Integer): TUpdateBuilder<T>; overload;
    function &Param(const ANome: string; const AValor: string): TUpdateBuilder<T>; overload;
    function &Param(const ANome: string; const AValor: Currency): TUpdateBuilder<T>; overload;
    function &Param(const ANome: string; const AValor: TDate): TUpdateBuilder<T>; overload;
    function &Param(const ANome: string; const AValor: Double): TUpdateBuilder<T>; overload;
    function Executar: Integer;
    procedure Preparar(const AQuery: TFDQuery);
  end;

  TDeleteBuilder<T: class, constructor> = class
  private
    FClausulaWhere: string;
    FParametros: TArray<TPair<string, TValue>>;
    function GerarSQL: string;
    procedure VincularParametro(const AQuery: TFDQuery; const ANome: string; const AValor: TValue);
  public
    class function Criar: TDeleteBuilder<T>;
    function Where(const ACondicao: string): TDeleteBuilder<T>;
    function &Param(const ANome: string; const AValor: Integer): TDeleteBuilder<T>; overload;
    function &Param(const ANome: string; const AValor: string): TDeleteBuilder<T>; overload;
    function &Param(const ANome: string; const AValor: Currency): TDeleteBuilder<T>; overload;
    function &Param(const ANome: string; const AValor: TDate): TDeleteBuilder<T>; overload;
    function &Param(const ANome: string; const AValor: Double): TDeleteBuilder<T>; overload;
    function Executar: Integer;
    procedure Preparar(const AQuery: TFDQuery);
  end;

  TRepositorioORM<T: class, constructor> = class
    class function Consulta(const AAlias: string = ''): TQueryBuilder<T>; overload;
    class function Consulta(const ACampos: array of string; const AAlias: string = ''): TQueryBuilder<T>; overload;
    class function Atualizacao: TUpdateBuilder<T>;
    class function Exclusao: TDeleteBuilder<T>;
  end;

implementation

uses
  System.SysUtils,
  System.TypInfo,
  System.StrUtils,

  uAtributosORM,
  uMapeador,
  Infra.Connection,
  Vcl.Dialogs;

{ TGeradorConsulta }

class function TGeradorConsulta.ObterTabela<T>: string;
var
  LAtributo: TCustomAttribute;
begin
  for LAtributo in TRttiContext.Create.GetType(T).GetAttributes do
    if LAtributo is TabelaAttribute then
      Exit(TabelaAttribute(LAtributo).Nome);
  Result := '';
end;

class function TGeradorConsulta.GerarColunas<T>: string;
begin
  var LPartes := TStringBuilder.Create;
  try
    var LContext := TRttiContext.Create;
    try
      for var LProp in LContext.GetType(T).GetProperties do
      begin
        if not LProp.IsWritable then Continue;
        if LProp.PropertyType.Handle.Kind in [tkClass, tkInterface, tkPointer, tkRecord] then
          Continue;
        if LProp.GetAttribute<IgnorarAttribute> <> nil then Continue;

        var LColunaAttr := LProp.GetAttribute<ColunaAttribute>;
        if LColunaAttr = nil then Continue;

        if LPartes.Length > 0 then
          LPartes.Append(', ');
        LPartes.AppendFormat('%s AS %s', [LColunaAttr.Nome, LProp.Name]);
      end;
    finally
      LContext.Free;
    end;
    Result := LPartes.ToString;
  finally
    LPartes.Free;
  end;
end;

class function TGeradorConsulta.GerarSelect<T>: string;
begin
  Result := Format('SELECT %s FROM %s', [GerarColunas<T>, ObterTabela<T>]);
end;

class function TGeradorConsulta.ObterColunaChave<T>: string;
begin
  var LContext := TRttiContext.Create;
  try
    for var LProp in LContext.GetType(T).GetProperties do
      if LProp.GetAttribute<ChaveAttribute> <> nil then
      begin
        var LColunaAttr := LProp.GetAttribute<ColunaAttribute>;
        if LColunaAttr <> nil then
          Exit(LColunaAttr.Nome);
      end;
  finally
    LContext.Free;
  end;
  Result := '';
end;

class function TGeradorConsulta.GerarSelectPorId<T>: string;
begin
  var LColunaChave := ObterColunaChave<T>;
  if LColunaChave = '' then Exit('');
  Result := Format('%s WHERE %s = :%s', [GerarSelect<T>, LColunaChave, LColunaChave]);
end;

class function TGeradorConsulta.GerarInsert<T>: string;
begin
  var LPartesColunas := TStringBuilder.Create;
  var LPartesValores := TStringBuilder.Create;
  try
    var LContext := TRttiContext.Create;
    try
      for var LProp in LContext.GetType(T).GetProperties do
      begin
        if not LProp.IsWritable then Continue;
        if LProp.PropertyType.Handle.Kind in [tkClass, tkInterface, tkPointer, tkRecord] then
          Continue;
        if LProp.GetAttribute<IgnorarAttribute> <> nil then Continue;
        if LProp.GetAttribute<ChaveAttribute> <> nil then Continue;

        var LColunaAttr := LProp.GetAttribute<ColunaAttribute>;
        if LColunaAttr = nil then Continue;

        if LPartesColunas.Length > 0 then
        begin
          LPartesColunas.Append(', ');
          LPartesValores.Append(', ');
        end;
        LPartesColunas.Append(LColunaAttr.Nome);
        LPartesValores.Append(':' + LColunaAttr.Nome);
      end;
    finally
      LContext.Free;
    end;
    Result := Format(
      'INSERT INTO %s (%s) VALUES (%s) RETURNING ID',
      [ObterTabela<T>, LPartesColunas.ToString, LPartesValores.ToString]);
  finally
    LPartesColunas.Free;
    LPartesValores.Free;
  end;
end;

class function TGeradorConsulta.GerarUpdate<T>: string;
begin
  var LColunaChave := ObterColunaChave<T>;
  if LColunaChave = '' then Exit('');

  var LPartes := TStringBuilder.Create;
  try
    var LContext := TRttiContext.Create;
    try
      for var LProp in LContext.GetType(T).GetProperties do
      begin
        if not LProp.IsWritable then Continue;
        if LProp.PropertyType.Handle.Kind in [tkClass, tkInterface, tkPointer, tkRecord] then
          Continue;
        if LProp.GetAttribute<IgnorarAttribute> <> nil then Continue;
        if LProp.GetAttribute<ChaveAttribute> <> nil then Continue;

        var LColunaAttr := LProp.GetAttribute<ColunaAttribute>;
        if LColunaAttr = nil then Continue;

        if LPartes.Length > 0 then
          LPartes.Append(', ');
        LPartes.AppendFormat('%s = :%s', [LColunaAttr.Nome, LColunaAttr.Nome]);
      end;
    finally
      LContext.Free;
    end;
    Result := Format(
      'UPDATE %s SET %s WHERE %s = :%s',
      [ObterTabela<T>, LPartes.ToString, LColunaChave, LColunaChave]);
  finally
    LPartes.Free;
  end;
end;

class function TGeradorConsulta.GerarDelete<T>: string;
begin
  var LColunaChave := ObterColunaChave<T>;
  if LColunaChave = '' then Exit('');
  Result := Format('DELETE FROM %s WHERE %s = :%s', [ObterTabela<T>, LColunaChave, LColunaChave]);
end;

class procedure TGeradorConsulta.VincularParametros<T>(const AQuery: TFDQuery; const AEntidade: T; const AIncluirChave: Boolean);
begin
  var LContext := TRttiContext.Create;
  try
    for var LProp in LContext.GetType(T).GetProperties do
    begin
      if not LProp.IsWritable then Continue;
      if LProp.PropertyType.Handle.Kind in [tkClass, tkInterface, tkPointer, tkRecord] then
        Continue;
      if LProp.GetAttribute<IgnorarAttribute> <> nil then Continue;

      var LColunaAttr := LProp.GetAttribute<ColunaAttribute>;
      if LColunaAttr = nil then Continue;

      if not AIncluirChave and (LProp.GetAttribute<ChaveAttribute> <> nil) then
        Continue;

      var LValor := LProp.GetValue(Pointer(AEntidade));

      case LProp.PropertyType.Handle.Kind of
        tkInteger, tkInt64:
          AQuery.ParamByName(LColunaAttr.Nome).AsInteger := LValor.AsInteger;
        tkFloat:
          if LProp.PropertyType.Handle = TypeInfo(TDate) then
          begin
            if LValor.AsType<TDate> = 0 then
              AQuery.ParamByName(LColunaAttr.Nome).Clear
            else
              AQuery.ParamByName(LColunaAttr.Nome).AsDate := LValor.AsType<TDate>;
          end
          else if LProp.PropertyType.Handle = TypeInfo(Currency) then
            AQuery.ParamByName(LColunaAttr.Nome).AsCurrency := LValor.AsCurrency
          else
            AQuery.ParamByName(LColunaAttr.Nome).AsFloat := LValor.AsExtended;
        tkEnumeration:
          if LProp.PropertyType.Handle = TypeInfo(Boolean) then
            AQuery.ParamByName(LColunaAttr.Nome).AsBoolean := LValor.AsBoolean
          else
            AQuery.ParamByName(LColunaAttr.Nome).AsString := Chr(LValor.AsOrdinal);
        tkChar, tkString, tkWChar, tkLString, tkWString, tkUString:
          begin
            var LParam := AQuery.ParamByName(LColunaAttr.Nome);
            LParam.Size := Length(LValor.AsString);
            LParam.AsString := LValor.AsString;
          end;
      end;
    end;
  finally
    LContext.Free;
  end;
end;

class procedure TGeradorConsulta.VincularParametroId<T>(const AQuery: TFDQuery; const AId: Integer);
begin
  var LColunaChave := ObterColunaChave<T>;
  if LColunaChave = '' then Exit;
  AQuery.ParamByName(LColunaChave).AsInteger := AId;
end;

class function TGeradorConsulta.LerIdGerado(const AQuery: TFDQuery): Integer;
begin
  Result := AQuery.FieldByName('ID').AsInteger;
end;

{ TQueryBuilder<T> }

class function TQueryBuilder<T>.Criar(const AAlias: string = ''): TQueryBuilder<T>;
begin
  Result := TQueryBuilder<T>.Create;
  Result.FAliasTabela := AAlias;
  Result.FFlagBloqueio := False;
end;

class function TQueryBuilder<T>.Criar(const ACampos: array of string; const AAlias: string = ''): TQueryBuilder<T>;
begin
  Result := TQueryBuilder<T>.Create;
  Result.FAliasTabela := AAlias;
  Result.FFlagBloqueio := False;
  Result.FTemCampos := True;
  var LLista := TList<string>.Create;
  try
    for var LCampo in ACampos do
      LLista.Add(LCampo);
    Result.FCampos := LLista.ToArray;
  finally
    LLista.Free;
  end;
end;

function TQueryBuilder<T>.Join(const ATipo, ATabela, AColunaOrigem, AColunaDestino: string): TQueryBuilder<T>;
begin
  var LJoin: TCondicaoJoin;
  LJoin.Tipo := ATipo;
  LJoin.Tabela := ATabela;
  LJoin.ColunaOrigem := AColunaOrigem;
  LJoin.ColunaDestino := AColunaDestino;

  var LLista := TList<TCondicaoJoin>.Create;
  try
    for var LJ in FJoins do
      LLista.Add(LJ);
    LLista.Add(LJoin);
    FJoins := LLista.ToArray;
  finally
    LLista.Free;
  end;
  Result := Self;
end;

function TQueryBuilder<T>.Where(const ACondicao: string): TQueryBuilder<T>;
begin
  if FClausulaWhere = '' then
    FClausulaWhere := ACondicao
  else
    FClausulaWhere := '(' + FClausulaWhere + ') AND (' + ACondicao + ')';
  Result := Self;
end;

function TQueryBuilder<T>.AdicionarParametro(const ANome: string; const AValor: TValue): TQueryBuilder<T>;
begin
  var LLista := TList<TPair<string, TValue>>.Create;
  try
    for var LP in FParametros do
      LLista.Add(LP);
    LLista.Add(TPair<string, TValue>.Create(ANome, AValor));
    FParametros := LLista.ToArray;
  finally
    LLista.Free;
  end;
  Result := Self;
end;

function TQueryBuilder<T>.&Param(const ANome: string; const AValor: Integer): TQueryBuilder<T>;
begin
  Result := AdicionarParametro(ANome, TValue.From<Integer>(AValor));
end;

function TQueryBuilder<T>.&Param(const ANome: string; const AValor: string): TQueryBuilder<T>;
begin
  Result := AdicionarParametro(ANome, TValue.From<string>(AValor));
end;

function TQueryBuilder<T>.&Param(const ANome: string; const AValor: Currency): TQueryBuilder<T>;
begin
  Result := AdicionarParametro(ANome, TValue.From<Currency>(AValor));
end;

function TQueryBuilder<T>.&Param(const ANome: string; const AValor: TDate): TQueryBuilder<T>;
begin
  Result := AdicionarParametro(ANome, TValue.From<TDate>(AValor));
end;

function TQueryBuilder<T>.&Param(const ANome: string; const AValor: Double): TQueryBuilder<T>;
begin
  Result := AdicionarParametro(ANome, TValue.From<Double>(AValor));
end;

function TQueryBuilder<T>.OrderBy(const ACampo: string): TQueryBuilder<T>;
begin
  FClausulaOrderBy := ACampo;
  Result := Self;
end;

function TQueryBuilder<T>.ForUpdate: TQueryBuilder<T>;
begin
  FFlagBloqueio := True;
  Result := Self;
end;

function TQueryBuilder<T>.GerarSQL: string;
begin
  var LSQL := TStringBuilder.Create;
  try
    LSQL.Append('SELECT ');

    if FTemCampos then
      LSQL.Append(string.Join(', ', FCampos))
    else
      LSQL.Append(TGeradorConsulta.GerarColunas<T>);

    LSQL.Append(' FROM ');
    LSQL.Append(TGeradorConsulta.ObterTabela<T>);
    if FAliasTabela <> '' then
    begin
      LSQL.Append(' ');
      LSQL.Append(FAliasTabela);
    end;

    for var LJoin in FJoins do
    begin
      LSQL.Append(' ');
      LSQL.Append(LJoin.Tipo);
      LSQL.Append(' JOIN ');
      LSQL.Append(LJoin.Tabela);
      LSQL.Append(' ON ');
      LSQL.Append(LJoin.ColunaOrigem);
      LSQL.Append(' = ');
      LSQL.Append(LJoin.ColunaDestino);
    end;

    if FClausulaWhere <> '' then
    begin
      LSQL.Append(' WHERE ');
      LSQL.Append(FClausulaWhere);
    end;

    if FClausulaOrderBy <> '' then
    begin
      LSQL.Append(' ORDER BY ');
      LSQL.Append(FClausulaOrderBy);
    end;

    if FFlagBloqueio then
      LSQL.Append(' FOR UPDATE WITH LOCK');

    Result := LSQL.ToString;
  finally
    LSQL.Free;
  end;
end;

procedure TQueryBuilder<T>.Open(const AQuery: TFDQuery);
begin
  AQuery.SQL.Text := GerarSQL;

  for var LP in FParametros do
    case LP.Value.Kind of
      tkInteger, tkInt64:
        AQuery.ParamByName(LP.Key).AsInteger := LP.Value.AsInteger;
      tkFloat:
        begin
          var LValor := LP.Value.AsExtended;
          if (LP.Value.TypeInfo <> nil) and (LP.Value.TypeInfo = TypeInfo(TDate)) then
          begin
            if LValor = 0 then
              AQuery.ParamByName(LP.Key).Clear
            else
              AQuery.ParamByName(LP.Key).AsDate := LValor;
          end
          else if (LP.Value.TypeInfo <> nil) and (LP.Value.TypeInfo = TypeInfo(Currency)) then
            AQuery.ParamByName(LP.Key).AsCurrency := LValor
          else
            AQuery.ParamByName(LP.Key).AsFloat := LValor;
        end;
      tkChar, tkString, tkWChar, tkLString, tkWString, tkUString:
        begin
          var LParam := AQuery.ParamByName(LP.Key);
          LParam.Size := Length(LP.Value.AsString);
          LParam.AsString := LP.Value.AsString;
        end;
    end;
end;

function TQueryBuilder<T>.ToList: TObjectList<T>;
begin
  var LQuery := TFDQuery.Create(nil);
  try
    LQuery.Connection := TConexao.ObterBancoDados;
    Open(LQuery);
    LQuery.Open;
    Result := TMapeador.MapearListaDoBanco<T>(LQuery);
  finally
    LQuery.Free;
  end;
end;

function TQueryBuilder<T>.ToOne: T;
begin
  Result := nil;
  var LQuery := TFDQuery.Create(nil);
  try
    LQuery.Connection := TConexao.ObterBancoDados;
    Open(LQuery);
    LQuery.Open;

    if not LQuery.EOF then
      Result := TMapeador.MapearDoBanco<T>(LQuery);
  finally
    LQuery.Free;
  end;
end;

{ TUpdateBuilder<T> }

class function TUpdateBuilder<T>.Criar: TUpdateBuilder<T>;
begin
  Result := TUpdateBuilder<T>.Create;
end;

function TUpdateBuilder<T>.SetField(const ANome: string; const AValor: Integer): TUpdateBuilder<T>;
begin
  var LLista := TList<TPair<string, TValue>>.Create;
  try
    for var LP in FValores do
      LLista.Add(LP);
    LLista.Add(TPair<string, TValue>.Create(ANome, TValue.From<Integer>(AValor)));
    FValores := LLista.ToArray;
  finally
    LLista.Free;
  end;
  Result := Self;
end;

function TUpdateBuilder<T>.SetField(const ANome: string; const AValor: string): TUpdateBuilder<T>;
begin
  var LLista := TList<TPair<string, TValue>>.Create;
  try
    for var LP in FValores do
      LLista.Add(LP);
    LLista.Add(TPair<string, TValue>.Create(ANome, TValue.From<string>(AValor)));
    FValores := LLista.ToArray;
  finally
    LLista.Free;
  end;
  Result := Self;
end;

function TUpdateBuilder<T>.SetField(const ANome: string; const AValor: Currency): TUpdateBuilder<T>;
begin
  var LLista := TList<TPair<string, TValue>>.Create;
  try
    for var LP in FValores do
      LLista.Add(LP);
    LLista.Add(TPair<string, TValue>.Create(ANome, TValue.From<Currency>(AValor)));
    FValores := LLista.ToArray;
  finally
    LLista.Free;
  end;
  Result := Self;
end;

function TUpdateBuilder<T>.SetField(const ANome: string; const AValor: TDate): TUpdateBuilder<T>;
begin
  var LLista := TList<TPair<string, TValue>>.Create;
  try
    for var LP in FValores do
      LLista.Add(LP);
    LLista.Add(TPair<string, TValue>.Create(ANome, TValue.From<TDate>(AValor)));
    FValores := LLista.ToArray;
  finally
    LLista.Free;
  end;
  Result := Self;
end;

function TUpdateBuilder<T>.SetField(const ANome: string; const AValor: Double): TUpdateBuilder<T>;
begin
  var LLista := TList<TPair<string, TValue>>.Create;
  try
    for var LP in FValores do
      LLista.Add(LP);
    LLista.Add(TPair<string, TValue>.Create(ANome, TValue.From<Double>(AValor)));
    FValores := LLista.ToArray;
  finally
    LLista.Free;
  end;
  Result := Self;
end;

function TUpdateBuilder<T>.Where(const ACondicao: string): TUpdateBuilder<T>;
begin
  FClausulaWhere := ACondicao;
  Result := Self;
end;

function TUpdateBuilder<T>.&Param(const ANome: string; const AValor: Integer): TUpdateBuilder<T>;
begin
  var LLista := TList<TPair<string, TValue>>.Create;
  try
    for var LP in FParametros do
      LLista.Add(LP);
    LLista.Add(TPair<string, TValue>.Create(ANome, TValue.From<Integer>(AValor)));
    FParametros := LLista.ToArray;
  finally
    LLista.Free;
  end;
  Result := Self;
end;

function TUpdateBuilder<T>.&Param(const ANome: string; const AValor: string): TUpdateBuilder<T>;
begin
  var LLista := TList<TPair<string, TValue>>.Create;
  try
    for var LP in FParametros do
      LLista.Add(LP);
    LLista.Add(TPair<string, TValue>.Create(ANome, TValue.From<string>(AValor)));
    FParametros := LLista.ToArray;
  finally
    LLista.Free;
  end;
  Result := Self;
end;

function TUpdateBuilder<T>.&Param(const ANome: string; const AValor: Currency): TUpdateBuilder<T>;
begin
  var LLista := TList<TPair<string, TValue>>.Create;
  try
    for var LP in FParametros do
      LLista.Add(LP);
    LLista.Add(TPair<string, TValue>.Create(ANome, TValue.From<Currency>(AValor)));
    FParametros := LLista.ToArray;
  finally
    LLista.Free;
  end;
  Result := Self;
end;

function TUpdateBuilder<T>.&Param(const ANome: string; const AValor: TDate): TUpdateBuilder<T>;
begin
  var LLista := TList<TPair<string, TValue>>.Create;
  try
    for var LP in FParametros do
      LLista.Add(LP);
    LLista.Add(TPair<string, TValue>.Create(ANome, TValue.From<TDate>(AValor)));
    FParametros := LLista.ToArray;
  finally
    LLista.Free;
  end;
  Result := Self;
end;

function TUpdateBuilder<T>.&Param(const ANome: string; const AValor: Double): TUpdateBuilder<T>;
begin
  var LLista := TList<TPair<string, TValue>>.Create;
  try
    for var LP in FParametros do
      LLista.Add(LP);
    LLista.Add(TPair<string, TValue>.Create(ANome, TValue.From<Double>(AValor)));
    FParametros := LLista.ToArray;
  finally
    LLista.Free;
  end;
  Result := Self;
end;

function TUpdateBuilder<T>.GerarSQL: string;
begin
  var LSQL := TStringBuilder.Create;
  try
    LSQL.Append('UPDATE ');
    LSQL.Append(TGeradorConsulta.ObterTabela<T>);
    LSQL.Append(' SET ');

    for var I := 0 to Length(FValores) - 1 do
    begin
      if I > 0 then
        LSQL.Append(', ');
      LSQL.Append(FValores[I].Key);
      LSQL.Append(' = :');
      LSQL.Append(FValores[I].Key);
    end;

    if FClausulaWhere <> '' then
    begin
      LSQL.Append(' WHERE ');
      LSQL.Append(FClausulaWhere);
    end;

    Result := LSQL.ToString;
  finally
    LSQL.Free;
  end;
end;

procedure TUpdateBuilder<T>.VincularParametro(const AQuery: TFDQuery; const ANome: string; const AValor: TValue);
begin
  case AValor.Kind of
    tkInteger, tkInt64:
      AQuery.ParamByName(ANome).AsInteger := AValor.AsInteger;
    tkFloat:
      begin
        var LValor := AValor.AsExtended;
        if (AValor.TypeInfo <> nil) and (AValor.TypeInfo = TypeInfo(TDate)) then
        begin
          if LValor = 0 then
            AQuery.ParamByName(ANome).Clear
          else
            AQuery.ParamByName(ANome).AsDate := LValor;
        end
        else if (AValor.TypeInfo <> nil) and (AValor.TypeInfo = TypeInfo(Currency)) then
          AQuery.ParamByName(ANome).AsCurrency := LValor
        else
          AQuery.ParamByName(ANome).AsFloat := LValor;
      end;
    tkChar, tkString, tkWChar, tkLString, tkWString, tkUString:
      begin
        var LParam := AQuery.ParamByName(ANome);
        LParam.Size := Length(AValor.AsString);
        LParam.AsString := AValor.AsString;
      end;
  end;
end;

procedure TUpdateBuilder<T>.Preparar(const AQuery: TFDQuery);
begin
  AQuery.SQL.Text := GerarSQL;

  for var LP in FValores do
    VincularParametro(AQuery, LP.Key, LP.Value);
  for var LP in FParametros do
    VincularParametro(AQuery, LP.Key, LP.Value);
end;

function TUpdateBuilder<T>.Executar: Integer;
begin
  var LQuery := TFDQuery.Create(nil);
  try
    LQuery.Connection := TConexao.ObterBancoDados;
    Preparar(LQuery);
    LQuery.ExecSQL;
    Result := LQuery.RowsAffected;
  finally
    LQuery.Free;
  end;
end;

{ TDeleteBuilder<T> }

class function TDeleteBuilder<T>.Criar: TDeleteBuilder<T>;
begin
  Result := TDeleteBuilder<T>.Create;
end;

function TDeleteBuilder<T>.Where(const ACondicao: string): TDeleteBuilder<T>;
begin
  FClausulaWhere := ACondicao;
  Result := Self;
end;

function TDeleteBuilder<T>.&Param(const ANome: string; const AValor: Integer): TDeleteBuilder<T>;
begin
  var LLista := TList<TPair<string, TValue>>.Create;
  try
    for var LP in FParametros do
      LLista.Add(LP);
    LLista.Add(TPair<string, TValue>.Create(ANome, TValue.From<Integer>(AValor)));
    FParametros := LLista.ToArray;
  finally
    LLista.Free;
  end;
  Result := Self;
end;

function TDeleteBuilder<T>.&Param(const ANome: string; const AValor: string): TDeleteBuilder<T>;
begin
  var LLista := TList<TPair<string, TValue>>.Create;
  try
    for var LP in FParametros do
      LLista.Add(LP);
    LLista.Add(TPair<string, TValue>.Create(ANome, TValue.From<string>(AValor)));
    FParametros := LLista.ToArray;
  finally
    LLista.Free;
  end;
  Result := Self;
end;

function TDeleteBuilder<T>.&Param(const ANome: string; const AValor: Currency): TDeleteBuilder<T>;
begin
  var LLista := TList<TPair<string, TValue>>.Create;
  try
    for var LP in FParametros do
      LLista.Add(LP);
    LLista.Add(TPair<string, TValue>.Create(ANome, TValue.From<Currency>(AValor)));
    FParametros := LLista.ToArray;
  finally
    LLista.Free;
  end;
  Result := Self;
end;

function TDeleteBuilder<T>.&Param(const ANome: string; const AValor: TDate): TDeleteBuilder<T>;
begin
  var LLista := TList<TPair<string, TValue>>.Create;
  try
    for var LP in FParametros do
      LLista.Add(LP);
    LLista.Add(TPair<string, TValue>.Create(ANome, TValue.From<TDate>(AValor)));
    FParametros := LLista.ToArray;
  finally
    LLista.Free;
  end;
  Result := Self;
end;

function TDeleteBuilder<T>.&Param(const ANome: string; const AValor: Double): TDeleteBuilder<T>;
begin
  var LLista := TList<TPair<string, TValue>>.Create;
  try
    for var LP in FParametros do
      LLista.Add(LP);
    LLista.Add(TPair<string, TValue>.Create(ANome, TValue.From<Double>(AValor)));
    FParametros := LLista.ToArray;
  finally
    LLista.Free;
  end;
  Result := Self;
end;

function TDeleteBuilder<T>.GerarSQL: string;
begin
  var LSQL := TStringBuilder.Create;
  try
    LSQL.Append('DELETE FROM ');
    LSQL.Append(TGeradorConsulta.ObterTabela<T>);

    if FClausulaWhere <> '' then
    begin
      LSQL.Append(' WHERE ');
      LSQL.Append(FClausulaWhere);
    end;

    Result := LSQL.ToString;
  finally
    LSQL.Free;
  end;
end;

procedure TDeleteBuilder<T>.VincularParametro(const AQuery: TFDQuery; const ANome: string; const AValor: TValue);
begin
  case AValor.Kind of
    tkInteger, tkInt64:
      AQuery.ParamByName(ANome).AsInteger := AValor.AsInteger;
    tkFloat:
      begin
        var LValor := AValor.AsExtended;
        if (AValor.TypeInfo <> nil) and (AValor.TypeInfo = TypeInfo(TDate)) then
        begin
          if LValor = 0 then
            AQuery.ParamByName(ANome).Clear
          else
            AQuery.ParamByName(ANome).AsDate := LValor;
        end
        else if (AValor.TypeInfo <> nil) and (AValor.TypeInfo = TypeInfo(Currency)) then
          AQuery.ParamByName(ANome).AsCurrency := LValor
        else
          AQuery.ParamByName(ANome).AsFloat := LValor;
      end;
    tkChar, tkString, tkWChar, tkLString, tkWString, tkUString:
      begin
        var LParam := AQuery.ParamByName(ANome);
        LParam.Size := Length(AValor.AsString);
        LParam.AsString := AValor.AsString;
      end;
  end;
end;

procedure TDeleteBuilder<T>.Preparar(const AQuery: TFDQuery);
begin
  AQuery.SQL.Text := GerarSQL;

  for var LP in FParametros do
    VincularParametro(AQuery, LP.Key, LP.Value);
end;

function TDeleteBuilder<T>.Executar: Integer;
begin
  var LQuery := TFDQuery.Create(nil);
  try
    LQuery.Connection := TConexao.ObterBancoDados;
    Preparar(LQuery);
    LQuery.ExecSQL;
    Result := LQuery.RowsAffected;
  finally
    LQuery.Free;
  end;
end;

{ TRepositorioORM<T> }

class function TRepositorioORM<T>.Consulta(const AAlias: string): TQueryBuilder<T>;
begin
  Result := TQueryBuilder<T>.Criar(AAlias);
end;

class function TRepositorioORM<T>.Consulta(const ACampos: array of string; const AAlias: string): TQueryBuilder<T>;
begin
  Result := TQueryBuilder<T>.Criar(ACampos, AAlias);
end;

class function TRepositorioORM<T>.Atualizacao: TUpdateBuilder<T>;
begin
  Result := TUpdateBuilder<T>.Criar;
end;

class function TRepositorioORM<T>.Exclusao: TDeleteBuilder<T>;
begin
  Result := TDeleteBuilder<T>.Criar;
end;

end.
