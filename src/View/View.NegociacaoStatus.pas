unit View.NegociacaoStatus;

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
  Vcl.Buttons,
  Controller.Negociacao,
  Model.Entidade.Negociacao;

type
  TFrmNegociacaoStatus = class(TForm)
    PnlTop: TPanel;
    LblTitulo: TLabel;
    PnlBusca: TPanel;
    LblCodigo: TLabel;
    EdtCodigo: TEdit;
    BtnBuscar: TBitBtn;
    PnlDados: TGroupBox;
    LblProdutorDesc: TLabel;
    LblProdutorNome: TLabel;
    LblDistribuidorDesc: TLabel;
    LblDistribuidorNome: TLabel;
    LblValorDesc: TLabel;
    LblValorTotal: TLabel;
    LblStatusDesc: TLabel;
    PnlStatus: TPanel;
    LblDataCadDesc: TLabel;
    LblDataCad: TLabel;
    LblDataAprovDesc: TLabel;
    LblDataAprov: TLabel;
    LblDataConcDesc: TLabel;
    LblDataConc: TLabel;
    LblDataCancDesc: TLabel;
    LblDataCanc: TLabel;
    PnlBotoesAcao: TPanel;
    BtnAprovar: TBitBtn;
    BtnConcluir: TBitBtn;
    BtnCancelar: TBitBtn;
    BtnFechar: TBitBtn;
    procedure FormCreate(Sender: TObject);
    procedure FormDestroy(Sender: TObject);
    procedure FormClose(Sender: TObject; var Action: TCloseAction);
    procedure BtnBuscarClick(Sender: TObject);
    procedure BtnAprovarClick(Sender: TObject);
    procedure BtnConcluirClick(Sender: TObject);
    procedure BtnCancelarClick(Sender: TObject);
    procedure BtnFecharClick(Sender: TObject);
    procedure EdtCodigoKeyPress(Sender: TObject; var Key: Char);
  private
    FController: TControllerNegociacao;
    FNegociacaoAtual: TNegociacao;
    procedure ConfigurarTextos;
    procedure LimparDados;
    procedure ExibirNegociacao(ANegociacao: TNegociacao);
    procedure AtualizarBotoes;
  public
  end;

var
  FrmNegociacaoStatus: TFrmNegociacaoStatus;

implementation

{$R *.dfm}

procedure TFrmNegociacaoStatus.FormCreate(Sender: TObject);
begin
  FController := TControllerNegociacao.Create;
  LimparDados;
end;

procedure TFrmNegociacaoStatus.ConfigurarTextos;
begin
  Caption := 'Manutenção de Status de Negociação';
  LblTitulo.Caption := 'Alteração de Status de Negociação';
  LblCodigo.Caption := 'Código da Negociação:';
  BtnBuscar.Caption := 'Buscar';
  PnlDados.Caption := ' Detalhes da Negociação ';
  LblProdutorDesc.Caption := 'Produtor:';
  LblDistribuidorDesc.Caption := 'Distribuidor:';
  LblValorDesc.Caption := 'Valor Total:';
  LblStatusDesc.Caption := 'Status Atual:';
  LblDataCadDesc.Caption := 'Data Cadastro:';
  LblDataAprovDesc.Caption := 'Data Aprovação:';
  LblDataConcDesc.Caption := 'Data Conclusão:';
  LblDataCancDesc.Caption := 'Data Cancelamento:';
  BtnAprovar.Caption := 'Aprovar';
  BtnConcluir.Caption := 'Concluir';
  BtnCancelar.Caption := 'Cancelar';
  BtnFechar.Caption := 'Fechar';
end;

procedure TFrmNegociacaoStatus.FormDestroy(Sender: TObject);
begin
  if Assigned(FNegociacaoAtual) then
    FNegociacaoAtual.Free;
  FController.Free;
end;

procedure TFrmNegociacaoStatus.FormClose(Sender: TObject; var Action: TCloseAction);
begin
  Action := caFree;
end;

procedure TFrmNegociacaoStatus.LimparDados;
begin
  if Assigned(FNegociacaoAtual) then
    FreeAndNil(FNegociacaoAtual);

  LblProdutorNome.Caption := '-';
  LblDistribuidorNome.Caption := '-';
  LblValorTotal.Caption := 'R$ 0,00';
  PnlStatus.Caption := 'NENHUM';
  PnlStatus.Color := clBtnFace;
  PnlStatus.Font.Color := clWindowText;
  LblDataCad.Caption := '-';
  LblDataAprov.Caption := '-';
  LblDataConc.Caption := '-';
  LblDataCanc.Caption := '-';

  BtnAprovar.Enabled := False;
  BtnConcluir.Enabled := False;
  BtnCancelar.Enabled := False;
end;

