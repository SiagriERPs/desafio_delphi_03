unit View.NegociacaoManutencao;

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
  Data.DB,
  FireDAC.Comp.Client,
  Controller.Negociacao,
  Controller.Produtor,
  Controller.Distribuidor,
  Controller.Produto,
  Model.Entidade.Negociacao,
  Model.Entidade.NegociacaoItem,
  Model.Entidade.Produtor,
  Model.Entidade.Distribuidor,
  Model.Entidade.Produto,
  Model.Service.Credito, FireDAC.Stan.Intf, FireDAC.Stan.Option,
  FireDAC.Stan.Param, FireDAC.Stan.Error, FireDAC.DatS, FireDAC.Phys.Intf,
  FireDAC.DApt.Intf, FireDAC.Comp.DataSet;

type
  TFrmNegociacaoManutencao = class(TForm)
    PnlTop: TPanel;
    LblTitulo: TLabel;
    PnlBotoes: TPanel;
    BtnNovo: TBitBtn;
    BtnGravar: TBitBtn;
    BtnFechar: TBitBtn;
    PnlCabecalho: TPanel;
    LblCodigo: TLabel;
    EdtCodigo: TEdit;
    LblProdutor: TLabel;
    CmbProdutor: TComboBox;
    LblDistribuidor: TLabel;
    CmbDistribuidor: TComboBox;
    LblStatus: TLabel;
    PnlStatus: TPanel;
    PnlResumoCredito: TGroupBox;
    LblLimiteTotal: TLabel;
    LblValorLimiteTotal: TLabel;
    LblComprometido: TLabel;
    LblValorComprometido: TLabel;
    LblDisponivel: TLabel;
    LblValorDisponivel: TLabel;
    GrpItens: TGroupBox;
    PnlAcoesItens: TPanel;
    LblProduto: TLabel;
    CmbProduto: TComboBox;
    LblQtd: TLabel;
    EdtQtd: TEdit;
    LblPreco: TLabel;
    EdtPreco: TEdit;
    LblSubtotal: TLabel;
    EdtSubtotal: TEdit;
    BtnAdicionarItem: TBitBtn;
    BtnRemoverItem: TBitBtn;
    DBGridItens: TDBGrid;
    PnlTotalGeral: TPanel;
    LblTotalGeralDesc: TLabel;
    LblTotalGeralValor: TLabel;
    DataSourceItens: TDataSource;
    MemTableItens: TFDMemTable;
    procedure FormCreate(Sender: TObject);
    procedure FormDestroy(Sender: TObject);
    procedure FormClose(Sender: TObject; var Action: TCloseAction);
    procedure CmbProdutorChange(Sender: TObject);
    procedure CmbDistribuidorChange(Sender: TObject);
    procedure CmbProdutoChange(Sender: TObject);
    procedure EdtQtdExit(Sender: TObject);
    procedure EdtPrecoExit(Sender: TObject);
    procedure BtnNovoClick(Sender: TObject);
    procedure BtnGravarClick(Sender: TObject);
    procedure BtnFecharClick(Sender: TObject);
    procedure BtnAdicionarItemClick(Sender: TObject);
    procedure BtnRemoverItemClick(Sender: TObject);
  private
    FController: TControllerNegociacao;
    FControllerProdutor: TControllerProdutor;
    FControllerDistribuidor: TControllerDistribuidor;
    FControllerProduto: TControllerProduto;
    FListaProdutores: TObjectList<TProdutor>;
    FListaDistribuidores: TObjectList<TDistribuidor>;
    FListaProdutos: TObjectList<TProduto>;
    FStatusAtual: TStatusNegociacao;
    procedure ConfigurarTextos;
    procedure ConfigurarMemTable;
    procedure CarregarCombos;
    procedure AtualizarResumoCredito;
    procedure RecalcularSubtotalItem;
    procedure RecalcularTotalGeral;
    procedure AtualizarStatusVisual(const AStatus: TStatusNegociacao);
    procedure ControlarEstadoBotoes;
    function ObterIdProdutorSelecionado: Integer;
    function ObterIdDistribuidorSelecionado: Integer;
    function ObterIdProdutoSelecionado: Integer;
    function ObterTotalItens: Double;
  public
    procedure CarregarNegociacaoPorId(const AID: Integer);
  end;

