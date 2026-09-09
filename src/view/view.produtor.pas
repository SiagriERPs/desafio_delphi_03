unit view.produtor;

interface

uses
  Winapi.Windows, Winapi.Messages, System.SysUtils, System.Variants, System.Classes,
  System.UITypes, Vcl.Graphics, Vcl.Controls, Vcl.Forms, Vcl.Dialogs, Vcl.StdCtrls,
  Vcl.ExtCtrls, Vcl.Grids, System.Generics.Collections,
  model.produtor, model.produtorlimite, model.distribuidor, model.enums,
  repository.interfaces, repository.produtor, repository.distribuidor,
  utils.documentos, utils.excecoes;

type
  TFrmProdutor = class(TForm)
  published
    pnlRodape: TPanel;
    btnNovo: TButton;
    btnEditar: TButton;
    btnSalvar: TButton;
    btnCancelar: TButton;
    btnExcluir: TButton;
    btnFechar: TButton;
    pnlLista: TPanel;
    pnlPesquisa: TPanel;
    lblPesquisar: TLabel;
    edtPesquisa: TEdit;
    gridProdutores: TStringGrid;
    splDivisao: TSplitter;
    pnlDados: TPanel;
    grpIdentificacao: TGroupBox;
    lblId: TLabel;
    edtId: TEdit;
    lblNome: TLabel;
    edtNome: TEdit;
    lblTipo: TLabel;
    cbxTipo: TComboBox;
    lblDocumento: TLabel;
    edtDocumento: TEdit;
    grpLimites: TGroupBox;
    pnlAdicionarLimite: TPanel;
    lblDistribuidor: TLabel;
    cbxDistribuidor: TComboBox;
    lblValorLimite: TLabel;
    edtValorLimite: TEdit;
    btnSalvarLimite: TButton;
    btnRemoverLimite: TButton;
    gridLimites: TStringGrid;
    procedure FormCreate(Sender: TObject);
    procedure FormDestroy(Sender: TObject);
    procedure FormShow(Sender: TObject);
    procedure btnNovoClick(Sender: TObject);
    procedure btnEditarClick(Sender: TObject);
    procedure btnSalvarClick(Sender: TObject);
    procedure btnCancelarClick(Sender: TObject);
    procedure btnExcluirClick(Sender: TObject);
    procedure btnFecharClick(Sender: TObject);
    procedure gridProdutoresSelectCell(Sender: TObject; ACol, ARow: Longint; var CanSelect: Boolean);
    procedure gridProdutoresDblClick(Sender: TObject);
    procedure edtPesquisaChange(Sender: TObject);
    procedure edtDocumentoExit(Sender: TObject);
    procedure cbxTipoChange(Sender: TObject);
    procedure btnSalvarLimiteClick(Sender: TObject);
    procedure btnRemoverLimiteClick(Sender: TObject);
    procedure edtValorLimiteExit(Sender: TObject);
    procedure edtValorLimiteKeyPress(Sender: TObject; var Key: Char);
  private
    FProdutorRepository: IProdutorRepository;
    FDistribuidorRepository: IDistribuidorRepository;
    FListaProdutores: TObjectList<TProdutor>;
    FListaDistribuidores: TObjectList<TDistribuidor>;
    FProdutorAtual: TProdutor;
    FEditando: Boolean;

    procedure CarregarDistribuidoresCombo;
    procedure CarregarProdutores;
    procedure AtualizarGridProdutores;
    procedure AtualizarGridLimites;
    procedure LimparCampos;
    procedure HabilitarEdicao(const AHabilitar: Boolean);
    procedure SelecionarProdutor(const AID: Integer);

  public
    constructor CreateWithRepositories(AOwner: TComponent;
                                       AProdutorRepository: IProdutorRepository = nil;
                                       ADistribuidorRepository: IDistribuidorRepository = nil); reintroduce;
  end;

var
  FrmProdutor: TFrmProdutor;

implementation

uses
  utils.formatacao;

{$R *.dfm}

constructor TFrmProdutor.CreateWithRepositories(AOwner: TComponent;
  AProdutorRepository: IProdutorRepository;
  ADistribuidorRepository: IDistribuidorRepository);
begin
  inherited Create(AOwner);
  if Assigned(AProdutorRepository) then
    FProdutorRepository := AProdutorRepository
  else
    FProdutorRepository := TProdutorRepository.Create;

  if Assigned(ADistribuidorRepository) then
    FDistribuidorRepository := ADistribuidorRepository
  else
    FDistribuidorRepository := TDistribuidorRepository.Create;
