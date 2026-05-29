unit frmNegociacaoStatus;

interface

uses
  Winapi.Windows, Winapi.Messages,
  System.SysUtils, System.Variants, System.Classes,
  Vcl.Graphics, Vcl.Controls, Vcl.Forms, Vcl.Dialogs,
  Vcl.StdCtrls, Vcl.ExtCtrls;

type
  TfrmNegociacaoStatus = class(TForm)
    pnlTop: TPanel;
    lblTitulo: TLabel;
    pnlBusca: TPanel;
    lblCodigoNegociacao: TLabel;
    edtCodigoNegociacao: TEdit;
    btnBuscar: TButton;
    lblBuscaHint: TLabel;
    gbDados: TGroupBox;
    lblProdutor: TLabel;
    lblProdutorValor: TLabel;
    lblDistribuidor: TLabel;
    lblDistribuidorValor: TLabel;
    lblTotal: TLabel;
    lblTotalValor: TLabel;
    lblStatusAtual: TLabel;
    lblStatusValor: TLabel;
    pnlAcoes: TPanel;
    btnAprovar: TButton;
    btnConcluir: TButton;
    btnCancelarNeg: TButton;
    pnlBotoes: TPanel;
    btnFechar: TButton;
    procedure btnBuscarClick(Sender: TObject);
    procedure btnAprovarClick(Sender: TObject);
    procedure btnConcluirClick(Sender: TObject);
    procedure btnCancelarNegClick(Sender: TObject);
    procedure btnFecharClick(Sender: TObject);
  public
    class procedure Abrir(AOwner: TComponent);
  private
    FNegociacaoId: Integer;
    FStatusAtual: string;
    procedure LimparDados;
    procedure AlterarStatus(const ANovoStatus: Char);
  end;

implementation

{$R *.dfm}

uses
  Conexao,
  FireDAC.Comp.Client,
  FireDAC.Stan.Async,
  FireDAC.DApt;

{ TfrmNegociacaoStatus }

class procedure TfrmNegociacaoStatus.Abrir(AOwner: TComponent);
var
  LFrm: TfrmNegociacaoStatus;
begin
  LFrm := TfrmNegociacaoStatus.Create(AOwner);
  try
    LFrm.ShowModal;
  finally
    LFrm.Free;
  end;
end;

procedure TfrmNegociacaoStatus.LimparDados;
begin
  FNegociacaoId          := 0;
  FStatusAtual           := '';
  lblProdutorValor.Caption    := '-';
  lblDistribuidorValor.Caption := '-';
  lblTotalValor.Caption        := '0,00';
  lblStatusValor.Caption       := '-';
  btnAprovar.Enabled    := False;
  btnConcluir.Enabled   := False;
  btnCancelarNeg.Enabled := False;
end;

procedure TfrmNegociacaoStatus.btnBuscarClick(Sender: TObject);
var
  LQry: TFDQuery;
  LId: Integer;
begin
  LimparDados;

  LId := StrToIntDef(edtCodigoNegociacao.Text, 0);
  if LId <= 0 then
  begin
    ShowMessage('Informe um c'#243'digo v'#225'lido.');
    edtCodigoNegociacao.SetFocus;
    Exit;
  end;

  if not TConexao.Conectado then
  begin
    ShowMessage('Sem conex'#227'o com o banco de dados.');
    Exit;
  end;

  LQry := TFDQuery.Create(nil);
  try
    LQry.Connection := TConexao.Instancia;
    LQry.SQL.Text :=
      'SELECT N.ID, N.STATUS, N.TOTAL, P.NOME AS PRODUTOR, D.NOME AS DISTRIBUIDOR ' +
      'FROM NEGOCIACAO N ' +
      'JOIN PRODUTOR P ON P.ID = N.ID_PRODUTOR ' +
      'JOIN DISTRIBUIDOR D ON D.ID = N.ID_DISTRIBUIDOR ' +
      'WHERE N.ID = :ID';
    LQry.ParamByName('ID').AsInteger := LId;
    LQry.Open;

    if LQry.IsEmpty then
    begin
      ShowMessage('Negocia'#231#227'o n'#227'o encontrada.');
      Exit;
    end;

    FNegociacaoId                := LQry.FieldByName('ID').AsInteger;
    FStatusAtual                 := LQry.FieldByName('STATUS').AsString;
    lblProdutorValor.Caption     := LQry.FieldByName('PRODUTOR').AsString;
    lblDistribuidorValor.Caption := LQry.FieldByName('DISTRIBUIDOR').AsString;
    lblTotalValor.Caption        := FormatFloat('#,##0.00', LQry.FieldByName('TOTAL').AsCurrency);

    case FStatusAtual[1] of
      'P': lblStatusValor.Caption := 'Pendente';
      'A': lblStatusValor.Caption := 'Aprovada';
      'C': lblStatusValor.Caption := 'Conclu'#237'da';
      'X': lblStatusValor.Caption := 'Cancelada';
    end;

    btnAprovar.Enabled     := FStatusAtual = 'P';
    btnConcluir.Enabled    := FStatusAtual = 'A';
    btnCancelarNeg.Enabled := FStatusAtual = 'P';
  finally
    LQry.Free;
  end;
end;

procedure TfrmNegociacaoStatus.AlterarStatus(const ANovoStatus: Char);
var
  LQry: TFDQuery;
begin
  if not TConexao.Conectado then
  begin
    ShowMessage('Sem conex'#227'o com o banco de dados.');
    Exit;
  end;

  LQry := TFDQuery.Create(nil);
  try
    LQry.Connection := TConexao.Instancia;
    LQry.SQL.Text   := 'UPDATE NEGOCIACAO SET STATUS = :STS WHERE ID = :ID';
    LQry.ParamByName('STS').AsString  := ANovoStatus;
    LQry.ParamByName('ID').AsInteger  := FNegociacaoId;
    LQry.ExecSQL;
  finally
    LQry.Free;
  end;

  edtCodigoNegociacao.Text := IntToStr(FNegociacaoId);
  btnBuscarClick(nil);
end;

procedure TfrmNegociacaoStatus.btnAprovarClick(Sender: TObject);
begin
  if MessageDlg('Aprovar esta negocia'#231#227'o?',
    mtConfirmation, [mbYes, mbNo], 0) = mrYes then
    AlterarStatus('A');
end;

procedure TfrmNegociacaoStatus.btnConcluirClick(Sender: TObject);
begin
  if MessageDlg('Concluir esta negocia'#231#227'o?',
    mtConfirmation, [mbYes, mbNo], 0) = mrYes then
    AlterarStatus('C');
end;

procedure TfrmNegociacaoStatus.btnCancelarNegClick(Sender: TObject);
begin
  if MessageDlg('Cancelar esta negocia'#231#227'o?',
    mtConfirmation, [mbYes, mbNo], 0) = mrYes then
    AlterarStatus('X');
end;

procedure TfrmNegociacaoStatus.btnFecharClick(Sender: TObject);
begin
  Close;
end;

end.
