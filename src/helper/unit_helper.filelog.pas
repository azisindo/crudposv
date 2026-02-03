{
Author...............: Awaludin Aziz
Github...............: https://github.com/azisindo
Date.................: 12/03/2025 09:39:55 PM
Modification.........: By
Date.................: 12/03/2025 09:39:55 PM
Notes Forms..........:
}

unit unit_helper.filelog;

{$mode ObjFPC}{$H+}

interface

uses
  Classes, SysUtils;

type

  { TLogger }

  TLogger = class
  private
    class var FLogFile : TextFile;
    class var FFileName: String;
    class var FIsOpen: Boolean;
    class procedure OpenLogFile;
    class procedure CloseLogFile;
  public
    class procedure Initialize(const FileName: String);
    class procedure Log(const Msg:string);
  end;

implementation

{ TLogger }

class procedure TLogger.OpenLogFile;
begin
  AssignFile(FLogFile,FFileName);
  try
    if FileExists(FFileName) then
      Append(FLogFile)
    else
      Rewrite(FLogFile);

    FIsOpen:=True;
  Except
   on E:Exception do
      WriteLn('Error Opening log File: ',E.Message);
  end;
end;

class procedure TLogger.CloseLogFile;
begin
  if FIsOpen then
    begin
      CloseFile(FLogFile);
      FIsOpen:= False;
    end;
end;

class procedure TLogger.Initialize(const FileName: String);
begin
  FFileName := FileName;
  FIsOpen := False;
  OpenLogFile;
end;


class procedure TLogger.Log(const Msg: string);
begin


  if FFileName='' then
    Initialize('LogFile.log');

  if not FIsOpen then
    OpenLogFile;

  if FIsOpen then
    begin
      try
        WriteLn(FLogFile,FormatDateTime('yyy-mm-dd hh:nn:ss',now),'-',msg);
        Flush(FLogFile);
      Except
       on E:Exception do
       begin
           raise Exception.Create('Error');
           CloseLogFile;
           OpenLogFile;;
       end;
      end;
    end;
end;

{
---------command--------------
call procedure
   --isi log nya.
  TLogger.Log('isi log keterangan di sini'); --
}

end.

