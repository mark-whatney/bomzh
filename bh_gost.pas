unit bh_gost;

interface

uses
  System.SysUtils, System.Classes, System.IOUtils,
  Winapi.Windows, Winapi.Winsock2, Vcl.Forms;

type
  // Состояния соединения GOST-прокси
  TGostState = (gsDisconnected, gsConnecting, gsConnected, gsError);

  // Информация о процессе GOST
  TGostProcess = record
    ProcessInfo: TProcessInformation;
    LocalPort: Integer;
  end;

  // Основная структура для работы с GOST прокси
  TGost = record
    PortListen: Integer;

    TypeForward: String;
    HostForward: String;
    PortForward: Integer;

    Username: string;
    Password: string;
    State: TGostState;
    LastError: string;
    Path: string;
    Process: TGostProcess;

    // Приватные методы
  private
    function GetFreePort(StartPort, EndPort: Integer): Integer;
    function GetRandomPort(StartPort, EndPort: Integer): Integer;
    procedure StopGostProxy(var Process: TGostProcess);

    // Публичные методы
  public
    procedure Init;
    procedure Disconnect;
    function IsConnected: Boolean;
    procedure SetError(const Error: string);
    function Start: Boolean; overload;
    function Start(const Host: string; Port: Integer; const ProxyType: string = 'socks5'; 
                   const Username: string = ''; const Password: string = ''): Boolean; overload;
    procedure Stop;
  end;

implementation

{ TGost }

procedure TGost.Init;
begin
  PortListen := 0;

  TypeForward := 'socks5';
  HostForward := '';
  PortForward := 0;

  Username := '';
  Password := '';
  State := gsDisconnected;
  LastError := '';
  Path := ExtractFilePath(Application.ExeName) + 'gost.exe';
  FillChar(Process, SizeOf(TGostProcess), 0);
end;

procedure TGost.Disconnect;
begin
  // Здесь будет логика отключения
  State := gsDisconnected;
  LastError := '';
end;

function TGost.IsConnected: Boolean;
begin
  Result := State = gsConnected;
end;

procedure TGost.SetError(const Error: string);
begin
  LastError := Error;
  State := gsError;
end;

// Перенесенная функция, может понадобиться в будущем
function TGost.GetRandomPort(StartPort, EndPort: Integer): Integer;
begin
  Result := StartPort + Random(EndPort - StartPort + 1);
end;

procedure TGost.StopGostProxy(var Process: TGostProcess);
begin
  if Process.ProcessInfo.hProcess <> 0 then
  begin
    TerminateProcess(Process.ProcessInfo.hProcess, 0);
    CloseHandle(Process.ProcessInfo.hProcess);
    CloseHandle(Process.ProcessInfo.hThread);
    Process.ProcessInfo.hProcess := 0;
    Process.ProcessInfo.hThread := 0;
  end;
end;

function TGost.GetFreePort(StartPort, EndPort: Integer): Integer;
var
  Socket: TSocket;
  SockAddr: TSockAddrIn;
  Port: Integer;
  WSAData: TWSAData;
begin
  Socket := INVALID_SOCKET;
  Result := 0;
  
  // Инициализируем Winsock
  WSAStartup($0202, WSAData);
  
  try
    // Проходим через диапазон портов
    for Port := StartPort to EndPort do
    begin
      // Создаем сокет
      Socket := WSASocket(AF_INET, SOCK_STREAM, IPPROTO_TCP, nil, 0, 0);
      if Socket = INVALID_SOCKET then
        Continue;
      
      try
        // Настраиваем адрес для подключения
        FillChar(SockAddr, SizeOf(SockAddr), 0);
        SockAddr.sin_family := AF_INET;
        SockAddr.sin_port := htons(Port);
        SockAddr.sin_addr.S_addr := inet_addr(PAnsiChar('127.0.0.1'));
        
        // Пытаемся подключиться - если не удалось, значит порт свободен (никто не слушает)
        if connect(Socket, TSockAddr(SockAddr), SizeOf(SockAddr)) = SOCKET_ERROR then
        begin
          // Проверяем код ошибки - нас интересует WSAECONNREFUSED (10061)
          if WSAGetLastError = WSAECONNREFUSED then
          begin
            Result := Port;
            Break;
          end;
        end;
      finally
        // Всегда закрываем сокет после проверки
        if Socket <> INVALID_SOCKET then
        begin
          closesocket(Socket);
          Socket := INVALID_SOCKET;
        end;
      end;
    end;
  finally
    // Всегда освобождаем ресурсы Winsock
    WSACleanup;
  end;
