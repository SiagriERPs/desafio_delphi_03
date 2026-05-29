unit frm.ManutencaoNegociacao;

interface

uses
  Winapi.Windows,
  System.SysUtils,
  System.Classes,
  System.UITypes,
  System.Generics.Collections,
  Vcl.Controls,
  Vcl.Forms,
  Vcl.Dialogs,
  Vcl.StdCtrls,
  Vcl.ExtCtrls,
  Vcl.Grids,
  Model.Negociacao,
  Model.ItemNegociacao,
  Model.Produtor,
  Model.Distribuidor,
  Repository.Interfaces,
  Service.Negociacao,
  Service.Produtor,
  CompositionRoot;

type
  TfrmManutencaoNegociacao = class(TForm)
    pnlTopo: TPanel;
    lblTitulo: TLabel;
    pnlBusca: TPanel;
    lblCodigo: TLabel;
    cbxCodigo: TComboBox;
    btnBuscar: TButton;
    pnlDados: TPanel;
    lblProdutor: TLabel;
    cbxProdutor: TComboBox;
    lblDistribuidor: TLabel;
    cbxDistribuidor: TComboBox;
    lblStatus: TLabel;
    edtStatus: TEdit;
    lblTotal: TLabel;
    edtTotal: TEdit;
    lblDataCadastro: TLabel;
    edtDataCadastro: TEdit;
    lblDataAprovacao: TLabel;
    edtDataAprovacao: TEdit;
    lblDataConclusao: TLabel;
    edtDataConclusao: TEdit;
    lblDataCancelamento: TLabel;
    edtDataCancelamento: TEdit;
    grdItens: TStringGrid;
    pnlAcoes: TPanel;
    btnAprovar: TButton;
    btnConcluir: TButton;
    btnCancelar: TButton;
    btnFechar: TButton;
    procedure FormCreate(Sender: TObject);
    procedure FormDestroy(Sender: TObject);
    procedure FormClose(Sender: TObject; var Action: TCloseAction);
    procedure btnBuscarClick(Sender: TObject);
    procedure btnAprovarClick(Sender: TObject);
    procedure btnConcluirClick(Sender: TObject);
    procedure btnCancelarClick(Sender: TObject);
    procedure btnFecharClick(Sender: TObject);
    procedure FormKeyDown(Sender: TObject; var Key: Word; Shift: TShiftState);
  private
    FServico: IServicoNegociacao;
    FServicoProdutor: IServicoProdutor;
    FRepositorioNegociacao: IRepositorioNegociacao;
    FRepositorioProdutor: IRepositorioProdutor;
    FRepositorioDistribuidor: IRepositorioDistribuidor;
    FNegociacao: TNegociacao;

    procedure CarregarNegociacao(const AId: Integer);
    procedure AtualizarBotoes;
    procedure LimparDados;
    procedure CarregarComboCodigos;
    procedure CarregarComboProdutores;
    procedure CarregarComboDistribuidores;
  end;

implementation

{$R *.dfm}

{ TfrmManutencaoNegociacao }

procedure TfrmManutencaoNegociacao.FormCreate(Sender: TObject);
begin
  FRepositorioNegociacao := TCompositionRoot.ObterRepositorioNegociacao;
  FRepositorioProdutor := TCompositionRoot.ObterRepositorioProdutor;
  FRepositorioDistribuidor := TCompositionRoot.ObterRepositorioDistribuidor;
  FServicoProdutor := TCompositionRoot.ObterServicoProdutor;
  FServico := TCompositionRoot.ObterServicoNegociacao;
  FNegociacao := nil;

  grdItens.Cells[0, 0] := 'Produto';
  grdItens.Cells[1, 0] := 'Quantidade';
  grdItens.Cells[2, 0] := 'Preco Unit.';
  grdItens.Cells[3, 0] := 'Total';

  CarregarComboCodigos;
  CarregarComboProdutores;
  CarregarComboDistribuidores;
  LimparDados;
end;

