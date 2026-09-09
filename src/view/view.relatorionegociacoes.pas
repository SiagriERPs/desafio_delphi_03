unit view.relatorionegociacoes;

interface

uses
  Winapi.Windows, Winapi.Messages, Winapi.ShellAPI, System.SysUtils, System.Variants,
  System.Classes, Vcl.Graphics, Vcl.Controls, Vcl.Forms, Vcl.Dialogs, Vcl.StdCtrls,
  Vcl.ExtCtrls, Vcl.ComCtrls, Vcl.Printers, System.Generics.Collections,
  model.negociacao, model.enums;

type
  TFrmRelatorioNegociacoes = class(TForm)
    pnlRodape: TPanel;
    btnImprimir: TButton;
    btnFechar: TButton;
    redtRelatorio: TRichEdit;
    PrintDialog: TPrintDialog;
    procedure btnImprimirClick(Sender: TObject);
    procedure btnFecharClick(Sender: TObject);
  private
    FListaNegociacoes: TObjectList<TNegociacao>;
    FFiltroDescricao: string;
  public
    procedure ExibirRelatorio(ALista: TObjectList<TNegociacao>; const AFiltroDescricao: string);
  end;

var
  FrmRelatorioNegociacoes: TFrmRelatorioNegociacoes;

implementation

{$R *.dfm}

function FormatarDataRelatorio(const AData: TDateTime): string;
begin
  if AData > 0 then
    Result := FormatDateTime('dd/mm/yyyy hh:nn', AData)
  else
    Result := '-';
end;

procedure TFrmRelatorioNegociacoes.ExibirRelatorio(ALista: TObjectList<TNegociacao>; const AFiltroDescricao: string);
var
  Indice, LarguraRelatorio: Integer;
  Negociacao: TNegociacao;
  TotalGeral: Currency;
  Linha: string;
begin
  FListaNegociacoes := ALista;
  FFiltroDescricao := AFiltroDescricao;

  redtRelatorio.Clear;

  redtRelatorio.Lines.Add('=');
  redtRelatorio.Lines.Add('                                          ALIARE - CONTROLE DE NEGOCIAÇÕES                                              ');
  redtRelatorio.Lines.Add('                                          RELATÓRIO GERAL DE NEGOCIAÇÕES                                                ');
  redtRelatorio.Lines.Add('=');
  redtRelatorio.Lines.Add('Data de Emissão: ' + FormatDateTime('dd/mm/yyyy hh:nn:ss', Now));
  redtRelatorio.Lines.Add('Filtros Aplicados: ' + AFiltroDescricao);
  redtRelatorio.Lines.Add('-');
  redtRelatorio.Lines.Add(
    Format('%-8s | %-22s | %-22s | %-10s | %-16s | %-16s | %-16s | %-16s | %14s',
      ['CONTRATO', 'PRODUTOR', 'DISTRIBUIDOR', 'STATUS', 'DT. CADASTRO', 'DT. APROV.', 'DT. CONCL.', 'DT. CANC.', 'VALOR TOTAL']));
  redtRelatorio.Lines.Add('-');

  TotalGeral := 0;
  if Assigned(ALista) then
  begin
    for Indice := 0 to ALista.Count - 1 do
    begin
      Negociacao := ALista[Indice];
      TotalGeral := TotalGeral + Negociacao.ValorTotal;

      Linha := Format('%-8d | %-22s | %-22s | %-10s | %-16s | %-16s | %-16s | %-16s | %14s',
        [Negociacao.ID,
         Copy(Negociacao.NomeProdutor, 1, 22),
         Copy(Negociacao.NomeDistribuidor, 1, 22),
         Copy(Negociacao.Status.AsDisplay, 1, 10),
         FormatarDataRelatorio(Negociacao.DataCadastro),
         FormatarDataRelatorio(Negociacao.DataAprovacao),
         FormatarDataRelatorio(Negociacao.DataConclusao),
         FormatarDataRelatorio(Negociacao.DataCancelamento),
         FormatCurr('R$ #,##0.00', Negociacao.ValorTotal)]);
      redtRelatorio.Lines.Add(Linha);
    end;
  end;

  redtRelatorio.Lines.Add('-');
  redtRelatorio.Lines.Add(Format('Total de Registros: %d', [ALista.Count]));
  redtRelatorio.Lines.Add(Format('VALOR TOTAL GERAL DAS NEGOCIAÇÕES: %s', [FormatCurr('R$ #,##0.00', TotalGeral)]));
  redtRelatorio.Lines.Add('=');

  LarguraRelatorio := 0;
  for Indice := 0 to redtRelatorio.Lines.Count - 1 do
    if Length(redtRelatorio.Lines[Indice]) > LarguraRelatorio then
      LarguraRelatorio := Length(redtRelatorio.Lines[Indice]);

  for Indice := 0 to redtRelatorio.Lines.Count - 1 do
  begin
    Linha := redtRelatorio.Lines[Indice];
    if (Linha = '=') or (Linha = '-') then
      redtRelatorio.Lines[Indice] := StringOfChar(Linha[1], LarguraRelatorio);
  end;
end;

procedure TFrmRelatorioNegociacoes.btnImprimirClick(Sender: TObject);
begin
  if PrintDialog.Execute then
    redtRelatorio.Print('Relatório de Negociações - Aliare');
end;

procedure TFrmRelatorioNegociacoes.btnFecharClick(Sender: TObject);
begin
  Close;
end;

end.
