unit view.maintest;

{$mode objfpc}{$H+}

interface

uses
  Classes, SysUtils, Forms, Controls, Graphics, Dialogs, DBGrids, RxDBGrid,
unit_db.connection_mysql,MyAccess,DB;

type

  { TForm1 }

  TForm1 = class(TForm)
    DBGrid1: TDBGrid;
    RxDBGrid1: TRxDBGrid;
    procedure FormShow(Sender: TObject);
  private

  public
    dbConn: TDBConnectionOther;



  end;

var
  Form1: TForm1;

implementation

{$R *.lfm}

{ TForm1 }

procedure TForm1.FormShow(Sender: TObject);
var
  Query      : TMyQuery;
  dsEmployee : TDataSource;

begin

  dbConn:=TDBConnectionOther.Create;
  dsEmployee := TDataSource.Create(Self);


  if not dbConn.Connect then
  begin
     ShowMessage('gagal koneksi');
     Application.Terminate;
     Exit;
  end;

  query              := dbConn.RunQuery('SELECT * FROM latihan.employee');
  dsEmployee.DataSet := query;
  DBGrid1.DataSource := dsEmployee;

  RxDBGrid1.DataSource:= dsEmployee;


end;

end.