procedure TfrmManutencaoNegociacao.FormDestroy(Sender: TObject);
begin
  FreeAndNil(FNegociacao);
end;

procedure TfrmManutencaoNegociacao.FormClose(Sender: TObject; var Action: TCloseAction);
begin
  Action := caFree;
end;

procedure TfrmManutencaoNegociacao.FormKeyDown(Sender: TObject; var Key: Word; Shift: TShiftState);
begin
  if Key = VK_ESCAPE then
    Close;
end;

procedure TfrmManutencaoNegociacao.btnFecharClick(Sender: TObject);
begin
  Close;
end;

procedure TfrmManutencaoNegociacao.LimparDados;
var
  I: Integer;
begin
  FreeAndNil(FNegociacao);
  cbxCodigo.ItemIndex := -1;
  cbxProdutor.ItemIndex := 0;
  cbxDistribuidor.ItemIndex := 0;
  edtStatus.Clear;
  edtTotal.Clear;
  edtDataCadastro.Clear;
  edtDataAprovacao.Clear;
  edtDataConclusao.Clear;
  edtDataCancelamento.Clear;
  grdItens.RowCount := 2;
  for I := 0 to 3 do
    grdItens.Cells[I, 1] := '';
  AtualizarBotoes;
end;

procedure TfrmManutencaoNegociacao.CarregarComboCodigos;
var
  LLista: TList<Integer>;
  I: Integer;
begin
  LLista := FRepositorioNegociacao.BuscarCodigosNegociacao;
  try
    cbxCodigo.Clear;
    for I := 0 to LLista.Count - 1 do
      cbxCodigo.Items.Add(LLista[I].ToString);
  finally
    LLista.Free;
  end;
end;

procedure TfrmManutencaoNegociacao.CarregarComboProdutores;
var
  LLista: TObjectList<TProdutor>;
  LItem: TProdutor;
begin
  LLista := FRepositorioProdutor.BuscarTodos;
  try
    cbxProdutor.Clear;
    cbxProdutor.Items.AddObject('(Selecione)', nil);
    for LItem in LLista do
      cbxProdutor.Items.AddObject(LItem.Nome, TObject(LItem.Identificador));
  finally
    LLista.Free;
  end;
end;

procedure TfrmManutencaoNegociacao.CarregarComboDistribuidores;
var
  LLista: TObjectList<TDistribuidor>;
  LItem: TDistribuidor;
begin
  LLista := FRepositorioDistribuidor.BuscarTodos;
  try
    cbxDistribuidor.Clear;
    cbxDistribuidor.Items.AddObject('(Selecione)', nil);
    for LItem in LLista do
      cbxDistribuidor.Items.AddObject(LItem.Nome, TObject(LItem.Identificador));
  finally
    LLista.Free;
  end;
end;

procedure TfrmManutencaoNegociacao.CarregarNegociacao(const AId: Integer);
var
  I: Integer;
  LItem: TItemNegociacao;
