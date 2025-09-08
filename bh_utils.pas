unit bh_utils;

interface

uses
  System.SysUtils, Winapi.Windows,
  System.IOUtils,
  System.Hash,
  bh_consts;

// Проверка, запущен ли процесс с указанным ID
function IsProcessRunning(ProcessID: Cardinal): Boolean;

function GetAppDir: string;

function GetChromePath: string;

function GenHash: string;

function GetChromeProfilesDir: string;

implementation

function IsProcessRunning(ProcessID: Cardinal): Boolean;
var
  Handle: THandle;
  ExitCode: DWORD;
begin
  Result := False;
  if ProcessID = 0 then
    Exit;

  Handle := OpenProcess(PROCESS_QUERY_INFORMATION, False, ProcessID);
  if Handle <> 0 then
  try
    if GetExitCodeProcess(Handle, ExitCode) then
      Result := ExitCode = STILL_ACTIVE;
  finally
    CloseHandle(Handle);
  end;
end;

function GetAppDir: string;
begin
  Result := ExtractFilePath(ParamStr(0));
end;

function GetChromePath: string;
begin
  Result := TPath.Combine(TPath.Combine(GetAppDir, CHROME_DIR), CHROME_EXE);
end;

function GenHash: string;
var
  HashSource: string;
begin
  HashSource := FormatDateTime('yyyymmddhhnnsszzz', Now) + TGUID.NewGuid.ToString;
  Result := Copy(THashMD5.GetHashString(HashSource), 1, 32);
end;

function GetChromeProfilesDir: string;
begin
  Result := TPath.Combine(GetAppDir, CHROME_PROFILES_DIR);
end;

end. 