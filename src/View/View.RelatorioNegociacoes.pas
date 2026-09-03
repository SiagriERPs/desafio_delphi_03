unit View.RelatorioNegociacoes;

interface

uses
  Winapi.Windows,
  Winapi.Messages,
  System.SysUtils,
  System.Variants,
  System.Classes,
  System.Generics.Collections,
  Vcl.Graphics,
  Vcl.Controls,
  Vcl.Forms,
  Vcl.Dialogs,
  Vcl.ExtCtrls,
  Vcl.StdCtrls,
  Vcl.Buttons,
  Vcl.Grids,
  Vcl.DBGrids,
  Vcl.Printers,
  Data.DB,
  FireDAC.Comp.Client,
  Model.Entidade.Negociacao, FireDAC.Stan.Intf, FireDAC.Stan.Option,
  FireDAC.Stan.Param, FireDAC.Stan.Error, FireDAC.DatS, FireDAC.Phys.Intf,
  FireDAC.DApt.Intf, FireDAC.Comp.DataSet;

type
  TFrmRelatorioNegociacoes = class(TForm)
    PnlTop: TPanel;
    LblTitulo: TLabel;
    LblSubtitulo: TLabel;
    PnlBotoes: TPanel;
    BtnImprimir: TBitBtn;
    BtnFechar: TBitBtn;
    PnlFiltrosAplicados: TPanel;
    LblFiltros: TLabel;
    DBGridRelatorio: TDBGrid;
    DataSourceRelatorio: TDataSource;
    MemTableRelatorio: TFDMemTable;
    PnlTotalizador: TPanel;
    LblTotalContratos: TLabel;
    LblTotalValor: TLabel;
    PrintDialog: TPrintDialog;
    procedure FormCreate(Sender: TObject);
    procedure FormClose(Sender: TObject; var Action: TCloseAction);
    procedure BtnFecharClick(Sender: TObject);
    procedure BtnImprimirClick(Sender: TObject);
  private
    procedure ConfigurarTextos;
    procedure ConfigurarMemTable;
  public
    procedure ExibirRelatorio(ALista: TObjectList<TNegociacao>; const AFiltroInfo: string);
  end;

var
  FrmRelatorioNegociacoes: TFrmRelatorioNegociacoes;

implementation

{$R *.dfm}

procedure TFrmRelatorioNegociacoes.FormCreate(Sender: TObject);
begin
  ConfigurarTextos;
  ConfigurarMemTable;
end;

procedure TFrmRelatorioNegociacoes.ConfigurarTextos;
begin
  Caption := 'Relatório de Negociações';
  LblTitulo.Caption := 'Relatório de Negociações';
  LblSubtitulo.Caption := 'Controle e acompanhamento de negociações';
  BtnImprimir.Caption := 'Imprimir';
  BtnFechar.Caption := 'Fechar';

  DBGridRelatorio.Columns[0].Title.Caption := 'Contrato';
  DBGridRelatorio.Columns[1].Title.Caption := 'Nome do Produtor';
  DBGridRelatorio.Columns[2].Title.Caption := 'Nome do Distribuidor';
  DBGridRelatorio.Columns[3].Title.Caption := 'Status';
  DBGridRelatorio.Columns[4].Title.Caption := 'Data Cadastro';
  DBGridRelatorio.Columns[5].Title.Caption := 'Data Aprovação';
  DBGridRelatorio.Columns[6].Title.Caption := 'Data Conclusão';
  DBGridRelatorio.Columns[7].Title.Caption := 'Data Canc.';
  DBGridRelatorio.Columns[8].Title.Caption := 'Valor Total';
end;

procedure TFrmRelatorioNegociacoes.FormClose(Sender: TObject; var Action: TCloseAction);
begin
  Action := caFree;
end;

