unit uFrmRelacProdutorDistribuidores;

interface

uses
  Winapi.Windows, Winapi.Messages, System.SysUtils, System.Variants, System.Classes, Vcl.Graphics,
  Vcl.Controls, Vcl.Forms, Vcl.Dialogs, uFrmCadastroPadrao, Data.DB, Vcl.ComCtrls, Vcl.ToolWin, Vcl.Grids, Vcl.DBGrids,
  Vcl.StdCtrls, Vcl.ExtCtrls, uControllerProdutorDistribuidor, uControllerProdutor, uControllerDistribuidor, FireDAC.Comp.Client,
  System.UITypes;

type
  TfrmRelacProdutorDistribuidores = class(TfrmCadastroPadrao)
    gpbRelacionamento: TGroupBox;
    cmbProdutores: TComboBox;
    lblProdutor: TLabel;
    Label1: TLabel;
    cmbDistribuidores: TComboBox;
    lblLimiteCredito: TLabel;
    edtLimiteCredito: TEdit;
    procedure FormCreate(Sender: TObject);
    procedure btnIncluirClick(Sender: TObject);
    procedure btnExcluirClick(Sender: TObject);
    procedure btnCancelarClick(Sender: TObject);
    procedure btnGravarClick(Sender: TObject);
    procedure edtLimiteCreditoExit(Sender: TObject);
    procedure btnPesquisarClick(Sender: TObject);
  private
    FControllerProdutorDistribuidor: IProdutorDistribuidoresController;
    FControllerProdutor: IProdutorController;
    FControllerDistribuidor: IDistribuidorController;
    procedure CarregarComboBox;
    function RecuperarIdProdutorSelecionado:Integer;
    function RecuperarIdDistribuidorSelecionado:Integer;
  public
    { Public declarations }
  protected
    procedure Adicionar; override;
    procedure Editar; override;
    procedure Excluir; override;
    procedure Gravar; override;
    procedure Cancelar; override;
    procedure Pesquisar(ADescricao: string); override;
    procedure LimparCamps; override;
    procedure ValidarCampos; override;
    procedure PopularCampos; override;
  end;

var
  frmRelacProdutorDistribuidores: TfrmRelacProdutorDistribuidores;

implementation

uses
  uLibGeral;

{$R *.dfm}

{ TfrmRelacProdutorDistribuidores }

procedure TfrmRelacProdutorDistribuidores.Adicionar;
begin
  inherited;
  CarregarComboBox;
end;

procedure TfrmRelacProdutorDistribuidores.btnCancelarClick(Sender: TObject);
begin
  inherited;
  LimparCamps;
  PageControl.ActivePage := tbsConsulta;
  ControlarBotoes(True);
end;

procedure TfrmRelacProdutorDistribuidores.btnExcluirClick(Sender: TObject);
begin
  inherited;
  Excluir;
end;

procedure TfrmRelacProdutorDistribuidores.btnGravarClick(Sender: TObject);
begin
  inherited;
  Gravar;
  LimparCamps;
  tbsConsulta.Show;
  ControlarBotoes(True);
end;

procedure TfrmRelacProdutorDistribuidores.btnIncluirClick(Sender: TObject);
begin
  inherited;
  Adicionar;
end;

procedure TfrmRelacProdutorDistribuidores.btnPesquisarClick(Sender: TObject);
begin
  inherited;
  Pesquisar(edtPesquisar.Text);
end;

procedure TfrmRelacProdutorDistribuidores.Cancelar;
begin
  LimparCamps;
  inherited;

end;

procedure TfrmRelacProdutorDistribuidores.Editar;
begin
  inherited;
  PopularCampos;
end;

procedure TfrmRelacProdutorDistribuidores.edtLimiteCreditoExit(Sender: TObject);
var
  lLimiteCredito: Currency;
begin
  inherited;
  lLimiteCredito := StrToCurrDef(edtLimiteCredito.Text, 0);
  edtLimiteCredito.Text := FormatCurr('#,##0.00', lLimiteCredito);
end;

procedure TfrmRelacProdutorDistribuidores.Excluir;
begin
  inherited;
  if MessageDlg('Deseja excluir este registro?', mtConfirmation, [mbYes, mbNo], 0) = mrYes then
  begin
    FControllerProdutorDistribuidor.Model.Id := DBGrid.DataSource.DataSet.FieldByName('id').AsInteger;
    FControllerProdutorDistribuidor.Excluir;
    Pesquisar('');
  end;
