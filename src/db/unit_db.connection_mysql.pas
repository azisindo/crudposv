unit unit_db.connection_mysql;

{$mode ObjFPC}{$H+}

interface

uses
  Classes, SysUtils, MyAccess,
  helper.db_config,
  unit_db.dbconnection_base ;

type
  TDBConnectionLocal = class(TDBConnectionBase)
  public
    constructor Create; reintroduce; // Gunakan reintroduce karena beda parameter dengan parent
  end;

  TDBConnectionCloud = class(TDBConnectionBase)
  public
    constructor Create; reintroduce;
  end;

  TDBConnectionOther = class(TDBConnectionBase)
  public
    constructor Create; reintroduce;
  end;

implementation

{ TDBConnectionLocal }

constructor TDBConnectionLocal.Create;
begin
  // Memanggil Create milik Parent (Base) dengan data dari ConfigLocal
  inherited Create(
    ConfigLocal.Host,
    ConfigLocal.Database, // Perhatikan nama field di record helper_dbconfig
    ConfigLocal.User,
    ConfigLocal.Pass,
    ConfigLocal.Port
  );
end;

{ TDBConnectionCloud }

constructor TDBConnectionCloud.Create;
begin
  inherited Create(
    ConfigCloud.Host,
    ConfigCloud.Database,
    ConfigCloud.User,
    ConfigCloud.Pass,
    ConfigCloud.Port
  );
end;

{ TDBConnectionOther }

constructor TDBConnectionOther.Create;
begin
  inherited Create(
    ConfigOther.Host,
    ConfigOther.Database,
    ConfigOther.User,
    ConfigOther.Pass,
    ConfigOther.Port
  );
end;

end.

