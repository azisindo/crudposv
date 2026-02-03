unit view.mainrxbgrid;

{$mode objfpc}{$H+}

interface

uses
  Classes, SysUtils, Forms, Controls, Graphics, Dialogs, StdCtrls, RxDBGrid,
  ColorSpeedButton, BCMaterialDesignButton, BCImageButton, BCMDButtonFocus,
  BGRAResizeSpeedButton, BCButtonFocus, MyAccess, DB, unit_db.connection_mysql ;

type

  { TForm1 }

  TForm1 = class(TForm)
    BCButtonFocus1: TBCButtonFocus;
    Button1: TButton;
    Edit1: TEdit;
    MyConnection1: TMyConnection;
    MyDataSource1: TMyDataSource;


    MyQuery1: TMyQuery;
    MyQuery1harga: TLongintField;
    MyQuery1harga_barang: TLongintField;
    MyQuery1kode_barang: TStringField;
    MyQuery1nama_barang: TStringField;
    MyQuery1qty: TLongintField;

    RxDBGrid1: TRxDBGrid;

    procedure BCButtonFocus1ButtonClick(Sender: TObject);
    procedure BCButtonFocus1Click(Sender: TObject);
    procedure Button1Click(Sender: TObject);
    procedure FormShow(Sender: TObject);
    procedure MyQuery1CalcFields(DataSet: TDataSet);
    procedure MyQuery1kode_barangValidate(Sender: TField);
    procedure RxDBGrid1ColExit(Sender: TObject);
    procedure RxDBGrid1Exit(Sender: TObject);
    procedure RxDBGrid1KeyDown(Sender: TObject; var Key: Word;
      Shift: TShiftState);
    procedure RxDBGrid1KeyPress(Sender: TObject; var Key: char);
    procedure RxDBGrid1KeyUp(Sender: TObject; var Key: Word; Shift: TShiftState
      );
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
begin

  dbConn:=TDBConnectionOther.Create;

  if not dbConn.Connect then
  begin
     ShowMessage('gagal koneksi');
     Application.Terminate;
     Exit;
  end;

   // PAKAI MyQuery1 DESIGNER
  //MyQuery1.Close;
  // set connection (sesuaikan property di class Anda)
  MyQuery1.Connection := dbConn.GetConnection;
  // set SQL, BUKAN object
  MyQuery1.SQL.Text :=  'SELECT * FROM latihan.transaksi_penjualan';
  // ini OPTIONAL, biasanya default sudah True
  MyQuery1.AutoCalcFields := True;
  // OPEN DATASET
  MyQuery1.Open;


  MyDataSource1.DataSet := MyQuery1;

  RxDBGrid1.DataSource:= MyDataSource1;
end;

procedure TForm1.Button1Click(Sender: TObject);
begin
 ShowMessage(RxDBGrid1.Columns.Items[4].Footers.Items[0].DisplayText);
end;

procedure TForm1.BCButtonFocus1ButtonClick(Sender: TObject);
begin
   ShowMessage(RxDBGrid1.Columns.Items[4].Footers.Items[0].DisplayText);
end;

procedure TForm1.BCButtonFocus1Click(Sender: TObject);
begin
    ShowMessage(RxDBGrid1.Columns.Items[4].Footers.Items[0].DisplayText);
end;

procedure TForm1.MyQuery1CalcFields(DataSet: TDataSet);
begin
   DataSet.FieldByName('harga').AsInteger := DataSet.FieldByName('qty').AsInteger*DataSet.FieldByName('harga_barang').AsInteger;
end;

procedure TForm1.MyQuery1kode_barangValidate(Sender: TField);
begin
      if Sender.AsString='234' then
         MyQuery1.FieldByName('nama_barang').AsString:='Djisamsoe'
      else
         MyQuery1.FieldByName('nama_barang').AsString:='lainnya';

end;

procedure TForm1.RxDBGrid1ColExit(Sender: TObject);
begin
  // Jika dataset dalam keadaan edit atau insert, maka simpan
  if (MyQuery1.State in [dsEdit, dsInsert]) then
  begin
    MyQuery1.Post;
    // RxDBGrid biasanya otomatis refresh footer setelah Post,
    // jika tidak, panggil:
    RxDBGrid1.Invalidate;
  end;
end;

procedure TForm1.RxDBGrid1Exit(Sender: TObject);
begin
   Edit1.Text:=RxDBGrid1.Columns.Items[4].Footers.Items[0].DisplayText;
end;

procedure TForm1.RxDBGrid1KeyDown(Sender: TObject; var Key: Word;
  Shift: TShiftState);
begin
  Edit1.Text:=RxDBGrid1.Columns.Items[4].Footers.Items[0].DisplayText;
end;

procedure TForm1.RxDBGrid1KeyPress(Sender: TObject; var Key: char);
begin
   Edit1.Text:=RxDBGrid1.Columns.Items[4].Footers.Items[0].DisplayText;
end;

procedure TForm1.RxDBGrid1KeyUp(Sender: TObject; var Key: Word;
  Shift: TShiftState);
begin
   //mengambil nilai total
   Edit1.Text:=RxDBGrid1.Columns.Items[4].Footers.Items[0].DisplayText;
end;

end.

