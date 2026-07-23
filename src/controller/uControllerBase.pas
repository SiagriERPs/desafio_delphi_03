unit uControllerBase;

interface

uses
  System.SysUtils,
  FireDAC.Comp.Client,
  FireDAC.Stan.Param,
  uDMConexao;

type
  IController<T: class> = interface
    ['{CD2A78AD-1ED8-4388-95F5-40D6D750A285}']
    function Model: T;
    function Atualizar: IController<T>;
    function Excluir: IController<T>;
    function Gravar: IController<T>;
    function GravarRecuperarID: Integer;
    function Pesquisar(ADescricao: string): TFDQuery;
    function PesquisarID(AId: Integer): TFDQuery;
    function PesquisarFiltro(AFiltro: string): TFDQuery;
  end;

  TControllerBase<T: class, constructor> = class(TInterfacedObject, IController<T>)
  private
    FModel: T;
  protected
    FConexao: TDMConexao;
    FQuery: TFDQuery;
  public
    constructor Create; virtual;
    destructor Destroy; override;

    function Model: T;
    function Atualizar: IController<T>; virtual; abstract;
    function Excluir: IController<T>; virtual; abstract;
    function Gravar: IController<T>; virtual; abstract;
    function GravarRecuperarID: Integer; virtual; abstract;
    function Pesquisar(ADescricao: string): TFDQuery; virtual; abstract;
    function PesquisarID(AId: Integer): TFDQuery; virtual; abstract;
    function PesquisarFiltro(AFiltro: string): TFDQuery; virtual; abstract;
  end;



implementation

{ TControllerBase<T> }

constructor TControllerBase<T>.Create;
begin
  inherited Create;
  FModel := T.Create;
  FQuery := TFDQuery.Create(nil);
  FConexao := TDMConexao.Create(nil);

  if Assigned(FConexao) and FConexao.FDConnection.Connected then
    FQuery.Connection := FConexao.FDConnection;
end;

destructor TControllerBase<T>.Destroy;
begin
  FModel.Free;
  FQuery.Free;
  FConexao.Free;
  inherited;
end;

function TControllerBase<T>.Model: T;
begin
  Result := FModel;
end;

end.
