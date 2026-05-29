unit frmNegociacao;

interface

uses
  Winapi.Windows, Winapi.Messages,
  System.SysUtils, System.Variants, System.Classes,
  Vcl.Graphics, Vcl.Controls, Vcl.Forms, Vcl.Dialogs,
  Vcl.StdCtrls, Vcl.Grids, Vcl.ExtCtrls;

type
  TfrmNegociacao = class(TForm)
    pnlTop: TPanel;
    lblTitulo: TLabel;
    pnlCabecalho: TPanel;
    lblCodigo: TLabel;
    edtCodigo: TEdit;
    lblProdutor: TLabel;
    cmbProdutor: TComboBox;
    lblDistribuidor: TLabel;
    cmbDistribuidor: TComboBox;
    lblDataCadastro: TLabel;
    edtDataCadastro: TEdit;
    lblStatus: TLabel;
    edtStatus: TEdit;
    lblTotal: TLabel;
    edtTotal: TEdit;
    gbItens: TGroupBox;
    lblProdutoItem: TLabel;
    cmbProduto: TComboBox;
    lblQuantidade: TLabel;
    edtQuantidade: TEdit;
    lblPrecoUnitario: TLabel;
    edtPrecoUnitario: TEdit;
    lblSubtotal: TLabel;
    edtSubtotal: TEdit;
    btnIncluirItem: TButton;
    btnRemoverItem: TButton;
    grdItens: TStringGrid;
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
    procedure btnIncluirItemClick(Sender: TObject);
    procedure btnRemoverItemClick(Sender: TObject);
    procedure edtQuantidadeChange(Sender: TObject);
    procedure edtPrecoUnitarioChange(Sender: TObject);
    procedure cmbProdutoChange(Sender: TObject);
  public
    class procedure Abrir(AOwner: TComponent);
  private
    FNegociacaoId: Integer;
    procedure LimparCampos;
    procedure CarregarCombos;
    procedure CarregarItens;
    procedure RecalcularTotal;
    function TextoParaMoeda(const ATexto: string; out AValor: Currency): Boolean;
  end;

implementation

{$R *.dfm}

uses
  Conexao,
  FireDAC.Comp.Client,
  FireDAC.Stan.Async,
  FireDAC.DApt;

{ TfrmNegociacao }

class procedure TfrmNegociacao.Abrir(AOwner: TComponent);
var
  LFrm: TfrmNegociacao;
begin
  LFrm := TfrmNegociacao.Create(AOwner);
  try
    LFrm.ShowModal;
  finally
    LFrm.Free;
  end;
end;

function TfrmNegociacao.TextoParaMoeda(const ATexto: string;
  out AValor: Currency): Boolean;
var
  LTexto: string;
  LDouble: Double;
begin
  LTexto := StringReplace(ATexto, '.', '', [rfReplaceAll]);
  LTexto := StringReplace(LTexto, ',', FormatSettings.DecimalSeparator, [rfReplaceAll]);
  Result := TryStrToFloat(LTexto, LDouble);
  if Result then
    AValor := LDouble;
end;

procedure TfrmNegociacao.FormCreate(Sender: TObject);
begin
  FNegociacaoId := 0;

  grdItens.Cells[0, 0] := 'Produto';
  grdItens.Cells[1, 0] := 'Qtd';
  grdItens.Cells[2, 0] := 'Pre'#231'o Unit.';
  grdItens.Cells[3, 0] := 'Subtotal';
  grdItens.Cells[4, 0] := 'ID Item';

  grdItens.ColWidths[0] := 240;
  grdItens.ColWidths[1] := 60;
  grdItens.ColWidths[2] := 100;
  grdItens.ColWidths[3] := 100;
  grdItens.ColWidths[4] := 0; { ID item oculto }
  grdItens.Cells[5, 0]  := 'ID Prod';
  grdItens.ColWidths[5] := 0; { ID produto oculto }

  LimparCampos;
end;

procedure TfrmNegociacao.FormShow(Sender: TObject);
begin
  CarregarCombos;
end;

