unit view.distribuidor;

interface

uses
  Winapi.Windows, Winapi.Messages, System.SysUtils, System.Variants, System.Classes,
  System.UITypes, Vcl.Graphics, Vcl.Controls, Vcl.Forms, Vcl.Dialogs, Vcl.StdCtrls,
  Vcl.ExtCtrls, Vcl.Grids, System.Generics.Collections,
  model.distribuidor, repository.interfaces, repository.distribuidor,
  utils.documentos, utils.excecoes, utils.formatacao;

type
  TFrmDistribuidor = class(TForm)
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
    gridDistribuidores: TStringGrid;
    splDivisao: TSplitter;
    pnlDados: TPanel;
    grpDados: TGroupBox;
    lblId: TLabel;
    edtId: TEdit;
    lblNome: TLabel;
    edtNome: TEdit;
    lblCNPJ: TLabel;
    edtCNPJ: TEdit;
    procedure FormCreate(Sender: TObject);
    procedure FormDestroy(Sender: TObject);
    procedure FormShow(Sender: TObject);
    procedure btnNovoClick(Sender: TObject);
    procedure btnEditarClick(Sender: TObject);
    procedure btnSalvarClick(Sender: TObject);
    procedure btnCancelarClick(Sender: TObject);
    procedure btnExcluirClick(Sender: TObject);
    procedure btnFecharClick(Sender: TObject);
    procedure gridDistribuidoresSelectCell(Sender: TObject; ACol, ARow: Longint; var CanSelect: Boolean);
    procedure gridDistribuidoresDblClick(Sender: TObject);
    procedure edtPesquisaChange(Sender: TObject);
    procedure edtCNPJExit(Sender: TObject);
  private
    FDistribuidorRepository: IDistribuidorRepository;
    FListaDistribuidores: TObjectList<TDistribuidor>;
    FEditando: Boolean;
    procedure CarregarDados;
    procedure AtualizarGrid;
    procedure LimparCampos;
    procedure HabilitarEdicao(const AHabilitar: Boolean);
    procedure SelecionarRegistroGrid(const ARow: Integer);
  public
    constructor CreateWithRepository(AOwner: TComponent; ADistribuidorRepository: IDistribuidorRepository = nil); reintroduce;
  end;

var
  FrmDistribuidor: TFrmDistribuidor;

implementation

{$R *.dfm}

constructor TFrmDistribuidor.CreateWithRepository(AOwner: TComponent; ADistribuidorRepository: IDistribuidorRepository);
begin
  inherited Create(AOwner);
  if Assigned(ADistribuidorRepository) then
    FDistribuidorRepository := ADistribuidorRepository
  else
    FDistribuidorRepository := TDistribuidorRepository.Create;
end;

procedure TFrmDistribuidor.FormCreate(Sender: TObject);
begin
  if not Assigned(FDistribuidorRepository) then
    FDistribuidorRepository := TDistribuidorRepository.Create;
  FListaDistribuidores := nil;
  FEditando := False;

  gridDistribuidores.Cells[0, 0] := 'ID';
  gridDistribuidores.Cells[1, 0] := 'Nome / Razão Social';
  gridDistribuidores.Cells[2, 0] := 'CNPJ';
end;

procedure TFrmDistribuidor.FormDestroy(Sender: TObject);
begin
  FreeAndNil(FListaDistribuidores);
end;

procedure TFrmDistribuidor.FormShow(Sender: TObject);
begin
  CarregarDados;
  HabilitarEdicao(False);
end;

procedure TFrmDistribuidor.CarregarDados;
begin
  FreeAndNil(FListaDistribuidores);
  FListaDistribuidores := FDistribuidorRepository.ListarTodos;
  AtualizarGrid;
end;

procedure TFrmDistribuidor.AtualizarGrid;
var
  Indice, Linha: Integer;
  Distribuidor: TDistribuidor;
  Filtro: string;
