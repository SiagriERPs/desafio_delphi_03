unit View.BaseCadastro;

interface

uses
  Winapi.Windows,
  Winapi.Messages,
  System.SysUtils,
  System.Variants,
  System.Classes,
  Vcl.Graphics,
  Vcl.Controls,
  Vcl.Forms,
  Vcl.Dialogs,
  Vcl.ExtCtrls,
  Vcl.StdCtrls,
  Vcl.ComCtrls,
  Vcl.Buttons,
  Vcl.Grids,
  Vcl.DBGrids,
  Data.DB,
  FireDAC.Comp.Client, FireDAC.Stan.Intf, FireDAC.Stan.Option,
  FireDAC.Stan.Param, FireDAC.Stan.Error, FireDAC.DatS, FireDAC.Phys.Intf,
  FireDAC.DApt.Intf, FireDAC.Comp.DataSet;

type
  TEstadoCadastro = (ecNavegando, ecInserindo, ecEditando);

  TFrmBaseCadastro = class(TForm)
    PnlTop: TPanel;
    LblTitulo: TLabel;
    PnlBotoes: TPanel;
    BtnNovo: TBitBtn;
    BtnEditar: TBitBtn;
    BtnGravar: TBitBtn;
    BtnCancelar: TBitBtn;
    BtnExcluir: TBitBtn;
    BtnFechar: TBitBtn;
    PageControlPrincipal: TPageControl;
    TabConsulta: TTabSheet;
    TabDados: TTabSheet;
    PnlFiltro: TPanel;
    LblPesquisa: TLabel;
    EdtPesquisa: TEdit;
    BtnPesquisar: TBitBtn;
    DBGridConsulta: TDBGrid;
    DataSourceConsulta: TDataSource;
    MemTableConsulta: TFDMemTable;
    procedure FormCreate(Sender: TObject);
    procedure FormClose(Sender: TObject; var Action: TCloseAction);
    procedure BtnNovoClick(Sender: TObject);
    procedure BtnEditarClick(Sender: TObject);
    procedure BtnGravarClick(Sender: TObject);
    procedure BtnCancelarClick(Sender: TObject);
    procedure BtnExcluirClick(Sender: TObject);
    procedure BtnFecharClick(Sender: TObject);
    procedure BtnPesquisarClick(Sender: TObject);
    procedure DBGridConsultaDblClick(Sender: TObject);
  protected
    FEstado: TEstadoCadastro;
    procedure ControlarBotoes; virtual;
    procedure LimparCampos; virtual; abstract;
    procedure CarregarDados; virtual; abstract;
    procedure SalvarRegistro; virtual; abstract;
    procedure ExcluirRegistro; virtual; abstract;
    procedure PesquisarRegistros; virtual; abstract;
    function ObterIdSelecionado: Integer; virtual;
  public
  end;

var
  FrmBaseCadastro: TFrmBaseCadastro;

implementation

{$R *.dfm}

procedure TFrmBaseCadastro.FormCreate(Sender: TObject);
begin
  FEstado := ecNavegando;
  PageControlPrincipal.ActivePage := TabConsulta;
  ControlarBotoes;
end;

procedure TFrmBaseCadastro.FormClose(Sender: TObject; var Action: TCloseAction);
begin
  Action := caFree;
end;

procedure TFrmBaseCadastro.ControlarBotoes;
begin
  BtnNovo.Enabled := (FEstado = ecNavegando);
  BtnEditar.Enabled := (FEstado = ecNavegando) and (not MemTableConsulta.IsEmpty);
  BtnExcluir.Enabled := (FEstado = ecNavegando) and (not MemTableConsulta.IsEmpty);
  BtnGravar.Enabled := (FEstado in [ecInserindo, ecEditando]);
  BtnCancelar.Enabled := (FEstado in [ecInserindo, ecEditando]);
  BtnFechar.Enabled := (FEstado = ecNavegando);

  TabConsulta.TabVisible := (FEstado = ecNavegando);
  TabDados.TabVisible := True;

  if FEstado in [ecInserindo, ecEditando] then
    PageControlPrincipal.ActivePage := TabDados
  else
    PageControlPrincipal.ActivePage := TabConsulta;
end;

function TFrmBaseCadastro.ObterIdSelecionado: Integer;
begin
  Result := 0;
  if MemTableConsulta.Active and (not MemTableConsulta.IsEmpty) then
  begin
    if MemTableConsulta.FindField('ID') <> nil then
      Result := MemTableConsulta.FieldByName('ID').AsInteger;
  end;
end;

procedure TFrmBaseCadastro.BtnNovoClick(Sender: TObject);
begin
  FEstado := ecInserindo;
  LimparCampos;
  ControlarBotoes;
end;

procedure TFrmBaseCadastro.BtnEditarClick(Sender: TObject);
begin
  if ObterIdSelecionado = 0 then
  begin
    ShowMessage('Selecione um registro para editar.');
    Exit;
  end;
  FEstado := ecEditando;
  CarregarDados;
  ControlarBotoes;
end;

procedure TFrmBaseCadastro.BtnGravarClick(Sender: TObject);
begin
  try
    SalvarRegistro;
    FEstado := ecNavegando;
    ControlarBotoes;
    PesquisarRegistros;
    ShowMessage('Registro gravado com sucesso!');
  except
    on E: Exception do
      ShowMessage('Erro ao gravar: ' + E.Message);
  end;
end;

procedure TFrmBaseCadastro.BtnCancelarClick(Sender: TObject);
begin
  FEstado := ecNavegando;
  LimparCampos;
  ControlarBotoes;
end;

procedure TFrmBaseCadastro.BtnExcluirClick(Sender: TObject);
begin
  if ObterIdSelecionado = 0 then
  begin
    ShowMessage('Selecione um registro para excluir.');
    Exit;
  end;

  if MessageDlg('Deseja realmente excluir o registro selecionado?', mtConfirmation, [mbYes, mbNo], 0) = mrYes then
  begin
    try
      ExcluirRegistro;
      PesquisarRegistros;
      ControlarBotoes;
      ShowMessage('Registro excluído com sucesso!');
    except
      on E: Exception do
        ShowMessage('Erro ao excluir: ' + E.Message);
    end;
  end;
end;

procedure TFrmBaseCadastro.BtnFecharClick(Sender: TObject);
begin
  Close;
end;

procedure TFrmBaseCadastro.BtnPesquisarClick(Sender: TObject);
begin
  PesquisarRegistros;
  ControlarBotoes;
end;

procedure TFrmBaseCadastro.DBGridConsultaDblClick(Sender: TObject);
begin
  if BtnEditar.Enabled then
    BtnEditarClick(Self);
end;

end.
