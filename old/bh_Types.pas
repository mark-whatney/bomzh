unit uTypes;

interface

uses
  System.Generics.Collections, System.SysUtils, System.Classes,
  Winapi.Windows, Winapi.Winsock2, System.IOUtils, Vcl.Forms,
  System.Win.Registry, System.TimeSpan, System.DateUtils,
  bh_gost; // Добавляем зависимость от нового модуля

type
  // Режимы прокси-сервера
  TProxyMode = (pmAuto, pmReal, pmManual);

  // Режимы часового пояса
  TTimezoneMode = (tmAuto, tmReal, tmManual);

  // Типы прокси
  TProxyType = (ptHTTP, ptSOCKS5);

  // Переносим определения из gost.pas
  TGostProcess = record
    ProcessInfo: TProcessInformation;
    LocalPort: Integer;
  end;

  PGostProcess = ^TGostProcess;

  TGeoInfo = record
    Country: string;
    CountryCode: string;
    Region: string;
    City: string;
    Timezone: string;
    Lat: Double;
    Lon: Double;
  end;

  TProxy = class
  private
    FId: Integer;
    FName: string;
    FHost: string;
    FPort: Integer;
    FUsername: string;
    FPassword: string;
    FProxyType: TProxyType;
    // Гео-информация
    FCountry: string;
    FCity: string;
    FISP: string;
    FStatus: string;
  public
    constructor Create;
    procedure Assign(Source: TProxy);
    property Id: Integer read FId write FId;
    property Name: string read FName write FName;
    property Host: string read FHost write FHost;
    property Port: Integer read FPort write FPort;
    property Username: string read FUsername write FUsername;
    property Password: string read FPassword write FPassword;
    property ProxyType: TProxyType read FProxyType write FProxyType;
    // Гео-информация
    property Country: string read FCountry write FCountry;
    property City: string read FCity write FCity;
    property ISP: string read FISP write FISP;
    property Status: string read FStatus write FStatus;
  end;

  TProfile = class
  private
    FId: Integer;
    FHash: string;
    FProfile_Id: string;
    FProfileName: string;
    FProfileType: Integer;
    FProxyId: Integer;
    FProxyMode: TProxyMode;
    FTimezoneMode: TTimezoneMode;

    FProxyName: String;
    FProxyType: string;
    FProxyHost: string;
    FProxyPort: Integer;
    FProxyUsername: string;
    FProxyPassword: string;

    FNote: string;
    FUserAgent: string;
    FLanguage: string;
    FAcceptLanguage: string;
    FPath: string;
    FChromeProcessId: Cardinal;
    FHomePage: string;
    FTimezone: string;
    FAutoLanguage: Boolean;
    FAutoAcceptLanguage: Boolean;
    FAutoTimezone: Boolean;
    FAutoUserAgent: Boolean;
    FAutoPath: Boolean;
  public
    constructor Create;
    property Id: Integer read FId write FId;
    property Hash: string read FHash write FHash;
    property Profile_Id: string read FProfile_Id write FProfile_Id;
    property ProfileName: string read FProfileName write FProfileName;
    property ProfileType: Integer read FProfileType write FProfileType;
    property ProxyId: Integer read FProxyId write FProxyId;
    property ProxyMode: TProxyMode read FProxyMode write FProxyMode;
    property ProxyName: String read FProxyName write FProxyName;

    property ProxyHost: string read FProxyHost write FProxyHost;
    property ProxyPort: Integer read FProxyPort write FProxyPort;
    property ProxyUsername: string read FProxyUsername write FProxyUsername;
    property ProxyPassword: string read FProxyPassword write FProxyPassword;
    property ProxyType: string read FProxyType write FProxyType;
    property Note: string read FNote write FNote;
    property UserAgent: string read FUserAgent write FUserAgent;
    property Language: string read FLanguage write FLanguage;
    property AcceptLanguage: string read FAcceptLanguage write FAcceptLanguage;
    property Path: string read FPath write FPath;
    property ChromeProcessId: Cardinal read FChromeProcessId write FChromeProcessId;
    property HomePage: string read FHomePage write FHomePage;
    property Timezone: string read FTimezone write FTimezone;
    property TimezoneMode: TTimezoneMode read FTimezoneMode write FTimezoneMode;
    property AutoLanguage: Boolean read FAutoLanguage write FAutoLanguage;
    property AutoAcceptLanguage: Boolean read FAutoAcceptLanguage write FAutoAcceptLanguage;
    property AutoTimezone: Boolean read FAutoTimezone write FAutoTimezone;
    property AutoUserAgent: Boolean read FAutoUserAgent write FAutoUserAgent;
    property AutoPath: Boolean read FAutoPath write FAutoPath;

    procedure Assign(Source: TProfile);
  end;

  TTimerProc = reference to procedure;

  TMyTimer = class(TThread)
  private
    FInterval: Cardinal;
    FOnTimer: TTimerProc;
    FEnabled: Boolean;
    procedure SetEnabled(const Value: Boolean);
  protected
    procedure Execute; override;
  public
    constructor Create;
    destructor Destroy; override;

    procedure Start;
    procedure Stop;

    property Interval: Cardinal read FInterval write FInterval;
    property OnTimer: TTimerProc read FOnTimer write FOnTimer;
    property Enabled: Boolean read FEnabled write SetEnabled;
  end;

  // Функции для работы с типом прокси
