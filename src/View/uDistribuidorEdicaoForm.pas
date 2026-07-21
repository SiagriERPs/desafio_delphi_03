unit uDistribuidorEdicaoForm;

interface

uses
  Winapi.Windows, Winapi.Messages, System.SysUtils, System.Variants, System.Classes,
  Vcl.Graphics, Vcl.Controls, Vcl.Forms, Vcl.Dialogs, Vcl.ExtCtrls, Vcl.StdCtrls,
  uDistribuidor, uDistribuidorService;

type
  TfrmDistribuidorEdicao = class(TForm)
    lblNome: TLabel;
    edtNome: TEdit;
    lblCnpj: TLabel;
    edtCnpj: TEdit;
    pnlBotoes: TPanel;
    btnGravar: TButton;
    btnCancelar: TButton;
    procedure FormCreate(Sender: TObject);
    procedure FormDestroy(Sender: TObject);
    procedure FormShow(Sender: TObject);
    procedure btnGravarClick(Sender: TObject);
    procedure btnCancelarClick(Sender: TObject);
    procedure edtCnpjChange(Sender: TObject);
  private
    FService: TDistribuidorService;
    FCodDistribuidor: Integer;
    FFormatandoCnpj: Boolean;
  public
    procedure Carregar(ACodDistribuidor: Integer);
  end;

var
  frmDistribuidorEdicao: TfrmDistribuidorEdicao;

implementation

{$R *.dfm}

uses
  uConexao, uDistribuidorRepository, uNegociacaoExceptions, uValidadores;

procedure TfrmDistribuidorEdicao.FormCreate(Sender: TObject);
begin
  FService := TDistribuidorService.Create(TDistribuidorRepositoryFireDAC.Create(Conexao));
end;

procedure TfrmDistribuidorEdicao.FormDestroy(Sender: TObject);
begin
  FService.Free;
end;

procedure TfrmDistribuidorEdicao.Carregar(ACodDistribuidor: Integer);
var
  LDistribuidor: TDistribuidor;
begin
  FCodDistribuidor := ACodDistribuidor;
  edtNome.Text := '';
  edtCnpj.Text := '';

  if FCodDistribuidor = 0 then
    Caption := 'Novo Distribuidor'
  else
  begin
    Caption := 'Editar Distribuidor';
    LDistribuidor := FService.BuscarPorCodigo(FCodDistribuidor);
    try
      if LDistribuidor <> nil then
      begin
        edtNome.Text := LDistribuidor.Nome;
        edtCnpj.Text := LDistribuidor.Cnpj;
      end;
    finally
      LDistribuidor.Free;
    end;
  end;
end;

procedure TfrmDistribuidorEdicao.FormShow(Sender: TObject);
begin
  edtNome.SetFocus;
end;

procedure TfrmDistribuidorEdicao.edtCnpjChange(Sender: TObject);
var
  LTextoFormatado: string;
  LPosicaoCursor: Integer;
begin
  if FFormatandoCnpj then
    Exit;

  FFormatandoCnpj := True;
  try
    LPosicaoCursor := edtCnpj.SelStart;
    LTextoFormatado := MascararCnpjProgressivo(edtCnpj.Text);
    if LTextoFormatado <> edtCnpj.Text then
    begin
      Inc(LPosicaoCursor, Length(LTextoFormatado) - Length(edtCnpj.Text));
      edtCnpj.Text := LTextoFormatado;
      if LPosicaoCursor < 0 then
        LPosicaoCursor := 0
      else if LPosicaoCursor > Length(edtCnpj.Text) then
        LPosicaoCursor := Length(edtCnpj.Text);
      edtCnpj.SelStart := LPosicaoCursor;
    end;
  finally
    FFormatandoCnpj := False;
  end;
end;

procedure TfrmDistribuidorEdicao.btnGravarClick(Sender: TObject);
var
  LDistribuidor: TDistribuidor;
begin
  LDistribuidor := TDistribuidor.Create;
  try
    LDistribuidor.CodDistribuidor := FCodDistribuidor;
    LDistribuidor.Nome := Trim(edtNome.Text);
    LDistribuidor.Cnpj := edtCnpj.Text;
    try
      FService.Salvar(LDistribuidor);
      ModalResult := mrOk;
    except
      on E: ENegocioException do
        MessageDlg(E.Message, mtWarning, [mbOK], 0);
    end;
  finally
    LDistribuidor.Free;
  end;
end;

procedure TfrmDistribuidorEdicao.btnCancelarClick(Sender: TObject);
begin
  ModalResult := mrCancel;
end;

end.
