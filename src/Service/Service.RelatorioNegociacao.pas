unit Service.RelatorioNegociacao;

interface

uses
  System.Generics.Collections,
  Model.Negociacao;

type
  TRelatorioNegociacao = class
    class function GerarHtml(const AResultado: TObjectList<TNegociacao>): string;
  end;

implementation

uses
  System.SysUtils,
  System.StrUtils,
  System.Math,
  System.Generics.Defaults;

class function TRelatorioNegociacao.GerarHtml(const AResultado: TObjectList<TNegociacao>): string;

  function Fmt(const AValor: Currency): string;
  begin
    Result := FormatCurr('R$ #,##0.00', AValor);
  end;

  function SvgNum(const AValor: Double): string;
  var
    LFS: TFormatSettings;
  begin
    LFS := TFormatSettings.Create;
    LFS.DecimalSeparator := '.';
    LFS.ThousandSeparator := #0;
    Result := FormatFloat('0.0', AValor, LFS);
  end;

var
  LHtml: TStringBuilder;
  LNeg: TNegociacao;
  LTotal: Currency;
  LCountP, LCountA, LCountC, LCountX: Integer;
  LValP, LValA, LValC, LValX: Currency;
  LProdDict: TDictionary<string, Currency>;
  LProdArr: TArray<TPair<string, Currency>>;
  LComp: IComparer<TPair<string, Currency>>;
  I, J, LMaxProd: Integer;
  LMaxBar: Currency;
  LBarW: Double;
