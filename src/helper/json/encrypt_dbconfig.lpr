{
Author........: Awaludin Aziz
Github........: https://github.com/azisindo
Date..........: 10/31/2025 06:06:15 AM
Modification..: By
Date..........: 10/31/2025 06:06:15 AM
Notes Forms...:
}

program encrypt_dbconfig;

{$mode objfpc}{$H+}

uses
  {$IFDEF UNIX}
  cthreads,
  {$ENDIF}
   SysUtils, Classes,
   Crt,
   fpjson, jsonparser,
   DCPrijndael, DCPsha256, DCPbase64, db.dbconnection_base;


function ReadFileContent(const Filename: string): string;
var
  SL: TStringList;
begin
  SL := TStringList.Create;
  try
    if FileExists(Filename) then
      SL.LoadFromFile(Filename)
    else
      SL.Text := '';
    Result := SL.Text;
  finally
    SL.Free;
  end;
end;

// Helper: Menulis string ke file text
procedure WriteFileContent(const Filename, Content: string);
var
  SL: TStringList;
begin
  SL := TStringList.Create;
  try
    SL.Text := Content;
    SL.SaveToFile(Filename);
  finally
    SL.Free;
  end;
end;

// Fungsi Enkripsi: AES (Rijndael) + Base64
function EncryptText(const AText, AKey: string): string;
var
  Cipher: TDCP_rijndael;
  Hasher: TDCP_sha256;
  Digest: array[0..31] of byte; // 256 bits key
  DataStr: string;
begin
  // Jika text kosong, kembalikan kosong
  if AText = '' then Exit('');

  // 1. Siapkan Key: Hash string password user menjadi binary key 256-bit
  Hasher := TDCP_sha256.Create(nil);
  try
    Hasher.Init;
    Hasher.UpdateStr(AKey);
    Hasher.Final(Digest);
  finally
    Hasher.Free;
  end;

  // 2. Lakukan Enkripsi AES
  Cipher := TDCP_rijndael.Create(nil);
  try
    Cipher.Init(Digest, 256, nil); // Init dengan Key yg sudah di-hash

    DataStr := AText;
    // DCPcrypt mengenkripsi string in-place
    DataStr := Cipher.EncryptString(DataStr);

    // 3. Encode ke Base64 agar aman disimpan di JSON
    Result := Base64EncodeStr(DataStr);

    Cipher.Burn;
  finally
    Cipher.Free;
  end;
end;

procedure EncryptDBConfig(const InputFile, OutputFile, SecretKey: string);
var
  JSONData, ConnsRaw, ConnObj: TJSONData;
  ConnsObj: TJSONObject;
  i: Integer;
  ConnName, PlainUser, PlainPass, EncUser, EncPass: string;
begin
  if not FileExists(InputFile) then
  begin
    WriteLn('Error: Input file not found -> ', InputFile);
    Halt(1);
  end;

  // Parse JSON
  JSONData := GetJSON(ReadFileContent(InputFile));
  try
    // Cari path 'connections'
    ConnsRaw := JSONData.FindPath('connections');

    if (ConnsRaw = nil) or (ConnsRaw.JSONType <> jtObject) then
    begin
      WriteLn('Error: Key "connections" is missing or not an object.');
      Exit;
    end;

    // Casting ke TJSONObject agar bisa looping
    ConnsObj := TJSONObject(ConnsRaw);

    // PERBAIKAN DI SINI: Looping langsung menggunakan Count dan Items
    for i := 0 to ConnsObj.Count - 1 do
    begin
      ConnName := ConnsObj.Names[i]; // Mengambil nama key (misal: "production", "development")
      ConnObj := ConnsObj.Items[i];  // Mengambil value object-nya

      if ConnObj <> nil then
      begin
        // Ambil user & pass plaintext (pastikan key-nya ada)
        if ConnObj.FindPath('user') <> nil then
           PlainUser := ConnObj.FindPath('user').AsString
        else
           PlainUser := '';

        if ConnObj.FindPath('password') <> nil then
           PlainPass := ConnObj.FindPath('password').AsString
        else
           PlainPass := '';

        if (PlainUser <> '') or (PlainPass <> '') then
        begin
          WriteLn('Encrypting connection: ', ConnName);

          // Enkripsi
          EncUser := EncryptText(PlainUser, SecretKey);
          EncPass := EncryptText(PlainPass, SecretKey);

          // Update JSON dengan nilai terenkripsi
          (ConnObj as TJSONObject).Strings['user'] := EncUser;
          (ConnObj as TJSONObject).Strings['password'] := EncPass;
        end;
      end;
    end;

    // Simpan hasil ke file baru
    WriteFileContent(OutputFile, JSONData.FormatJSON);
  finally
    JSONData.Free;
  end;
end;

// MAIN BLOCK
begin
  ClrScr;
  try
    if ParamCount < 3 then
    begin
      WriteLn('------------------------------------------------');
      WriteLn('Tool Enkripsi Config DB (AES-256 + Base64)');
      WriteLn('------------------------------------------------');
      WriteLn('Usage: encrypt_dbconfig <input.json> <output.json> <secret_key>');
      Halt(1);
    end;

    EncryptDBConfig(ParamStr(1), ParamStr(2), ParamStr(3));

    WriteLn('------------------------------------------------');
    WriteLn('SUCCESS! Output saved to: ', ParamStr(2));
  except
    on E: Exception do
      WriteLn('Fatal Error: ', E.Message);
  end;
end.

end.