begin
  Filtro := UpperCase(Trim(edtPesquisa.Text));
  gridDistribuidores.RowCount := 2;
  gridDistribuidores.Rows[1].Clear;

  if not Assigned(FListaDistribuidores) or (FListaDistribuidores.Count = 0) then
    Exit;

  Linha := 1;
  for Indice := 0 to FListaDistribuidores.Count - 1 do
  begin
    Distribuidor := FListaDistribuidores[Indice];
    if (Filtro = '') or
       TFormatacaoUtils.TextoCorrespondeFiltro(Distribuidor.Nome, Filtro) or
       TFormatacaoUtils.TextoCorrespondeFiltro(Distribuidor.CNPJ, Filtro) or
       TFormatacaoUtils.TextoCorrespondeFiltro(TDocumentoUtils.FormatarCNPJ(Distribuidor.CNPJ), Filtro) then
    begin
      if Linha >= gridDistribuidores.RowCount then
        gridDistribuidores.RowCount := Linha + 1;

      gridDistribuidores.Cells[0, Linha] := IntToStr(Distribuidor.ID);
      gridDistribuidores.Cells[1, Linha] := Distribuidor.Nome;
      gridDistribuidores.Cells[2, Linha] := TDocumentoUtils.FormatarCNPJ(Distribuidor.CNPJ);
      Inc(Linha);
    end;
  end;

  if gridDistribuidores.RowCount > 1 then
    SelecionarRegistroGrid(1);
end;

procedure TFrmDistribuidor.SelecionarRegistroGrid(const ARow: Integer);
var
  Id: Integer;
  Distribuidor: TDistribuidor;
begin
  if (ARow < 1) or (ARow >= gridDistribuidores.RowCount) or (gridDistribuidores.Cells[0, ARow] = '') then
    Exit;

  Id := StrToIntDef(gridDistribuidores.Cells[0, ARow], 0);
  if Id <= 0 then
    Exit;

  for Distribuidor in FListaDistribuidores do
  begin
    if Distribuidor.ID = Id then
    begin
      edtId.Text := IntToStr(Distribuidor.ID);
      edtNome.Text := Distribuidor.Nome;
      edtCNPJ.Text := TDocumentoUtils.FormatarCNPJ(Distribuidor.CNPJ);
      btnEditar.Enabled := not FEditando and (edtId.Text <> '');
      btnExcluir.Enabled := not FEditando and (edtId.Text <> '');
      Break;
    end;
  end;
end;

procedure TFrmDistribuidor.LimparCampos;
begin
  edtId.Clear;
  edtNome.Clear;
  edtCNPJ.Clear;
  btnEditar.Enabled := False;
  btnExcluir.Enabled := False;
end;

procedure TFrmDistribuidor.HabilitarEdicao(const AHabilitar: Boolean);
begin
  FEditando := AHabilitar;
  edtNome.ReadOnly := not AHabilitar;
  edtCNPJ.ReadOnly := not AHabilitar;
  gridDistribuidores.Enabled := not AHabilitar;
  edtPesquisa.Enabled := not AHabilitar;

  btnNovo.Enabled := not AHabilitar;
  btnEditar.Enabled := not AHabilitar and (edtId.Text <> '');
  btnSalvar.Enabled := AHabilitar;
  btnCancelar.Enabled := AHabilitar;
  btnExcluir.Enabled := not AHabilitar and (edtId.Text <> '');
  btnFechar.Enabled := not AHabilitar;
end;

procedure TFrmDistribuidor.btnNovoClick(Sender: TObject);
begin
  LimparCampos;
  HabilitarEdicao(True);
  edtNome.SetFocus;
end;

procedure TFrmDistribuidor.btnEditarClick(Sender: TObject);
begin
  if StrToIntDef(edtId.Text, 0) <= 0 then
  begin
    ShowMessage('Selecione um distribuidor para editar.');
    Exit;
  end;

  HabilitarEdicao(True);
  edtNome.SetFocus;
end;

procedure TFrmDistribuidor.btnSalvarClick(Sender: TObject);
var
  Distribuidor: TDistribuidor;
  DistribuidorExistente: TDistribuidor;
  CNPJNormalizado: string;
  IdAtual: Integer;