procedure TfrmNegociacao.LimparCampos;
begin
  FNegociacaoId := 0;
  edtCodigo.Text       := '';
  cmbProdutor.ItemIndex    := -1;
  cmbDistribuidor.ItemIndex := -1;
  edtDataCadastro.Text := FormatDateTime('dd/mm/yyyy', Now);
  edtStatus.Text       := 'Pendente';
  edtTotal.Text        := '0,00';
  edtQuantidade.Text   := '1';
  edtPrecoUnitario.Text := '0,00';
  edtSubtotal.Text     := '0,00';
  cmbProduto.ItemIndex := -1;

  grdItens.RowCount     := 2;
  grdItens.Cells[0, 1] := '';
  grdItens.Cells[1, 1] := '';
  grdItens.Cells[2, 1] := '';
  grdItens.Cells[3, 1] := '';
  grdItens.Cells[4, 1] := '';
  grdItens.Cells[5, 1] := '';
end;

procedure TfrmNegociacao.CarregarCombos;
var
  LQry: TFDQuery;
begin
  cmbProdutor.Items.Clear;
  cmbProdutor.Items.AddObject('(selecione)', TObject(0));
  cmbDistribuidor.Items.Clear;
  cmbDistribuidor.Items.AddObject('(selecione)', TObject(0));
  cmbProduto.Items.Clear;
  cmbProduto.Items.AddObject('(selecione)', TObject(0));

  if not TConexao.Conectado then
    Exit;

  LQry := TFDQuery.Create(nil);
  try
    LQry.Connection := TConexao.Instancia;

    LQry.SQL.Text := 'SELECT ID, NOME FROM PRODUTOR ORDER BY NOME';
    LQry.Open;
    while not LQry.Eof do
    begin
      cmbProdutor.Items.AddObject(
        LQry.FieldByName('NOME').AsString,
        TObject(LQry.FieldByName('ID').AsInteger));
      LQry.Next;
    end;

    LQry.Close;
    LQry.SQL.Text := 'SELECT ID, NOME FROM DISTRIBUIDOR ORDER BY NOME';
    LQry.Open;
    while not LQry.Eof do
    begin
      cmbDistribuidor.Items.AddObject(
        LQry.FieldByName('NOME').AsString,
        TObject(LQry.FieldByName('ID').AsInteger));
      LQry.Next;
    end;

    LQry.Close;
    LQry.SQL.Text := 'SELECT ID, NOME, PRECO_VENDA FROM PRODUTO ORDER BY NOME';
    LQry.Open;
    while not LQry.Eof do
    begin
      cmbProduto.Items.AddObject(
        LQry.FieldByName('NOME').AsString + ' (R$ ' +
          FormatFloat('#,##0.00', LQry.FieldByName('PRECO_VENDA').AsCurrency) + ')',
        TObject(LQry.FieldByName('ID').AsInteger));
      LQry.Next;
    end;
  finally
    LQry.Free;
  end;
end;

procedure TfrmNegociacao.CarregarItens;
var
  LQry: TFDQuery;
  LRow: Integer;
begin
  grdItens.RowCount     := 2;
  grdItens.Cells[0, 1] := '';
  grdItens.Cells[1, 1] := '';
  grdItens.Cells[2, 1] := '';
  grdItens.Cells[3, 1] := '';
  grdItens.Cells[4, 1] := '';
  grdItens.Cells[5, 1] := '';

  if (FNegociacaoId <= 0) or not TConexao.Conectado then
    Exit;

  LQry := TFDQuery.Create(nil);
  try
    LQry.Connection := TConexao.Instancia;
    LQry.SQL.Text :=
      'SELECT I.ID, I.ID_PRODUTO, P.NOME, I.QUANTIDADE, I.PRECO_UNITARIO, ' +
      '       (I.QUANTIDADE * I.PRECO_UNITARIO) AS SUBTOTAL ' +
      'FROM ITEM_NEGOCIACAO I JOIN PRODUTO P ON P.ID = I.ID_PRODUTO ' +
      'WHERE I.ID_NEGOCIACAO = :ID ORDER BY P.NOME';
    LQry.ParamByName('ID').AsInteger := FNegociacaoId;
    LQry.Open;

    grdItens.RowCount := LQry.RecordCount + 1;
    if grdItens.RowCount < 2 then
      grdItens.RowCount := 2;

    LRow := 1;
    while not LQry.Eof do
    begin
      grdItens.Cells[0, LRow] := LQry.FieldByName('NOME').AsString;
      grdItens.Cells[1, LRow] := LQry.FieldByName('QUANTIDADE').AsString;
      grdItens.Cells[2, LRow] := FormatFloat('#,##0.00', LQry.FieldByName('PRECO_UNITARIO').AsCurrency);
      grdItens.Cells[3, LRow] := FormatFloat('#,##0.00', LQry.FieldByName('SUBTOTAL').AsCurrency);
      grdItens.Cells[4, LRow] := LQry.FieldByName('ID').AsString;
      grdItens.Cells[5, LRow] := LQry.FieldByName('ID_PRODUTO').AsString;
      Inc(LRow);
      LQry.Next;
    end;
  finally
    LQry.Free;
  end;

  RecalcularTotal;
