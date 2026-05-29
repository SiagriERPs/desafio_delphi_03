unit frmCadProdutor;

interface

uses
  Winapi.Windows, Winapi.Messages,
  System.SysUtils, System.Variants, System.Classes,
  Vcl.Graphics, Vcl.Controls, Vcl.Forms, Vcl.Dialogs,
  Vcl.StdCtrls, Vcl.Grids, Vcl.ExtCtrls;

type
  TfrmCadProdutor = class(TForm)
    pnlTop: TPanel;
    lblTitulo: TLabel;
    pnlDados: TPanel;
    lblCodigo: TLabel;
    edtCodigo: TEdit;
    lblNome: TLabel;
    edtNome: TEdit;
    lblCpfCnpj: TLabel;
    edtCpfCnpj: TEdit;
    lblDadosHint: TLabel;
    gbLimites: TGroupBox;
    lblDistribuidor: TLabel;
    cmbDistribuidor: TComboBox;
    lblLimiteCredito: TLabel;
    edtLimiteCredito: TEdit;
    btnAdicionarLimite: TButton;
    btnRemoverLimite: TButton;
    grdLimites: TStringGrid;
    pnlBotoes: TPanel;
    btnNovo: TButton;
    btnSalvar: TButton;
    btnCancelar: TButton;
    btnFechar: TButton;
    procedure FormCreate(Sender: TObject);
    procedure FormShow(Sender: TObject);
    procedure btnNovoClick(Sender: TObject);
    procedure btnSalvarClick(Sender: TObject);
    procedure btnCancelarClick(Sender: TObject);
    procedure btnFecharClick(Sender: TObject);
    procedure btnAdicionarLimiteClick(Sender: TObject);
    procedure btnRemoverLimiteClick(Sender: TObject);
    procedure grdLimitesClick(Sender: TObject);
  public
    class procedure Abrir(AOwner: TComponent);
  private
    FProdutorId: Integer;
    procedure LimparCampos;
    procedure CarregarDistribuidores;
    procedure CarregarLimites;
  end;

implementation

{$R *.dfm}

uses
  Conexao,
  FireDAC.Comp.Client,
  FireDAC.Stan.Async,
  FireDAC.DApt;

{ TfrmCadProdutor }

class procedure TfrmCadProdutor.Abrir(AOwner: TComponent);
var
  LFrm: TfrmCadProdutor;
begin
  LFrm := TfrmCadProdutor.Create(AOwner);
  try
    LFrm.ShowModal;
  finally
    LFrm.Free;
  end;
end;

procedure TfrmCadProdutor.FormCreate(Sender: TObject);
begin
  FProdutorId := 0;

  grdLimites.Cells[0, 0] := 'Distribuidor';
  grdLimites.Cells[1, 0] := 'Limite (R$)';
  grdLimites.Cells[2, 0] := 'ID Cr'#233'dito';

  grdLimites.ColWidths[0] := 320;
  grdLimites.ColWidths[1] := 160;
  grdLimites.ColWidths[2] := 160;

  LimparCampos;
end;

procedure TfrmCadProdutor.FormShow(Sender: TObject);
begin
  CarregarDistribuidores;
  edtNome.SetFocus;
end;

procedure TfrmCadProdutor.LimparCampos;
begin
  FProdutorId        := 0;
  edtCodigo.Text     := '';
  edtNome.Text       := '';
  edtCpfCnpj.Text    := '';
  edtLimiteCredito.Text := '0,00';
  cmbDistribuidor.ItemIndex := -1;

  grdLimites.RowCount     := 2;
  grdLimites.Cells[0, 1] := '';
  grdLimites.Cells[1, 1] := '';
  grdLimites.Cells[2, 1] := '';

  if Visible then
    edtNome.SetFocus;
end;

procedure TfrmCadProdutor.CarregarDistribuidores;
var
  LQry: TFDQuery;
