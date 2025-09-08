unit bh_Types;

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

  // Режимы языка
  TLanguageMode = (lmAuto, lmReal, lmManual);

  // Режимы Accept-Language
  TAcceptLanguageMode = (almAuto, almReal, almManual);

  // Типы прокси
  TProxyType = (ptHTTP, ptSOCKS5);

  // Переносим определения из gost.pas
  TGostProcess = record
    ProcessInfo: TProcessInformation;
    LocalPort: Integer;
  end;

  PGostProcess = ^TGostProcess;

  TGeo = record
    Latitude: Double;
    Longitude: Double;
    class function FromString(const AString: string): TGeo; static;
    function ToString: string;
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
    FStatus: string;
    FCountry: string;
    FCity: string;
    FTimeZone: string;
    FGeo: string;
    FIsDeleted: Boolean;
    FCreatedAt: TDateTime;
    FUpdatedAt: TDateTime;
    FDeletedAt: TDateTime;
  public
    constructor Create;
    destructor Destroy; override;
    procedure Assign(Source: TProxy);
    property Id: Integer read FId write FId;
    property Name: string read FName write FName;
    property Host: string read FHost write FHost;
    property Port: Integer read FPort write FPort;
    property Username: string read FUsername write FUsername;
    property Password: string read FPassword write FPassword;
    property ProxyType: TProxyType read FProxyType write FProxyType;
    property Status: string read FStatus write FStatus;
    property Country: string read FCountry write FCountry;
    property City: string read FCity write FCity;
    property TimeZone: string read FTimeZone write FTimeZone;
    property Geo: string read FGeo write FGeo;
    property IsDeleted: Boolean read FIsDeleted write FIsDeleted;
    property CreatedAt: TDateTime read FCreatedAt write FCreatedAt;
    property UpdatedAt: TDateTime read FUpdatedAt write FUpdatedAt;
    property DeletedAt: TDateTime read FDeletedAt write FDeletedAt;
  end;

  // --- Новые Enum для режимов --- 
  TGeolocationMode = (gmAuto, gmReal, gmManual, gmBlocked);
  TMacAddressMode = (mamAuto, mamReal, mamManual);
  TUserAgentMode = (uamAuto, uamReal, uamManual);
  TPathMode = (pathmAuto, pathmManual);
  // Добавь сюда другие нужные режимы (Canvas, WebGL и т.д.)

  TProfile = class
  private
    FID: Integer;
    FHash: string;
    FProfile_Id: string;
    FProfileName: string;
    FProfileType: Integer;
    FProxyId: Integer;
    FProxyMode: TProxyMode;
    FTimezoneMode: TTimezoneMode;
    FNote: string;
    FUserAgent: string;
    FLanguage: string;
    FAcceptLanguage: string;
    FPath: string;
    FChromeProcessId: Cardinal;
    FHomePage: string;
    FTimezone: string;
    FLanguageMode: TLanguageMode;
    FAcceptLanguageMode: TAcceptLanguageMode;
    FAutoTimezone: Boolean;
    FAutoUserAgent: Boolean;
    FAutoPath: Boolean;
    FProxy: TProxy;

    // --- Добавленные поля --- 
    FGeolocationMode: TGeolocationMode;
    FGeolocation: string; // Строка для координат или статуса
    FOS: string;
    FCPUArch: string;
    FCPUThreads: Integer;
    FMemory: string; // Оставляем строкой? (напр. '8 GB')
    FMacAddressMode: TMacAddressMode;
    FMacAddress: string;
    FScreenResolution: string;
    FColorDepth: string;
    FPixelRatio: Double;
    FUserAgentMode: TUserAgentMode;
    FPathMode: TPathMode;
    // Добавь сюда другие нужные поля (Canvas, WebGL и т.д.)

  public
    constructor Create;
    destructor Destroy; override;
    property ID: Integer read FID write FID;
    property Hash: string read FHash write FHash;
    property Profile_Id: string read FProfile_Id write FProfile_Id;
    property ProfileName: string read FProfileName write FProfileName;
    property ProfileType: Integer read FProfileType write FProfileType;
    property ProxyId: Integer read FProxyId write FProxyId;
    property ProxyMode: TProxyMode read FProxyMode write FProxyMode;
    property Note: string read FNote write FNote;
    property UserAgent: string read FUserAgent write FUserAgent;
    property Language: string read FLanguage write FLanguage;
    property AcceptLanguage: string read FAcceptLanguage write FAcceptLanguage;
    property Path: string read FPath write FPath;
    property ChromeProcessId: Cardinal read FChromeProcessId write FChromeProcessId;
    property HomePage: string read FHomePage write FHomePage;
    property Timezone: string read FTimezone write FTimezone;
    property TimezoneMode: TTimezoneMode read FTimezoneMode write FTimezoneMode;
    property LanguageMode: TLanguageMode read FLanguageMode write FLanguageMode;
    property AcceptLanguageMode: TAcceptLanguageMode read FAcceptLanguageMode write FAcceptLanguageMode;
    property AutoTimezone: Boolean read FAutoTimezone write FAutoTimezone;
    property AutoUserAgent: Boolean read FAutoUserAgent write FAutoUserAgent;
    property AutoPath: Boolean read FAutoPath write FAutoPath;
    property Proxy: TProxy read FProxy write FProxy;

    // --- Добавленные свойства --- 
    property GeolocationMode: TGeolocationMode read FGeolocationMode write FGeolocationMode;
    property Geolocation: string read FGeolocation write FGeolocation;
    property OS: string read FOS write FOS;
    property CPUArch: string read FCPUArch write FCPUArch;
    property CPUThreads: Integer read FCPUThreads write FCPUThreads;
    property Memory: string read FMemory write FMemory;
    property MacAddressMode: TMacAddressMode read FMacAddressMode write FMacAddressMode;
    property MacAddress: string read FMacAddress write FMacAddress;
    property ScreenResolution: string read FScreenResolution write FScreenResolution;
    property ColorDepth: string read FColorDepth write FColorDepth;
    property PixelRatio: Double read FPixelRatio write FPixelRatio;
    property UserAgentMode: TUserAgentMode read FUserAgentMode write FUserAgentMode;
    property PathMode: TPathMode read FPathMode write FPathMode;
    // Добавь сюда другие нужные свойства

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
  FProxyType := ptHTTP;
  FStatus := '';
  FCountry := '';
  FCity := '';
  FTimeZone := '';
  FGeo := '';
  FIsDeleted := False;
  FCreatedAt := 0;
  FUpdatedAt := 0;
  FDeletedAt := 0;
