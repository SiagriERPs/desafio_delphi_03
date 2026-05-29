unit frm.ListagemBase;

{ Formulario base abstrato para telas de listagem com grid, botoes e busca }

interface

uses
  Winapi.Windows,
  System.SysUtils,
  System.Classes,
  System.UITypes,
  System.SyncObjs,
  System.Threading,
  Vcl.Controls,
  Vcl.Forms,
  Vcl.Dialogs,
  Vcl.StdCtrls,
  Vcl.Grids,
  Vcl.ExtCtrls,
  Vcl.Graphics,
  uListagemHelper,
  System.Generics.Collections;

type
  // Formulario base para listagens. Herdeiros implementam metodos virtuais abstratos.
  TfrmListagemBase = class(TForm)
    procedure FormCreate(Sender: TObject);
    procedure FormDestroy(Sender: TObject);
    procedure FormClose(Sender: TObject; var Action: TCloseAction);
    procedure FormKeyDown(Sender: TObject; var Key: Word; Shift: TShiftState);
    procedure grdDadosClick(Sender: TObject);
    procedure grdDadosDblClick(Sender: TObject);
    procedure btnNovoClick(Sender: TObject);
    procedure btnEditarClick(Sender: TObject);
    procedure btnExcluirClick(Sender: TObject);
    procedure btnFecharClick(Sender: TObject);
  protected
    pnlTopo: TPanel;
    lblTitulo: TLabel;
    pnlGrid: TPanel;
    grdDados: TStringGrid;
    pnlBotoes: TPanel;
    btnNovo: TButton;
    btnEditar: TButton;
    btnExcluir: TButton;
    btnFechar: TButton;
    FListaCompleta: TObjectList<TObject>;
    FEdtBusca: TEdit;
    FSecaoCritica: TCriticalSection;
    FFechando: Boolean;         // Evita AV ao destruir form com task em execucao
    FTask: ITask;

    // Retorna todos os registros do repositorio como TObjectList (cast interno)
    function BuscarTodosRepositorio: TObjectList<TObject>; virtual; abstract;
    // Condicao de filtro para busca paralela (TParallel.For)
    function FiltrarCondicao(const AIndex: Integer; const AFiltro: string): Boolean; virtual; abstract;
    // Preenche o grid com os indices filtrados
    procedure CarregarDadosGrid(const AIndices: TArray<Integer>); virtual; abstract;
    // Exibe formulario de novo registro. Retorna True se salvou.
    function NovoRegistro: Boolean; virtual; abstract;
    // Exibe formulario de edicao. Retorna True se salvou.
    function EditarRegistro(const AId: Integer): Boolean; virtual; abstract;
    // Exclui com tratamento de excessoes (try-except). Chama ExcluirNoRepositorio.
    function ExcluirRegistro(const AId: Integer): Boolean; virtual;
    // Exclui no repositorio (sem tratamento, lancando excessao). Implementado por herdeiros.
    function ExcluirNoRepositorio(const AId: Integer): Boolean; virtual; abstract;
    // Mensagem exibida na confirmacao de exclusao
    function MensagemExclusao: string; virtual; abstract;
    // Configura titulo, colunas e larguras do grid
    procedure ConfigurarColunas; virtual; abstract;

    procedure CarregarLista;
    procedure FiltrarLista(const AFiltro: string);
    procedure AtualizarBotoes;
    function IdentificadorSelecionado: Integer;
    procedure edtBuscaChange(Sender: TObject);
    procedure DesenharLinhaZebrada(Sender: TObject; ACol, ARow: Integer; Rect: TRect; State: TGridDrawState); virtual;
  end;

implementation

uses
  uConstantes,
  Infra.Connection;

{ TfrmListagemBase }

