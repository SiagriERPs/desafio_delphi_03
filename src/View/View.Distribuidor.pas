unit View.Distribuidor;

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
  Controller.Distribuidor,
  Model.Entidade.Distribuidor, FireDAC.Stan.Intf, FireDAC.Stan.Option,
  FireDAC.Stan.Param, FireDAC.Stan.Error, FireDAC.DatS, FireDAC.Phys.Intf,
  FireDAC.DApt.Intf, FireDAC.Comp.DataSet;

type
  TFrmDistribuidor = class(TFrmBaseCadastro)
    LblId: TLabel;
    EdtId: TEdit;
    LblNome: TLabel;
    EdtNome: TEdit;
    LblCnpj: TLabel;
    EdtCnpj: TEdit;
    procedure FormCreate(Sender: TObject);
    procedure FormDestroy(Sender: TObject);
  private
    FController: TControllerDistribuidor;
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
  FrmDistribuidor: TFrmDistribuidor;

implementation

{$R *.dfm}

procedure TFrmDistribuidor.FormCreate(Sender: TObject);
begin
  inherited;
  ConfigurarTextos;
  FController := TControllerDistribuidor.Create;
  ConfigurarMemTable;
  PesquisarRegistros;
end;

procedure TFrmDistribuidor.ConfigurarTextos;
begin
  LblTitulo.Caption := 'Cadastro de Distribuidores';
  Caption := 'Cadastro de Distribuidores';
  LblId.Caption := 'Código:';
  LblNome.Caption := 'Nome do Distribuidor:';
  LblCnpj.Caption := 'CNPJ:';

  DBGridConsulta.Columns[0].Title.Caption := 'Código';
  DBGridConsulta.Columns[1].Title.Caption := 'Nome do Distribuidor';
  DBGridConsulta.Columns[2].Title.Caption := 'CNPJ';
end;

procedure TFrmDistribuidor.FormDestroy(Sender: TObject);
begin
  FController.Free;
  inherited;
end;

procedure TFrmDistribuidor.ConfigurarMemTable;
begin
  MemTableConsulta.FieldDefs.Clear;
  MemTableConsulta.FieldDefs.Add('ID', ftInteger);
  MemTableConsulta.FieldDefs.Add('NOME', ftString, 100);
  MemTableConsulta.FieldDefs.Add('CNPJ', ftString, 18);
  MemTableConsulta.FieldDefs.Add('DATA_CADASTRO', ftDateTime);
  MemTableConsulta.CreateDataSet;
end;

procedure TFrmDistribuidor.ControlarBotoes;
begin
  inherited;
  EdtNome.Enabled := (FEstado in [ecInserindo, ecEditando]);
  EdtCnpj.Enabled := (FEstado in [ecInserindo, ecEditando]);
end;

procedure TFrmDistribuidor.LimparCampos;
begin
  EdtId.Text := '';
  EdtNome.Text := '';
  EdtCnpj.Text := '';
  if EdtNome.CanFocus then
    EdtNome.SetFocus;
end;

procedure TFrmDistribuidor.CarregarDados;
var
  vDist: TDistribuidor;
begin
  vDist := FController.ObterPorId(ObterIdSelecionado);
  if Assigned(vDist) then
  begin
    try
      EdtId.Text := IntToStr(vDist.ID);
      EdtNome.Text := vDist.Nome;
      EdtCnpj.Text := vDist.CNPJ;
    finally
      vDist.Free;
    end;
  end;
end;

procedure TFrmDistribuidor.SalvarRegistro;
var
  vDist: TDistribuidor;
begin
  vDist := TDistribuidor.Create;
  try
    if Trim(EdtId.Text) <> '' then
      vDist.ID := StrToIntDef(EdtId.Text, 0);

    vDist.Nome := Trim(EdtNome.Text);
    vDist.CNPJ := Trim(EdtCnpj.Text);
    FController.Salvar(vDist);
  finally
    vDist.Free;
  end;
end;

procedure TFrmDistribuidor.ExcluirRegistro;
begin
  FController.Excluir(ObterIdSelecionado);
end;

procedure TFrmDistribuidor.PesquisarRegistros;
var
  vLista: TObjectList<TDistribuidor>;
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
      MemTableConsulta.FieldByName('CNPJ').AsString := vLista[i].CNPJ;
      MemTableConsulta.FieldByName('DATA_CADASTRO').AsDateTime := vLista[i].DataCadastro;
      MemTableConsulta.Post;
    end;
  finally
    vLista.Free;
  end;
end;

end.