end;

function TGost.Start: Boolean;
var
  StartInfo: TStartupInfo;
  GostParams, CommandLine: string;
  ErrorMsg: string;
  ExitCode: Cardinal;
begin
  Result := False;
  if State = gsConnected then
    Exit(True);

  if not FileExists(Path) then
  begin
    SetError('GOST proxy not found: ' + Path);
    Exit;
  end;

  if (HostForward = '') or (PortForward = 0) then
  begin
    SetError('Forward host or port not specified');
    Exit;
  end;

  try
    Randomize;

    // Ищем свободный порт для прослушивания
    try
      PortListen := GetFreePort(49152, 65535);
    except
      on E: Exception do
      begin
        SetError('Error finding free port: ' + E.Message);
        Exit;
      end;
    end;

    // Формируем параметры для GOST
    if (Username <> '') and (Password <> '') then
      GostParams := Format('-L=socks5://127.0.0.1:%d -F=%s://%s:%s@%s:%d', [PortListen, LowerCase(TypeForward), Username, Password,
        HostForward, PortForward])
    else
      GostParams := Format('-L=socks5://127.0.0.1:%d -F=%s://%s:%d', [PortListen, LowerCase(TypeForward), HostForward, PortForward]);

    // Формируем полную командную строку
    CommandLine := Format('"%s" %s', [Path, GostParams]);

    // Настраиваем структуру запуска процесса
    FillChar(StartInfo, SizeOf(StartInfo), 0);
    StartInfo.cb := SizeOf(StartInfo);
    StartInfo.dwFlags := STARTF_USESHOWWINDOW;
    StartInfo.wShowWindow := SW_HIDE; // Скрываем окно процесса

    State := gsConnecting;

    // Инициализируем структуру процесса
    FillChar(Process, SizeOf(TGostProcess), 0);
    Process.LocalPort := PortListen;

    // Запускаем GOST прокси
    if CreateProcess(nil, PChar(CommandLine), nil, nil, False, CREATE_NO_WINDOW, nil, nil, StartInfo,
      Process.ProcessInfo) then
    begin
      Sleep(500); // Даем время на запуск

      // Проверяем не завершился ли процесс с ошибкой
      if GetExitCodeProcess(Process.ProcessInfo.hProcess, ExitCode) and (ExitCode <> STILL_ACTIVE) then
      begin
        case ExitCode of
          1:
            ErrorMsg := 'Failed to start proxy';
          2:
            ErrorMsg := 'Invalid configuration';
          3:
            ErrorMsg := 'Network error';
          4:
            ErrorMsg := 'Authentication failed';
        else
          ErrorMsg := Format('Unknown error (code: %d)', [ExitCode]);
        end;
        SetError('GOST Error: ' + ErrorMsg);
        Exit;
      end;

      State := gsConnected;
      Result := True;
    end
    else
    begin
      SetError('Failed to start GOST proxy: ' + SysErrorMessage(GetLastError));
    end;

  except
    on E: Exception do
    begin
      SetError(E.Message);
      // Очищаем handles если они были созданы
      if Process.ProcessInfo.hProcess <> 0 then
      begin
        CloseHandle(Process.ProcessInfo.hProcess);
        Process.ProcessInfo.hProcess := 0;
      end;
      if Process.ProcessInfo.hThread <> 0 then
      begin
        CloseHandle(Process.ProcessInfo.hThread);
        Process.ProcessInfo.hThread := 0;
      end;
    end;
  end;
end;

function TGost.Start(const Host: string; Port: Integer; const ProxyType: string = 'socks5'; 
                     const Username: string = ''; const Password: string = ''): Boolean;
begin
  // Устанавливаем параметры
  TypeForward := ProxyType;
  HostForward := Host;
  PortForward := Port;
  Self.Username := Username;
  Self.Password := Password;

  // Вызываем основной метод запуска
  Result := Start;
end;

procedure TGost.Stop;
begin
  if State = gsDisconnected then
    Exit;

  StopGostProxy(Process);
  State := gsDisconnected;
  LastError := '';
end;

end. 