procedure TfrmListagemBase.FormCreate(Sender: TObject);
begin
  Color := clBtnFace;
  Font.Charset := DEFAULT_CHARSET;
  Font.Color := clWindowText;
  Font.Height := -13;
  Font.Name := 'Segoe UI';
  Font.Style := [];
  Position := poOwnerFormCenter;
  PixelsPerInch := 96;
  KeyPreview := True; // Habilita atalhos de teclado (F2, F3, Del, Esc)

  // Painel do cabecalho com cor padrao
  pnlTopo := TPanel.Create(Self);
  pnlTopo.Parent := Self;
  pnlTopo.Align := alTop;
  pnlTopo.Height := 50;
  pnlTopo.BevelOuter := bvNone;
  pnlTopo.Color := COR_CABECALHO;
  pnlTopo.ParentBackground := False;

  lblTitulo := TLabel.Create(Self);
  lblTitulo.Parent := pnlTopo;
  lblTitulo.Left := 16;
  lblTitulo.Top := 12;
  lblTitulo.Font.Charset := DEFAULT_CHARSET;
  lblTitulo.Font.Color := clWhite;
  lblTitulo.Font.Height := -17;
  lblTitulo.Font.Name := 'Segoe UI';
  lblTitulo.Font.Style := [fsBold];

  pnlGrid := TPanel.Create(Self);
  pnlGrid.Parent := Self;
  pnlGrid.Align := alClient;
  pnlGrid.BevelOuter := bvNone;
  pnlGrid.Caption := '';
  pnlGrid.Top := 50;

  grdDados := TStringGrid.Create(Self);
  grdDados.Parent := pnlGrid;
  grdDados.Left := 10;
  grdDados.Top := 10;
  grdDados.Anchors := [akLeft, akTop, akRight, akBottom];
  grdDados.ColCount := 3;
  grdDados.RowCount := 2;
  grdDados.FixedRows := 1;
  grdDados.Options := [goFixedVertLine, goFixedHorzLine, goVertLine, goHorzLine, goRangeSelect, goDrawFocusSelected, goColSizing, goRowSelect];
  grdDados.OnClick := grdDadosClick;
  grdDados.OnDblClick := grdDadosDblClick;

  pnlBotoes := TPanel.Create(Self);
  pnlBotoes.Parent := Self;
  pnlBotoes.Align := alBottom;
  pnlBotoes.Height := 40;
  pnlBotoes.BevelOuter := bvNone;

  btnNovo := TButton.Create(Self);
  btnNovo.Parent := pnlBotoes;
  btnNovo.Left := 10;
  btnNovo.Top := 8;
  btnNovo.Width := 90;
  btnNovo.Height := 26;
  btnNovo.Caption := 'Novo';
  btnNovo.OnClick := btnNovoClick;

  btnEditar := TButton.Create(Self);
  btnEditar.Parent := pnlBotoes;
  btnEditar.Left := 110;
  btnEditar.Top := 8;
  btnEditar.Width := 90;
  btnEditar.Height := 26;
  btnEditar.Caption := 'Editar';
  btnEditar.OnClick := btnEditarClick;

  btnExcluir := TButton.Create(Self);
  btnExcluir.Parent := pnlBotoes;
  btnExcluir.Left := 210;
  btnExcluir.Top := 8;
  btnExcluir.Width := 90;
  btnExcluir.Height := 26;
  btnExcluir.Caption := 'Excluir';
  btnExcluir.OnClick := btnExcluirClick;

  btnFechar := TButton.Create(Self);
  btnFechar.Parent := pnlBotoes;
  btnFechar.Left := 10000;
  btnFechar.Anchors := [akTop, akRight];
  btnFechar.Top := 8;
  btnFechar.Width := 90;
  btnFechar.Height := 26;
  btnFechar.Caption := 'Fechar';
  btnFechar.OnClick := btnFecharClick;

  grdDados.Top := 40;
  grdDados.OnDrawCell := DesenharLinhaZebrada;
  FSecaoCritica := TCriticalSection.Create;
  FFechando := False;
  FTask := nil;
  FListaCompleta := nil;
  FEdtBusca := TListagemAjudante.CriarCampoBusca(pnlGrid, edtBuscaChange);
  ConfigurarColunas;

  // Inicializa conexao na thread principal antes de disparar thread de fundo
  TConexao.ObterBancoDados;

  CarregarLista;
end;

procedure TfrmListagemBase.FormDestroy(Sender: TObject);
begin
  // Sinaliza fechamento para a task; callbacks do TThread.Queue verificam esta flag
  FFechando := True;
  FTask := nil;
  FSecaoCritica.Free;
  FreeAndNil(FListaCompleta);
end;

procedure TfrmListagemBase.FormClose(Sender: TObject; var Action: TCloseAction);
begin
  Action := caFree;
end;

