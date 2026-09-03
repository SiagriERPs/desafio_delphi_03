unit View.Produtor;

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
  View.BaseCadastro,
  Data.DB,
  FireDAC.Comp.Client,
  Vcl.Grids,
  Vcl.DBGrids,
  Vcl.StdCtrls,
  Vcl.Buttons,
  Vcl.ComCtrls,
  Vcl.ExtCtrls,
  Controller.Produtor,
  Controller.Distribuidor,
  Model.Entidade.Produtor,
  Model.Entidade.ProdutorLimite,
  Model.Entidade.Distribuidor, FireDAC.Stan.Intf, FireDAC.Stan.Option,
  FireDAC.Stan.Param, FireDAC.Stan.Error, FireDAC.DatS, FireDAC.Phys.Intf,
  FireDAC.DApt.Intf, FireDAC.Comp.DataSet;

type
  TFrmProdutor = class(TFrmBaseCadastro)
    LblId: TLabel;
    EdtId: TEdit;
    LblNome: TLabel;
    EdtNome: TEdit;
    LblCpfCnpj: TLabel;
    EdtCpfCnpj: TEdit;
    GrpLimites: TGroupBox;
    DBGridLimites: TDBGrid;
    PnlAcoesLimites: TPanel;
    CmbDistribuidor: TComboBox;
    LblDistribuidor: TLabel;
    LblLimiteValor: TLabel;
    EdtLimiteValor: TEdit;
    BtnAdicionarLimite: TBitBtn;
    BtnRemoverLimite: TBitBtn;
    MemTableLimites: TFDMemTable;
    DataSourceLimites: TDataSource;
    procedure FormCreate(Sender: TObject);
    procedure FormDestroy(Sender: TObject);
    procedure BtnAdicionarLimiteClick(Sender: TObject);
    procedure BtnRemoverLimiteClick(Sender: TObject);
  private
    FController: TControllerProdutor;
    FControllerDistribuidor: TControllerDistribuidor;
    FListaDistribuidores: TObjectList<TDistribuidor>;
    procedure ConfigurarTextos;
    procedure CarregarComboDistribuidores;
    procedure ConfigurarMemTables;
    procedure AtualizarMemTableLimites(ALimites: TObjectList<TProdutorLimite>);
  protected
    procedure LimparCampos; override;
    procedure CarregarDados; override;
    procedure SalvarRegistro; override;
    procedure ExcluirRegistro; override;
    procedure PesquisarRegistros; override;
    procedure ControlarBotoes; override;
  public
  end;

var
  FrmProdutor: TFrmProdutor;

implementation

{$R *.dfm}

procedure TFrmProdutor.FormCreate(Sender: TObject);
begin
  inherited;
  ConfigurarTextos;
  FController := TControllerProdutor.Create;
  FControllerDistribuidor := TControllerDistribuidor.Create;
  ConfigurarMemTables;
  CarregarComboDistribuidores;
  PesquisarRegistros;
end;

procedure TFrmProdutor.ConfigurarTextos;
begin
  LblTitulo.Caption := 'Cadastro de Produtores';
  Caption := 'Cadastro de Produtores';
  LblId.Caption := 'Código:';
  LblNome.Caption := 'Nome do Produtor:';
  LblCpfCnpj.Caption := 'CPF / CNPJ:';
  GrpLimites.Caption := ' Limites de Crédito por Distribuidor ';
  LblDistribuidor.Caption := 'Distribuidor:';
  LblLimiteValor.Caption := 'Limite de Crédito (R$):';
  BtnAdicionarLimite.Caption := '+ Adicionar';
  BtnRemoverLimite.Caption := '- Remover';

  DBGridConsulta.Columns[0].Title.Caption := 'Código';
  DBGridConsulta.Columns[1].Title.Caption := 'Nome do Produtor';
  DBGridConsulta.Columns[2].Title.Caption := 'CPF / CNPJ';
  DBGridConsulta.Columns[3].Title.Caption := 'Data Cadastro';

  DBGridLimites.Columns[0].Title.Caption := 'Nome do Distribuidor';
  DBGridLimites.Columns[1].Title.Caption := 'Limite de Crédito';
