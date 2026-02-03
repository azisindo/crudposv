{
  Author...............: Awaludin Aziz
  Github...............: https://github.com/azisindo
  Date.................: 12/01/2025 09:56:34 PM
  Modification.........: By
  Date.................: 12/01/2025 09:56:34 PM
  Notes Forms..........:
}

unit helper.db_config;

{$mode objfpc}{$H+}

interface

uses
  Classes, SysUtils, fpjson, jsonparser,
  DCPrijndael, DCPsha256, DCPbase64;

type
  TDBConfigData = record
    Host: string;
    Database: string;
    User: string;
    Pass: string;
    Port: Integer;
  end;

var
  ConfigLocal: TDBConfigData;
  ConfigCloud: TDBConfigData;
  ConfigOther: TDBConfigData;

implementation

// --- KONFIGURASI STATIC DI SINI ---
const
  C_CONFIG_FILENAME = 'config.json'; // Nama file
  C_SECRET_KEY      = 'Rahasia123';  // Kunci rahasia Anda

// Fungsi Dekripsi (Tetap sama)
function DecryptText(const EncryptedText, AKey: string): string;
var
  Cipher: TDCP_rijndael;
  Hasher: TDCP_sha256;
  Digest: array[0..31] of byte;
  DataStr: string;
begin
  if EncryptedText = '' then Exit('');
  try
    DataStr := Base64DecodeStr(EncryptedText);
  except
    Exit('');
  end;

  Hasher := TDCP_sha256.Create(nil);
  try
    Hasher.Init;
    Hasher.UpdateStr(AKey);
    Hasher.Final(Digest);
  finally
    Hasher.Free;
  end;

  Cipher := TDCP_rijndael.Create(nil);
  try
    Cipher.Init(Digest, 256, nil);
    Result := Cipher.DecryptString(DataStr);
    Cipher.Burn;
  finally
    Cipher.Free;
  end;
end;

procedure ParseConfig(AJson: TJSONData; const Path: string; var AConfig: TDBConfigData);
var
  Node: TJSONData;
begin
  Node := AJson.FindPath('connections.' + Path);
  if Assigned(Node) then
  begin
    AConfig.Host     := Node.FindPath('host').AsString;
    AConfig.Database := Node.FindPath('database').AsString;
    AConfig.Port     := Node.FindPath('port').AsInteger;
    // Dekripsi menggunakan konstanta C_SECRET_KEY
    AConfig.User     := DecryptText(Node.FindPath('user').AsString, C_SECRET_KEY);
    AConfig.Pass     := DecryptText(Node.FindPath('password').AsString, C_SECRET_KEY);
  end;
end;

// Procedure Internal (Tidak perlu dipanggil dari luar lagi)
procedure InitConfiguration;
var
  JsonData: TJSONData;
  SL: TStringList;
begin
  // Cek apakah file ada
  if not FileExists(C_CONFIG_FILENAME) then
  begin
    WriteLn('Warning: File config tidak ditemukan: ', C_CONFIG_FILENAME);
    Exit;
  end;

  SL := TStringList.Create;
  try
    SL.LoadFromFile(C_CONFIG_FILENAME);
    try
      JsonData := GetJSON(SL.Text);
      try
        ParseConfig(JsonData, 'local', ConfigLocal);
        ParseConfig(JsonData, 'cloud', ConfigCloud);
        ParseConfig(JsonData, 'other', ConfigOther);
      finally
        JsonData.Free;
      end;
    except
      on E: Exception do
        WriteLn('Error parsing JSON Config: ', E.Message);
    end;
  finally
    SL.Free;
  end;
end;

// --- BAGIAN AJAIBNYA DI SINI ---
initialization
  // Kode ini otomatis jalan saat aplikasi start
  InitConfiguration;

end.