var
  FrmNegociacaoManutencao: TFrmNegociacaoManutencao;

implementation

{$R *.dfm}

procedure TFrmNegociacaoManutencao.FormCreate(Sender: TObject);
begin
  FController := TControllerNegociacao.Create;
  FControllerProdutor := TControllerProdutor.Create;
  FControllerDistribuidor := TControllerDistribuidor.Create;
  FControllerProduto := TControllerProduto.Create;

  ConfigurarTextos;
  ConfigurarMemTable;
  CarregarCombos;
  BtnNovoClick(Self);
end;

procedure TFrmNegociacaoManutencao.ConfigurarTextos;
begin
  Caption := 'Manutenção de Negociação';
  LblTitulo.Caption := 'Manutenção de Negociação';
  LblCodigo.Caption := 'Código:';
  LblProdutor.Caption := 'Produtor:';
  LblDistribuidor.Caption := 'Distribuidor:';
  LblStatus.Caption := 'Status:';
  PnlResumoCredito.Caption := ' Limite e Situação de Crédito do Produtor com o Distribuidor ';
  LblLimiteTotal.Caption := 'Limite Total Concedido:';
  LblComprometido.Caption := 'Saldo Comprometido:';
  LblDisponivel.Caption := 'Saldo Disponível:';
  GrpItens.Caption := ' Itens da Negociação ';
  LblProduto.Caption := 'Produto:';
  LblQtd.Caption := 'Quantidade:';
  LblPreco.Caption := 'Preço Unitário:';
  LblSubtotal.Caption := 'Subtotal:';
  BtnAdicionarItem.Caption := '+ Adicionar';
  BtnRemoverItem.Caption := '- Remover';
  LblTotalGeralDesc.Caption := 'Total da Negociação:';

  BtnNovo.Caption := '&Novo';
  BtnGravar.Caption := '&Gravar';
  BtnFechar.Caption := '&Fechar';

  DBGridItens.Columns[0].Title.Caption := 'Produto';
  DBGridItens.Columns[1].Title.Caption := 'Qtd';
  DBGridItens.Columns[2].Title.Caption := 'Preço Unitário';
  DBGridItens.Columns[3].Title.Caption := 'Total do Item';
end;

procedure TFrmNegociacaoManutencao.FormDestroy(Sender: TObject);
begin
  if Assigned(FListaProdutos) then
    FListaProdutos.Free;
  if Assigned(FListaDistribuidores) then
    FListaDistribuidores.Free;
  if Assigned(FListaProdutores) then
    FListaProdutores.Free;

  FControllerProduto.Free;
  FControllerDistribuidor.Free;
  FControllerProdutor.Free;
  FController.Free;
end;

procedure TFrmNegociacaoManutencao.FormClose(Sender: TObject; var Action: TCloseAction);
begin
  Action := caFree;
end;

procedure TFrmNegociacaoManutencao.ConfigurarMemTable;
begin
  MemTableItens.FieldDefs.Clear;
  MemTableItens.FieldDefs.Add('ID_PRODUTO', ftInteger);
  MemTableItens.FieldDefs.Add('PRODUTO_NOME', ftString, 100);
  MemTableItens.FieldDefs.Add('QUANTIDADE', ftFloat);
  MemTableItens.FieldDefs.Add('PRECO_UNITARIO', ftFloat);
  MemTableItens.FieldDefs.Add('VALOR_TOTAL', ftFloat);
  MemTableItens.CreateDataSet;

  (MemTableItens.FieldByName('QUANTIDADE') as TFloatField).DisplayFormat := '#,##0.00';
  (MemTableItens.FieldByName('PRECO_UNITARIO') as TFloatField).DisplayFormat := 'R$ #,##0.00';
  (MemTableItens.FieldByName('VALOR_TOTAL') as TFloatField).DisplayFormat := 'R$ #,##0.00';
