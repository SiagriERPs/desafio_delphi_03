unit repository.base;

interface

uses
  System.SysUtils, System.Classes, Data.DB,
  FireDAC.Comp.Client, FireDAC.Stan.Param,
  connection.interfaces, connection.firedac;

type
  TBaseRepository = class(TInterfacedObject)
  protected
    FConnection: IConnection;
    function CriarQuery: TFDQuery;
  public
    constructor Create(AConnection: IConnection = nil); virtual;
    destructor Destroy; override;
  end;

implementation

{ TBaseRepository }

constructor TBaseRepository.Create(AConnection: IConnection);
begin
  inherited Create;
  if Assigned(AConnection) then
    FConnection := AConnection
  else
    FConnection := TFireDACConnection.ObterInstancia;
end;

destructor TBaseRepository.Destroy;
begin
  FConnection := nil;
  inherited;
end;

function TBaseRepository.CriarQuery: TFDQuery;
begin
  Result := TFDQuery.Create(nil);
  Result.Connection := FConnection.GetFDConnection;
end;

end.