end;

constructor TProfile.Create;
begin
  inherited;
  FProxyMode := pmManual;
  FID := 0;
  FHash := '';
  FProfile_Id := '';
  FProfileName := '';
  FProfileType := 0;
  FProxyId := 0;
  FNote := '';
  FUserAgent := '';
  FLanguage := '';
  FAcceptLanguage := '';
  FPath := '';
  FChromeProcessId := 0;
  FHomePage := '';
  FTimezone := '';
  FLanguageMode := lmAuto;
  FAcceptLanguageMode := almAuto;
  FAutoTimezone := True;
  FAutoUserAgent := True;
  FAutoPath := True;
  FProxy := nil;

  // --- Инициализация добавленных полей --- 
  FGeolocationMode := gmAuto;
  FGeolocation := '';
  FOS := '';
  FCPUArch := '';
  FCPUThreads := 0;
  FMemory := '';
  FMacAddressMode := mamAuto;
  FMacAddress := '';
  FScreenResolution := '';
  FColorDepth := '';
  FPixelRatio := 0.0;
  FUserAgentMode := uamAuto;
  FPathMode := pathmAuto;
  // Инициализируй здесь другие добавленные поля
end;

destructor TProfile.Destroy;
begin
  // Не освобождаем FProxy, так как он принадлежит другому объекту
  inherited;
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
  if not Assigned(Source) then Exit;
  Self.FID := Source.FID;
  Self.FHash := Source.FHash;
  Self.FProfile_Id := Source.FProfile_Id;
  Self.FProfileName := Source.FProfileName;
  Self.FProfileType := Source.FProfileType;
  Self.FProxyId := Source.FProxyId;
  Self.FProxyMode := Source.FProxyMode;
  Self.FTimezoneMode := Source.FTimezoneMode;
  Self.FNote := Source.FNote;
  Self.FUserAgent := Source.FUserAgent;
  Self.FLanguage := Source.FLanguage;
  Self.FAcceptLanguage := Source.FAcceptLanguage;
  Self.FPath := Source.FPath;
  Self.FChromeProcessId := Source.FChromeProcessId;
  Self.FHomePage := Source.FHomePage;
  Self.FTimezone := Source.FTimezone;
  Self.FLanguageMode := Source.FLanguageMode;
  Self.FAcceptLanguageMode := Source.FAcceptLanguageMode;
  Self.FAutoTimezone := Source.FAutoTimezone;
  Self.FAutoUserAgent := Source.FAutoUserAgent;
  Self.FAutoPath := Source.FAutoPath;
  Self.FProxy := Source.FProxy;

  // --- Копирование добавленных полей --- 
  Self.FGeolocationMode := Source.FGeolocationMode;
  Self.FGeolocation := Source.FGeolocation;
  Self.FOS := Source.FOS;
  Self.FCPUArch := Source.FCPUArch;
  Self.FCPUThreads := Source.FCPUThreads;
  Self.FMemory := Source.FMemory;
  Self.FMacAddressMode := Source.FMacAddressMode;
  Self.FMacAddress := Source.FMacAddress;
  Self.FScreenResolution := Source.FScreenResolution;
  Self.FColorDepth := Source.FColorDepth;
  Self.FPixelRatio := Source.FPixelRatio;
  Self.FUserAgentMode := Source.FUserAgentMode;
  Self.FPathMode := Source.FPathMode;
  // Скопируй здесь другие добавленные поля