end;

procedure TFrmProdutor.FormCreate(Sender: TObject);
begin
  if not Assigned(FProdutorRepository) then
    FProdutorRepository := TProdutorRepository.Create;
  if not Assigned(FDistribuidorRepository) then
    FDistribuidorRepository := TDistribuidorRepository.Create;

  FListaProdutores := nil;
  FListaDistribuidores := nil;
  FProdutorAtual := TProdutor.Create;
  FEditando := False;

  gridProdutores.Cells[0, 0] := 'ID';
  gridProdutores.Cells[1, 0] := 'Nome';
  gridProdutores.Cells[2, 0] := 'Tipo';
  gridProdutores.Cells[3, 0] := 'CPF / CNPJ';

  gridLimites.Cells[0, 0] := 'IdDist';
  gridLimites.Cells[1, 0] := 'Distribuidor';
  gridLimites.Cells[2, 0] := 'CNPJ';
  gridLimites.Cells[3, 0] := 'Limite de Crédito (R$)';
  gridLimites.ColWidths[0] := 55;
  gridLimites.ColWidths[1] := 200;
  gridLimites.ColWidths[2] := 130;
  gridLimites.ColWidths[3] := 140;
end;

procedure TFrmProdutor.FormDestroy(Sender: TObject);
begin
  FreeAndNil(FProdutorAtual);
  FreeAndNil(FListaProdutores);
  FreeAndNil(FListaDistribuidores);
end;

procedure TFrmProdutor.FormShow(Sender: TObject);
begin
  CarregarDistribuidoresCombo;
  CarregarProdutores;
  HabilitarEdicao(False);
end;

procedure TFrmProdutor.CarregarDistribuidoresCombo;
var
  Distribuidor: TDistribuidor;
begin
  cbxDistribuidor.Items.Clear;
  FreeAndNil(FListaDistribuidores);
  FListaDistribuidores := FDistribuidorRepository.ListarTodos;

  for Distribuidor in FListaDistribuidores do
    cbxDistribuidor.Items.AddObject(Distribuidor.Nome, TObject(IntPtr(Distribuidor.ID)));

  if cbxDistribuidor.Items.Count > 0 then
    cbxDistribuidor.ItemIndex := 0;
end;

procedure TFrmProdutor.CarregarProdutores;
begin
  FreeAndNil(FListaProdutores);
  FListaProdutores := FProdutorRepository.ListarTodos;
  AtualizarGridProdutores;
end;

procedure TFrmProdutor.AtualizarGridProdutores;
var
  Indice, Linha: Integer;
  Produtor: TProdutor;
  Filtro: string;
begin
  Filtro := UpperCase(Trim(edtPesquisa.Text));
  gridProdutores.RowCount := 2;
  gridProdutores.Rows[1].Clear;

  if not Assigned(FListaProdutores) or (FListaProdutores.Count = 0) then
    Exit;

  Linha := 1;
  for Indice := 0 to FListaProdutores.Count - 1 do
  begin
    Produtor := FListaProdutores[Indice];
    if (Filtro = '') or
       TFormatacaoUtils.TextoCorrespondeFiltro(Produtor.Nome, Filtro) or
       TFormatacaoUtils.TextoCorrespondeFiltro(Produtor.CPFCnpj, Filtro) or
       TFormatacaoUtils.TextoCorrespondeFiltro(TDocumentoUtils.FormatarCPFouCNPJ(Produtor.CPFCnpj), Filtro) then
    begin
      if Linha >= gridProdutores.RowCount then
        gridProdutores.RowCount := Linha + 1;

      gridProdutores.Cells[0, Linha] := IntToStr(Produtor.ID);
      gridProdutores.Cells[1, Linha] := Produtor.Nome;
      gridProdutores.Cells[2, Linha] := Produtor.TipoPessoa.AsDisplay;
      gridProdutores.Cells[3, Linha] := TDocumentoUtils.FormatarCPFouCNPJ(Produtor.CPFCnpj);
      Inc(Linha);
    end;
  end;

  if gridProdutores.RowCount > 1 then
    SelecionarProdutor(StrToIntDef(gridProdutores.Cells[0, 1], 0));
end;

procedure TFrmProdutor.AtualizarGridLimites;
var
  Indice: Integer;
  Limite: TProdutorLimite;
