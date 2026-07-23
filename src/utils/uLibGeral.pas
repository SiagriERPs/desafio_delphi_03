unit uLibGeral;

interface

uses
  System.Classes, Vcl.StdCtrls, Data.DB;

type
  TStatusNegociacao = (snPendente, snAprovado, snConcluido, snCancelado);

  TUtils = class
  public
    class function ValidarFormatarCPFCNPJ(ATexto: string): String;
    class function StatusNegociacao(AStatus: TStatusNegociacao): string;
    class function RemoverMascaraDecimal(ATexto: String): Currency;
    class function FormatarData(ANomeField: string; ADataSet: TDataSet): string;
    class function FormatarValor(ANomeField: string; ADataSet: TDataSet): string;
  end;

implementation

uses
  System.SysUtils;

{ TUtils }

class function TUtils.FormatarData(ANomeField: string; ADataSet: TDataSet): string;
var
    Field: TField;
  begin
    Field := ADataSet.FindField(ANomeField);
    if (Field <> nil) and not Field.IsNull then
      Result := FormatDateTime('dd/mm/yyyy', Field.AsDateTime)
    else
      Result := '-';
end;

class function TUtils.FormatarValor(ANomeField: string; ADataSet: TDataSet): string;
var
  Field: TField;
begin
  Field := ADataSet.FindField(ANomeField);
  if (Field <> nil) and not Field.IsNull then
    Result := FormatFloat('R$ #,##0.00', Field.AsFloat)
  else
    Result := 'R$ 0,00';
end;

class function TUtils.RemoverMascaraDecimal(ATexto: String): Currency;
var
  lTexto: string;
begin
  lTexto := StringReplace(ATexto, '.','', []);
  lTexto := StringReplace(lTexto, '.','', []);

  Result := StrToCurrDef(lTexto, 0);
end;

class function TUtils.StatusNegociacao(AStatus: TStatusNegociacao): string;
begin
  case AStatus of
    snPendente: Result := 'Pendente';
    snAprovado: Result := 'Aprovado';
    snConcluido: Result := 'Concluído';
    snCancelado: Result := 'Cancelado';
  end;
end;

class function TUtils.ValidarFormatarCPFCNPJ(ATexto: string): String;
begin
  case Length(ATexto) of
    11:
    begin
      Result := Copy(ATexto,1,3) + '.' +
                Copy(ATexto,4,3) + '.' +
                Copy(ATexto,7,3) + '-' +
                Copy(ATexto,10,2);
    end;
    14:
    begin
      Result := Copy(ATexto,1,2) + '.' +
                Copy(ATexto,3,3) + '.' +
                Copy(ATexto,6,3) + '/' +
                Copy(ATexto,9,4) + '-' +
                Copy(ATexto,13,2);
    end;
  end;
end;

end.
