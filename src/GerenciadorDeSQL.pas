{TODO -oOwner -cGeneral : ActionItem}unit GerenciadorDeSQL;

interface
uses SysUtils, Classes;
type
 IField = Interface
 ['{15EA6897-E580-4E57-B6AE-4B5A911D00C9}']
 procedure SetNome(Value: String);
 function GetNome: String;
 property Nome: String read GetNome write SetNome;
 end;

 IJoin = interface
 ['{4BD52CAA-32C3-4102-8DBF-D3FF7ADD9058}']
 procedure SetJoin(Value: String);
 function GetJoin: String;
 property Join: String read GetJoin write SetJoin;
 end;
 ISelect = interface
 ['{4FB1939F-DCC8-48E7-97B3-BDECF46B9531}']
 procedure SetNomeTabela(Value: String);
 procedure SetCampo(vNomeCampo: String);
 procedure SetField(Value: IField);
 procedure SetUsaDistinct(Value: Boolean);
 procedure AddJoin(Value: IJoin);
 function GetSqlSelect: String;
 procedure SetHaving(Value: String);
 procedure SetWhere(Value: String);
 procedure SetOrderBy(Value: String);
 procedure SetGroupBy(Value: String);
 procedure LimparSqlGerado;
 procedure SetInnerJoin(Value: String);
 procedure SetLeftJoin(Value: String);
 procedure SetRightJoin(Value: String);
 procedure SetFirst(Value: Integer);
 procedure SetSkip(Value: Integer);
 procedure SetUsarPaginacao(Value: Boolean);
 property NomeTabela: String write SetNomeTabela;
 property Campo: String write SetCampo;
 property SqlSelect: String read GetSqlSelect;
 property Where: String write SetWhere;
 property OrdeBy: String write SetOrderBy;
 property GroupBy: String write SetGroupBy;
 property Having: String write SetHaving;
 property UsaDistinct: Boolean write SetUsaDistinct;
 property InnerJoin: String write SetInnerJoin;
 property LeftJoin: String write SetLeftJoin;
 property RightJoin: String write SetRightJoin;
 property First: Integer write SetFirst;
 property Skip: Integer write SetSkip;
 property UsarPaginacao: Boolean write SetUsarPaginacao;
 end;
 IUnion = interface
 ['{A36F07B8-41AE-4CB4-B68B-CFD7560D81A4}']
 procedure AddSelect(Value: ISelect);
 procedure SetOrderBy(Value: String);
 function GetSqlSelectUnion: String;
 property OrderBy: String write SetOrderBy;
 property SqlSelectUnion: String read GetSqlSelectUnion;
 end;
 TInnerJoin = class(TInterfacedObject, IJoin)
 private
 FInnerJoin: String;
 procedure SetJoin(value: String);
 function GetJoin: String;
 public
 constructor Create;
 destructor Destroy; override;
 end;
 TLeftJoin = class(TInterfacedObject, IJoin)
 private
 FLeftJoin: String;
 procedure SetJoin(value: String);
 function GetJoin: String;
 public
 constructor Create;
 destructor Destroy; override;
 end;
 TRigthJoin= class(TInterfacedObject, IJoin)
 private
 FRigthJoin: String;
 procedure SetJoin(value: String);
 function GetJoin: String;
 public
 constructor Create;
 destructor Destroy; override;
 end;
 TField = class(TInterfacedObject, IField)
 private
 FNome: String;
 procedure SetNome(Value: String);
 function GetNome: String;
 public
 constructor Create;
 destructor Destroy; override;
 end;

 TSelect = class(TInterfacedObject, ISelect)
 private
 FNomeTabela: String;
 FUsarPaginacao,
 FUsaDistinct: Boolean;
 FListaCampos: TInterfaceList;
 FListaJoins : TInterfaceList;
 FHaving,
 FGroupBy,
 FOrderBy,
 FWhere: String;
 FFirst,
 FSkip: Integer;
 procedure SetNomeTabela(Value: String);
 procedure SetCampo(vNomeCampo: String);
 procedure SetUsaDistinct(Value: Boolean);
 procedure LimparSqlGerado;
 procedure SetField(Value: IField);
 procedure AddJoin(Value: IJoin);
 procedure SetWhere(Value: String);
 procedure SetOrderBy(Value: String);
 procedure SetGroupBy(Value: String);
 function GetSqlSelect: String;
 procedure SetHaving(Value: String);
 procedure SetInnerJoin(Value: String);
 procedure SetLeftJoin(Value: String);
 procedure SetRightJoin(Value: String);
 procedure SetFirst(Value: Integer);
 procedure SetSkip(Value: Integer);
 procedure SetUsarPaginacao(Value: Boolean);
 public
 constructor Create;
 destructor Destroy; override;
 end;
 TUnion = class(TInterfacedObject, IUnion)
 private
 FStrOrderBy: String;
 FListSelect: TInterfaceList;
 procedure AddSelect(Value: ISelect);
 procedure SetOrderBy(Value: String);
 function GetSqlSelectUnion: String;
 public
 constructor Create;
 destructor Destroy; override;
 end;

 implementation