function ProxyTypeToStr(ProxyType: TProxyType): string;
function StrToProxyType(const S: string): TProxyType;

implementation

constructor TProxy.Create;
begin
  inherited;
  FId := 0;
  FName := '';
  FHost := '';
  FPort := 0;
  FUsername := '';
  FPassword := '';
  FProxyType := ptHTTP; // По умолчанию HTTP
end;

constructor TProfile.Create;
begin
  inherited;
  FProxyMode := pmManual; // Инициализируем значением перечисления
  FId := 0;
  FHash := '';
  FProfile_Id := '';
  FProfileName := '';
  FProfileType := 0;
  FProxyId := 0;
  FProxyName := '';
  FProxyType := '';
  FProxyHost := '';
  FProxyPort := 0;
  FProxyUsername := '';
  FProxyPassword := '';
  FNote := '';
  FUserAgent := '';
  FLanguage := '';
  FAcceptLanguage := '';
  FPath := '';
  FChromeProcessId := 0;
  FHomePage := '';
  FTimezone := '';
  FAutoLanguage := False;
  FAutoAcceptLanguage := False;
  FAutoTimezone := False;
  FAutoUserAgent := False;
  FAutoPath := False;
  FTimezoneMode := tmAuto;
end;

{ TMyTimer }

constructor TMyTimer.Create;
begin
  inherited Create(True); // Создаем приостановленным
  FInterval := 1000; // 1 секунда по умолчанию
  FEnabled := False;
end;

destructor TMyTimer.Destroy;
begin
  Stop;
  inherited;
end;

procedure TMyTimer.Execute;
begin
  while not Terminated do
  begin
    if FEnabled and Assigned(FOnTimer) then
      Synchronize(
        procedure
        begin
          FOnTimer();
        end);
    Sleep(FInterval);
  end;
end;

procedure TMyTimer.SetEnabled(const Value: Boolean);
begin
  FEnabled := Value;
end;

procedure TMyTimer.Start;
begin
  FEnabled := True;
  Resume;
end;

procedure TMyTimer.Stop;
begin
  FEnabled := False;
  Suspend;
end;

function ProxyTypeToStr(ProxyType: TProxyType): string;
begin
  case ProxyType of
    ptHTTP:
      Result := 'http';
    ptSOCKS5:
      Result := 'socks5';
  else
    Result := 'http'; // По умолчанию
  end;
end;

function StrToProxyType(const S: string): TProxyType;
begin
  if CompareText(S, 'socks5') = 0 then
    Result := ptSOCKS5
  else
    Result := ptHTTP;
end;

procedure TProfile.Assign(Source: TProfile);
begin
  if not Assigned(Source) then
    Exit;

  Self.Id := Source.Id;
  Self.Hash := Source.Hash;
  Self.Profile_Id := Source.Profile_Id;
  Self.ProfileName := Source.ProfileName;
  Self.ProfileType := Source.ProfileType;
  Self.ProxyId := Source.ProxyId;
  Self.ProxyMode := Source.ProxyMode;
  Self.ProxyName := Source.ProxyName;
  Self.ProxyHost := Source.ProxyHost;
  Self.ProxyPort := Source.ProxyPort;
  Self.ProxyUsername := Source.ProxyUsername;
  Self.ProxyPassword := Source.ProxyPassword;
  Self.ProxyType := Source.ProxyType;
  Self.Note := Source.Note;
  Self.UserAgent := Source.UserAgent;
  Self.Language := Source.Language;
  Self.AcceptLanguage := Source.AcceptLanguage;
  Self.Path := Source.Path;
  Self.ChromeProcessId := Source.ChromeProcessId;
  Self.HomePage := Source.HomePage;
  Self.Timezone := Source.Timezone;
  Self.AutoLanguage := Source.AutoLanguage;
  Self.AutoAcceptLanguage := Source.AutoAcceptLanguage;
  Self.AutoTimezone := Source.AutoTimezone;
  Self.AutoUserAgent := Source.AutoUserAgent;
  Self.AutoPath := Source.AutoPath;
  Self.TimezoneMode := Source.TimezoneMode;
end;

procedure TProxy.Assign(Source: TProxy);
begin
  if not Assigned(Source) then
    Exit;

  Self.Id := Source.Id;
  Self.Name := Source.Name;
  Self.Host := Source.Host;
  Self.Port := Source.Port;
  Self.Username := Source.Username;
  Self.Password := Source.Password;
  Self.ProxyType := Source.ProxyType;
  
  // Копируем гео-информацию
  Self.Country := Source.Country;
  Self.City := Source.City;
  Self.ISP := Source.ISP;
  Self.Status := Source.Status;
end;

end.
