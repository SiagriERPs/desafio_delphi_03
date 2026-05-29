unit frmRelatorioNegociacoes;

interface

uses
  Winapi.Windows, Winapi.Messages,
  System.SysUtils, System.Variants, System.Classes,
  Vcl.Graphics, Vcl.Controls, Vcl.Forms, Vcl.Dialogs,
  Vcl.StdCtrls, Vcl.Grids, Vcl.ExtCtrls;

type
  TfrmRelatorioNegociacoes = class(TForm)
    pnlTop: TPanel;
    lblTitulo: TLabel;
    memRelatorio: TMemo;
    grdRelatorio: TStringGrid;
    pnlBotoes: TPanel;
    btnImprimir: TButton;
    btnFechar: TButton;
    procedure FormShow(Sender: TObject);
    procedure btnFecharClick(Sender: TObject);
  public
    class procedure Abrir(AOwner: TComponent);
  private
    procedure GerarRelatorio;
  end;

implementation

{$R *.dfm}

uses
  Conexao,
  FireDAC.Comp.Client,
  FireDAC.Stan.Async,
  FireDAC.DApt;

{ TfrmRelatorioNegociacoes }

class procedure TfrmRelatorioNegociacoes.Abrir(AOwner: TComponent);
var
  LFrm: TfrmRelatorioNegociacoes;
begin
  LFrm := TfrmRelatorioNegociacoes.Create(AOwner);
  try
    LFrm.ShowModal;
  finally
    LFrm.Free;
  end;
end;

procedure TfrmRelatorioNegociacoes.FormShow(Sender: TObject);
begin
  GerarRelatorio;
end;

procedure TfrmRelatorioNegociacoes.GerarRelatorio;
var
  LQry: TFDQuery;
  LTotalGeral: Currency;
  LContP, LContA, LContC, LContX: Integer;
begin
  memRelatorio.Clear;

  if not TConexao.Conectado then
  begin
    memRelatorio.Lines.Add('ERRO: Sem conex'#227'o com o banco de dados.');
    Exit;
  end;

  LTotalGeral := 0;
  LContP := 0; LContA := 0; LContC := 0; LContX := 0;

  memRelatorio.Lines.Add('======================================================');
  memRelatorio.Lines.Add('         RELAT'#211'RIO GERAL DE NEGOCIA'#199#213'ES             ');
  memRelatorio.Lines.Add('  Emitido em: ' + FormatDateTime('dd/mm/yyyy hh:nn:ss', Now));
  memRelatorio.Lines.Add('======================================================');
  memRelatorio.Lines.Add('');

  LQry := TFDQuery.Create(nil);
  try
    LQry.Connection := TConexao.Instancia;
    LQry.SQL.Text :=
      'SELECT N.ID, P.NOME AS PRODUTOR, D.NOME AS DISTRIBUIDOR, ' +
      '       N.TOTAL, N.STATUS ' +
      'FROM NEGOCIACAO N ' +
      'JOIN PRODUTOR P ON P.ID = N.ID_PRODUTOR ' +
      'JOIN DISTRIBUIDOR D ON D.ID = N.ID_DISTRIBUIDOR ' +
      'ORDER BY N.STATUS, N.ID';
    LQry.Open;

    while not LQry.Eof do
    begin
      case LQry.FieldByName('STATUS').AsString[1] of
        'P': begin Inc(LContP); memRelatorio.Lines.Add('[PENDENTE ]'); end;
        'A': begin Inc(LContA); memRelatorio.Lines.Add('[APROVADA ]'); end;
        'C': begin Inc(LContC); memRelatorio.Lines.Add('[CONCLU'#205'DA]'); end;
        'X': begin Inc(LContX); memRelatorio.Lines.Add('[CANCELADA]'); end;
      end;

      memRelatorio.Lines.Add(
        '  Neg. #' + LQry.FieldByName('ID').AsString);
      memRelatorio.Lines.Add(
        '  Produtor    : ' + LQry.FieldByName('PRODUTOR').AsString);
      memRelatorio.Lines.Add(
        '  Distribuidor: ' + LQry.FieldByName('DISTRIBUIDOR').AsString);
      memRelatorio.Lines.Add(
        '  Total       : R$ ' + FormatFloat('#,##0.00', LQry.FieldByName('TOTAL').AsCurrency));
      memRelatorio.Lines.Add('  ------------------------------------------------');

      LTotalGeral := LTotalGeral + LQry.FieldByName('TOTAL').AsCurrency;
      LQry.Next;
    end;
  finally
    LQry.Free;
  end;

  memRelatorio.Lines.Add('');
  memRelatorio.Lines.Add('======================================================');
  memRelatorio.Lines.Add('RESUMO');
  memRelatorio.Lines.Add('  Pendentes : ' + IntToStr(LContP));
  memRelatorio.Lines.Add('  Aprovadas : ' + IntToStr(LContA));
  memRelatorio.Lines.Add('  Conclu'#237'das: ' + IntToStr(LContC));
  memRelatorio.Lines.Add('  Canceladas: ' + IntToStr(LContX));
  memRelatorio.Lines.Add('  Total Geral (excl. canceladas): R$ ' +
    FormatFloat('#,##0.00', LTotalGeral));
  memRelatorio.Lines.Add('======================================================');
end;

procedure TfrmRelatorioNegociacoes.btnFecharClick(Sender: TObject);
begin
  Close;
end;

end.