procedure TFrmNegociacaoStatus.ExibirNegociacao(ANegociacao: TNegociacao);
begin
  if Assigned(FNegociacaoAtual) then
    FNegociacaoAtual.Free;
  FNegociacaoAtual := ANegociacao;

  LblProdutorNome.Caption := ANegociacao.NomeProdutor;
  LblDistribuidorNome.Caption := ANegociacao.NomeDistribuidor;
  LblValorTotal.Caption := FormatFloat('R$ #,##0.00', ANegociacao.ValorTotal);
  PnlStatus.Caption := ANegociacao.Status.ToString;

  case ANegociacao.Status of
    snPendente:
    begin
      PnlStatus.Color := $0000A5FF;
      PnlStatus.Font.Color := clWhite;
    end;
    snAprovada:
    begin
      PnlStatus.Color := $00388E3C;
      PnlStatus.Font.Color := clWhite;
    end;
    snConcluida:
    begin
      PnlStatus.Color := $001976D2;
      PnlStatus.Font.Color := clWhite;
    end;
    snCancelada:
    begin
      PnlStatus.Color := $003030D3;
      PnlStatus.Font.Color := clWhite;
    end;
  end;

  if ANegociacao.DataCadastro > 0 then
    LblDataCad.Caption := DateTimeToStr(ANegociacao.DataCadastro)
  else
    LblDataCad.Caption := '-';

  if ANegociacao.DataAprovacao > 0 then
    LblDataAprov.Caption := DateTimeToStr(ANegociacao.DataAprovacao)
  else
    LblDataAprov.Caption := '-';

  if ANegociacao.DataConclusao > 0 then
    LblDataConc.Caption := DateTimeToStr(ANegociacao.DataConclusao)
  else
    LblDataConc.Caption := '-';

  if ANegociacao.DataCancelamento > 0 then
    LblDataCanc.Caption := DateTimeToStr(ANegociacao.DataCancelamento)
  else
    LblDataCanc.Caption := '-';

  AtualizarBotoes;
end;

procedure TFrmNegociacaoStatus.AtualizarBotoes;
begin
  if Assigned(FNegociacaoAtual) then
  begin
    BtnAprovar.Enabled := FNegociacaoAtual.Status.PodeAprovar;
    BtnConcluir.Enabled := FNegociacaoAtual.Status.PodeConcluir;
    BtnCancelar.Enabled := FNegociacaoAtual.Status.PodeCancelar;
  end
  else
  begin
    BtnAprovar.Enabled := False;
    BtnConcluir.Enabled := False;
    BtnCancelar.Enabled := False;
  end;
end;

procedure TFrmNegociacaoStatus.BtnBuscarClick(Sender: TObject);
var
  vId: Integer;
  vNegociacao: TNegociacao;
begin
  vId := StrToIntDef(EdtCodigo.Text, 0);
  if vId <= 0 then
  begin
    ShowMessage('Informe um código de negociação válido.');
    Exit;
  end;

  vNegociacao := FController.ObterPorId(vId);
  if not Assigned(vNegociacao) then
  begin
    LimparDados;
    ShowMessage(Format('Negociação de código %d não encontrada.', [vId]));
    Exit;
  end;

  ExibirNegociacao(vNegociacao);
end;

procedure TFrmNegociacaoStatus.BtnAprovarClick(Sender: TObject);
begin
  if not Assigned(FNegociacaoAtual) then Exit;

  if MessageDlg('Confirma a APROVAÇÃO desta negociação?', mtConfirmation, [mbYes, mbNo], 0) = mrYes then
  begin
    try
      FController.Aprovar(FNegociacaoAtual.ID);
      ShowMessage('Negociação APROVADA com sucesso!');
      BtnBuscarClick(Self);
    except
      on E: Exception do
        ShowMessage('Atenção: ' + E.Message);
    end;
  end;
end;

procedure TFrmNegociacaoStatus.BtnConcluirClick(Sender: TObject);
begin
  if not Assigned(FNegociacaoAtual) then Exit;

  if MessageDlg('Confirma a CONCLUSÃO desta negociação?', mtConfirmation, [mbYes, mbNo], 0) = mrYes then
  begin
    try
      FController.Concluir(FNegociacaoAtual.ID);
      ShowMessage('Negociação CONCLUÍDA com sucesso!');
      BtnBuscarClick(Self);
    except
      on E: Exception do
        ShowMessage('Atenção: ' + E.Message);
    end;
  end;
end;

procedure TFrmNegociacaoStatus.BtnCancelarClick(Sender: TObject);
begin
  if not Assigned(FNegociacaoAtual) then Exit;

  if MessageDlg('Confirma o CANCELAMENTO desta negociação?', mtConfirmation, [mbYes, mbNo], 0) = mrYes then
  begin
    try
      FController.Cancelar(FNegociacaoAtual.ID);
      ShowMessage('Negociação CANCELADA com sucesso!');
      BtnBuscarClick(Self);
    except
      on E: Exception do
        ShowMessage('Atenção: ' + E.Message);
    end;
  end;
end;

procedure TFrmNegociacaoStatus.BtnFecharClick(Sender: TObject);
begin
  Close;
end;

procedure TFrmNegociacaoStatus.EdtCodigoKeyPress(Sender: TObject; var Key: Char);
begin
  if Key = #13 then
  begin
    Key := #0;
    BtnBuscarClick(Self);
  end;
end;

end.