procedure TFrmRelatorioNegociacoes.ConfigurarMemTable;
begin
  MemTableRelatorio.FieldDefs.Clear;
  MemTableRelatorio.FieldDefs.Add('ID_CONTRATO', ftInteger);
  MemTableRelatorio.FieldDefs.Add('PRODUTOR_NOME', ftString, 100);
  MemTableRelatorio.FieldDefs.Add('DISTRIBUIDOR_NOME', ftString, 100);
  MemTableRelatorio.FieldDefs.Add('STATUS', ftString, 20);
  MemTableRelatorio.FieldDefs.Add('DATA_CADASTRO', ftDateTime);
  MemTableRelatorio.FieldDefs.Add('DATA_APROVACAO', ftDateTime);
  MemTableRelatorio.FieldDefs.Add('DATA_CONCLUSAO', ftDateTime);
  MemTableRelatorio.FieldDefs.Add('DATA_CANCELAMENTO', ftDateTime);
  MemTableRelatorio.FieldDefs.Add('VALOR_TOTAL', ftFloat);
  MemTableRelatorio.CreateDataSet;

  (MemTableRelatorio.FieldByName('VALOR_TOTAL') as TFloatField).DisplayFormat := 'R$ #,##0.00';
end;

procedure TFrmRelatorioNegociacoes.ExibirRelatorio(ALista: TObjectList<TNegociacao>; const AFiltroInfo: string);
var
  i: Integer;
  vTotalGeral: Double;
begin
  LblFiltros.Caption := 'Filtros aplicados: ' + AFiltroInfo;
  MemTableRelatorio.EmptyDataSet;
  vTotalGeral := 0;

  if Assigned(ALista) then
  begin
    for i := 0 to ALista.Count - 1 do
    begin
      MemTableRelatorio.Append;
      MemTableRelatorio.FieldByName('ID_CONTRATO').AsInteger := ALista[i].ID;
      MemTableRelatorio.FieldByName('PRODUTOR_NOME').AsString := ALista[i].NomeProdutor;
      MemTableRelatorio.FieldByName('DISTRIBUIDOR_NOME').AsString := ALista[i].NomeDistribuidor;
      MemTableRelatorio.FieldByName('STATUS').AsString := ALista[i].Status.ToString;
      MemTableRelatorio.FieldByName('DATA_CADASTRO').AsDateTime := ALista[i].DataCadastro;

      if ALista[i].DataAprovacao > 0 then
        MemTableRelatorio.FieldByName('DATA_APROVACAO').AsDateTime := ALista[i].DataAprovacao
      else
        MemTableRelatorio.FieldByName('DATA_APROVACAO').Clear;

      if ALista[i].DataConclusao > 0 then
        MemTableRelatorio.FieldByName('DATA_CONCLUSAO').AsDateTime := ALista[i].DataConclusao
      else
        MemTableRelatorio.FieldByName('DATA_CONCLUSAO').Clear;

      if ALista[i].DataCancelamento > 0 then
        MemTableRelatorio.FieldByName('DATA_CANCELAMENTO').AsDateTime := ALista[i].DataCancelamento
      else
        MemTableRelatorio.FieldByName('DATA_CANCELAMENTO').Clear;

      MemTableRelatorio.FieldByName('VALOR_TOTAL').AsFloat := ALista[i].ValorTotal;
      MemTableRelatorio.Post;

      vTotalGeral := vTotalGeral + ALista[i].ValorTotal;
    end;
  end;

  LblTotalContratos.Caption := Format('Total de Contratos: %d', [MemTableRelatorio.RecordCount]);
  LblTotalValor.Caption := Format('Valor Total: %s', [FormatFloat('R$ #,##0.00', vTotalGeral)]);
  ShowModal;
end;

procedure TFrmRelatorioNegociacoes.BtnFecharClick(Sender: TObject);
begin
  Close;
end;

procedure TFrmRelatorioNegociacoes.BtnImprimirClick(Sender: TObject);
var
  i, vLinha, vMargemEsq, vLarguraUtil: Integer;
  vColunaX: Integer;

  function TextoAjustado(const ATexto: string; ALargura: Integer): string;
  begin
    Result := ATexto;
    while (Result <> '') and (Printer.Canvas.TextWidth(Result) > ALargura) do
      Delete(Result, Length(Result), 1);

    if Result <> ATexto then
    begin
      while (Result <> '') and (Printer.Canvas.TextWidth(Result + '...') > ALargura) do
        Delete(Result, Length(Result), 1);
      Result := Result + '...';
    end;
  end;

  procedure ImprimirColuna(const ATexto: string; APercentual: Integer);
  var
    vLargura: Integer;
  begin
    vLargura := (vLarguraUtil * APercentual) div 1000;
    Printer.Canvas.TextOut(vColunaX, vLinha, TextoAjustado(ATexto, vLargura - 8));
    Inc(vColunaX, vLargura);
  end;
