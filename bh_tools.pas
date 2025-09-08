unit bh_tools;

interface

uses
  System.SysUtils, System.Hash, System.DateUtils, System.IOUtils,
  Winapi.Windows,
  bh_Types, System.TimeSpan,
  System.Classes, System.StrUtils, System.Generics.Collections,
  bh_DataModule,
  bh_utils, // Для использования функций из bh_utils
  bh_gost; // Для использования типа TGost

// Поиск главного окна Chrome для указанного ID процесса
function FindMainChromeWindow(ProcessID: DWORD): HWND;

// Активация окна Chrome с указанным ID профиля
procedure ActivateProfileWindow(ProfileId: Integer);

// Запуск браузера Chrome с указанными параметрами
function LaunchChrome(const AProfile: TProfile; const ProxyParams: string = ''): Cardinal;

// Настройка и запуск прокси для профиля
function LaunchProxy(const AProfile: TProfile): string;

// Запуск профиля (настройка прокси и запуск Chrome)
function LaunchProfile(const AProfile: TProfile): Boolean;

implementation

uses
  Vcl.Dialogs; // Для ShowMessage

// Поиск главного окна Chrome для указанного ID процесса
function FindMainChromeWindow(ProcessID: DWORD): HWND;
type
  TWindowInfo = record
    ProcessID: DWORD;
    WindowHandle: HWND;
  end;

  function EnumWindowsProc(Wnd: HWND; Data: LPARAM): BOOL; stdcall;
  var
    WndProcessID: DWORD;
    Info: ^TWindowInfo;
  begin
    Result := True;
    GetWindowThreadProcessId(Wnd, @WndProcessID);
    if WndProcessID = TWindowInfo(Pointer(Data)^).ProcessID then
    begin
      if IsWindowVisible(Wnd) then
      begin
        TWindowInfo(Pointer(Data)^).WindowHandle := Wnd;
        Result := False; // Прекращаем поиск
      end;
    end;
  end;

var
  Info: TWindowInfo;
begin
  Info.ProcessID := ProcessID;
  Info.WindowHandle := 0;
  EnumWindows(@EnumWindowsProc, LPARAM(@Info));
  Result := Info.WindowHandle;
end;

// Активация окна Chrome с указанным ID профиля
procedure ActivateProfileWindow(ProfileId: Integer);
var
  ProfileWindow: HWND;
begin
  ProfileWindow := FindMainChromeWindow(ProfileId);
  if ProfileWindow <> 0 then
  begin
    if IsIconic(ProfileWindow) then
      ShowWindow(ProfileWindow, SW_RESTORE);
    SetForegroundWindow(ProfileWindow);
  end;
end;

function LaunchChrome(const AProfile: TProfile; const ProxyParams: string = ''): Cardinal;
var
  ExtensionsPath, ProfilePath: string;
  StartupInfo: TStartupInfo;
  ProcessInfo: TProcessInformation;
  CommandLine: string;
  ChromePath: string;
  Params: TStringList;