begin
  gridLimites.RowCount := 2;
  gridLimites.Rows[1].Clear;

  if not Assigned(FProdutorAtual) or (FProdutorAtual.Limites.Count = 0) then
    Exit;

  gridLimites.RowCount := FProdutorAtual.Limites.Count + 1;
  for Indice := 0 to FProdutorAtual.Limites.Count - 1 do
  begin
    Limite := FProdutorAtual.Limites[Indice];
    gridLimites.Cells[0, Indice + 1] := IntToStr(Limite.IDDistribuidor);
    gridLimites.Cells[1, Indice + 1] := Limite.NomeDistribuidor;
    gridLimites.Cells[2, Indice + 1] := TDocumentoUtils.FormatarCNPJ(Limite.CNPJDistribuidor);
    gridLimites.Cells[3, Indice + 1] := FormatCurr('R$ #,##0.00', Limite.LimiteCredito);
  end;
end;

procedure TFrmProdutor.SelecionarProdutor(const AID: Integer);
var
  ProdutorSelecionado: TProdutor;
begin
  if AID <= 0 then
    Exit;

  ProdutorSelecionado := FProdutorRepository.ObterPorId(AID, True);
  if not Assigned(ProdutorSelecionado) then
    Exit;

  try
    FProdutorAtual.ID := ProdutorSelecionado.ID;
    FProdutorAtual.Nome := ProdutorSelecionado.Nome;
    FProdutorAtual.CPFCnpj := ProdutorSelecionado.CPFCnpj;
    FProdutorAtual.TipoPessoa := ProdutorSelecionado.TipoPessoa;
    FProdutorAtual.Limites.Clear;
    FProdutorRepository.CarregarLimites(FProdutorAtual);

    edtId.Text := IntToStr(FProdutorAtual.ID);
    edtNome.Text := FProdutorAtual.Nome;
    cbxTipo.ItemIndex := Ord(FProdutorAtual.TipoPessoa);
    edtDocumento.Text := TDocumentoUtils.FormatarCPFouCNPJ(FProdutorAtual.CPFCnpj);

    AtualizarGridLimites;
    btnEditar.Enabled := not FEditando and (edtId.Text <> '');
    btnExcluir.Enabled := not FEditando and (edtId.Text <> '');
  finally
    ProdutorSelecionado.Free;
  end;
end;

procedure TFrmProdutor.LimparCampos;
begin
  edtId.Clear;
  edtNome.Clear;
  cbxTipo.ItemIndex := 0;
  edtDocumento.Clear;
  edtValorLimite.Clear;
  FProdutorAtual.ID := 0;
  FProdutorAtual.Nome := '';
  FProdutorAtual.CPFCnpj := '';
  FProdutorAtual.Limites.Clear;
  AtualizarGridLimites;
  btnEditar.Enabled := False;
  btnExcluir.Enabled := False;
end;

procedure TFrmProdutor.HabilitarEdicao(const AHabilitar: Boolean);
begin
  FEditando := AHabilitar;
  edtNome.ReadOnly := not AHabilitar;
  cbxTipo.Enabled := AHabilitar;
  edtDocumento.ReadOnly := not AHabilitar;
  pnlAdicionarLimite.Enabled := AHabilitar;
  gridProdutores.Enabled := not AHabilitar;
  edtPesquisa.Enabled := not AHabilitar;

  btnNovo.Enabled := not AHabilitar;
  btnEditar.Enabled := not AHabilitar and (edtId.Text <> '');
  btnSalvar.Enabled := AHabilitar;
  btnCancelar.Enabled := AHabilitar;
  btnExcluir.Enabled := not AHabilitar and (edtId.Text <> '');
  btnFechar.Enabled := not AHabilitar;
end;

procedure TFrmProdutor.btnNovoClick(Sender: TObject);
begin
  LimparCampos;
  HabilitarEdicao(True);
  edtNome.SetFocus;
end;

procedure TFrmProdutor.btnEditarClick(Sender: TObject);
begin
  if StrToIntDef(edtId.Text, 0) <= 0 then
  begin
    ShowMessage('Selecione um produtor para editar.');
    Exit;
  end;

  HabilitarEdicao(True);
  edtNome.SetFocus;
end;

procedure TFrmProdutor.btnSalvarClick(Sender: TObject);
var
  DocumentoNormalizado: string;
  Valido: Boolean;
  ProdutorExistente: TProdutor;
  IdAtual: Integer;