end;

procedure TFrmNegociacaoManutencao.CarregarCombos;
var
  i: Integer;
begin
  // Produtores
  CmbProdutor.Items.Clear;
  if Assigned(FListaProdutores) then
    FListaProdutores.Free;
  FListaProdutores := FControllerProdutor.Listar;
  for i := 0 to FListaProdutores.Count - 1 do
    CmbProdutor.Items.AddObject(FListaProdutores[i].Nome, TObject(IntPtr(FListaProdutores[i].ID)));

  // Distribuidores
  CmbDistribuidor.Items.Clear;
  if Assigned(FListaDistribuidores) then
    FListaDistribuidores.Free;
  FListaDistribuidores := FControllerDistribuidor.Listar;
  for i := 0 to FListaDistribuidores.Count - 1 do
    CmbDistribuidor.Items.AddObject(FListaDistribuidores[i].Nome, TObject(IntPtr(FListaDistribuidores[i].ID)));

  // Produtos
  CmbProduto.Items.Clear;
  if Assigned(FListaProdutos) then
    FListaProdutos.Free;
  FListaProdutos := FControllerProduto.Listar;
  for i := 0 to FListaProdutos.Count - 1 do
    CmbProduto.Items.AddObject(FListaProdutos[i].Nome, TObject(IntPtr(FListaProdutos[i].ID)));
end;

function TFrmNegociacaoManutencao.ObterIdProdutorSelecionado: Integer;
begin
  Result := 0;
  if CmbProdutor.ItemIndex >= 0 then
    Result := Integer(IntPtr(CmbProdutor.Items.Objects[CmbProdutor.ItemIndex]));
end;

function TFrmNegociacaoManutencao.ObterIdDistribuidorSelecionado: Integer;
begin
  Result := 0;
  if CmbDistribuidor.ItemIndex >= 0 then
    Result := Integer(IntPtr(CmbDistribuidor.Items.Objects[CmbDistribuidor.ItemIndex]));
end;

function TFrmNegociacaoManutencao.ObterIdProdutoSelecionado: Integer;
begin
  Result := 0;
  if CmbProduto.ItemIndex >= 0 then
    Result := Integer(IntPtr(CmbProduto.Items.Objects[CmbProduto.ItemIndex]));
end;

function TFrmNegociacaoManutencao.ObterTotalItens: Double;
var
  vClone: TFDMemTable;
begin
  Result := 0.0;
  vClone := TFDMemTable.Create(nil);
  try
    vClone.CloneCursor(MemTableItens, True);
    vClone.First;
    while not vClone.Eof do
    begin
      Result := Result + vClone.FieldByName('VALOR_TOTAL').AsFloat;
      vClone.Next;
    end;
  finally
    vClone.Free;
  end;
end;

procedure TFrmNegociacaoManutencao.AtualizarResumoCredito;
var
  vIdProd, vIdDist, vIdNeg, vIdNegExcluir: Integer;
  vSituacao: TSituacaoCredito;