end;

procedure TFrmProdutor.FormDestroy(Sender: TObject);
begin
  if Assigned(FListaDistribuidores) then
    FListaDistribuidores.Free;
  FControllerDistribuidor.Free;
  FController.Free;
  inherited;
end;

procedure TFrmProdutor.ConfigurarMemTables;
begin
  MemTableConsulta.FieldDefs.Clear;
  MemTableConsulta.FieldDefs.Add('ID', ftInteger);
  MemTableConsulta.FieldDefs.Add('NOME', ftString, 100);
  MemTableConsulta.FieldDefs.Add('CPF_CNPJ', ftString, 18);
  MemTableConsulta.FieldDefs.Add('DATA_CADASTRO', ftDateTime);
  MemTableConsulta.CreateDataSet;

  MemTableLimites.FieldDefs.Clear;
  MemTableLimites.FieldDefs.Add('ID_DISTRIBUIDOR', ftInteger);
  MemTableLimites.FieldDefs.Add('DISTRIBUIDOR_NOME', ftString, 100);
  MemTableLimites.FieldDefs.Add('LIMITE_CREDITO', ftFloat);
  MemTableLimites.CreateDataSet;
  (MemTableLimites.FieldByName('LIMITE_CREDITO') as TFloatField).DisplayFormat := 'R$ #,##0.00';
end;

procedure TFrmProdutor.CarregarComboDistribuidores;
var
  i: Integer;
begin
  CmbDistribuidor.Items.Clear;
  if Assigned(FListaDistribuidores) then
    FListaDistribuidores.Free;

  FListaDistribuidores := FControllerDistribuidor.Listar;
  for i := 0 to FListaDistribuidores.Count - 1 do
  begin
    CmbDistribuidor.Items.AddObject(
      FListaDistribuidores[i].Nome,
      TObject(IntPtr(FListaDistribuidores[i].ID))
    );
  end;

  if CmbDistribuidor.Items.Count > 0 then
    CmbDistribuidor.ItemIndex := 0;
end;

procedure TFrmProdutor.AtualizarMemTableLimites(ALimites: TObjectList<TProdutorLimite>);
var
  i: Integer;
begin
  MemTableLimites.EmptyDataSet;
  if Assigned(ALimites) then
  begin
    for i := 0 to ALimites.Count - 1 do
    begin
      MemTableLimites.Append;
      MemTableLimites.FieldByName('ID_DISTRIBUIDOR').AsInteger := ALimites[i].IDDistribuidor;
      MemTableLimites.FieldByName('DISTRIBUIDOR_NOME').AsString := ALimites[i].NomeDistribuidor;
      MemTableLimites.FieldByName('LIMITE_CREDITO').AsFloat := ALimites[i].LimiteCredito;
      MemTableLimites.Post;
    end;
  end;
end;

procedure TFrmProdutor.ControlarBotoes;
begin
  inherited;
  PnlAcoesLimites.Enabled := (FEstado in [ecInserindo, ecEditando]);
  EdtNome.Enabled := (FEstado in [ecInserindo, ecEditando]);
  EdtCpfCnpj.Enabled := (FEstado in [ecInserindo, ecEditando]);
end;

procedure TFrmProdutor.LimparCampos;
begin
  EdtId.Text := '';
  EdtNome.Text := '';
  EdtCpfCnpj.Text := '';
  EdtLimiteValor.Text := '0,00';
  MemTableLimites.EmptyDataSet;
  CarregarComboDistribuidores;
  if EdtNome.CanFocus then
    EdtNome.SetFocus;
end;

procedure TFrmProdutor.CarregarDados;
var
  vProdutor: TProdutor;
begin
  vProdutor := FController.ObterPorId(ObterIdSelecionado);
  if Assigned(vProdutor) then
  begin
    try
      EdtId.Text := IntToStr(vProdutor.ID);
      EdtNome.Text := vProdutor.Nome;
      EdtCpfCnpj.Text := vProdutor.CPFCNPJ;
      AtualizarMemTableLimites(vProdutor.Limites);
    finally
      vProdutor.Free;
    end;
  end;