end;

procedure TProxy.Assign(Source: TProxy);
begin
  Self.Id := Source.Id;
  Self.Name := Source.Name;
  Self.Host := Source.Host;
  Self.Port := Source.Port;
  Self.Username := Source.Username;
  Self.Password := Source.Password;
  Self.ProxyType := Source.ProxyType;
  Self.Status := Source.Status;
  Self.Country := Source.Country;
  Self.City := Source.City;
  Self.TimeZone := Source.TimeZone;
  Self.Geo := Source.Geo;
  Self.IsDeleted := Source.IsDeleted;
  Self.CreatedAt := Source.CreatedAt;
  Self.UpdatedAt := Source.UpdatedAt;
  Self.DeletedAt := Source.DeletedAt;
end;

destructor TProxy.Destroy;
begin
  inherited;
end;

{ TGeo }

class function TGeo.FromString(const AString: string): TGeo;
var
  Parts: TArray<string>;
  FormatSettings: TFormatSettings;
begin
  Result.Latitude := 0;
  Result.Longitude := 0;
  
  if AString = '' then
    Exit;
    
  FormatSettings := TFormatSettings.Create;
  FormatSettings.DecimalSeparator := '.';
  
  Parts := AString.Split([',']);
  if Length(Parts) = 2 then
  begin
    Result.Latitude := StrToFloatDef(Parts[0].Trim, 0, FormatSettings);
    Result.Longitude := StrToFloatDef(Parts[1].Trim, 0, FormatSettings);
  end;
end;

function TGeo.ToString: string;
begin
  Result := Format('%.6f,%.6f', [Latitude, Longitude]);
end;

end.