begin
  vIdProd := ObterIdProdutorSelecionado;
  vIdDist := ObterIdDistribuidorSelecionado;
  vIdNeg := StrToIntDef(EdtCodigo.Text, 0);

  if FStatusAtual = snPendente then
    vIdNegExcluir := vIdNeg
  else
    vIdNegExcluir := 0;

  if (vIdProd > 0) and (vIdDist > 0) then
  begin
    vSituacao := FController.ConsultarSituacaoCredito(vIdProd, vIdDist, ObterTotalItens, vIdNegExcluir);
    LblValorLimiteTotal.Caption := FormatFloat('R$ #,##0.00', vSituacao.LimiteTotal);
    LblValorComprometido.Caption := FormatFloat('R$ #,##0.00', vSituacao.SaldoComprometido);
    LblValorDisponivel.Caption := FormatFloat('R$ #,##0.00', vSituacao.SaldoDisponivel);

    if vSituacao.SaldoDisponivel < ObterTotalItens then
      LblValorDisponivel.Font.Color := clRed
    else
      LblValorDisponivel.Font.Color := $001A73E8;
  end
  else
  begin
    LblValorLimiteTotal.Caption := 'R$ 0,00';
    LblValorComprometido.Caption := 'R$ 0,00';
    LblValorDisponivel.Caption := 'R$ 0,00';
    LblValorDisponivel.Font.Color := clWindowText;
  end;
end;

procedure TFrmNegociacaoManutencao.AtualizarStatusVisual(const AStatus: TStatusNegociacao);
begin
  FStatusAtual := AStatus;
  PnlStatus.Caption := AStatus.ToString;

  case AStatus of
    snPendente:
    begin
      PnlStatus.Color := $0000A5FF; // Laranja suave
      PnlStatus.Font.Color := clWhite;
    end;
    snAprovada:
    begin
      PnlStatus.Color := $00388E3C; // Verde
      PnlStatus.Font.Color := clWhite;
    end;
    snConcluida:
    begin
      PnlStatus.Color := $001976D2; // Azul
      PnlStatus.Font.Color := clWhite;
    end;
    snCancelada:
    begin
      PnlStatus.Color := $003030D3; // Vermelho
      PnlStatus.Font.Color := clWhite;
    end;
  end;

  ControlarEstadoBotoes;
end;

procedure TFrmNegociacaoManutencao.ControlarEstadoBotoes;
var
  vIsNovo: Boolean;
begin
  vIsNovo := (StrToIntDef(EdtCodigo.Text, 0) = 0);

  BtnGravar.Enabled := (vIsNovo) or (FStatusAtual = snPendente);

  PnlAcoesItens.Enabled := BtnGravar.Enabled;
  CmbProdutor.Enabled := vIsNovo;
  CmbDistribuidor.Enabled := vIsNovo;
end;

procedure TFrmNegociacaoManutencao.RecalcularSubtotalItem;
var
  vQtd, vPreco: Double;
begin
  vQtd := StrToFloatDef(StringReplace(EdtQtd.Text, '.', '', [rfReplaceAll]), 0);
  vPreco := StrToFloatDef(StringReplace(EdtPreco.Text, '.', '', [rfReplaceAll]), 0);
  EdtSubtotal.Text := FormatFloat('#,##0.00', vQtd * vPreco);
end;

procedure TFrmNegociacaoManutencao.RecalcularTotalGeral;
var
  vTotal: Double;
begin
  vTotal := ObterTotalItens;
  LblTotalGeralValor.Caption := FormatFloat('R$ #,##0.00', vTotal);
  AtualizarResumoCredito;
end;

procedure TFrmNegociacaoManutencao.CmbProdutorChange(Sender: TObject);
begin
  AtualizarResumoCredito;
end;

procedure TFrmNegociacaoManutencao.CmbDistribuidorChange(Sender: TObject);
begin
  AtualizarResumoCredito;
end;

procedure TFrmNegociacaoManutencao.CmbProdutoChange(Sender: TObject);
var
  vIdProd: Integer;
  i: Integer;
begin
  vIdProd := ObterIdProdutoSelecionado;
  for i := 0 to FListaProdutos.Count - 1 do
  begin
    if FListaProdutos[i].ID = vIdProd then
    begin
      EdtPreco.Text := FormatFloat('#,##0.00', FListaProdutos[i].PrecoVenda);
      Break;
    end;
  end;
  RecalcularSubtotalItem;
