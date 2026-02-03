{
Author...............: Awaludin Aziz
Github...............: https://github.com/azisindo
Date.................: 12/01/2025 08:52:03 PM
Modification.........: By
Date.................: 12/01/2025 08:52:03 PM
Notes Forms..........: Tool Dekripsi Config DB (Base64 -> AES-256)
}

program decrypt_dbconfig;

{$mode objfpc}{$H+}

uses
  {$IFDEF UNIX}
  cthreads,
  {$ENDIF}
   SysUtils, Classes, Crt,
   fpjson, jsonparser,
   DCPrijndael, DCPsha256, DCPbase64;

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

// ---------------------------------------------------------
// FUNGSI DEKRIPSI UTAMA
// ---------------------------------------------------------
function DecryptText(const EncryptedText, AKey: string): string;
var
  Cipher: TDCP_rijndael;
  Hasher: TDCP_sha256;
  Digest: array[0..31] of byte; // 256 bits key
  DataStr: string;
begin
  // Jika kosong, kembalikan kosong
  if EncryptedText = '' then Exit('');

  // 1. Decode Base64 dulu (Kembalikan ke format binary string terenkripsi)
  //    DCPbase64 menyediakan fungsi Base64DecodeStr
  try
    DataStr := Base64DecodeStr(EncryptedText);
  except
    // Jika string bukan base64 valid, kembalikan error atau string asli
    Exit('Error: Invalid Base64');
  end;

  // 2. Siapkan Key: Hash password user (Harus SAMA PERSIS dengan saat enkripsi)
  Hasher := TDCP_sha256.Create(nil);
  try
    Hasher.Init;
    Hasher.UpdateStr(AKey);
    Hasher.Final(Digest);
  finally
    Hasher.Free;
  end;

  // 3. Lakukan Dekripsi AES
  Cipher := TDCP_rijndael.Create(nil);
  try
    Cipher.Init(Digest, 256, nil); // Init dengan Key yg sudah di-hash

    // DecryptString melakukan proses kebalikan dari EncryptString
    Result := Cipher.DecryptString(DataStr);

    Cipher.Burn;
  finally
    Cipher.Free;
  end;
end;

procedure DecryptDBConfig(const InputFile, OutputFile, SecretKey: string);
var
  JSONData, ConnsRaw, ConnObj: TJSONData;
  ConnsObj: TJSONObject;
  i: Integer;
  ConnName, EncUser, EncPass, DecUser, DecPass: string;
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
      WriteLn('Error: Key "connections" missing or invalid format.');
      Exit;
    end;

    ConnsObj := TJSONObject(ConnsRaw);

    // Looping setiap koneksi (local, staging, dll)
    for i := 0 to ConnsObj.Count - 1 do
    begin
      ConnName := ConnsObj.Names[i];
      ConnObj := ConnsObj.Items[i];

      if ConnObj <> nil then
      begin
        // Ambil value yang terenkripsi
        if ConnObj.FindPath('user') <> nil then
           EncUser := ConnObj.FindPath('user').AsString
        else EncUser := '';

        if ConnObj.FindPath('password') <> nil then
           EncPass := ConnObj.FindPath('password').AsString
        else EncPass := '';

        if (EncUser <> '') or (EncPass <> '') then
        begin
          WriteLn('Decrypting connection: ', ConnName);

          // Lakukan Dekripsi
          DecUser := DecryptText(EncUser, SecretKey);
          DecPass := DecryptText(EncPass, SecretKey);

          // Timpa nilai di JSON object dengan hasil dekripsi (Plaintext)
          (ConnObj as TJSONObject).Strings['user'] := DecUser;
          (ConnObj as TJSONObject).Strings['password'] := DecPass;

          // Debug visual (Opsional, matikan di production)
          // WriteLn(' -> User: ', DecUser);
        end;
      end;
    end;

    // Simpan hasil dekripsi ke file baru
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
      WriteLn('Tool DEKRIPSI Config DB (Base64 -> AES-256)');
      WriteLn('------------------------------------------------');
      WriteLn('Usage: decrypt_dbconfig <encrypted.json> <output_plain.json> <secret_key>');
      Halt(1);
    end;

    DecryptDBConfig(ParamStr(1), ParamStr(2), ParamStr(3));

    WriteLn('------------------------------------------------');
    WriteLn('SUCCESS! Decrypted file saved to: ', ParamStr(2));
    WriteLn('PERINGATAN: Jaga file output ini dengan aman!');
  except
    on E: Exception do
      WriteLn('Fatal Error: ', E.Message);
  end;
end.

