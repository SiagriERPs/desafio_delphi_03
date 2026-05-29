unit frm.Produtor;

{ Listagem de produtores com grid, busca, novo/editar/excluir }

interface

uses
  System.SysUtils,
  System.Classes,
  Vcl.Controls,
  Vcl.Forms,
  Vcl.Dialogs,
  uListagemHelper,
  System.Generics.Collections,
  Repository.Interfaces,
  CompositionRoot,
  Model.Produtor,
  frm.ListagemBase;

type
  // Listagem de produtores herdando de TfrmListagemBase
  TfrmProdutor = class(TfrmListagemBase)
    procedure FormCreate(Sender: TObject);
  private
    FRepositorio: IRepositorioProdutor;
  protected
    function BuscarTodosRepositorio: TObjectList<TObject>; override;
    function FiltrarCondicao(const AIndex: Integer; const AFiltro: string): Boolean; override;
    procedure CarregarDadosGrid(const AIndices: TArray<Integer>); override;
    function NovoRegistro: Boolean; override;
    function EditarRegistro(const AId: Integer): Boolean; override;
    function ExcluirNoRepositorio(const AId: Integer): Boolean; override;
    function MensagemExclusao: string; override;
    procedure ConfigurarColunas; override;
  end;

implementation

{$R *.dfm}

uses
  uConstantes,
  uCriptografia,
  frm.EditorProdutor;

{ TfrmProdutor }

procedure TfrmProdutor.FormCreate(Sender: TObject);
begin
  // Cria repositorio real (fallback para quando nao injetado)
  FRepositorio := TCompositionRoot.ObterRepositorioProdutor;
  inherited;
end;

function TfrmProdutor.BuscarTodosRepositorio: TObjectList<TObject>;
begin
  Result := TObjectList<TObject>(FRepositorio.BuscarTodos);
end;

function TfrmProdutor.FiltrarCondicao(const AIndex: Integer; const AFiltro: string): Boolean;
var
  LProd: TProdutor;
begin
  LProd := TProdutor(FListaCompleta[AIndex]);
  Result := (Pos(UpperCase(AFiltro), UpperCase(LProd.Nome)) > 0) or
            (Pos(UpperCase(AFiltro), UpperCase(
              TCriptografia.Descriptografar(LProd.CpfCnpj))) > 0);
end;

procedure TfrmProdutor.CarregarDadosGrid(const AIndices: TArray<Integer>);
var
  I: Integer;
  LProd: TProdutor;
begin
  grdDados.RowCount := Length(AIndices) + 1;
  for I := 0 to High(AIndices) do
  begin
    LProd := TProdutor(FListaCompleta[AIndices[I]]);
    grdDados.Cells[0, I + 1] := LProd.Identificador.ToString;
    grdDados.Cells[1, I + 1] := LProd.Nome;
    grdDados.Cells[2, I + 1] := TCriptografia.Descriptografar(LProd.CpfCnpj);
  end;
end;

procedure TfrmProdutor.ConfigurarColunas;
begin
  lblTitulo.Caption := 'Produtores';
  grdDados.ColWidths[0] := LARGURA_COL_ID;
  grdDados.ColWidths[1] := LARGURA_COL_NOME;
  grdDados.ColWidths[2] := LARGURA_COL_CPF_CNPJ;
  grdDados.Cells[0, 0] := 'ID';
  grdDados.Cells[1, 0] := 'Nome';
  grdDados.Cells[2, 0] := 'CPF/CNPJ';
end;

function TfrmProdutor.NovoRegistro: Boolean;
var
  LEditor: TfrmEditorProdutor;
begin
  LEditor := TfrmEditorProdutor.Create(Self);
  try
    Result := LEditor.Executar;
  finally
    LEditor.Free;
  end;
end;

function TfrmProdutor.EditarRegistro(const AId: Integer): Boolean;
var
  LEditor: TfrmEditorProdutor;
begin
  LEditor := TfrmEditorProdutor.Create(Self);
  try
    Result := LEditor.Executar(AId);
  finally
    LEditor.Free;
  end;
end;

function TfrmProdutor.ExcluirNoRepositorio(const AId: Integer): Boolean;
begin
  FRepositorio.Excluir(AId);
  Result := True;
end;

function TfrmProdutor.MensagemExclusao: string;
begin
  Result := 'Confirma a exclusao deste produtor?';
end;

end.
