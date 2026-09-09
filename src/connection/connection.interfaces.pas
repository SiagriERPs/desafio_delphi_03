unit connection.interfaces;

interface

uses
  FireDAC.Comp.Client, Data.DB;

type
  IConnection = interface
    ['{C581971F-5079-4B52-87C3-8991307D5E81}']
    function Connect: Boolean;
    procedure Disconnect;
    function IsConnected: Boolean;
    procedure StartTransaction;
    procedure Commit;
    procedure Rollback;
    function InTransaction: Boolean;
    function CreateQuery: TFDQuery;
    function GetFDConnection: TFDConnection;
  end;

implementation

end.
