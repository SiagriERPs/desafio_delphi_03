unit uMapeador;

interface

uses
  System.Rtti,
  System.Generics.Collections,
  Data.DB,
  FireDAC.Comp.Client;

type
  TMapeador = class
    class function MapearDoBanco<T: class, constructor>(AQuery: TFDQuery): T;
    class function MapearListaDoBanco<T: class, constructor>(AQuery: TFDQuery): TObjectList<T>;
  end;

implementation

uses
  System.SysUtils,
  System.TypInfo,
  System.Variants;

class function TMapeador.MapearDoBanco<T>(AQuery: TFDQuery): T;
var
  LProp: TRttiProperty;
  LField: TRttiField;
  LTipProp: TRttiType;
  LNomeCampo: string;
  LCampo: TField;
  LValor: TValue;
begin
  Result := T.Create;
  LTipProp := TRttiContext.Create.GetType(T);
  LField := nil;

  for LProp in LTipProp.GetProperties do
  begin
    if not LProp.IsWritable then
    begin
      LField := LTipProp.GetField('F' + LProp.Name);
      if LField = nil then Continue;
    end;

    LNomeCampo := LProp.Name;
    LCampo := AQuery.FindField(LNomeCampo);
    if LCampo = nil then Continue;

    if LProp.PropertyType.Handle = TypeInfo(TDate) then
      LValor := TValue.From<TDate>(LCampo.AsDateTime)
    else
      case LProp.PropertyType.Handle.Kind of
        tkInteger, tkInt64:
          LValor := TValue.From<Integer>(LCampo.AsInteger);
        tkFloat:
          if LProp.PropertyType.Handle = TypeInfo(Currency) then
            LValor := TValue.From<Currency>(LCampo.AsCurrency)
          else
            LValor := TValue.From<Double>(LCampo.AsFloat);
        tkChar, tkString, tkWChar, tkLString, tkWString, tkUString:
          LValor := TValue.From<string>(LCampo.AsString);
        tkEnumeration:
          if LProp.PropertyType.Handle = TypeInfo(Boolean) then
            LValor := TValue.From<Boolean>(LCampo.AsBoolean)
          else if (LCampo.DataType in [ftString, ftFixedChar, ftWideString]) and (LCampo.AsString <> '') then
            LValor := TValue.FromOrdinal(
              LProp.PropertyType.Handle, Ord(LCampo.AsString[1]))
          else
            LValor := TValue.FromOrdinal(
              LProp.PropertyType.Handle, LCampo.AsInteger);
      else
        LValor := TValue.FromVariant(LCampo.Value);
      end;

    if LProp.IsWritable then
      LProp.SetValue(Pointer(Result), LValor)
    else
      LField.SetValue(Pointer(Result), LValor);
  end;

end;

class function TMapeador.MapearListaDoBanco<T>(AQuery: TFDQuery): TObjectList<T>;
begin
  Result := TObjectList<T>.Create(True);
  while not AQuery.EOF do
  begin
    Result.Add(MapearDoBanco<T>(AQuery));
    AQuery.Next;
  end;
end;

end.