uses StrUtils;
{ TField }
constructor TField.Create;
begin
 inherited;
end;
destructor TField.Destroy;
begin
 inherited;
end;
function TField.GetNome: String;
begin
 Result:= FNome;
end;
procedure TField.SetNome(Value: String);
begin
 FNome:= Value;
end;
{ TSelect }
procedure TSelect.AddJoin(Value: IJoin);
begin
 FListaJoins.Add(Value);
end;
constructor TSelect.Create;
begin
 inherited;
 FFirst:= 0;
 FSkip := 0;
 FListaCampos:= TInterfaceList.Create;
 FListaJoins:= TInterfaceList.Create;
end;
destructor TSelect.Destroy;
begin
 FreeAndNil(FListaCampos);
 FreeAndNil(FListaJoins);
 inherited;
end;
function TSelect.GetSqlSelect: String;
var strSelect: TStringList;
 vstrCampo,
 vSeparator: String;
 i: Integer;
begin
 try
 strSelect:= TStringList.Create;
 if FUsaDistinct and FUsarPaginacao then
 strSelect.Add('SELECT FIRST '+IntToStr(FFirst)+' SKIP '+IntToStr(FSkip)+' DISTINCT')
 else
 if FUsaDistinct and not FUsarPaginacao then
 strSelect.Add('SELECT DISTINCT')
 else
 strSelect.Add('SELECT');
 vSeparator:= ' ';
 for i:= 0 to FListaCampos.Count -1 do
 begin
 vstrCampo:= vSeparator + IField(FListaCampos.Items[i]).Nome;
 strSelect.Add(vstrCampo);
 vSeparator:= ', ';
 end;
 strSelect.Add('FROM ' + FNomeTabela);
 for i:= 0 to FListaJoins.Count - 1 do
 strSelect.Add(IJoin(FListaJoins.Items[i]).Join);
 if FWhere <> EmptyStr then
 strSelect.Add(FWhere);
 if FGroupBy <> EmptyStr then
 strSelect.Add(FGroupBy);
 if FHaving <> EmptyStr then
 strSelect.Add(FHaving);
 if FOrderBy<> EmptyStr then
 strSelect.Add(FOrderBy);

 Result:= strSelect.Text;
 finally
 FreeAndNil(strSelect);
 end;
end;
procedure TSelect.LimparSqlGerado;
begin
 FListaCampos.Clear;
 FListaJoins.Clear;
 FWhere:= EmptyStr;
 FOrderBy:= EmptyStr;
 FGroupBy:= EmptyStr;
 FHaving:= EmptyStr;
 FFirst:= 0;
 FSkip := 0;
 FUsaDistinct := False;
 FUsarPaginacao:= False;
end;
procedure TSelect.SetCampo(vNomeCampo: String);
var vField: IField;
begin
 vField:= TField.Create;
 vField.Nome:= vNomeCampo;
 FListaCampos.Add(vField);
end;
procedure TSelect.SetField(Value: IField);
begin
 FListaCampos.Add(Value);
end;
procedure TSelect.SetFirst(Value: Integer);
begin
 FFirst:= Value;
