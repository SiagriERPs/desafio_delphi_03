unit View.Produto;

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
  Controller.Produto,
  Model.Entidade.Produto, FireDAC.Stan.Intf, FireDAC.Stan.Option,
  FireDAC.Stan.Param, FireDAC.Stan.Error, FireDAC.DatS, FireDAC.Phys.Intf,
  FireDAC.DApt.Intf, FireDAC.Comp.DataSet;

type
  TFrmProduto = class(TFrmBaseCadastro)
    LblId: TLabel;
    EdtId: TEdit;
    LblNome: TLabel;
    EdtNome: TEdit;
    LblPrecoVenda: TLabel;
    EdtPrecoVenda: TEdit;
    procedure FormCreate(Sender: TObject);
    procedure FormDestroy(Sender: TObject);
  private
    FController: TControllerProduto;
    procedure ConfigurarTextos;
    procedure ConfigurarMemTable;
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
  FrmProduto: TFrmProduto;

implementation

{$R *.dfm}

procedure TFrmProduto.FormCreate(Sender: TObject);
begin
  inherited;
  ConfigurarTextos;
  FController := TControllerProduto.Create;
  ConfigurarMemTable;
  PesquisarRegistros;
end;

procedure TFrmProduto.ConfigurarTextos;
begin
  LblTitulo.Caption := 'Cadastro de Produtos';
  Caption := 'Cadastro de Produtos';
  LblId.Caption := 'Código:';
  LblNome.Caption := 'Nome do Produto:';
  LblPrecoVenda.Caption := 'Preço de Venda (R$):';

  DBGridConsulta.Columns[0].Title.Caption := 'Código';
  DBGridConsulta.Columns[1].Title.Caption := 'Nome do Produto';
  DBGridConsulta.Columns[2].Title.Caption := 'Preço de Venda';
end;

procedure TFrmProduto.FormDestroy(Sender: TObject);
begin
  FController.Free;
  inherited;
end;

procedure TFrmProduto.ConfigurarMemTable;
begin
  MemTableConsulta.FieldDefs.Clear;
  MemTableConsulta.FieldDefs.Add('ID', ftInteger);
  MemTableConsulta.FieldDefs.Add('NOME', ftString, 100);
  MemTableConsulta.FieldDefs.Add('PRECO_VENDA', ftFloat);
  MemTableConsulta.FieldDefs.Add('DATA_CADASTRO', ftDateTime);
  MemTableConsulta.CreateDataSet;
  (MemTableConsulta.FieldByName('PRECO_VENDA') as TFloatField).DisplayFormat := 'R$ #,##0.00';
end;

procedure TFrmProduto.ControlarBotoes;
begin
  inherited;
  EdtNome.Enabled := (FEstado in [ecInserindo, ecEditando]);
  EdtPrecoVenda.Enabled := (FEstado in [ecInserindo, ecEditando]);
end;

procedure TFrmProduto.LimparCampos;
begin
  EdtId.Text := '';
  EdtNome.Text := '';
  EdtPrecoVenda.Text := '0,00';
  if EdtNome.CanFocus then
    EdtNome.SetFocus;
end;

procedure TFrmProduto.CarregarDados;
var
  vProd: TProduto;
begin
  vProd := FController.ObterPorId(ObterIdSelecionado);
  if Assigned(vProd) then
  begin
    try
      EdtId.Text := IntToStr(vProd.ID);
      EdtNome.Text := vProd.Nome;
      EdtPrecoVenda.Text := FormatFloat('#,##0.00', vProd.PrecoVenda);
    finally
      vProd.Free;
    end;
  end;
end;

procedure TFrmProduto.SalvarRegistro;
var
  vProd: TProduto;
begin
  vProd := TProduto.Create;
  try
    if Trim(EdtId.Text) <> '' then
      vProd.ID := StrToIntDef(EdtId.Text, 0);

    vProd.Nome := Trim(EdtNome.Text);
    vProd.PrecoVenda := StrToFloatDef(StringReplace(EdtPrecoVenda.Text, '.', '', [rfReplaceAll]), 0);
    FController.Salvar(vProd);
  finally
    vProd.Free;
  end;
end;

procedure TFrmProduto.ExcluirRegistro;
begin
  FController.Excluir(ObterIdSelecionado);
end;

procedure TFrmProduto.PesquisarRegistros;
var
  vLista: TObjectList<TProduto>;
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
      MemTableConsulta.FieldByName('PRECO_VENDA').AsFloat := vLista[i].PrecoVenda;
      MemTableConsulta.FieldByName('DATA_CADASTRO').AsDateTime := vLista[i].DataCadastro;
      MemTableConsulta.Post;
    end;
  finally
    vLista.Free;
  end;
end;

end.