begin
  if not PrintDialog.Execute then Exit;

  Printer.Orientation := poLandscape;
  Printer.BeginDoc;
  try
    Printer.Canvas.Font.Name := 'Arial';
    Printer.Canvas.Font.Size := 14;
    Printer.Canvas.Font.Style := [fsBold];

    vMargemEsq := 100;
    vLarguraUtil := Printer.PageWidth - (vMargemEsq * 2);
    vLinha := 100;

    Printer.Canvas.TextOut(vMargemEsq, vLinha, 'ALIARE - RELATÓRIO DE NEGOCIAÇÕES DE INSUMOS');
    vLinha := vLinha + Printer.Canvas.TextHeight('Ag') + 20;

    Printer.Canvas.Font.Size := 9;
    Printer.Canvas.Font.Style := [];
    Printer.Canvas.TextOut(vMargemEsq, vLinha, LblFiltros.Caption + ' | Emissão: ' + DateTimeToStr(Now));
    vLinha := vLinha + Printer.Canvas.TextHeight('Ag') + 15;

    // Cabeçalho de colunas
    Printer.Canvas.Font.Style := [fsBold];
    vColunaX := vMargemEsq;
    ImprimirColuna('Contrato', 60);
    ImprimirColuna('Produtor', 190);
    ImprimirColuna('Distribuidor', 190);
    ImprimirColuna('Status', 100);
    ImprimirColuna('Dt Cadastro', 90);
    ImprimirColuna('Dt Aprov.', 90);
    ImprimirColuna('Dt Concl.', 90);
    ImprimirColuna('Dt Canc.', 90);
    ImprimirColuna('Valor Total', 100);
    vLinha := vLinha + Printer.Canvas.TextHeight('Ag') + 15;

    Printer.Canvas.Font.Style := [];
    MemTableRelatorio.First;
    while not MemTableRelatorio.Eof do
    begin
      vColunaX := vMargemEsq;
      ImprimirColuna(MemTableRelatorio.FieldByName('ID_CONTRATO').AsString, 60);
      ImprimirColuna(MemTableRelatorio.FieldByName('PRODUTOR_NOME').AsString, 190);
      ImprimirColuna(MemTableRelatorio.FieldByName('DISTRIBUIDOR_NOME').AsString, 190);
      ImprimirColuna(MemTableRelatorio.FieldByName('STATUS').AsString, 100);
      ImprimirColuna(FormatDateTime('dd/mm/yyyy', MemTableRelatorio.FieldByName('DATA_CADASTRO').AsDateTime), 90);

      if not MemTableRelatorio.FieldByName('DATA_APROVACAO').IsNull then
        ImprimirColuna(FormatDateTime('dd/mm/yyyy', MemTableRelatorio.FieldByName('DATA_APROVACAO').AsDateTime), 90)
      else
        ImprimirColuna('-', 90);

      if not MemTableRelatorio.FieldByName('DATA_CONCLUSAO').IsNull then
        ImprimirColuna(FormatDateTime('dd/mm/yyyy', MemTableRelatorio.FieldByName('DATA_CONCLUSAO').AsDateTime), 90)
      else
        ImprimirColuna('-', 90);

      if not MemTableRelatorio.FieldByName('DATA_CANCELAMENTO').IsNull then
        ImprimirColuna(FormatDateTime('dd/mm/yyyy', MemTableRelatorio.FieldByName('DATA_CANCELAMENTO').AsDateTime), 90)
      else
        ImprimirColuna('-', 90);

      ImprimirColuna(FormatFloat('R$ #,##0.00', MemTableRelatorio.FieldByName('VALOR_TOTAL').AsFloat), 100);

      vLinha := vLinha + Printer.Canvas.TextHeight('Ag') + 15;
      MemTableRelatorio.Next;
    end;

    vLinha := vLinha + 15;
    Printer.Canvas.Font.Style := [fsBold];
    Printer.Canvas.TextOut(vMargemEsq, vLinha, LblTotalContratos.Caption + '   |   ' + LblTotalValor.Caption);
  finally
    Printer.EndDoc;
  end;
end;

end.
