unit frm.Splash;

interface

uses
  System.SysUtils,
  System.Classes,
  Vcl.Controls,
  Vcl.Forms,
  Vcl.StdCtrls,
  Vcl.ComCtrls,
  Vcl.ExtCtrls,
  Vcl.Graphics;

type
  TfrmSplash = class(TForm)
    procedure FormCreate(Sender: TObject);
  private
    FProgressBar: TProgressBar;
    FStatusLabel: TLabel;
    FTituloLabel: TLabel;
    procedure AtualizarProgresso(AMax, APos: Integer; AStatus: string);
  public
    function ExecutarMigrations: Boolean;
  end;

implementation

{$R *.dfm}

uses
  Servico.Migracao,
  Infra.Connection;

{ TfrmSplash }

procedure TfrmSplash.FormCreate(Sender: TObject);
begin
  BorderStyle := bsNone;
  Position := poScreenCenter;
  Width := 450;
  Height := 180;
  Color := clWhite;
  DoubleBuffered := True;

  FTituloLabel := TLabel.Create(Self);
  FTituloLabel.Parent := Self;
  FTituloLabel.Left := 20;
  FTituloLabel.Top := 30;
  FTituloLabel.Width := ClientWidth - 40;
  FTituloLabel.Height := 30;
  FTituloLabel.Font.Size := 14;
  FTituloLabel.Font.Style := [fsBold];
  FTituloLabel.Alignment := taCenter;
  FTituloLabel.Caption := 'Controle de Negociacao';
  FTituloLabel.Transparent := True;

  FStatusLabel := TLabel.Create(Self);
  FStatusLabel.Parent := Self;
  FStatusLabel.Left := 20;
  FStatusLabel.Top := 80;
  FStatusLabel.Width := ClientWidth - 40;
  FStatusLabel.Height := 20;
  FStatusLabel.Font.Size := 10;
  FStatusLabel.Alignment := taCenter;
  FStatusLabel.Caption := 'Preparando...';
  FStatusLabel.Transparent := True;

  FProgressBar := TProgressBar.Create(Self);
  FProgressBar.Parent := Self;
  FProgressBar.Left := 40;
  FProgressBar.Top := 120;
  FProgressBar.Width := ClientWidth - 80;
  FProgressBar.Height := 20;
  FProgressBar.Smooth := True;
  FProgressBar.Style := pbstMarquee;
end;

procedure TfrmSplash.AtualizarProgresso(AMax, APos: Integer; AStatus: string);
begin
  FStatusLabel.Caption := AStatus;
  if AMax > 1 then
  begin
    FProgressBar.Style := pbstNormal;
    FProgressBar.Max := AMax;
    FProgressBar.Position := APos;
  end
  else
    FProgressBar.Style := pbstMarquee;
  Update;
end;

function TfrmSplash.ExecutarMigrations: Boolean;
var
  LServico: TServicoMigracao;
begin
  Result := True;
  LServico := TServicoMigracao.Create(
    ObterCaminhoBanco
  );
  try
    LServico.OnProgresso := AtualizarProgresso;
    try
      LServico.ExecutarTodas;
    except
      on E: Exception do
      begin
        FStatusLabel.Caption := 'Erro: ' + E.Message;
        FStatusLabel.Font.Color := clRed;
        Update;
        Sleep(3000);
        Result := False;
      end;
    end;
  finally
    LServico.Free;
  end;
end;

end.