begin
  Result := 0;

  // Создаем директорию профиля
  ForceDirectories(AProfile.Path);
  
  // Получаем пути
  ExtensionsPath := TPath.Combine(GetAppDir, 'chrome_extensions');
  ChromePath := GetChromePath;

  // Создаем список параметров
  Params := TStringList.Create;
  try
    // Базовые параметры Chrome
    Params.Add(Format('--user-data-dir="%s"', [AProfile.Path]));
    Params.Add(Format('--load-extension="%s"', [ExtensionsPath]));
    
    // Добавляем новые параметры
    Params.Add(Format('--bh-timezone="%s"', [AProfile.TimeZone])); // Добавляем часовой пояс
    
    // Параметры прокси (если есть)
    if ProxyParams <> '' then
      Params.Add(ProxyParams);
    
    // Параметры языка
    Params.Add(Format('--lang="%s"', [AProfile.Language]));
    
    // Переопределение Accept-Language (если задано)
    if AProfile.AcceptLanguage <> '' then
      Params.Add(Format('--accept-lang="%s"', [AProfile.AcceptLanguage]));
      
    // Параметры пользовательского агента (если задан)
    if AProfile.UserAgent <> '' then
      Params.Add(Format('--user-agent="%s"', [AProfile.UserAgent]));
    
    // Стандартные флаги
    Params.Add('--no-default-browser-check');
    Params.Add('--no-first-run');
    Params.Add('--enable-logging');
    Params.Add('--v=1');
    Params.Add('--disable-features=ReduceAcceptLanguage,ReduceAcceptLanguageHTTP');
    
    // Домашняя страница (если задана)
    if AProfile.HomePage <> '' then
      Params.Add(AProfile.HomePage);
    
    // Собираем командную строку без лишних кавычек
    CommandLine := Format('"%s"', [ChromePath]);
    for var i := 0 to Params.Count - 1 do
      CommandLine := CommandLine + ' ' + Params[i];
  finally
    Params.Free;
  end;

  // Запускаем Chrome
  FillChar(StartupInfo, SizeOf(StartupInfo), 0);
  StartupInfo.cb := SizeOf(StartupInfo);
  StartupInfo.dwFlags := STARTF_USESHOWWINDOW;
  StartupInfo.wShowWindow := SW_SHOWNORMAL;

  if CreateProcess(nil,
    PChar(CommandLine),
    nil,
    nil,
    False,
    CREATE_NEW_CONSOLE or NORMAL_PRIORITY_CLASS,
    nil,
    PChar(GetAppDir),
    StartupInfo,
    ProcessInfo) then
  begin
    Result := ProcessInfo.dwProcessId;
    CloseHandle(ProcessInfo.hProcess);
    CloseHandle(ProcessInfo.hThread);
  end
  else
    RaiseLastOSError;
end;

function LaunchProxy(const AProfile: TProfile): string;
var
  Gost: TGost;
begin
  Result := '';

  // Проверяем наличие прокси и его параметров
  if (AProfile.Proxy = nil) or (AProfile.Proxy.Host = '') or (AProfile.Proxy.Port <= 0) then
    Exit;

  Gost.Init;
  try
    Gost.TypeForward := LowerCase(ProxyTypeToStr(AProfile.Proxy.ProxyType));
    Gost.HostForward := AProfile.Proxy.Host;
    Gost.PortForward := AProfile.Proxy.Port;
    Gost.Username := AProfile.Proxy.Username;
    Gost.Password := AProfile.Proxy.Password;

    if Gost.Start then
    begin
      Result := Format('--proxy-server=socks5://127.0.0.1:%d', [Gost.PortListen]);
    end
    else
    begin
      raise Exception.Create('Failed to start proxy: ' + Gost.LastError);
    end;
  except
    Gost.Stop;
    raise;
  end;
end;

function LaunchProfile(const AProfile: TProfile): Boolean;
var
  ChromeProcessId: Cardinal;
  ProxyParams: string;
begin
  Result := False;

  try
    // Проверяем, не запущен ли уже профиль
    if AProfile.ChromeProcessId <> 0 then
    begin
      if IsProcessRunning(AProfile.ChromeProcessId) then
      begin
        ActivateProfileWindow(AProfile.Id);
        Result := True;
        Exit;
      end;
      // Если процесс не работает, но ChromeID остался - очищаем его
      AProfile.ChromeProcessId := 0;
    end;

    // Настраиваем прокси если есть
    ProxyParams := LaunchProxy(AProfile);
    
    // Запускаем Chrome только если прокси запущен успешно или не требуется
    if (ProxyParams <> '') or (AProfile.Proxy = nil) or (AProfile.Proxy.Host = '') or (AProfile.Proxy.Port <= 0) then
    begin
      // Запускаем Chrome
      ChromeProcessId := LaunchChrome(AProfile, ProxyParams);
      if ChromeProcessId > 0 then
      begin
        AProfile.ChromeProcessId := ChromeProcessId;
        Result := True;
      end;
    end;

  except
    on E: Exception do
    begin
      ShowMessage('Failed to launch profile: ' + E.Message);
    end;
  end;
end;

end. 