begin
  if Trim(edtNome.Text) = '' then
  begin
    ShowMessage('Informe o nome do distribuidor.');
    edtNome.SetFocus;
    Exit;
  end;

  CNPJNormalizado := TDocumentoUtils.NormalizarCNPJ(edtCNPJ.Text);
  if not TDocumentoUtils.ValidarCNPJ(CNPJNormalizado) then
  begin
    ShowMessage('CNPJ inválido! Por favor verifique o número informado.');
    edtCNPJ.SetFocus;
    Exit;
  end;

  IdAtual := StrToIntDef(edtId.Text, 0);

  DistribuidorExistente := FDistribuidorRepository.ObterPorCNPJ(CNPJNormalizado);
  if Assigned(DistribuidorExistente) then
  begin
    try
      if DistribuidorExistente.ID <> IdAtual then
      begin
        ShowMessage(Format(
          'Já existe outro distribuidor cadastrado com este CNPJ!' + sLineBreak +
          'Código: %d | Nome: %s',
          [DistribuidorExistente.ID, DistribuidorExistente.Nome]
        ));
        edtCNPJ.SetFocus;
        Exit;
      end;
    finally
      DistribuidorExistente.Free;
    end;
  end;

  Distribuidor := TDistribuidor.Create;
  try
    Distribuidor.ID := IdAtual;
    Distribuidor.Nome := Trim(edtNome.Text);
    Distribuidor.CNPJ := CNPJNormalizado;

    try
      if Distribuidor.ID = 0 then
        FDistribuidorRepository.Inserir(Distribuidor)
      else
        FDistribuidorRepository.Atualizar(Distribuidor);

      ShowMessage('Distribuidor gravado com sucesso!');
      HabilitarEdicao(False);
      CarregarDados;
    except
      on E: Exception do
        ShowMessage(TTratadorExcecaoGlobal.ObterMensagemAmigavel(E));
    end;
  finally
    Distribuidor.Free;
  end;
end;

procedure TFrmDistribuidor.btnCancelarClick(Sender: TObject);
begin
  HabilitarEdicao(False);
  if gridDistribuidores.Row >= 1 then
    SelecionarRegistroGrid(gridDistribuidores.Row)
  else
    LimparCampos;
end;

procedure TFrmDistribuidor.btnExcluirClick(Sender: TObject);
var
  Id: Integer;
begin
  Id := StrToIntDef(edtId.Text, 0);
  if Id <= 0 then
  begin
    ShowMessage('Selecione um distribuidor para excluir.');
    Exit;
  end;

  if MessageDlg('Deseja realmente excluir este distribuidor?', mtConfirmation, [mbYes, mbNo], 0) = mrYes then
  begin
    try
      FDistribuidorRepository.Excluir(Id);
      ShowMessage('Distribuidor excluído com sucesso!');
      LimparCampos;
      CarregarDados;
    except
      on E: Exception do
        ShowMessage(TTratadorExcecaoGlobal.ObterMensagemAmigavel(E));
    end;
  end;
end;

procedure TFrmDistribuidor.btnFecharClick(Sender: TObject);
begin
  Close;
end;

procedure TFrmDistribuidor.gridDistribuidoresSelectCell(Sender: TObject; ACol, ARow: Longint;
  var CanSelect: Boolean);
begin
  if not FEditando then
    SelecionarRegistroGrid(ARow);
end;

procedure TFrmDistribuidor.gridDistribuidoresDblClick(Sender: TObject);
begin
  if not FEditando and (edtId.Text <> '') then
    btnEditarClick(nil);
end;

procedure TFrmDistribuidor.edtPesquisaChange(Sender: TObject);
begin
  AtualizarGrid;
end;

procedure TFrmDistribuidor.edtCNPJExit(Sender: TObject);
begin
  edtCNPJ.Text := TDocumentoUtils.FormatarCNPJ(edtCNPJ.Text);
end;

end.