begin
  if Trim(edtNome.Text) = '' then
  begin
    ShowMessage('Informe o nome do produtor.');
    edtNome.SetFocus;
    Exit;
  end;

  if cbxTipo.ItemIndex = 0 then
    DocumentoNormalizado := TDocumentoUtils.SomenteDigitos(edtDocumento.Text)
  else
    DocumentoNormalizado := TDocumentoUtils.NormalizarCNPJ(edtDocumento.Text);

  if cbxTipo.ItemIndex = 0 then
    Valido := TDocumentoUtils.ValidarCPF(DocumentoNormalizado)
  else
    Valido := TDocumentoUtils.ValidarCNPJ(DocumentoNormalizado);

  if not Valido then
  begin
    ShowMessage('Documento (CPF/CNPJ) inválido para o tipo selecionado! Verifique os números.');
    edtDocumento.SetFocus;
    Exit;
  end;

  IdAtual := StrToIntDef(edtId.Text, 0);

  ProdutorExistente := FProdutorRepository.ObterPorDocumento(DocumentoNormalizado);
  if Assigned(ProdutorExistente) then
  begin
    try
      if ProdutorExistente.ID <> IdAtual then
      begin
        ShowMessage(Format(
          'Já existe outro produtor cadastrado com este documento (%s)!' + sLineBreak +
          'Código: %d | Nome: %s',
          [TDocumentoUtils.FormatarCPFouCNPJ(DocumentoNormalizado), ProdutorExistente.ID, ProdutorExistente.Nome]
        ));
        edtDocumento.SetFocus;
        Exit;
      end;
    finally
      ProdutorExistente.Free;
    end;
  end;

  FProdutorAtual.ID := IdAtual;
  FProdutorAtual.Nome := Trim(edtNome.Text);
  FProdutorAtual.CPFCnpj := DocumentoNormalizado;
  FProdutorAtual.TipoPessoa := TTipoPessoa(cbxTipo.ItemIndex);

  try
    if FProdutorAtual.ID = 0 then
      FProdutorRepository.Inserir(FProdutorAtual)
    else
      FProdutorRepository.Atualizar(FProdutorAtual);

    ShowMessage('Produtor gravado com sucesso!');
    HabilitarEdicao(False);
    CarregarProdutores;
  except
    on E: Exception do
      ShowMessage(TTratadorExcecaoGlobal.ObterMensagemAmigavel(E));
  end;
end;

procedure TFrmProdutor.btnCancelarClick(Sender: TObject);
begin
  HabilitarEdicao(False);
  if gridProdutores.Row >= 1 then
    SelecionarProdutor(StrToIntDef(gridProdutores.Cells[0, gridProdutores.Row], 0))
  else
    LimparCampos;
end;

procedure TFrmProdutor.btnExcluirClick(Sender: TObject);
var
  Id: Integer;
begin
  Id := StrToIntDef(edtId.Text, 0);
  if Id <= 0 then
  begin
    ShowMessage('Selecione um produtor para excluir.');
    Exit;
  end;

  if MessageDlg('Deseja realmente excluir este produtor e seus limites?', mtConfirmation, [mbYes, mbNo], 0) = mrYes then
  begin
    try
      FProdutorRepository.Excluir(Id);
      ShowMessage('Produtor excluído com sucesso!');
      LimparCampos;
      CarregarProdutores;
    except
      on E: Exception do
        ShowMessage(TTratadorExcecaoGlobal.ObterMensagemAmigavel(E));
    end;
  end;
end;

procedure TFrmProdutor.btnFecharClick(Sender: TObject);
begin
  Close;
end;

procedure TFrmProdutor.gridProdutoresSelectCell(Sender: TObject; ACol, ARow: Longint; var CanSelect: Boolean);
begin
  if not FEditando then
    SelecionarProdutor(StrToIntDef(gridProdutores.Cells[0, ARow], 0));
end;

procedure TFrmProdutor.gridProdutoresDblClick(Sender: TObject);
begin
  if not FEditando and (edtId.Text <> '') then
    btnEditarClick(nil);
end;

procedure TFrmProdutor.edtPesquisaChange(Sender: TObject);
begin
  AtualizarGridProdutores;
end;

procedure TFrmProdutor.edtDocumentoExit(Sender: TObject);
begin
  edtDocumento.Text := TDocumentoUtils.FormatarCPFouCNPJ(edtDocumento.Text);
end;

procedure TFrmProdutor.cbxTipoChange(Sender: TObject);
begin
  if cbxTipo.ItemIndex = 0 then
    lblDocumento.Caption := 'CPF:'
  else
    lblDocumento.Caption := 'CNPJ:';