end;

procedure TfrmNegociacao.RecalcularTotal;
var
  I: Integer;
  LTotal, LSub: Currency;
  LDouble: Double;
begin
  LTotal := 0;
  for I := 1 to grdItens.RowCount - 1 do
  begin
    if TryStrToFloat(
         StringReplace(StringReplace(grdItens.Cells[3, I], '.', '', [rfReplaceAll]),
           ',', FormatSettings.DecimalSeparator, [rfReplaceAll]),
         LDouble) then
    begin
      LSub := LDouble;
      LTotal := LTotal + LSub;
    end;
  end;
  edtTotal.Text := FormatFloat('#,##0.00', LTotal);
end;

procedure TfrmNegociacao.edtQuantidadeChange(Sender: TObject);
var
  LQtd: Integer;
  LPreco: Currency;
begin
  LQtd := StrToIntDef(edtQuantidade.Text, 0);
  if TextoParaMoeda(edtPrecoUnitario.Text, LPreco) and (LQtd > 0) then
    edtSubtotal.Text := FormatFloat('#,##0.00', LQtd * LPreco)
  else
    edtSubtotal.Text := '0,00';
end;

procedure TfrmNegociacao.edtPrecoUnitarioChange(Sender: TObject);
begin
  edtQuantidadeChange(Sender);
end;

procedure TfrmNegociacao.cmbProdutoChange(Sender: TObject);
var
  LQry: TFDQuery;
  LIdProduto: Integer;
begin
  if cmbProduto.ItemIndex <= 0 then
  begin
    edtPrecoUnitario.Text := '0,00';
    edtSubtotal.Text      := '0,00';
    Exit;
  end;

  LIdProduto := Integer(cmbProduto.Items.Objects[cmbProduto.ItemIndex]);

  if not TConexao.Conectado then
    Exit;

  LQry := TFDQuery.Create(nil);
  try
    LQry.Connection := TConexao.Instancia;
    LQry.SQL.Text   := 'SELECT PRECO_VENDA FROM PRODUTO WHERE ID = :ID';
    LQry.ParamByName('ID').AsInteger := LIdProduto;
    LQry.Open;
    if not LQry.Eof then
      edtPrecoUnitario.Text :=
        FormatFloat('#,##0.00', LQry.FieldByName('PRECO_VENDA').AsCurrency);
  finally
    LQry.Free;
  end;

  edtQuantidadeChange(Sender);
end;

procedure TfrmNegociacao.btnNovoClick(Sender: TObject);
begin
  LimparCampos;
end;

procedure TfrmNegociacao.btnSalvarClick(Sender: TObject);
var
  LQry: TFDQuery;
  LIdProd, LIdDist, LIdProduto, LQtd, I: Integer;
  LPreco: Currency;