end;
procedure TSelect.SetGroupBy(Value: String);
begin
 FGroupBy:= 'GROUP BY '+ Value;
end;
procedure TSelect.SetHaving(Value: String);
begin
 FHaving:= 'HAVING '+ Value;
end;
procedure TSelect.SetInnerJoin(Value: String);
var vInnerJoin: IJoin;
begin
 vInnerJoin:= TInnerJoin.Create;
 vInnerJoin.Join:= Value;
 FListaJoins.Add(vInnerJoin);
end;
procedure TSelect.SetLeftJoin(Value: String);
var vLeftJoin: IJoin;
begin
 vLeftJoin:= TLeftJoin.Create;
 vLeftJoin.Join:= Value;
 FListaJoins.Add(vLeftJoin);
end;
procedure TSelect.SetNomeTabela(Value: String);
begin
 FNomeTabela:= Value;
end;
procedure TSelect.SetOrderBy(Value: String);
begin
 FOrderBy:= 'ORDER BY '+ Value;
end;
procedure TSelect.SetRightJoin(Value: String);
var vRightJoin: IJoin;
begin
 vRightJoin:= TRigthJoin.Create;
 vRightJoin.Join:= Value;
 FListaJoins.Add(vRightJoin);
end;
procedure TSelect.SetSkip(Value: Integer);
begin
 FSkip:= Value;
end;
procedure TSelect.SetUsaDistinct(Value: Boolean);
begin
 FUsaDistinct:= Value;
end;
procedure TSelect.SetUsarPaginacao(Value: Boolean);
begin
 FUsarPaginacao:= Value;
end;
procedure TSelect.SetWhere(Value: String);
begin
 FWhere:= 'WHERE '+ Value;
end;
{ TInnerJoin }
constructor TInnerJoin.Create;
begin
 inherited;
end;
destructor TInnerJoin.Destroy;
begin
 inherited;
end;
function TInnerJoin.GetJoin: String;
begin
 Result:= FInnerJoin;
end;
procedure TInnerJoin.SetJoin(value: String);
begin
 FInnerJoin:= 'INNER JOIN ' + value;
end;
{ TLeftJoin }
constructor TLeftJoin.Create;
begin
 inherited;
end;
destructor TLeftJoin.Destroy;
begin
 inherited;
end;
function TLeftJoin.GetJoin: String;
begin
 Result:= FLeftJoin;
end;
procedure TLeftJoin.SetJoin(value: String);
begin
 FLeftJoin:= 'LEFT OUTER JOIN ' + value;
end;
{ TRigthJoin }
constructor TRigthJoin.Create;
begin
 inherited;
end;
destructor TRigthJoin.Destroy;
begin
 inherited;
end;
function TRigthJoin.GetJoin: String;
begin
 Result:= FRigthJoin;
end;
procedure TRigthJoin.SetJoin(value: String);
begin
 FRigthJoin:= 'RIGHT OUTER JOIN '+ value;
end;
{ TUnion }
procedure TUnion.AddSelect(Value: ISelect);
begin
 FListSelect.Add(Value);
end;
constructor TUnion.Create;
begin
 inherited;
 FListSelect:= TInterfaceList.Create;
end;
destructor TUnion.Destroy;
begin
 FreeAndNil(FListSelect);
 inherited;
end;
function TUnion.GetSqlSelectUnion: String;
var i: Integer;
 retStrUnion: TStringList;
 strUnion: String;
begin
 try
 retStrUnion:= TStringList.Create;
 strUnion:= '';
 for i:= 0 to FListSelect.Count - 1 do
 begin
 retStrUnion.Add(Trim(ISelect(FListSelect.Items[i]).SqlSelect));
 strUnion:= 'UNION ';
 if i < FListSelect.Count - 1 then
 retStrUnion.Add(strUnion);
 end;
 if FStrOrderBy <> EmptyStr then
 retStrUnion.Add(FStrOrderBy);
 Result:= retStrUnion.Text;
 finally
 FreeAndNil(retStrUnion);
 end;
end;
procedure TUnion.SetOrderBy(Value: String);
begin
 FStrOrderBy:= 'ORDER BY ' + Value;
end;
end.