end;

procedure TFrmNegociacaoManutencao.EdtQtdExit(Sender: TObject);
begin
  RecalcularSubtotalItem;
end;

procedure TFrmNegociacaoManutencao.EdtPrecoExit(Sender: TObject);
begin
  RecalcularSubtotalItem;
end;

procedure TFrmNegociacaoManutencao.BtnNovoClick(Sender: TObject);
begin
  EdtCodigo.Text := '';
  MemTableItens.EmptyDataSet;
  if CmbProdutor.Items.Count > 0 then CmbProdutor.ItemIndex := 0;
  if CmbDistribuidor.Items.Count > 0 then CmbDistribuidor.ItemIndex := 0;
  if CmbProduto.Items.Count > 0 then
  begin
    CmbProduto.ItemIndex := 0;
    CmbProdutoChange(Self);
  end;

  EdtQtd.Text := '1,00';
  RecalcularSubtotalItem;
  RecalcularTotalGeral;
  AtualizarStatusVisual(snPendente);
end;

procedure TFrmNegociacaoManutencao.BtnAdicionarItemClick(Sender: TObject);
var
  vIdProd: Integer;
  vNomeProd: string;
  vQtd, vPreco: Double;
begin
  vIdProd := ObterIdProdutoSelecionado;
  if vIdProd <= 0 then
  begin
    ShowMessage('Selecione um produto.');
    Exit;
  end;

  vNomeProd := CmbProduto.Text;
  vQtd := StrToFloatDef(StringReplace(EdtQtd.Text, '.', '', [rfReplaceAll]), 0);
  vPreco := StrToFloatDef(StringReplace(EdtPreco.Text, '.', '', [rfReplaceAll]), 0);

  if vQtd <= 0 then
  begin
    ShowMessage('Informe uma quantidade maior que zero.');
    Exit;
  end;

  if vPreco <= 0 then
  begin
    ShowMessage('Informe um preço unitário maior que zero.');
    Exit;
  end;

  if MemTableItens.Locate('ID_PRODUTO', vIdProd, []) then
  begin
    MemTableItens.Edit;
    MemTableItens.FieldByName('QUANTIDADE').AsFloat := MemTableItens.FieldByName('QUANTIDADE').AsFloat + vQtd;
    MemTableItens.FieldByName('PRECO_UNITARIO').AsFloat := vPreco;
    MemTableItens.FieldByName('VALOR_TOTAL').AsFloat := MemTableItens.FieldByName('QUANTIDADE').AsFloat * vPreco;
    MemTableItens.Post;
  end
  else
  begin
    MemTableItens.Append;
    MemTableItens.FieldByName('ID_PRODUTO').AsInteger := vIdProd;
    MemTableItens.FieldByName('PRODUTO_NOME').AsString := vNomeProd;
    MemTableItens.FieldByName('QUANTIDADE').AsFloat := vQtd;
    MemTableItens.FieldByName('PRECO_UNITARIO').AsFloat := vPreco;
    MemTableItens.FieldByName('VALOR_TOTAL').AsFloat := vQtd * vPreco;
    MemTableItens.Post;
  end;

  RecalcularTotalGeral;
  EdtQtd.Text := '1,00';
  RecalcularSubtotalItem;
end;

procedure TFrmNegociacaoManutencao.BtnRemoverItemClick(Sender: TObject);
begin
  if not MemTableItens.IsEmpty then
  begin
    MemTableItens.Delete;
    RecalcularTotalGeral;
  end;
end;

procedure TFrmNegociacaoManutencao.BtnGravarClick(Sender: TObject);
var
  vNegociacao: TNegociacao;
  vItem: TNegociacaoItem;