begin
  cmbDistribuidor.Items.Clear;
  cmbDistribuidor.Items.AddObject('(selecione)', TObject(0));

  if not TConexao.Conectado then
    Exit;

  LQry := TFDQuery.Create(nil);
  try
    LQry.Connection := TConexao.Instancia;
    LQry.SQL.Text   := 'SELECT ID, NOME FROM DISTRIBUIDOR ORDER BY NOME';
    LQry.Open;
    while not LQry.Eof do
    begin
      cmbDistribuidor.Items.AddObject(
        LQry.FieldByName('NOME').AsString,
        TObject(LQry.FieldByName('ID').AsInteger));
      LQry.Next;
    end;
  finally
    LQry.Free;
  end;
end;

procedure TfrmCadProdutor.CarregarLimites;
var
  LQry: TFDQuery;
  LRow: Integer;
begin
  grdLimites.RowCount     := 2;
  grdLimites.Cells[0, 1] := '';
  grdLimites.Cells[1, 1] := '';
  grdLimites.Cells[2, 1] := '';

  if (FProdutorId <= 0) or not TConexao.Conectado then
    Exit;

  LQry := TFDQuery.Create(nil);
  try
    LQry.Connection := TConexao.Instancia;
    LQry.SQL.Text   :=
      'SELECT C.ID, D.NOME, C.LIMITE ' +
      'FROM CREDITO C JOIN DISTRIBUIDOR D ON D.ID = C.ID_DISTRIBUIDOR ' +
      'WHERE C.ID_PRODUTOR = :ID ORDER BY D.NOME';
    LQry.ParamByName('ID').AsInteger := FProdutorId;
    LQry.Open;

    grdLimites.RowCount := LQry.RecordCount + 1;
    if grdLimites.RowCount < 2 then
      grdLimites.RowCount := 2;

    LRow := 1;
    while not LQry.Eof do
    begin
      grdLimites.Cells[0, LRow] := LQry.FieldByName('NOME').AsString;
      grdLimites.Cells[1, LRow] := FormatFloat('#,##0.00', LQry.FieldByName('LIMITE').AsCurrency);
      grdLimites.Cells[2, LRow] := LQry.FieldByName('ID').AsString;
      Inc(LRow);
      LQry.Next;
    end;
  finally
    LQry.Free;
  end;
end;

procedure TfrmCadProdutor.btnNovoClick(Sender: TObject);
begin
  LimparCampos;
end;

procedure TfrmCadProdutor.btnSalvarClick(Sender: TObject);
var
  LQry: TFDQuery;
begin
  if Trim(edtNome.Text) = '' then
  begin
    ShowMessage('Informe o nome do produtor.');
    edtNome.SetFocus;
    Exit;
  end;

  if Trim(edtCpfCnpj.Text) = '' then
  begin
    ShowMessage('Informe o CPF/CNPJ do produtor.');
    edtCpfCnpj.SetFocus;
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

    if FProdutorId > 0 then
    begin
      LQry.SQL.Text :=
        'UPDATE PRODUTOR SET NOME = :NOME, CPF_CNPJ = :DOC WHERE ID = :ID';
      LQry.ParamByName('NOME').AsString := Trim(edtNome.Text);
      LQry.ParamByName('DOC').AsString  := Trim(edtCpfCnpj.Text);
      LQry.ParamByName('ID').AsInteger  := FProdutorId;
      LQry.ExecSQL;
      edtCodigo.Text := IntToStr(FProdutorId);
    end
    else
    begin
      { Inserção ? obtém o ID gerado pelo trigger via RETURNING }
      LQry.SQL.Text :=
        'INSERT INTO PRODUTOR (NOME, CPF_CNPJ) VALUES (:NOME, :DOC) ' +
        'RETURNING ID';
      LQry.ParamByName('NOME').AsString := Trim(edtNome.Text);
      LQry.ParamByName('DOC').AsString  := Trim(edtCpfCnpj.Text);
      LQry.Open;
      FProdutorId    := LQry.FieldByName('ID').AsInteger;
      edtCodigo.Text := IntToStr(FProdutorId);
      LQry.Close;
    end;

    ShowMessage('Produtor salvo com sucesso.');
    CarregarLimites;
  finally
    LQry.Free;
  end;
