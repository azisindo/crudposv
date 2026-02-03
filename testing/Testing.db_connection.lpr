{
Author...............: Awaludin Aziz
Github...............: https://github.com/azisindo
Date.................: 12/01/2025 10:32:41 PM
Modification.........: By
Date.................: 12/01/2025 10:32:41 PM
Notes Forms..........:
}

program Testing.db_connection;

{$mode objfpc}{$H+}

uses
  {$IFDEF UNIX} cthreads, {$ENDIF}
  Classes, SysUtils, mydac10,
 // helper.db_config,
  db.connection_mysql,MyAccess ;

// -----------------------------------------------------------
// Procedure didefinisikan langsung di sini (Standalone)
// -----------------------------------------------------------
procedure ListAllUnitUsaha;
var
  Conn: TDBConnectionOther;
  Q: TMyQuery;
begin
  // Create koneksi
  // (Otomatis baca ConfigLocal dari helper_dbconfig karena class ini pakai itu)
  Conn := TDBConnectionOther.Create;

  if Conn.Connect then
  begin
    try
      Q := Conn.RunQuery('SELECT * FROM latihan.employee');
      try
        if Q.IsEmpty then
        begin
          WriteLn('Data Employee Kosong.');
        end
        else
        begin
          WriteLn('--- Daftar Employee ---');
          while not Q.EOF do
          begin
            // Sesuaikan field dengan database Anda
            WriteLn('- ', Q.FieldByName('name').AsString);
            Q.Next;
          end;
        end;
      finally
        Q.Free;
      end;
    finally
      Conn.Disconnect;
    end;
  end
  else
  begin
    WriteLn('Gagal konek: ', Conn.Logger);
  end;
end;


// -----------------------------------------------------------
// Main Program Block
// -----------------------------------------------------------
begin
  try
    WriteLn('Sedang mengambil data...');
    WriteLn('------------------------');

    // Panggil procedure di atas langsung
    ListAllUnitUsaha;

  except
    on E: Exception do
      WriteLn('Error Utama: ', E.Message);
  end;

  WriteLn('------------------------');
  WriteLn('Selesai. Tekan Enter.');
  ReadLn;
end.