begin
  FreeAndNil(FNegociacao);
  FNegociacao := FRepositorioNegociacao.BuscarPorId(AId);
  if not Assigned(FNegociacao) then
  begin
    ShowMessage('Negociacao nao encontrada.');
    LimparDados;
    Exit;
  end;

  edtStatus.Text := StatusParaRotulo(FNegociacao.Status);
  edtTotal.Text := FormatCurr('R$ #,##0.00', FNegociacao.ValorTotal);

  if FNegociacao.DataCadastro > 0 then
    edtDataCadastro.Text := DateToStr(FNegociacao.DataCadastro)
  else
    edtDataCadastro.Clear;

  if FNegociacao.DataAprovacao > 0 then
    edtDataAprovacao.Text := DateToStr(FNegociacao.DataAprovacao)
  else
    edtDataAprovacao.Clear;

  if FNegociacao.DataConclusao > 0 then
    edtDataConclusao.Text := DateToStr(FNegociacao.DataConclusao)
  else
    edtDataConclusao.Clear;

  if FNegociacao.DataCancelamento > 0 then
    edtDataCancelamento.Text := DateToStr(FNegociacao.DataCancelamento)
  else
    edtDataCancelamento.Clear;

  cbxProdutor.ItemIndex := cbxProdutor.Items.IndexOfObject(
    TObject(FNegociacao.CodigoProdutor));
  if cbxProdutor.ItemIndex < 0 then
    cbxProdutor.ItemIndex := 0;

  cbxDistribuidor.ItemIndex := cbxDistribuidor.Items.IndexOfObject(
    TObject(FNegociacao.CodigoDistribuidor));
  if cbxDistribuidor.ItemIndex < 0 then
    cbxDistribuidor.ItemIndex := 0;

  grdItens.RowCount := FNegociacao.Itens.Count + 1;
  for I := 0 to FNegociacao.Itens.Count - 1 do
  begin
    LItem := FNegociacao.Itens[I];
    grdItens.Cells[0, I + 1] := LItem.NomeProduto;
    grdItens.Cells[1, I + 1] := FormatFloat('#,##0.000', LItem.Quantidade);
    grdItens.Cells[2, I + 1] := FormatCurr('R$ #,##0.00', LItem.PrecoUnitario);
    grdItens.Cells[3, I + 1] := FormatCurr('R$ #,##0.00', LItem.ValorTotal);
  end;

  AtualizarBotoes;
end;

procedure TfrmManutencaoNegociacao.AtualizarBotoes;
begin
  if not Assigned(FNegociacao) then
  begin
    btnAprovar.Enabled := False;
    btnConcluir.Enabled := False;
    btnCancelar.Enabled := False;
    Exit;
  end;

  btnAprovar.Enabled := FNegociacao.Status = stPendente;
  btnConcluir.Enabled := FNegociacao.Status = stAprovada;
  btnCancelar.Enabled := FNegociacao.Status = stPendente;
end;

procedure TfrmManutencaoNegociacao.btnBuscarClick(Sender: TObject);
var
  LId: Integer;
begin
  if cbxCodigo.ItemIndex < 0 then
  begin
    ShowMessage('Selecione um codigo de negociacao.');
    Exit;
  end;
  LId := StrToIntDef(cbxCodigo.Text, 0);
  if LId <= 0 then
  begin
    ShowMessage('Codigo de negociacao invalido.');
    Exit;
  end;

  CarregarNegociacao(LId);
end;

procedure TfrmManutencaoNegociacao.btnAprovarClick(Sender: TObject);
begin
  if not Assigned(FNegociacao) then Exit;

  if MessageDlg('Confirmar aprovacao desta negociacao?',
    mtConfirmation, [mbYes, mbNo], 0) = mrYes then
  begin
    try
      FServico.Aprovar(FNegociacao.Identificador);
      CarregarNegociacao(FNegociacao.Identificador);
    except
      on E: Exception do
        ShowMessage('Erro ao aprovar: ' + E.Message);
    end;
  end;
end;

procedure TfrmManutencaoNegociacao.btnConcluirClick(Sender: TObject);
begin
  if not Assigned(FNegociacao) then Exit;

  if MessageDlg('Confirmar conclusao desta negociacao?',
    mtConfirmation, [mbYes, mbNo], 0) = mrYes then
  begin
    try
      FServico.Concluir(FNegociacao.Identificador);
      CarregarNegociacao(FNegociacao.Identificador);
    except
      on E: Exception do
        ShowMessage('Erro ao concluir: ' + E.Message);
    end;
  end;
end;

procedure TfrmManutencaoNegociacao.btnCancelarClick(Sender: TObject);
begin
  if not Assigned(FNegociacao) then Exit;

  if MessageDlg('Confirmar cancelamento desta negociacao?',
    mtConfirmation, [mbYes, mbNo], 0) = mrYes then
  begin
    try
      FServico.Cancelar(FNegociacao.Identificador);
      CarregarNegociacao(FNegociacao.Identificador);
    except
      on E: Exception do
        ShowMessage('Erro ao cancelar: ' + E.Message);
    end;
  end;
end;

end.