end;

procedure TfrmRelacProdutorDistribuidores.FormCreate(Sender: TObject);
begin
  inherited;
  FControllerProdutorDistribuidor := TProdutorDistribuidoresController.New;
  FControllerProdutor := TProdutorController.New;
  FControllerDistribuidor := TDistribuidorController.New;

  CarregarComboBox;
end;

procedure TfrmRelacProdutorDistribuidores.Gravar;
begin
  inherited;
  ValidarCampos;
  RecuperarIdProdutorSelecionado;
  RecuperarIdDistribuidorSelecionado;

  FControllerProdutorDistribuidor.Model.IdProduto := RecuperarIdProdutorSelecionado;
  FControllerProdutorDistribuidor.Model.IdDistribuidor := RecuperarIdDistribuidorSelecionado;
  FControllerProdutorDistribuidor.Model.LimiteCredito := TUtils.RemoverMascaraDecimal(edtLimiteCredito.Text);
  FControllerProdutorDistribuidor.Gravar;

  ControlarBotoes(False);
  FControllerProdutorDistribuidor.Pesquisar('');
end;

procedure TfrmRelacProdutorDistribuidores.LimparCamps;
begin
  inherited;

end;

procedure TfrmRelacProdutorDistribuidores.Pesquisar(ADescricao: string);
begin
  inherited;
  DBGrid.DataSource.DataSet := FControllerProdutorDistribuidor.Pesquisar(ADescricao);
end;

procedure TfrmRelacProdutorDistribuidores.PopularCampos;
begin
  inherited;
  { TODO : fazer a edição e popular os campos }
end;

procedure TfrmRelacProdutorDistribuidores.CarregarComboBox;
var
  mtProdutores, mtDistribuidores: TFDMemTable;
begin
  inherited;

  cmbProdutores.Items.Clear;
  cmbDistribuidores.Items.Clear;

  mtProdutores := TFDMemTable.Create(nil);
  try
    mtProdutores.Data := FControllerProdutor.Pesquisar('');

    mtProdutores.First;
    while not mtProdutores.Eof do
    begin
      cmbProdutores.Items.AddObject(
        mtProdutores.FieldByName('nome').AsString,
        TObject(mtProdutores.FieldByName('id').AsInteger)
      );

      mtProdutores.Next;
    end;
  finally
    mtProdutores.Free;
  end;

  mtDistribuidores := TFDMemTable.Create(nil);
  try
    mtDistribuidores.Data := FControllerDistribuidor.Pesquisar('');

    mtDistribuidores.First;
    while not mtDistribuidores.Eof do
    begin
      cmbDistribuidores.Items.AddObject(
        mtProdutores.FieldByName('nome').AsString,
        TObject(mtDistribuidores.FieldByName('id').AsInteger)
      );

      mtDistribuidores.Next;
    end;
  finally
    mtDistribuidores.Free;
  end;
end;

function TfrmRelacProdutorDistribuidores.RecuperarIdDistribuidorSelecionado: Integer;
begin
  Result := 0;

  if cmbDistribuidores.ItemIndex >= 0 then
    Result := Integer(cmbDistribuidores.Items.Objects[cmbDistribuidores.ItemIndex]);
end;

function TfrmRelacProdutorDistribuidores.RecuperarIdProdutorSelecionado: Integer;
begin
  Result := 0;

  if cmbProdutores.ItemIndex >= 0 then
    Result := Integer(cmbProdutores.Items.Objects[cmbProdutores.ItemIndex]);
end;

procedure TfrmRelacProdutorDistribuidores.ValidarCampos;
begin
  if cmbProdutores.ItemIndex = -1 then
  begin
    cmbProdutores.SetFocus;
    raise Exception.Create('É preciso selecionar um Produtor.');
  end;

  if cmbDistribuidores.ItemIndex = -1 then
  begin
     cmbDistribuidores.SetFocus;
     raise Exception.Create('É preciso selecionar um Distribuidor.');
  end;

  if Trim(edtLimiteCredito.Text) = '' then
  begin
     edtLimiteCredito.SetFocus;
     raise Exception.Create('É preciso adicionar valor de Limite Crédito.');
  end;
end;

end.
