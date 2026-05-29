unit frmCadDistribuidor;

interface

uses
  Winapi.Windows, Winapi.Messages,
  System.SysUtils, System.Variants, System.Classes,
  Vcl.Graphics, Vcl.Controls, Vcl.Forms, Vcl.Dialogs,
  Vcl.StdCtrls, Vcl.Grids, Vcl.ExtCtrls;

type
  TfrmCadDistribuidor = class(TForm)
    pnlTop: TPanel;
    lblTitulo: TLabel;
    pnlDados: TPanel;
    lblCodigo: TLabel;
    edtCodigo: TEdit;
    lblNome: TLabel;
    edtNome: TEdit;
    lblCnpj: TLabel;
    edtCnpj: TEdit;
    grdDistribuidores: TStringGrid;
    pnlBotoes: TPanel;
    btnNovo: TButton;
    btnSalvar: TButton;
    btnExcluir: TButton;
    btnFechar: TButton;
    procedure FormCreate(Sender: TObject);
    procedure FormShow(Sender: TObject);
    procedure btnNovoClick(Sender: TObject);
    procedure btnSalvarClick(Sender: TObject);
    procedure btnExcluirClick(Sender: TObject);
    procedure btnFecharClick(Sender: TObject);
    procedure grdDistribuidoresClick(Sender: TObject);
  public
    class procedure Abrir(AOwner: TComponent);
  private
    procedure LimparCampos;
    procedure CarregarGrid;
  end;

implementation

{$R *.dfm}

uses
  Conexao,
  FireDAC.Comp.Client,
  FireDAC.Stan.Async,
  FireDAC.DApt;

{ TfrmCadDistribuidor }

class procedure TfrmCadDistribuidor.Abrir(AOwner: TComponent);
var
  LFrm: TfrmCadDistribuidor;
begin
  LFrm := TfrmCadDistribuidor.Create(AOwner);
  try
    LFrm.ShowModal;
  finally
    LFrm.Free;
  end;
end;

procedure TfrmCadDistribuidor.FormCreate(Sender: TObject);
begin
  grdDistribuidores.Cells[0, 0] := 'C'#243'digo';
  grdDistribuidores.Cells[1, 0] := 'Nome';
  grdDistribuidores.Cells[2, 0] := 'CNPJ';

  grdDistribuidores.ColWidths[0] := 80;
  grdDistribuidores.ColWidths[1] := 280;
  grdDistribuidores.ColWidths[2] := 160;

  LimparCampos;
end;

procedure TfrmCadDistribuidor.FormShow(Sender: TObject);
begin
  CarregarGrid;
  edtNome.SetFocus;
end;

procedure TfrmCadDistribuidor.LimparCampos;
begin
  edtCodigo.Text := '';
  edtNome.Text   := '';
  edtCnpj.Text   := '';
  if Visible then
    edtNome.SetFocus;
end;

procedure TfrmCadDistribuidor.CarregarGrid;
var
  LQry: TFDQuery;
  LRow: Integer;
begin
  grdDistribuidores.RowCount     := 2;
  grdDistribuidores.Cells[0, 1] := '';
  grdDistribuidores.Cells[1, 1] := '';
  grdDistribuidores.Cells[2, 1] := '';

  if not TConexao.Conectado then
    Exit;

  LQry := TFDQuery.Create(nil);
  try
    LQry.Connection := TConexao.Instancia;
    LQry.SQL.Text   := 'SELECT ID, NOME, CNPJ FROM DISTRIBUIDOR ORDER BY NOME';
    LQry.Open;

    grdDistribuidores.RowCount := LQry.RecordCount + 1;
    if grdDistribuidores.RowCount < 2 then
      grdDistribuidores.RowCount := 2;

    LRow := 1;
    while not LQry.Eof do
    begin
      grdDistribuidores.Cells[0, LRow] := LQry.FieldByName('ID').AsString;
      grdDistribuidores.Cells[1, LRow] := LQry.FieldByName('NOME').AsString;
      grdDistribuidores.Cells[2, LRow] := LQry.FieldByName('CNPJ').AsString;
      Inc(LRow);
      LQry.Next;
    end;
  finally
    LQry.Free;
  end;
end;

procedure TfrmCadDistribuidor.btnNovoClick(Sender: TObject);
begin
  LimparCampos;
end;

procedure TfrmCadDistribuidor.btnSalvarClick(Sender: TObject);
var
  LQry: TFDQuery;
  LId: Integer;
begin
  if Trim(edtNome.Text) = '' then
  begin
    ShowMessage('Informe o nome do distribuidor.');
    edtNome.SetFocus;
    Exit;
  end;

  if Trim(edtCnpj.Text) = '' then
  begin
    ShowMessage('Informe o CNPJ do distribuidor.');
    edtCnpj.SetFocus;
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
    LId := StrToIntDef(edtCodigo.Text, 0);

    if LId > 0 then
    begin
      LQry.SQL.Text :=
        'UPDATE DISTRIBUIDOR SET NOME = :NOME, CNPJ = :CNPJ WHERE ID = :ID';
      LQry.ParamByName('NOME').AsString := Trim(edtNome.Text);
      LQry.ParamByName('CNPJ').AsString := Trim(edtCnpj.Text);
      LQry.ParamByName('ID').AsInteger  := LId;
      LQry.ExecSQL;
    end
    else
    begin
      LQry.SQL.Text :=
        'INSERT INTO DISTRIBUIDOR (NOME, CNPJ) VALUES (:NOME, :CNPJ)';
      LQry.ParamByName('NOME').AsString := Trim(edtNome.Text);
      LQry.ParamByName('CNPJ').AsString := Trim(edtCnpj.Text);
      LQry.ExecSQL;
    end;

    CarregarGrid;
    LimparCampos;
  finally
    LQry.Free;
  end;
end;

procedure TfrmCadDistribuidor.btnExcluirClick(Sender: TObject);
var
  LQry: TFDQuery;
  LId: Integer;
begin
  LId := StrToIntDef(edtCodigo.Text, 0);
  if LId <= 0 then
  begin
    ShowMessage('Selecione um distribuidor na lista para excluir.');
    Exit;
  end;

  if not TConexao.Conectado then
  begin
    ShowMessage('Sem conex'#227'o com o banco de dados.');
    Exit;
  end;

  if MessageDlg('Confirmar exclus'#227'o do distribuidor?',
    mtConfirmation, [mbYes, mbNo], 0) = mrYes then
  begin
    LQry := TFDQuery.Create(nil);
    try
      LQry.Connection := TConexao.Instancia;
      LQry.SQL.Text   := 'DELETE FROM DISTRIBUIDOR WHERE ID = :ID';
      LQry.ParamByName('ID').AsInteger := LId;
      LQry.ExecSQL;
    finally
      LQry.Free;
    end;
    CarregarGrid;
    LimparCampos;
  end;
end;

procedure TfrmCadDistribuidor.btnFecharClick(Sender: TObject);
begin
  Close;
end;

procedure TfrmCadDistribuidor.grdDistribuidoresClick(Sender: TObject);
var
  LLinha: Integer;
begin
  LLinha := grdDistribuidores.Row;
  if (LLinha < 1) or (grdDistribuidores.Cells[0, LLinha] = '') then
    Exit;

  edtCodigo.Text := grdDistribuidores.Cells[0, LLinha];
  edtNome.Text   := grdDistribuidores.Cells[1, LLinha];
  edtCnpj.Text   := grdDistribuidores.Cells[2, LLinha];
end;

end.