begin
  if ObterIdProdutorSelecionado <= 0 then
  begin
    ShowMessage('Selecione o Produtor.');
    Exit;
  end;

  if ObterIdDistribuidorSelecionado <= 0 then
  begin
    ShowMessage('Selecione o Distribuidor.');
    Exit;
  end;

  if MemTableItens.IsEmpty then
  begin
    ShowMessage('Adicione ao menos um item de produto na negociação.');
    Exit;
  end;

  vNegociacao := TNegociacao.Create;
  try
    vNegociacao.ID := StrToIntDef(EdtCodigo.Text, 0);
    vNegociacao.IDProdutor := ObterIdProdutorSelecionado;
    vNegociacao.IDDistribuidor := ObterIdDistribuidorSelecionado;
    vNegociacao.Status := FStatusAtual;

    MemTableItens.First;
    while not MemTableItens.Eof do
    begin
      vItem := TNegociacaoItem.Create;
      vItem.IDProduto := MemTableItens.FieldByName('ID_PRODUTO').AsInteger;
      vItem.Quantidade := MemTableItens.FieldByName('QUANTIDADE').AsFloat;
      vItem.PrecoUnitario := MemTableItens.FieldByName('PRECO_UNITARIO').AsFloat;
      vItem.ValorTotal := MemTableItens.FieldByName('VALOR_TOTAL').AsFloat;
      vNegociacao.Itens.Add(vItem);
      MemTableItens.Next;
    end;

    try
      FController.Salvar(vNegociacao);
      EdtCodigo.Text := IntToStr(vNegociacao.ID);
      AtualizarStatusVisual(vNegociacao.Status);
      AtualizarResumoCredito;
      ShowMessage(Format('Negociação nº %d gravada com sucesso!', [vNegociacao.ID]));
    except
      on E: Exception do
      begin
        ShowMessage('Atenção: ' + E.Message);
      end;
    end;
  finally
    vNegociacao.Free;
  end;
end;

procedure TFrmNegociacaoManutencao.CarregarNegociacaoPorId(const AID: Integer);
var
  vNegociacao: TNegociacao;
  i: Integer;
begin
  vNegociacao := FController.ObterPorId(AID);
  if Assigned(vNegociacao) then
  begin
    try
      EdtCodigo.Text := IntToStr(vNegociacao.ID);

      // Posiciona combos
      for i := 0 to CmbProdutor.Items.Count - 1 do
        if Integer(IntPtr(CmbProdutor.Items.Objects[i])) = vNegociacao.IDProdutor then
        begin
          CmbProdutor.ItemIndex := i;
          Break;
        end;

      for i := 0 to CmbDistribuidor.Items.Count - 1 do
        if Integer(IntPtr(CmbDistribuidor.Items.Objects[i])) = vNegociacao.IDDistribuidor then
        begin
          CmbDistribuidor.ItemIndex := i;
          Break;
        end;

      // Carrega Itens
      MemTableItens.EmptyDataSet;
      for i := 0 to vNegociacao.Itens.Count - 1 do
      begin
        MemTableItens.Append;
        MemTableItens.FieldByName('ID_PRODUTO').AsInteger := vNegociacao.Itens[i].IDProduto;
        MemTableItens.FieldByName('PRODUTO_NOME').AsString := vNegociacao.Itens[i].NomeProduto;
        MemTableItens.FieldByName('QUANTIDADE').AsFloat := vNegociacao.Itens[i].Quantidade;
        MemTableItens.FieldByName('PRECO_UNITARIO').AsFloat := vNegociacao.Itens[i].PrecoUnitario;
        MemTableItens.FieldByName('VALOR_TOTAL').AsFloat := vNegociacao.Itens[i].ValorTotal;
        MemTableItens.Post;
      end;

      AtualizarStatusVisual(vNegociacao.Status);
      RecalcularTotalGeral;
    finally
      vNegociacao.Free;
    end;
  end;
end;

procedure TFrmNegociacaoManutencao.BtnFecharClick(Sender: TObject);
begin
  Close;
end;

end.