end;

procedure TfrmCadProdutor.btnCancelarClick(Sender: TObject);
begin
  LimparCampos;
end;

procedure TfrmCadProdutor.btnFecharClick(Sender: TObject);
begin
  Close;
end;

procedure TfrmCadProdutor.btnAdicionarLimiteClick(Sender: TObject);
var
  LQry: TFDQuery;
  LIdDist: Integer;
  LLimite: Currency;
  LDouble: Double;
  LTexto: string;
begin
  if FProdutorId <= 0 then
  begin
    ShowMessage('Salve o produtor antes de adicionar limites.');
    Exit;
  end;

  if cmbDistribuidor.ItemIndex <= 0 then
  begin
    ShowMessage('Selecione um distribuidor.');
    Exit;
  end;

  LTexto := StringReplace(edtLimiteCredito.Text, '.', '', [rfReplaceAll]);
  LTexto := StringReplace(LTexto, ',', FormatSettings.DecimalSeparator, [rfReplaceAll]);
  if not TryStrToFloat(LTexto, LDouble) then
  begin
    ShowMessage('Valor de limite inv'#225'lido.');
    edtLimiteCredito.SetFocus;
    Exit;
  end;
  LLimite := LDouble;

  if not TConexao.Conectado then
  begin
    ShowMessage('Sem conex'#227'o com o banco de dados.');
    Exit;
  end;

  LIdDist := Integer(cmbDistribuidor.Items.Objects[cmbDistribuidor.ItemIndex]);

  LQry := TFDQuery.Create(nil);
  try
    LQry.Connection := TConexao.Instancia;
    { UPDATE OR INSERT: se já existe registro, atualiza o limite }
    LQry.SQL.Text :=
      'UPDATE OR INSERT INTO CREDITO (ID_PRODUTOR, ID_DISTRIBUIDOR, LIMITE) ' +
      'VALUES (:PROD, :DIST, :LIM) MATCHING (ID_PRODUTOR, ID_DISTRIBUIDOR)';
    LQry.ParamByName('PROD').AsInteger  := FProdutorId;
    LQry.ParamByName('DIST').AsInteger  := LIdDist;
    LQry.ParamByName('LIM').AsCurrency  := LLimite;
    LQry.ExecSQL;
  finally
    LQry.Free;
  end;

  edtLimiteCredito.Text := '0,00';
  cmbDistribuidor.ItemIndex := 0;
  CarregarLimites;
end;

procedure TfrmCadProdutor.btnRemoverLimiteClick(Sender: TObject);
var
  LQry: TFDQuery;
  LLinha: Integer;
  LIdCredito: Integer;
begin
  LLinha := grdLimites.Row;
  if (LLinha < 1) or (grdLimites.Cells[2, LLinha] = '') then
  begin
    ShowMessage('Selecione um limite na lista para remover.');
    Exit;
  end;

  LIdCredito := StrToIntDef(grdLimites.Cells[2, LLinha], 0);
  if LIdCredito <= 0 then
    Exit;

  if not TConexao.Conectado then
  begin
    ShowMessage('Sem conex'#227'o com o banco de dados.');
    Exit;
  end;

  if MessageDlg('Confirmar remo'#231#227'o do limite?',
    mtConfirmation, [mbYes, mbNo], 0) = mrYes then
  begin
    LQry := TFDQuery.Create(nil);
    try
      LQry.Connection := TConexao.Instancia;
      LQry.SQL.Text   := 'DELETE FROM CREDITO WHERE ID = :ID';
      LQry.ParamByName('ID').AsInteger := LIdCredito;
      LQry.ExecSQL;
    finally
      LQry.Free;
    end;
    CarregarLimites;
  end;
end;

procedure TfrmCadProdutor.grdLimitesClick(Sender: TObject);
begin
  { seleção visual apenas ? sem ação adicional }
end;

end.