end;

procedure TFrmProdutor.btnSalvarLimiteClick(Sender: TObject);
var
  IdDistribuidor: Integer;
  NomeDistribuidor, CNPJDistribuidor: string;
  ValorLimite: Currency;
  Item: TProdutorLimite;
  Existente: TProdutorLimite;
  Indice: Integer;
begin
  if cbxDistribuidor.ItemIndex < 0 then
  begin
    ShowMessage('Selecione um distribuidor.');
    Exit;
  end;

  IdDistribuidor := Integer(IntPtr(cbxDistribuidor.Items.Objects[cbxDistribuidor.ItemIndex]));
  NomeDistribuidor := cbxDistribuidor.Text;
  ValorLimite := TFormatacaoUtils.ConverterTextoParaMoeda(edtValorLimite.Text, -1);

  if ValorLimite < 0 then
  begin
    ShowMessage('Informe um valor de limite de crédito válido (maior ou igual a zero).');
    edtValorLimite.SetFocus;
    Exit;
  end;

  CNPJDistribuidor := '';
  if Assigned(FListaDistribuidores) then
  begin
    for Indice := 0 to FListaDistribuidores.Count - 1 do
    begin
      if FListaDistribuidores[Indice].ID = IdDistribuidor then
      begin
        CNPJDistribuidor := FListaDistribuidores[Indice].CNPJ;
        Break;
      end;
    end;
  end;

  Existente := nil;
  for Item in FProdutorAtual.Limites do
  begin
    if Item.IDDistribuidor = IdDistribuidor then
    begin
      Existente := Item;
      Break;
    end;
  end;

  if Assigned(Existente) then
  begin
    Existente.LimiteCredito := ValorLimite;
  end
  else
  begin
    Item := TProdutorLimite.Create;
    Item.IDProdutor := FProdutorAtual.ID;
    Item.IDDistribuidor := IdDistribuidor;
    Item.NomeDistribuidor := NomeDistribuidor;
    Item.CNPJDistribuidor := CNPJDistribuidor;
    Item.LimiteCredito := ValorLimite;
    FProdutorAtual.Limites.Add(Item);
  end;

  AtualizarGridLimites;
  edtValorLimite.Clear;
end;

procedure TFrmProdutor.btnRemoverLimiteClick(Sender: TObject);
var
  LinhaSelecionada, IdDistribuidor, Indice: Integer;
begin
  LinhaSelecionada := gridLimites.Row;
  if (LinhaSelecionada < 1) or (gridLimites.Cells[0, LinhaSelecionada] = '') then
  begin
    ShowMessage('Selecione o limite que deseja remover na grade.');
    Exit;
  end;

  IdDistribuidor := StrToIntDef(gridLimites.Cells[0, LinhaSelecionada], 0);
  for Indice := FProdutorAtual.Limites.Count - 1 downto 0 do
  begin
    if FProdutorAtual.Limites[Indice].IDDistribuidor = IdDistribuidor then
    begin
      // Exclusão física no banco se já tiver ID, e remove da memória
      if FProdutorAtual.Limites[Indice].ID > 0 then
        FProdutorRepository.ExcluirLimite(FProdutorAtual.Limites[Indice].ID);

      FProdutorAtual.Limites.Delete(Indice);
      Break;
    end;
  end;

  AtualizarGridLimites;
end;

procedure TFrmProdutor.edtValorLimiteExit(Sender: TObject);
var
  ValorLimite: Currency;
begin
  if Trim(edtValorLimite.Text) = '' then
    Exit;

  ValorLimite := TFormatacaoUtils.ConverterTextoParaMoeda(edtValorLimite.Text, -1);
  if ValorLimite < 0 then
  begin
    ShowMessage('Informe um valor de limite de crédito válido (maior ou igual a zero).');
    edtValorLimite.SetFocus;
    Exit;
  end;

  edtValorLimite.Text := FormatCurr('#,##0.00', ValorLimite);
end;

procedure TFrmProdutor.edtValorLimiteKeyPress(Sender: TObject; var Key: Char);
begin
  if CharInSet(Key, ['.', ',']) then
  begin
    Key := FormatSettings.DecimalSeparator;
    if (Pos(Key, edtValorLimite.Text) > 0) and (edtValorLimite.SelLength = 0) then
      Key := #0;
  end
  else if not CharInSet(Key, ['0'..'9']) and (Key >= #32) then
    Key := #0;
end;

end.
