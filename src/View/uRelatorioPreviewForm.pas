unit uRelatorioPreviewForm;

interface

uses
  Winapi.Windows, Winapi.Messages, System.SysUtils, System.Variants, System.Classes,
  System.Generics.Collections, Vcl.Graphics, Vcl.Controls, Vcl.Forms, Vcl.Dialogs,
  Vcl.ExtCtrls, Vcl.StdCtrls, Vcl.ComCtrls, Vcl.Printers, uNegociacaoResumo;

type
  TfrmRelatorioPreview = class(TForm)
    RichEdit1: TRichEdit;
    pnlBotoes: TPanel;
    btnImprimir: TButton;
    btnFechar: TButton;
    procedure btnImprimirClick(Sender: TObject);
    procedure btnFecharClick(Sender: TObject);
  private
  public
    procedure Carregar(AResumos: TObjectList<TNegociacaoResumo>);
  end;

implementation

{$R *.dfm}

function FormatarDataRelatorio(const AData: TDateTime): string;
begin
  if AData = 0 then
    Result := '-'
  else
    Result := DateToStr(AData);
end;

procedure TfrmRelatorioPreview.Carregar(AResumos: TObjectList<TNegociacaoResumo>);
const
  LARGURA_LINHA = 118;
var
  LResumo: TNegociacaoResumo;
  LTotalGeral: Currency;
  LLinha: string;
begin
  RichEdit1.Lines.BeginUpdate;
  try
    RichEdit1.Lines.Clear;
    RichEdit1.Lines.Add('CONTROLEX - RELATÓRIO DE NEGOCIAÇÕES');
    RichEdit1.Lines.Add('Emitido em: ' + DateTimeToStr(Now));
    RichEdit1.Lines.Add(StringOfChar('-', LARGURA_LINHA));
    RichEdit1.Lines.Add(Format('%-6s %-20s %-20s %-11s %-11s %-11s %-11s %14s',
      ['Cód', 'Produtor', 'Distribuidor', 'Cadastro', 'Aprovação', 'Conclusão', 'Cancelam.', 'Valor Total']));
    RichEdit1.Lines.Add(StringOfChar('-', LARGURA_LINHA));

    LTotalGeral := 0;
    for LResumo in AResumos do
    begin
      LLinha := Format('%-6d %-20s %-20s %-11s %-11s %-11s %-11s %14s',
        [LResumo.NroNegociacao,
         Copy(LResumo.NomeProdutor, 1, 20),
         Copy(LResumo.NomeDistribuidor, 1, 20),
         FormatarDataRelatorio(LResumo.DataCadastro),
         FormatarDataRelatorio(LResumo.DataAprovacao),
         FormatarDataRelatorio(LResumo.DataConclusao),
         FormatarDataRelatorio(LResumo.DataCancelamento),
         FormatFloat('#,##0.00', LResumo.ValorTotal)]);
      RichEdit1.Lines.Add(LLinha);
      LTotalGeral := LTotalGeral + LResumo.ValorTotal;
    end;

    RichEdit1.Lines.Add(StringOfChar('-', LARGURA_LINHA));
    RichEdit1.Lines.Add(Format('Total de negocia'#231#245'es: %d', [AResumos.Count]));
    RichEdit1.Lines.Add(Format('Valor total geral: %14s', [FormatFloat('R$ #,##0.00', LTotalGeral)]));
  finally
    RichEdit1.Lines.EndUpdate;
  end;
end;

procedure TfrmRelatorioPreview.btnImprimirClick(Sender: TObject);
begin
  Printer.Orientation := poLandscape;
  RichEdit1.Print('ControleX - Relatório de Negociações');
end;

procedure TfrmRelatorioPreview.btnFecharClick(Sender: TObject);
begin
  Close;
end;

end.
