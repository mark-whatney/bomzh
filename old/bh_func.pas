unit bh_func;

interface

uses
  System.SysUtils, System.Hash, System.DateUtils, System.IOUtils,
  Winapi.Windows, // Добавляем для CreateProcess
  bh_Types, System.TimeSpan, // Добавляем для TProfile
  System.Classes, System.StrUtils, System.Generics.Collections, // Правильный модуль для Delphi 12
  bh_languages, System.Math, Winapi.ShellAPI; // Добавили System.Math для Random

const
  CHROME_EXE = 'chrome.exe';
  CHROME_DIR = 'chrome'; // Добавляем константу для пути к Chrome
  CHROME_PROFILES_DIR = 'chrome_profiles';

  // Получение путей
function GetExePath: string;
function GetChromeProfilesPath: string; // Более понятное название

function GetChromePath: string; // Добавляем новую функцию

function GenProfileHash: string;

implementation

function GetExePath: string;
begin
  Result := ExtractFilePath(ParamStr(0));
end;

function GetChromeProfilesPath: string; // Более понятное название
begin
  Result := TPath.Combine(GetExePath, CHROME_PROFILES_DIR);
end;

function GenProfileHash: string;
var
  HashSource: string;
begin
  HashSource := FormatDateTime('yyyymmddhhnnsszzz', Now) + TGUID.NewGuid.ToString;
  Result := Copy(THashMD5.GetHashString(HashSource), 1, 32);
end;

function GetChromePath: string;
begin
  Result := TPath.Combine(TPath.Combine(GetExePath, CHROME_DIR), CHROME_EXE);
end;

end.