procedure TfrmListagemBase.CarregarLista;
begin
  // Desabilita botoes durante o carregamento
  btnNovo.Enabled := False;
  btnEditar.Enabled := False;
  btnExcluir.Enabled := False;
  grdDados.RowCount := 2;
  grdDados.Cells[0, 1] := 'Carregando...';
  grdDados.Cells[1, 1] := '';

  // Task no ThreadPool para carregamento assincrono dos dados
  FTask := TTask.Run(
    procedure
    var
      LLista: TObjectList<TObject>;
    begin
      try
        if FFechando then Exit;
        LLista := BuscarTodosRepositorio;
        TThread.Queue(nil,
          procedure
          begin
            if FFechando then
            begin
              LLista.Free;
              Exit;
            end;
            FSecaoCritica.Enter;
            try
              if Assigned(LLista) then
              begin
                FreeAndNil(FListaCompleta);
                FListaCompleta := LLista;
                FiltrarLista(FEdtBusca.Text);
              end;
            finally
              FSecaoCritica.Leave;
            end;
            btnNovo.Enabled := True;
            AtualizarBotoes;
          end);
      finally
        TConexao.FinalizarThread;
      end;
    end);
end;

procedure TfrmListagemBase.FiltrarLista(const AFiltro: string);
var
  LIndices: TArray<Integer>;
begin
  if not Assigned(FListaCompleta) then Exit;

  FSecaoCritica.Enter;
  try
    LIndices := TListagemAjudante.FiltrarIndices(FListaCompleta.Count, AFiltro,
      function(I: Integer): Boolean
      begin
        Result := FiltrarCondicao(I, AFiltro);
      end);

    CarregarDadosGrid(LIndices);
    if grdDados.RowCount > 1 then
    begin
      grdDados.Row := 1;
      grdDados.SetFocus;
    end;
    AtualizarBotoes;
  finally
    FSecaoCritica.Leave;
  end;
end;

procedure TfrmListagemBase.edtBuscaChange(Sender: TObject);
begin
  FiltrarLista(TEdit(Sender).Text);
end;

function TfrmListagemBase.IdentificadorSelecionado: Integer;
begin
  Result := TListagemAjudante.IdentificadorSelecionado(grdDados);
end;

procedure TfrmListagemBase.AtualizarBotoes;
begin
  TListagemAjudante.AtualizarBotoes(grdDados, btnEditar, btnExcluir);
end;

procedure TfrmListagemBase.DesenharLinhaZebrada(Sender: TObject; ACol, ARow: Integer;
  Rect: TRect; State: TGridDrawState);
begin
  TListagemAjudante.DesenharLinhaZebrada(Sender, ACol, ARow, Rect, State);
end;

procedure TfrmListagemBase.grdDadosClick(Sender: TObject);
begin
  AtualizarBotoes;
end;

procedure TfrmListagemBase.grdDadosDblClick(Sender: TObject);
begin
  if IdentificadorSelecionado > 0 then
    btnEditarClick(Sender);
end;

procedure TfrmListagemBase.btnNovoClick(Sender: TObject);
begin
  if NovoRegistro then
    CarregarLista;
end;

procedure TfrmListagemBase.btnEditarClick(Sender: TObject);
var
  LId: Integer;
begin
  LId := IdentificadorSelecionado;
  if LId <= 0 then Exit;
  if EditarRegistro(LId) then
    CarregarLista;
end;

procedure TfrmListagemBase.btnExcluirClick(Sender: TObject);
var
  LId: Integer;
begin
  LId := IdentificadorSelecionado;
  if LId <= 0 then Exit;

  if MessageDlg(MensagemExclusao, mtConfirmation, [mbYes, mbNo], 0) = mrYes then
  begin
    if ExcluirRegistro(LId) then
      CarregarLista;
  end;
end;

function TfrmListagemBase.ExcluirRegistro(const AId: Integer): Boolean;
begin
  try
    Result := ExcluirNoRepositorio(AId);
  except
    on E: Exception do
    begin
      if Pos('violation of FOREIGN KEY', E.Message) > 0 then
        ShowMessage('Nao e possivel excluir o registro pois existem registros vinculados a ele.')
      else
        ShowMessage('Erro ao excluir: ' + E.Message);
      Result := False;
    end;
  end;
end;

procedure TfrmListagemBase.btnFecharClick(Sender: TObject);
begin
  Close;
end;

procedure TfrmListagemBase.FormKeyDown(Sender: TObject; var Key: Word; Shift: TShiftState);
begin
  // Atalhos: F2=Novo, F3=Editar, Del=Excluir, Esc=Fechar
  case Key of
    VK_F2: btnNovoClick(Self);
    VK_F3: if btnEditar.Enabled then btnEditarClick(Self);
    VK_DELETE: if btnExcluir.Enabled then btnExcluirClick(Self);
    VK_ESCAPE: Close;
  end;
end;

end.