unit uFrmCadastroPadrao;

interface

uses
  Winapi.Windows, Winapi.Messages, System.SysUtils, System.Variants, System.Classes, Vcl.Graphics,
  Vcl.Controls, Vcl.Forms, Vcl.Dialogs, Data.DB, Vcl.Grids, Vcl.DBGrids, Vcl.ExtCtrls, FireDAC.Stan.Intf,
  FireDAC.Stan.Option, FireDAC.Stan.Param, FireDAC.Stan.Error, FireDAC.DatS, FireDAC.Phys.Intf, FireDAC.DApt.Intf,
  FireDAC.Stan.Async, FireDAC.DApt, FireDAC.Comp.DataSet, FireDAC.Comp.Client, Vcl.StdCtrls, Vcl.ToolWin, Vcl.ComCtrls;

type
  TfrmCadastroPadrao = class(TForm)
    pnlPesquisar: TPanel;
    dsGrid: TDataSource;
    PageControl: TPageControl;
    tbsConsulta: TTabSheet;
    tbsManutencao: TTabSheet;
    tlbBotoes: TToolBar;
    btnIncluir: TButton;
    btnEditar: TButton;
    btnExcluir: TButton;
    tlbSeparador: TToolButton;
    btnGravar: TButton;
    btnCancelar: TButton;
    lblPesquisar: TLabel;
    edtPesquisar: TEdit;
    btnPesquisar: TButton;
    pnlBotoes: TPanel;
    DBGrid: TDBGrid;
    procedure FormShow(Sender: TObject);
    procedure PageControlChange(Sender: TObject);
    procedure btnIncluirClick(Sender: TObject);
    procedure btnEditarClick(Sender: TObject);
  private

  protected
    procedure Adicionar; virtual;
    procedure Editar; virtual;
    procedure Excluir; virtual;
    procedure Gravar; virtual;
    procedure Cancelar; virtual;
    procedure Pesquisar(ADescricao: string); virtual;
    procedure ControlarBotoes(AHabilita: Boolean);
    procedure LimparCamps; virtual;
    procedure ValidarCampos; virtual;
    procedure PopularCampos; virtual;
  public
    { Public declarations }
  end;

var
  frmCadastroPadrao: TfrmCadastroPadrao;

implementation

{$R *.dfm}

procedure TfrmCadastroPadrao.FormShow(Sender: TObject);
begin
  PageControl.ActivePage := tbsConsulta;
  ControlarBotoes(True);
end;

procedure TfrmCadastroPadrao.PageControlChange(Sender: TObject);
begin

  ControlarBotoes(True);
end;

procedure TfrmCadastroPadrao.Pesquisar(ADescricao: string);
begin

end;

procedure TfrmCadastroPadrao.PopularCampos;
begin

end;

procedure TfrmCadastroPadrao.ValidarCampos;
begin

end;

procedure TfrmCadastroPadrao.btnEditarClick(Sender: TObject);
begin
  Editar;
end;

procedure TfrmCadastroPadrao.btnIncluirClick(Sender: TObject);
begin
  Adicionar;
end;

procedure TfrmCadastroPadrao.ControlarBotoes(AHabilita: Boolean);
begin
  btnIncluir.Enabled := AHabilita;
  btnGravar.Enabled := not AHabilita;
  btnCancelar.Enabled := not AHabilita;

  if PageControl.ActivePage = tbsConsulta then
  begin
    if not(DBGrid.DataSource = nil) and not (DBGrid.DataSource.DataSet = nil) and
      (DBGrid.DataSource.DataSet.RecordCount > 0) then
    begin
      btnEditar.Enabled := AHabilita;
      btnExcluir.Enabled := AHabilita;
      //btnCancelar.Enabled := AHabilita;
    end
    else
    begin
      btnEditar.Enabled := not AHabilita;
      btnExcluir.Enabled := not AHabilita;
      //.Enabled := not AHabilita;
    end;
  end
  else
  begin // tbsManutencao
    btnIncluir.Enabled := not AHabilita;
    btnEditar.Enabled := not AHabilita;
    btnExcluir.Enabled := not AHabilita;
    btnGravar.Enabled := AHabilita;
    btnCancelar.Enabled := AHabilita;
  end;
end;

procedure TfrmCadastroPadrao.Adicionar;
begin
  PageControl.ActivePage := tbsManutencao;
  ControlarBotoes(True);
end;

procedure TfrmCadastroPadrao.Editar;
begin
  PageControl.ActivePage := tbsManutencao;
  ControlarBotoes(True);
end;

procedure TfrmCadastroPadrao.Excluir;
begin

end;

procedure TfrmCadastroPadrao.Gravar;
begin

end;

procedure TfrmCadastroPadrao.LimparCamps;
begin

end;

procedure TfrmCadastroPadrao.Cancelar;
begin
  PageControl.ActivePage := tbsConsulta;
end;

end.
