unit frm.Produto;

{ Listagem de produtos com grid, busca, novo/editar/excluir }

interface

uses
  System.SysUtils,
  System.Classes,
  Vcl.Controls,
  Vcl.Forms,
  Vcl.Dialogs,
  uListagemHelper,
  System.Generics.Collections,
  Model.Produto,
  Repository.Interfaces,
  CompositionRoot,
  frm.ListagemBase;

type
  // Listagem de produtos herdando de TfrmListagemBase
  TfrmProduto = class(TfrmListagemBase)
    procedure FormCreate(Sender: TObject);
  private
    FRepositorio: IRepositorioProduto;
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
  frm.EditorProduto;

{ TfrmProduto }

procedure TfrmProduto.FormCreate(Sender: TObject);
begin
  FRepositorio := TCompositionRoot.ObterRepositorioProduto;
  inherited;
end;

function TfrmProduto.BuscarTodosRepositorio: TObjectList<TObject>;
begin
  Result := TObjectList<TObject>(FRepositorio.BuscarTodos);
end;

function TfrmProduto.FiltrarCondicao(const AIndex: Integer; const AFiltro: string): Boolean;
var
  LE: TProduto;
begin
  LE := TProduto(FListaCompleta[AIndex]);
  Result := Pos(UpperCase(AFiltro), UpperCase(LE.Nome)) > 0;
end;

procedure TfrmProduto.CarregarDadosGrid(const AIndices: TArray<Integer>);
var
  I: Integer;
  LE: TProduto;
begin
  grdDados.RowCount := Length(AIndices) + 1;
  for I := 0 to High(AIndices) do
  begin
    LE := TProduto(FListaCompleta[AIndices[I]]);
    grdDados.Cells[0, I + 1] := LE.Identificador.ToString;
    grdDados.Cells[1, I + 1] := LE.Nome;
    grdDados.Cells[2, I + 1] := FormatCurr('R$ #,##0.00', LE.PrecoVenda);
  end;
end;

procedure TfrmProduto.ConfigurarColunas;
begin
  lblTitulo.Caption := 'Produtos';
  grdDados.ColWidths[0] := LARGURA_COL_ID;
  grdDados.ColWidths[1] := 300;
  grdDados.ColWidths[2] := 120;
  grdDados.Cells[0, 0] := 'ID';
  grdDados.Cells[1, 0] := 'Nome';
  grdDados.Cells[2, 0] := 'Preco Venda';
end;

function TfrmProduto.NovoRegistro: Boolean;
var
  LEditor: TfrmEditorProduto;
begin
  LEditor := TfrmEditorProduto.Create(Self);
  try
    Result := LEditor.Executar;
  finally
    LEditor.Free;
  end;
end;

function TfrmProduto.EditarRegistro(const AId: Integer): Boolean;
var
  LEditor: TfrmEditorProduto;
begin
  LEditor := TfrmEditorProduto.Create(Self);
  try
    Result := LEditor.Executar(AId);
  finally
    LEditor.Free;
  end;
end;

function TfrmProduto.ExcluirNoRepositorio(const AId: Integer): Boolean;
begin
  FRepositorio.Excluir(AId);
  Result := True;
end;

function TfrmProduto.MensagemExclusao: string;
begin
  Result := 'Confirma a exclusao deste produto?';
end;

end.