end;

procedure TFrmProdutor.SalvarRegistro;
var
  vProdutor: TProdutor;
  vLimite: TProdutorLimite;
begin
  vProdutor := TProdutor.Create;
  try
    if Trim(EdtId.Text) <> '' then
      vProdutor.ID := StrToIntDef(EdtId.Text, 0);

    vProdutor.Nome := Trim(EdtNome.Text);
    vProdutor.CPFCNPJ := Trim(EdtCpfCnpj.Text);

    // Carrega limites da grid
    MemTableLimites.First;
    while not MemTableLimites.Eof do
    begin
      vLimite := TProdutorLimite.Create;
      vLimite.IDProdutor := vProdutor.ID;
      vLimite.IDDistribuidor := MemTableLimites.FieldByName('ID_DISTRIBUIDOR').AsInteger;
      vLimite.NomeDistribuidor := MemTableLimites.FieldByName('DISTRIBUIDOR_NOME').AsString;
      vLimite.LimiteCredito := MemTableLimites.FieldByName('LIMITE_CREDITO').AsFloat;
      vProdutor.Limites.Add(vLimite);
      MemTableLimites.Next;
    end;

    FController.Salvar(vProdutor);
  finally
    vProdutor.Free;
  end;
end;

procedure TFrmProdutor.ExcluirRegistro;
begin
  FController.Excluir(ObterIdSelecionado);
end;

procedure TFrmProdutor.PesquisarRegistros;
var
  vLista: TObjectList<TProdutor>;
  i: Integer;
begin
  vLista := FController.Listar(EdtPesquisa.Text);
  try
    MemTableConsulta.EmptyDataSet;
    for i := 0 to vLista.Count - 1 do
    begin
      MemTableConsulta.Append;
      MemTableConsulta.FieldByName('ID').AsInteger := vLista[i].ID;
      MemTableConsulta.FieldByName('NOME').AsString := vLista[i].Nome;
      MemTableConsulta.FieldByName('CPF_CNPJ').AsString := vLista[i].CPFCNPJ;
      MemTableConsulta.FieldByName('DATA_CADASTRO').AsDateTime := vLista[i].DataCadastro;
      MemTableConsulta.Post;
    end;
  finally
    vLista.Free;
  end;
end;

procedure TFrmProdutor.BtnAdicionarLimiteClick(Sender: TObject);
var
  vIdDist: Integer;
  vNomeDist: string;
  vValor: Double;
begin
  if CmbDistribuidor.ItemIndex < 0 then
  begin
    ShowMessage('Selecione um distribuidor.');
    Exit;
  end;

  vIdDist := Integer(IntPtr(CmbDistribuidor.Items.Objects[CmbDistribuidor.ItemIndex]));
  vNomeDist := CmbDistribuidor.Text;
  vValor := StrToFloatDef(StringReplace(EdtLimiteValor.Text, '.', '', [rfReplaceAll]), 0);

  if vValor <= 0 then
  begin
    ShowMessage('Informe um valor de limite maior que zero.');
    Exit;
  end;

  if MemTableLimites.Locate('ID_DISTRIBUIDOR', vIdDist, []) then
  begin
    MemTableLimites.Edit;
    MemTableLimites.FieldByName('LIMITE_CREDITO').AsFloat := vValor;
    MemTableLimites.Post;
  end
  else
  begin
    MemTableLimites.Append;
    MemTableLimites.FieldByName('ID_DISTRIBUIDOR').AsInteger := vIdDist;
    MemTableLimites.FieldByName('DISTRIBUIDOR_NOME').AsString := vNomeDist;
    MemTableLimites.FieldByName('LIMITE_CREDITO').AsFloat := vValor;
    MemTableLimites.Post;
  end;

  EdtLimiteValor.Text := '0,00';
end;

procedure TFrmProdutor.BtnRemoverLimiteClick(Sender: TObject);
begin
  if not MemTableLimites.IsEmpty then
    MemTableLimites.Delete;
end;

end.