begin
  LTotal := 0;
  LCountP := 0; LCountA := 0; LCountC := 0; LCountX := 0;
  LValP := 0; LValA := 0; LValC := 0; LValX := 0;
  LProdDict := TDictionary<string, Currency>.Create;
  try
    for LNeg in AResultado do
    begin
      LTotal := LTotal + LNeg.ValorTotal;
      case LNeg.Status of
        stPendente:  begin Inc(LCountP); LValP := LValP + LNeg.ValorTotal; end;
        stAprovada:  begin Inc(LCountA); LValA := LValA + LNeg.ValorTotal; end;
        stConcluida: begin Inc(LCountC); LValC := LValC + LNeg.ValorTotal; end;
        stCancelada: begin Inc(LCountX); LValX := LValX + LNeg.ValorTotal; end;
      end;
      if LProdDict.ContainsKey(LNeg.NomeProdutor) then
        LProdDict[LNeg.NomeProdutor] := LProdDict[LNeg.NomeProdutor] + LNeg.ValorTotal
      else
        LProdDict.Add(LNeg.NomeProdutor, LNeg.ValorTotal);
    end;

    LHtml := TStringBuilder.Create;
    try
      LHtml.Append('<html><head><meta charset="utf-8"><title>Relatorio de Negociacoes</title>');
      LHtml.Append(
        '<style>' +
        'body{font-family:Segoe UI;font-size:12px;padding:24px;}' +
        '.cards{display:flex;gap:12px;margin-bottom:24px;flex-wrap:wrap;}' +
        '.card{background:#fff;border-radius:8px;padding:16px 20px;' +
        'box-shadow:0 1px 4px rgba(0,0,0,0.08);flex:1;min-width:140px;}' +
        '.lbl{font-size:11px;text-transform:uppercase;color:#888;}' +
        '.val{font-size:22px;font-weight:700;margin-top:4px;}' +
        '.g{border-left:4px solid #27ae60}  .b{border-left:4px solid #2980b9}' +
        '.o{border-left:4px solid #e67e22}  .p{border-left:4px solid #8e44ad}' +
        '.cx{display:flex;gap:16px;margin-bottom:24px;flex-wrap:wrap;}' +
        '.cb{background:#fff;border-radius:8px;padding:16px;' +
        'box-shadow:0 1px 4px rgba(0,0,0,0.08);flex:1;min-width:280px;}' +
        '.cb h3{font-size:14px;margin-bottom:12px;color:#463E1D;}' +
        'table{border-collapse:collapse;width:100%;}' +
        'th,td{border:1px solid #ccc;padding:4px 8px;text-align:left;}' +
        'th{background:#463E1D;color:white;}' +
        '</style></head><body>');

      LHtml.Append('<h2>Relatorio de Negociacoes</h2>');

      LHtml.Append('<div class="cards">');
      LHtml.AppendFormat(
        '<div class="card g"><div class="lbl">Total negociacoes</div><div class="val">%d</div></div>' +
        '<div class="card b"><div class="lbl">Valor total</div><div class="val">%s</div></div>' +
        '<div class="card o"><div class="lbl">Pendentes</div><div class="val">%d</div></div>' +
        '<div class="card p"><div class="lbl">Aprovadas</div><div class="val">%d</div></div>',
        [AResultado.Count, Fmt(LTotal), LCountP, LCountA]);
      LHtml.Append('</div>');

      LHtml.Append('<div class="cx">');

      LHtml.Append('<div class="cb"><h3>Valor total por status</h3>');
      LMaxBar := 0;
      if LValP > LMaxBar then LMaxBar := LValP;
      if LValA > LMaxBar then LMaxBar := LValA;
      if LValC > LMaxBar then LMaxBar := LValC;
      if LValX > LMaxBar then LMaxBar := LValX;

      LHtml.Append('<svg viewBox="0 0 500 148" style="width:100%;height:auto;font-family:Segoe UI,sans-serif;font-size:12px;">');
      LHtml.Append('<text x="5" y="22" fill="#e67e22">Pendente</text>');
      if LMaxBar > 0 then LBarW := (LValP / LMaxBar) * 260 else LBarW := 2;
      if LBarW < 2 then LBarW := 2;
      LHtml.Append('<rect x="110" y="8" width="' + FormatFloat('0', LBarW) + '" height="18" fill="#e67e22" rx="3"/>');
      LHtml.Append('<text x="380" y="22" fill="#333">' + Fmt(LValP) + '</text>');

      LHtml.Append('<text x="5" y="54" fill="#2980b9">Aprovada</text>');
      if LMaxBar > 0 then LBarW := (LValA / LMaxBar) * 260 else LBarW := 2;
      if LBarW < 2 then LBarW := 2;
      LHtml.Append('<rect x="110" y="40" width="' + FormatFloat('0', LBarW) + '" height="18" fill="#2980b9" rx="3"/>');
      LHtml.Append('<text x="380" y="54" fill="#333">' + Fmt(LValA) + '</text>');

      LHtml.Append('<text x="5" y="86" fill="#27ae60">Concluida</text>');
      if LMaxBar > 0 then LBarW := (LValC / LMaxBar) * 260 else LBarW := 2;
      if LBarW < 2 then LBarW := 2;
      LHtml.Append('<rect x="110" y="72" width="' + FormatFloat('0', LBarW) + '" height="18" fill="#27ae60" rx="3"/>');
      LHtml.Append('<text x="380" y="86" fill="#333">' + Fmt(LValC) + '</text>');

      LHtml.Append('<text x="5" y="118" fill="#c0392b">Cancelada</text>');
      if LMaxBar > 0 then LBarW := (LValX / LMaxBar) * 260 else LBarW := 2;
      if LBarW < 2 then LBarW := 2;
      LHtml.Append('<rect x="110" y="104" width="' + FormatFloat('0', LBarW) + '" height="18" fill="#c0392b" rx="3"/>');
      LHtml.Append('<text x="380" y="118" fill="#333">' + Fmt(LValX) + '</text>');
      LHtml.Append('</svg></div>');

      LHtml.Append('<div class="cb"><h3>Quantidade por status</h3>');
      LHtml.Append('<svg viewBox="0 0 400 220" style="width:100%;height:auto;font-family:Segoe UI,sans-serif;font-size:12px;">');
      var LCirc := 2 * PI * 75;
      var LAcc: Double := 0;
      var LTot := AResultado.Count;

      if LCountP > 0 then
      begin
        var LSeg := (LCountP / LTot) * LCirc;
        LHtml.Append('<circle cx="95" cy="110" r="75" fill="none" stroke="#e67e22" stroke-width="24" stroke-dasharray="' +
          SvgNum(LSeg) + ' ' + SvgNum(LCirc - LSeg) + '" stroke-dashoffset="' + SvgNum(-LAcc) +
          '" transform="rotate(-90 95 110)"/>');
        LAcc := LAcc + LSeg;
      end;
      if LCountA > 0 then
      begin
        var LSeg := (LCountA / LTot) * LCirc;
        LHtml.Append('<circle cx="95" cy="110" r="75" fill="none" stroke="#2980b9" stroke-width="24" stroke-dasharray="' +
          SvgNum(LSeg) + ' ' + SvgNum(LCirc - LSeg) + '" stroke-dashoffset="' + SvgNum(-LAcc) +
          '" transform="rotate(-90 95 110)"/>');
        LAcc := LAcc + LSeg;
      end;
      if LCountC > 0 then
      begin
        var LSeg := (LCountC / LTot) * LCirc;
        LHtml.Append('<circle cx="95" cy="110" r="75" fill="none" stroke="#27ae60" stroke-width="24" stroke-dasharray="' +
          SvgNum(LSeg) + ' ' + SvgNum(LCirc - LSeg) + '" stroke-dashoffset="' + SvgNum(-LAcc) +
          '" transform="rotate(-90 95 110)"/>');
        LAcc := LAcc + LSeg;
      end;
      if LCountX > 0 then
      begin
        var LSeg := (LCountX / LTot) * LCirc;
        LHtml.Append('<circle cx="95" cy="110" r="75" fill="none" stroke="#c0392b" stroke-width="24" stroke-dasharray="' +
          SvgNum(LSeg) + ' ' + SvgNum(LCirc - LSeg) + '" stroke-dashoffset="' + SvgNum(-LAcc) +
          '" transform="rotate(-90 95 110)"/>');
      end;

      LHtml.Append(
        '<rect x="195" y="45" width="12" height="12" fill="#e67e22" rx="2"/>' +
        '<text x="213" y="55" fill="#333">Pendente: ' + IntToStr(LCountP) + ' (' +
        SvgNum((LCountP / LTot) * 100) + '%)</text>' +
        '<rect x="195" y="70" width="12" height="12" fill="#2980b9" rx="2"/>' +
        '<text x="213" y="80" fill="#333">Aprovada: ' + IntToStr(LCountA) + ' (' +
        SvgNum((LCountA / LTot) * 100) + '%)</text>' +
        '<rect x="195" y="95" width="12" height="12" fill="#27ae60" rx="2"/>' +
        '<text x="213" y="105" fill="#333">Concluida: ' + IntToStr(LCountC) + ' (' +
        SvgNum((LCountC / LTot) * 100) + '%)</text>' +
        '<rect x="195" y="120" width="12" height="12" fill="#c0392b" rx="2"/>' +
        '<text x="213" y="130" fill="#333">Cancelada: ' + IntToStr(LCountX) + ' (' +
        SvgNum((LCountX / LTot) * 100) + '%)</text>');
      LHtml.Append('</svg></div></div>');

      if LProdDict.Count > 0 then
      begin
        LComp := TComparer<TPair<string, Currency>>.Construct(
          function(const A, B: TPair<string, Currency>): Integer
          begin Result := -CompareValue(A.Value, B.Value); end);
        LProdArr := LProdDict.ToArray;
        TArray.Sort<TPair<string, Currency>>(LProdArr, LComp);

        LMaxProd := Min(10, Length(LProdArr));
        LHtml.Append('<div class="cx"><div class="cb"><h3>Valor por produtor (top 10)</h3>');
        LHtml.Append('<svg viewBox="0 0 620 ' + IntToStr(LMaxProd * 32 + 20) + '" style="width:100%;height:auto;font-family:Segoe UI,sans-serif;font-size:12px;">');

        LMaxBar := 0;
        for I := 0 to LMaxProd - 1 do
          if LProdArr[I].Value > LMaxBar then LMaxBar := LProdArr[I].Value;

        for I := 0 to LMaxProd - 1 do
        begin
          J := I * 32 + 8;
          LHtml.Append('<text x="5" y="' + IntToStr(J + 14) + '" fill="#2980b9">' + LProdArr[I].Key + '</text>');
          if LMaxBar > 0 then LBarW := (LProdArr[I].Value / LMaxBar) * 240 else LBarW := 2;
          if LBarW < 2 then LBarW := 2;
          LHtml.Append('<rect x="230" y="' + IntToStr(J) + '" width="' + FormatFloat('0', LBarW) +
            '" height="18" fill="#2980b9" rx="3"/>');
          LHtml.Append('<text x="490" y="' + IntToStr(J + 14) + '" fill="#333">' + Fmt(LProdArr[I].Value) + '</text>');
        end;

        LHtml.Append('</svg></div></div>');
      end;

      LHtml.Append('<table><tr>');
      LHtml.Append('<th>Cod.</th><th>Produtor</th><th>Distribuidor</th><th>Status</th>');
      LHtml.Append('<th>Dt.Cadastro</th><th>Dt.Aprovacao</th><th>Dt.Conclusao</th><th>Dt.Cancelamento</th><th>Total</th>');
      LHtml.Append('</tr>');

      for LNeg in AResultado do
        LHtml.AppendFormat(
          '<tr><td>%d</td><td>%s</td><td>%s</td><td>%s</td><td>%s</td><td>%s</td><td>%s</td><td>%s</td><td>%s</td></tr>',
          [LNeg.Identificador, LNeg.NomeProdutor, LNeg.NomeDistribuidor,
           StatusParaRotulo(LNeg.Status), DateToStr(LNeg.DataCadastro),
           IfThen(LNeg.DataAprovacao > 0, DateToStr(LNeg.DataAprovacao), ''),
           IfThen(LNeg.DataConclusao > 0, DateToStr(LNeg.DataConclusao), ''),
           IfThen(LNeg.DataCancelamento > 0, DateToStr(LNeg.DataCancelamento), ''),
           Fmt(LNeg.ValorTotal)]);

      LHtml.Append('</table></body></html>');
      Result := LHtml.ToString;
    finally
      LHtml.Free;
    end;
  finally
    LProdDict.Free;
  end;
end;

end.
