{
Author...............: Awaludin Aziz
Github...............: https://github.com/azisindo
Date.................: 12/01/2025 10:32:15 PM
Modification.........: By
Date.................: 12/01/2025 10:32:15 PM
Notes Forms..........:
}

unit unit_db.dbconnection_base;

{$mode ObjFPC}{$H+}

interface

uses
  Classes, SysUtils, MyAccess;

type
  IDBConnection = interface
    ['{FA78E9B4-2C40-4D6C-BDA8-1E2D3F4B5C6D}']
    function Connect: Boolean;
    procedure Disconnect;
    function IsConnected: Boolean;
    function RunQuery(const ASQL: string): TMyQuery;
    function RunDdl(const ASQL: string): Integer;
    function RunExecSQL(const ASQL: string; const Params: array of Variant): Boolean;
    function GetConnection: TMyConnection;
  end;

  { TDBConnectionBase }

  TDBConnectionBase = class(TInterfacedObject, IDBConnection)
  protected
    FConnection: TMyConnection;
    FHost, FDatabase, FUser, FPassword: string;
    FPort: Integer;
    FLogger: string;
  public
    constructor Create(const AHost, ADatabase, AUser, APassword: string; APort: Integer); virtual;
    destructor Destroy; override;

    function Connect: Boolean; virtual;
    procedure Disconnect; virtual;
    function IsConnected: Boolean; virtual;

    function RunQuery(const ASQL: string): TMyQuery; virtual;
    function RunDdl(const ASQL: string): Integer; virtual;
    function RunExecSQL(const ASQL: string; const Params: array of Variant): Boolean; virtual;

    function GetConnection: TMyConnection;

    property Logger: string read FLogger;
  end;

implementation

{ TDBConnectionBase }

constructor TDBConnectionBase.Create(const AHost, ADatabase, AUser, APassword: string; APort: Integer);
begin
  FHost := AHost;
  FDatabase := ADatabase;
  FUser := AUser;
  FPassword := APassword;
  FPort := APort;

  FConnection := TMyConnection.Create(nil);
  FConnection.Server := FHost;
  FConnection.Username := FUser;
  FConnection.Password := FPassword;
  FConnection.Port := FPort;
  FConnection.Database := FDatabase;
  FConnection.LoginPrompt := False;
end;

destructor TDBConnectionBase.Destroy;
begin
  Disconnect;
  FConnection.Free;
  inherited Destroy;
end;

function TDBConnectionBase.Connect: Boolean;
begin
  try
    FConnection.Open;
    Result := FConnection.Connected;
  except
    on E: Exception do
    begin
      FLogger := 'Koneksi gagal: ' + E.Message;
      Result := False;
    end;
  end;
end;

procedure TDBConnectionBase.Disconnect;
begin
  if FConnection.Connected then
    FConnection.Close;
end;

function TDBConnectionBase.IsConnected: Boolean;
begin
  Result := FConnection.Connected;
end;

function TDBConnectionBase.RunQuery(const ASQL: string): TMyQuery;
begin
  Result := TMyQuery.Create(nil);
  try
    Result.Connection := FConnection;
    Result.SQL.Text := ASQL;
    Result.Open;
  except
    on E: Exception do
    begin
      FLogger := 'Error Query: ' + E.Message;
      Result.Free;
      raise;
    end;
  end;
end;

function TDBConnectionBase.RunDdl(const ASQL: string): Integer;
var
  Cmd: TMyCommand;
begin
  Cmd := TMyCommand.Create(nil);
  try
    Cmd.Connection := FConnection;
    Cmd.SQL.Text := ASQL;
    Cmd.Execute;
    Result := Cmd.RowsAffected;
  finally
    Cmd.Free;
  end;
end;

function TDBConnectionBase.RunExecSQL(const ASQL: string; const Params: array of Variant): Boolean;
begin
  Result := True;
  try
    FConnection.StartTransaction;
    FConnection.ExecSQL(ASQL, Params);
    FConnection.Commit;
  except
    on E: Exception do
    begin
      FConnection.Rollback;
      FLogger := 'Error Execute: ' + E.Message;
      Result := False;
    end;
  end;
end;

function TDBConnectionBase.GetConnection: TMyConnection;
begin
  Result := FConnection;
end;

end.