begin
  if cmbProdutor.ItemIndex <= 0 then
  begin
    ShowMessage('Selecione o produtor.');
    Exit;
  end;

  if cmbDistribuidor.ItemIndex <= 0 then
  begin
    ShowMessage('Selecione o distribuidor.');
    Exit;
  end;

  if (grdItens.RowCount < 2) or (grdItens.Cells[5, 1] = '') then
  begin
    ShowMessage('Adicione ao menos um produto antes de salvar.');
    Exit;
  end;

  if not TConexao.Conectado then
  begin
    ShowMessage('Sem conex'#227'o com o banco de dados.');
    Exit;
  end;

  LIdProd := Integer(cmbProdutor.Items.Objects[cmbProdutor.ItemIndex]);
  LIdDist := Integer(cmbDistribuidor.Items.Objects[cmbDistribuidor.ItemIndex]);

  LQry := TFDQuery.Create(nil);
  try
    LQry.Connection := TConexao.Instancia;

    if FNegociacaoId > 0 then
    begin
      LQry.SQL.Text :=
        'UPDATE NEGOCIACAO SET ID_PRODUTOR = :PROD, ID_DISTRIBUIDOR = :DIST WHERE ID = :ID';
      LQry.ParamByName('PROD').AsInteger := LIdProd;
      LQry.ParamByName('DIST').AsInteger := LIdDist;
      LQry.ParamByName('ID').AsInteger   := FNegociacaoId;
      LQry.ExecSQL;
    end
    else
    begin
      LQry.SQL.Text :=
        'INSERT INTO NEGOCIACAO (ID_PRODUTOR, ID_DISTRIBUIDOR) ' +
        'VALUES (:PROD, :DIST) RETURNING ID';
      LQry.ParamByName('PROD').AsInteger := LIdProd;
      LQry.ParamByName('DIST').AsInteger := LIdDist;
      LQry.Open;
      FNegociacaoId  := LQry.FieldByName('ID').AsInteger;
      edtCodigo.Text := IntToStr(FNegociacaoId);
      LQry.Close;
    end;

    { Persiste itens ainda nao gravados (col[4] = '0') }
    for I := 1 to grdItens.RowCount - 1 do
    begin
      if grdItens.Cells[5, I] = '' then Continue;
      if grdItens.Cells[4, I] <> '0' then Continue;

      LIdProduto := StrToIntDef(grdItens.Cells[5, I], 0);
      LQtd       := StrToIntDef(grdItens.Cells[1, I], 0);
      TextoParaMoeda(grdItens.Cells[2, I], LPreco);

      if (LIdProduto > 0) and (LQtd > 0) then
      begin
        LQry.SQL.Text :=
          'INSERT INTO ITEM_NEGOCIACAO (ID_NEGOCIACAO, ID_PRODUTO, QUANTIDADE, PRECO_UNITARIO) ' +
          'VALUES (:NEG, :PROD, :QTD, :PRECO)';
        LQry.ParamByName('NEG').AsInteger    := FNegociacaoId;
        LQry.ParamByName('PROD').AsInteger   := LIdProduto;
        LQry.ParamByName('QTD').AsInteger    := LQtd;
        LQry.ParamByName('PRECO').AsCurrency := LPreco;
        LQry.ExecSQL;
      end;
    end;

    { Atualiza total }
    LQry.SQL.Text :=
      'UPDATE NEGOCIACAO SET TOTAL = ' +
      '(SELECT COALESCE(SUM(QUANTIDADE * PRECO_UNITARIO), 0) ' +
      ' FROM ITEM_NEGOCIACAO WHERE ID_NEGOCIACAO = :ID) WHERE ID = :ID';
    LQry.ParamByName('ID').AsInteger := FNegociacaoId;
    LQry.ExecSQL;

    CarregarItens;
    ShowMessage('Negocia'#231#227'o salva com sucesso!');
  finally
    LQry.Free;
  end;
end;

procedure TfrmNegociacao.btnCancelarClick(Sender: TObject);
begin
  LimparCampos;
end;

procedure TfrmNegociacao.btnFecharClick(Sender: TObject);
begin
  Close;
end;

procedure TfrmNegociacao.btnIncluirItemClick(Sender: TObject);
var
  LIdProduto, LQtd, LRow, LPos: Integer;
  LPreco: Currency;
  LNome: string;
begin
  if cmbProduto.ItemIndex <= 0 then
  begin
    ShowMessage('Selecione um produto.');
    Exit;
  end;

  LQtd := StrToIntDef(edtQuantidade.Text, 0);
  if LQtd <= 0 then
  begin
    ShowMessage('Informe uma quantidade v'#225'lida.');
    edtQuantidade.SetFocus;
    Exit;
  end;

  if not TextoParaMoeda(edtPrecoUnitario.Text, LPreco) or (LPreco < 0) then
  begin
    ShowMessage('Informe um pre'#231'o unit'#225'rio v'#225'lido.');
    edtPrecoUnitario.SetFocus;
    Exit;
  end;

  LIdProduto := Integer(cmbProduto.Items.Objects[cmbProduto.ItemIndex]);

  { Extrai nome sem o sufixo de preco do combo }
  LNome := cmbProduto.Items[cmbProduto.ItemIndex];
  LPos  := Pos(' (R$', LNome);
  if LPos > 0 then
    LNome := Copy(LNome, 1, LPos - 1);

  { Determina linha no grid }
  if (grdItens.RowCount >= 2) and (grdItens.Cells[5, 1] <> '') then
  begin
    grdItens.RowCount := grdItens.RowCount + 1;
    LRow := grdItens.RowCount - 1;
  end
  else
    LRow := 1;

  grdItens.Cells[0, LRow] := LNome;
  grdItens.Cells[1, LRow] := IntToStr(LQtd);
  grdItens.Cells[2, LRow] := FormatFloat('#,##0.00', LPreco);
  grdItens.Cells[3, LRow] := FormatFloat('#,##0.00', LQtd * LPreco);
  grdItens.Cells[4, LRow] := '0';  { ainda nao persistido }
  grdItens.Cells[5, LRow] := IntToStr(LIdProduto);

  RecalcularTotal;

  cmbProduto.ItemIndex  := -1;
  edtQuantidade.Text    := '1';
  edtPrecoUnitario.Text := '0,00';
  edtSubtotal.Text      := '0,00';
end;

procedure TfrmNegociacao.btnRemoverItemClick(Sender: TObject);
var
  LQry: TFDQuery;
  LLinha, LIdItem, I: Integer;
begin
  LLinha := grdItens.Row;
  if (LLinha < 1) or (grdItens.Cells[5, LLinha] = '') then
  begin
    ShowMessage('Selecione um item na lista para remover.');
    Exit;
  end;

  if MessageDlg('Confirmar remo'#231#227'o do item?',
    mtConfirmation, [mbYes, mbNo], 0) <> mrYes then
    Exit;

  { Se o item ja foi salvo no banco, exclui de la }
  LIdItem := StrToIntDef(grdItens.Cells[4, LLinha], 0);
  if (LIdItem > 0) and TConexao.Conectado then
  begin
    LQry := TFDQuery.Create(nil);
    try
      LQry.Connection := TConexao.Instancia;
      LQry.SQL.Text   := 'DELETE FROM ITEM_NEGOCIACAO WHERE ID = :ID';
      LQry.ParamByName('ID').AsInteger := LIdItem;
      LQry.ExecSQL;
      LQry.SQL.Text :=
        'UPDATE NEGOCIACAO SET TOTAL = ' +
        '(SELECT COALESCE(SUM(QUANTIDADE * PRECO_UNITARIO), 0) ' +
        ' FROM ITEM_NEGOCIACAO WHERE ID_NEGOCIACAO = :ID) WHERE ID = :ID';
      LQry.ParamByName('ID').AsInteger := FNegociacaoId;
      LQry.ExecSQL;
    finally
      LQry.Free;
    end;
  end;

  { Remove linha do grid deslocando as demais }
  for I := LLinha to grdItens.RowCount - 2 do
  begin
    grdItens.Cells[0, I] := grdItens.Cells[0, I + 1];
    grdItens.Cells[1, I] := grdItens.Cells[1, I + 1];
    grdItens.Cells[2, I] := grdItens.Cells[2, I + 1];
    grdItens.Cells[3, I] := grdItens.Cells[3, I + 1];
    grdItens.Cells[4, I] := grdItens.Cells[4, I + 1];
    grdItens.Cells[5, I] := grdItens.Cells[5, I + 1];
  end;
  if grdItens.RowCount > 2 then
    grdItens.RowCount := grdItens.RowCount - 1
  else
  begin
    grdItens.Cells[0, 1] := '';
    grdItens.Cells[1, 1] := '';
    grdItens.Cells[2, 1] := '';
    grdItens.Cells[3, 1] := '';
    grdItens.Cells[4, 1] := '';
    grdItens.Cells[5, 1] := '';
  end;

  RecalcularTotal;
end;

end.
