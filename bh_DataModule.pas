unit bh_DataModule;

interface

uses
  // System
  System.SysUtils, System.Classes, System.Variants, System.IOUtils,
  System.Generics.Collections, System.StrUtils, System.Hash,
  System.TimeSpan, System.DateUtils,
  
  // WinAPI
  Winapi.Windows, Winapi.ShellAPI,
  
  // FireDAC
  FireDAC.Stan.Intf, FireDAC.Stan.Option, FireDAC.Stan.Error,
  FireDAC.Stan.Def, FireDAC.Stan.Pool, FireDAC.Stan.Async,
  FireDAC.Phys.Intf, FireDAC.Phys, FireDAC.Phys.SQLite,
  FireDAC.Phys.SQLiteDef, FireDAC.Stan.ExprFuncs,
  FireDAC.VCLUI.Wait, FireDAC.Comp.Client, FireDAC.Stan.Param,
  FireDAC.DatS, FireDAC.DApt.Intf, FireDAC.DApt,
  FireDAC.Comp.DataSet, FireDAC.Phys.SQLiteWrapper.Stat,
  
  // Data
  Data.DB,
  
  // User modules
  bh_Types, FireDAC.UI.Intf, bh_DBConsts;

type
  TMyDataModule = class(TDataModule)
    FDConnection: TFDConnection;
    qryProfiles: TFDQuery;
    FDQuery: TFDQuery;
    procedure DataModuleCreate(Sender: TObject);
  private
    FProfileList: TObjectList<TProfile>;
    FProxyList: TObjectList<TProxy>;

    procedure LoadProxyList;
    procedure LoadProfileList;
    procedure LoadDataBase;
    procedure EnsureDatabaseSchema;
    procedure EnsureTableExistsAndHasColumns(const ATableName: string; const ARequiredColumns: TDictionary<string, string>; const ACreationSQL: string);
  public
    constructor Create(AOwner: TComponent); override;
    destructor Destroy; override;

    function SaveProxy(const AProxy: TProxy): Boolean;
    function SaveProfile(const AProfile: TProfile): Boolean;

    function DeleteProfile(const AId: Integer): Boolean;

    procedure DeleteProxy(const ID: Integer);
    function ProxyExists(const AId: Integer): Boolean;

    function GetProxyById(const AId: Integer): TProxy;
    function GetProfileById(const AId: Integer): TProfile;

    property ProfileList: TObjectList<TProfile> read FProfileList;
    property ProxyList: TObjectList<TProxy> read FProxyList;
  end;

var
  MyDataModule: TMyDataModule;

implementation

{%CLASSGROUP 'Vcl.Controls.TControl'}
{$R *.dfm}

procedure TMyDataModule.LoadProfileList;
var
  Profile: TProfile;
begin
  // Больше не загружаем список прокси здесь, так как LoadDataBase будет загружать оба списка
  // в правильном порядке
  
  // Очищаем и загружаем список профилей
  FProfileList.Clear;

  with FDQuery do
  begin
    Close;
    SQL.Text := 'SELECT * FROM ' + TABLE_PROFILES + ' WHERE ' + FIELD_IS_DELETED + ' = 0';
    Open;

    while not Eof do
    begin
      Profile := TProfile.Create;

      Profile.ID := FieldByName(FIELD_ID).AsInteger;
      Profile.Hash:= FieldByName(PROFILE_FIELD_HASH).AsString;
      Profile.Profile_Id := FieldByName(PROFILE_FIELD_PROFILE_ID).AsString;
      Profile.ProfileName := FieldByName(PROFILE_FIELD_PROFILE_NAME).AsString;
      Profile.ProfileType := FieldByName(PROFILE_FIELD_PROFILE_TYPE).AsInteger;
      Profile.ProxyId := FieldByName(PROFILE_FIELD_PROXY_ID).AsInteger;
      Profile.ProxyMode := TProxyMode(FieldByName(PROFILE_FIELD_PROXY_MODE).AsInteger);
      Profile.LanguageMode:= TLanguageMode(FieldByName(PROFILE_FIELD_LANGUAGE_MODE).AsInteger);
      Profile.Note := FieldByName(PROFILE_FIELD_NOTE).AsString;
      Profile.UserAgent := FieldByName(PROFILE_FIELD_USER_AGENT).AsString;
      Profile.Language := FieldByName(PROFILE_FIELD_LANGUAGE).AsString;
      Profile.AcceptLanguageMode := TAcceptLanguageMode(FieldByName(PROFILE_FIELD_ACCEPT_LANGUAGE_MODE).AsInteger);
      Profile.AcceptLanguage := FieldByName(PROFILE_FIELD_ACCEPT_LANGUAGE).AsString;
      Profile.Path := FieldByName(PROFILE_FIELD_PATH).AsString;
      Profile.ChromeProcessId := FieldByName(PROFILE_FIELD_CHROME_ID).AsLongWord;
      Profile.HomePage := FieldByName(PROFILE_FIELD_HOMEPAGE).AsString;
      Profile.Timezone := FieldByName(PROFILE_FIELD_TIMEZONE).AsString;
      Profile.AutoTimezone := FieldByName(PROFILE_FIELD_AUTO_TIMEZONE).AsBoolean;
      Profile.AutoUserAgent := FieldByName(PROFILE_FIELD_AUTO_USER_AGENT).AsBoolean;
      Profile.AutoPath := FieldByName(PROFILE_FIELD_AUTO_PATH).AsBoolean;

      // Загружаем информацию о прокси, если он есть
      if Profile.ProxyId > 0 then
      begin
        Profile.Proxy := GetProxyById(Profile.ProxyId);
      end;

      FProfileList.Add(Profile);
      Next;
    end;

    Close;
  end;
end;

procedure TMyDataModule.LoadProxyList;
var
  Query: TFDQuery;
  Proxy: TProxy;
begin
  // Очищаем текущий список
  ProxyList.Clear;
  
  Query := TFDQuery.Create(nil);
  try
    Query.Connection := FDConnection;
    Query.SQL.Text := 'SELECT * FROM ' + TABLE_PROXIES + ' WHERE ' + FIELD_IS_DELETED + ' = 0 ORDER BY ' + FIELD_ID;
    Query.Open;
    
    while not Query.Eof do
    begin
      Proxy := TProxy.Create;
      try
        Proxy.Id := Query.FieldByName(FIELD_ID).AsInteger;
        Proxy.Name := Query.FieldByName(PROXY_FIELD_NAME).AsString;
        Proxy.Host := Query.FieldByName(PROXY_FIELD_HOST).AsString;
        Proxy.Port := Query.FieldByName(PROXY_FIELD_PORT).AsInteger;
        Proxy.Username := Query.FieldByName(PROXY_FIELD_USERNAME).AsString;
        Proxy.Password := Query.FieldByName(PROXY_FIELD_PASSWORD).AsString;
        Proxy.ProxyType := StrToProxyType(Query.FieldByName(PROXY_FIELD_PROXY_TYPE).AsString);
        Proxy.Status := Query.FieldByName(PROXY_FIELD_STATUS).AsString;
        Proxy.Country := Query.FieldByName(PROXY_FIELD_COUNTRY).AsString;
        Proxy.City := Query.FieldByName(PROXY_FIELD_CITY).AsString;
        Proxy.TimeZone := Query.FieldByName(PROXY_FIELD_TIMEZONE).AsString;
        Proxy.Geo := Query.FieldByName(PROXY_FIELD_GEO).AsString;
        Proxy.IsDeleted := Query.FieldByName(FIELD_IS_DELETED).AsBoolean;
        Proxy.CreatedAt := Query.FieldByName(FIELD_CREATED_AT).AsDateTime;
        Proxy.UpdatedAt := Query.FieldByName(FIELD_UPDATED_AT).AsDateTime;
        Proxy.DeletedAt := Query.FieldByName(FIELD_DELETED_AT).AsDateTime;
        
        ProxyList.Add(Proxy);
      except
        Proxy.Free;
        raise;
      end;
      Query.Next;
    end;
  finally
    Query.Free;
  end;
end;

procedure TMyDataModule.DataModuleCreate(Sender: TObject);
var
  DBPath: string;
begin
  DBPath := ExtractFilePath(ParamStr(0)) + 'bomzh.bh';

  FDConnection.Params.Database := DBPath;
  FDConnection.Params.DriverID := 'SQLite';
  FDConnection.LoginPrompt := False;

  // <<< Добавляем параметры для улучшения параллелизма и явного указания режима доступа >>>
  FDConnection.Params.Values['JournalMode'] := 'WAL'; // Write-Ahead Logging для лучшей конкурентности
  FDConnection.Params.Values['LockingMode'] := 'Normal'; // Стандартный режим для совместного доступа
  // <<< Конец добавления >>>

  FDQuery.Connection := FDConnection;

  try
    FDConnection.Connected := True;
    EnsureDatabaseSchema;
    
    // Загружаем данные при запуске
    LoadDataBase;
  except
    on E: Exception do
      raise Exception.Create('Error connecting to database: ' + E.Message);
  end;
end;

constructor TMyDataModule.Create(AOwner: TComponent);
begin
  inherited;
  FProfileList := TObjectList<TProfile>.Create(True);
  FProxyList := TObjectList<TProxy>.Create(True);
end;

destructor TMyDataModule.Destroy;
begin
  FProfileList.Free;
  FProxyList.Free;
  inherited;
end;

function TMyDataModule.SaveProfile(const AProfile: TProfile): Boolean;
var
  Query: TFDQuery;
  CurrentTime: TDateTime;
  ProfileHash: string;
  SQL: string;
  ActualProxyId: Integer;
begin
  Result := False;
  Query := TFDQuery.Create(nil);
  try
    Query.Connection := FDConnection;
    CurrentTime := Now;
    
    // Проверяем proxy_id перед сохранением
    ActualProxyId := AProfile.ProxyId;
    if (ActualProxyId > 0) and not ProxyExists(ActualProxyId) then
      ActualProxyId := 0; // Если прокси не существует, устанавливаем NULL
    
    // Определяем SQL в зависимости от операции
    if AProfile.ID = 0 then
    begin
      SQL := 'INSERT INTO ' + TABLE_PROFILES + ' (' +
             PROFILE_FIELD_PROFILE_NAME + ', ' + PROFILE_FIELD_PROFILE_TYPE + ', ' + PROFILE_FIELD_PROXY_ID + ', ' + PROFILE_FIELD_PROXY_MODE + ', ' +
             PROFILE_FIELD_LANGUAGE_MODE + ', ' + PROFILE_FIELD_NOTE + ', ' + PROFILE_FIELD_USER_AGENT + ', ' + PROFILE_FIELD_LANGUAGE + ', ' +
             PROFILE_FIELD_ACCEPT_LANGUAGE_MODE + ', ' + PROFILE_FIELD_ACCEPT_LANGUAGE + ', ' + PROFILE_FIELD_PATH + ', ' + PROFILE_FIELD_CHROME_ID + ', ' + PROFILE_FIELD_HOMEPAGE + ', ' +
             PROFILE_FIELD_TIMEZONE + ', ' + PROFILE_FIELD_AUTO_TIMEZONE + ', ' + PROFILE_FIELD_AUTO_USER_AGENT + ', ' + PROFILE_FIELD_AUTO_PATH + ', ' +
             PROFILE_FIELD_HASH + ', ' + FIELD_CREATED_AT + ', ' + FIELD_UPDATED_AT + ') VALUES (' +
             ':' + PROFILE_FIELD_PROFILE_NAME + ', :' + PROFILE_FIELD_PROFILE_TYPE + ', :' + PROFILE_FIELD_PROXY_ID + ', :' + PROFILE_FIELD_PROXY_MODE + ', ' +
             ':' + PROFILE_FIELD_LANGUAGE_MODE + ', :' + PROFILE_FIELD_NOTE + ', :' + PROFILE_FIELD_USER_AGENT + ', :' + PROFILE_FIELD_LANGUAGE + ', ' +
             ':' + PROFILE_FIELD_ACCEPT_LANGUAGE_MODE + ', :' + PROFILE_FIELD_ACCEPT_LANGUAGE + ', :' + PROFILE_FIELD_PATH + ', :' + PROFILE_FIELD_CHROME_ID + ', :' + PROFILE_FIELD_HOMEPAGE + ', ' +
             ':' + PROFILE_FIELD_TIMEZONE + ', :' + PROFILE_FIELD_AUTO_TIMEZONE + ', :' + PROFILE_FIELD_AUTO_USER_AGENT + ', :' + PROFILE_FIELD_AUTO_PATH + ', ' +
             ':' + PROFILE_FIELD_HASH + ', :' + FIELD_CREATED_AT + ', :' + FIELD_UPDATED_AT + ')';
    end
    else
    begin
      SQL := 'UPDATE ' + TABLE_PROFILES + ' SET ' +
             PROFILE_FIELD_PROFILE_NAME + ' = :' + PROFILE_FIELD_PROFILE_NAME + ', ' +
             PROFILE_FIELD_PROFILE_TYPE + ' = :' + PROFILE_FIELD_PROFILE_TYPE + ', ' +
             PROFILE_FIELD_PROXY_ID + ' = :' + PROFILE_FIELD_PROXY_ID + ', ' +
             PROFILE_FIELD_PROXY_MODE + ' = :' + PROFILE_FIELD_PROXY_MODE + ', ' +
             PROFILE_FIELD_LANGUAGE_MODE + ' = :' + PROFILE_FIELD_LANGUAGE_MODE + ', ' +
             PROFILE_FIELD_NOTE + ' = :' + PROFILE_FIELD_NOTE + ', ' +
             PROFILE_FIELD_USER_AGENT + ' = :' + PROFILE_FIELD_USER_AGENT + ', ' +
             PROFILE_FIELD_LANGUAGE + ' = :' + PROFILE_FIELD_LANGUAGE + ', ' +
             PROFILE_FIELD_ACCEPT_LANGUAGE_MODE + ' = :' + PROFILE_FIELD_ACCEPT_LANGUAGE_MODE + ', ' +
             PROFILE_FIELD_ACCEPT_LANGUAGE + ' = :' + PROFILE_FIELD_ACCEPT_LANGUAGE + ', ' +
             PROFILE_FIELD_PATH + ' = :' + PROFILE_FIELD_PATH + ', ' +
             PROFILE_FIELD_CHROME_ID + ' = :' + PROFILE_FIELD_CHROME_ID + ', ' +
             PROFILE_FIELD_HOMEPAGE + ' = :' + PROFILE_FIELD_HOMEPAGE + ', ' +
             PROFILE_FIELD_TIMEZONE + ' = :' + PROFILE_FIELD_TIMEZONE + ', ' +
             PROFILE_FIELD_AUTO_TIMEZONE + ' = :' + PROFILE_FIELD_AUTO_TIMEZONE + ', ' +
             PROFILE_FIELD_AUTO_USER_AGENT + ' = :' + PROFILE_FIELD_AUTO_USER_AGENT + ', ' +
             PROFILE_FIELD_AUTO_PATH + ' = :' + PROFILE_FIELD_AUTO_PATH + ', ' +
             PROFILE_FIELD_HASH + ' = :' + PROFILE_FIELD_HASH + ', ' +
             FIELD_UPDATED_AT + ' = :' + FIELD_UPDATED_AT + ' WHERE ' + FIELD_ID + ' = :' + FIELD_ID;
    end;
    
    // Устанавливаем SQL запрос
    Query.SQL.Text := SQL;
    
    // Заполняем параметры
    with Query.Params do
    begin
      // Базовые параметры профиля
      ParamByName(PROFILE_FIELD_PROFILE_NAME).AsString := AProfile.ProfileName;
      ParamByName(PROFILE_FIELD_PROFILE_TYPE).AsInteger := AProfile.ProfileType;
      
      // Устанавливаем proxy_id с учетом проверки существования
      if ActualProxyId > 0 then
        ParamByName(PROFILE_FIELD_PROXY_ID).AsInteger := ActualProxyId
      else
      begin
        // Явно указываем тип данных перед установкой NULL
        ParamByName(PROFILE_FIELD_PROXY_ID).DataType := ftInteger;
        ParamByName(PROFILE_FIELD_PROXY_ID).Clear; // Устанавливаем NULL для proxy_id
      end;
      
      ParamByName(PROFILE_FIELD_PROXY_MODE).AsInteger := Ord(AProfile.ProxyMode);
      ParamByName(PROFILE_FIELD_LANGUAGE_MODE).AsInteger := Ord(AProfile.LanguageMode);
      ParamByName(PROFILE_FIELD_NOTE).AsString := AProfile.Note;
      ParamByName(PROFILE_FIELD_USER_AGENT).AsString := AProfile.UserAgent;
      ParamByName(PROFILE_FIELD_LANGUAGE).AsString := AProfile.Language;
      ParamByName(PROFILE_FIELD_ACCEPT_LANGUAGE_MODE).AsInteger := Integer(AProfile.AcceptLanguageMode);
      ParamByName(PROFILE_FIELD_ACCEPT_LANGUAGE).AsString := AProfile.AcceptLanguage;
      ParamByName(PROFILE_FIELD_PATH).AsString := AProfile.Path;
      ParamByName(PROFILE_FIELD_CHROME_ID).AsInteger := AProfile.ChromeProcessId;
      ParamByName(PROFILE_FIELD_HOMEPAGE).AsString := AProfile.HomePage;
      ParamByName(PROFILE_FIELD_TIMEZONE).AsString := AProfile.Timezone;
      
      // Автоматические настройки
      ParamByName(PROFILE_FIELD_AUTO_TIMEZONE).AsBoolean := AProfile.AutoTimezone;
      ParamByName(PROFILE_FIELD_AUTO_USER_AGENT).AsBoolean := AProfile.AutoUserAgent;
      ParamByName(PROFILE_FIELD_AUTO_PATH).AsBoolean := AProfile.AutoPath;
      
      // Хэш и даты
      ParamByName(PROFILE_FIELD_HASH).AsString := AProfile.Hash;
      ParamByName(FIELD_UPDATED_AT).AsDateTime := CurrentTime;
      
      // Для нового профиля - дата создания
      if AProfile.ID = 0 then
        ParamByName(FIELD_CREATED_AT).AsDateTime := CurrentTime
      else
        ParamByName(FIELD_ID).AsInteger := AProfile.ID;
    end;
    
    // Выполняем запрос
    Query.ExecSQL;
    Result := True;
    
    // Получаем ID нового профиля
    if AProfile.ID = 0 then
      AProfile.ID := FDConnection.GetLastAutoGenValue(TABLE_PROFILES);
      
    // Обновляем списки после сохранения
    LoadDataBase;
  finally
    Query.Free;
  end;
end;

function TMyDataModule.SaveProxy(const AProxy: TProxy): Boolean;
const
  FIELDS = PROXY_FIELD_NAME + ', ' + PROXY_FIELD_PROXY_TYPE + ', ' + PROXY_FIELD_HOST + ', ' + PROXY_FIELD_PORT + ', ' +
           PROXY_FIELD_USERNAME + ', ' + PROXY_FIELD_PASSWORD + ', ' + PROXY_FIELD_STATUS + ', ' + PROXY_FIELD_COUNTRY + ', ' +
           PROXY_FIELD_CITY + ', ' + PROXY_FIELD_TIMEZONE + ', ' + PROXY_FIELD_GEO + ', ' + FIELD_IS_DELETED + ', ' +
           FIELD_CREATED_AT + ', ' + FIELD_UPDATED_AT;
  PARAMS = ':' + PROXY_FIELD_NAME + ', :' + PROXY_FIELD_PROXY_TYPE + ', :' + PROXY_FIELD_HOST + ', :' + PROXY_FIELD_PORT + ', ' +
           ':' + PROXY_FIELD_USERNAME + ', :' + PROXY_FIELD_PASSWORD + ', :' + PROXY_FIELD_STATUS + ', :' + PROXY_FIELD_COUNTRY + ', ' +
           ':' + PROXY_FIELD_CITY + ', :' + PROXY_FIELD_TIMEZONE + ', :' + PROXY_FIELD_GEO + ', 0, ' + // is_deleted = 0
           ':' + FIELD_CREATED_AT + ', :' + FIELD_UPDATED_AT;
  UPDATES = PROXY_FIELD_NAME + ' = :' + PROXY_FIELD_NAME + ', ' + PROXY_FIELD_PROXY_TYPE + ' = :' + PROXY_FIELD_PROXY_TYPE + ', ' +
            PROXY_FIELD_HOST + ' = :' + PROXY_FIELD_HOST + ', ' + PROXY_FIELD_PORT + ' = :' + PROXY_FIELD_PORT + ', ' +
            PROXY_FIELD_USERNAME + ' = :' + PROXY_FIELD_USERNAME + ', ' + PROXY_FIELD_PASSWORD + ' = :' + PROXY_FIELD_PASSWORD + ', ' +
            PROXY_FIELD_STATUS + ' = :' + PROXY_FIELD_STATUS + ', ' + PROXY_FIELD_COUNTRY + ' = :' + PROXY_FIELD_COUNTRY + ', ' +
            PROXY_FIELD_CITY + ' = :' + PROXY_FIELD_CITY + ', ' + PROXY_FIELD_TIMEZONE + ' = :' + PROXY_FIELD_TIMEZONE + ', ' +
            PROXY_FIELD_GEO + ' = :' + PROXY_FIELD_GEO + ', ' + FIELD_UPDATED_AT + ' = :' + FIELD_UPDATED_AT;
var
  Query: TFDQuery;
  CurrentTime: TDateTime;
begin
  Result := False;
  Query := TFDQuery.Create(nil);
  try
    Query.Connection := FDConnection;
    CurrentTime := Now; // Текущая дата и время
    
    if AProxy.ID = 0 then
      Query.SQL.Text := 'INSERT INTO ' + TABLE_PROXIES + ' (' + FIELDS + ') VALUES (' + PARAMS + ')'
    else
      Query.SQL.Text := 'UPDATE ' + TABLE_PROXIES + ' SET ' + UPDATES + ' WHERE ' + FIELD_ID + ' = :' + FIELD_ID;
    
    // Заполняем параметры
    with Query.Params do
    begin
      ParamByName(PROXY_FIELD_NAME).AsString := AProxy.Name;
      ParamByName(PROXY_FIELD_PROXY_TYPE).AsString := ProxyTypeToStr(AProxy.ProxyType);
      ParamByName(PROXY_FIELD_HOST).AsString := AProxy.Host;
      ParamByName(PROXY_FIELD_PORT).AsInteger := AProxy.Port;
      ParamByName(PROXY_FIELD_USERNAME).AsString := AProxy.Username;
      ParamByName(PROXY_FIELD_PASSWORD).AsString := AProxy.Password;
      ParamByName(PROXY_FIELD_STATUS).AsString := AProxy.Status;
      ParamByName(PROXY_FIELD_COUNTRY).AsString := AProxy.Country;
      ParamByName(PROXY_FIELD_CITY).AsString := AProxy.City;
      ParamByName(PROXY_FIELD_TIMEZONE).AsString := AProxy.TimeZone;
      ParamByName(PROXY_FIELD_GEO).AsString := AProxy.Geo;
      ParamByName(FIELD_UPDATED_AT).AsDateTime := CurrentTime;
      
      if AProxy.ID = 0 then
        ParamByName(FIELD_CREATED_AT).AsDateTime := CurrentTime;
      
      if AProxy.ID > 0 then
        ParamByName(FIELD_ID).AsInteger := AProxy.ID;
    end;
    
    Query.ExecSQL;
    
    if AProxy.ID = 0 then
      AProxy.ID := FDConnection.GetLastAutoGenValue(TABLE_PROXIES);
      
    Result := True;
    
    // Обновляем списки после сохранения
    LoadDataBase;
  finally
    Query.Free;
  end;
end;

function TMyDataModule.DeleteProfile(const AId: Integer): Boolean;
begin
  FDConnection.ExecSQL(
    'UPDATE ' + TABLE_PROFILES + ' SET ' + FIELD_IS_DELETED + ' = 1, ' + FIELD_DELETED_AT + ' = :' + FIELD_DELETED_AT + ' WHERE ' + FIELD_ID + ' = :' + FIELD_ID,
    [Now, AId]
  );
  Result := True;
end;

procedure TMyDataModule.DeleteProxy(const ID: Integer);
begin
  FDConnection.ExecSQL(
    'UPDATE ' + TABLE_PROXIES + ' SET ' + FIELD_IS_DELETED + ' = 1, ' + FIELD_DELETED_AT + ' = :' + FIELD_DELETED_AT + ' WHERE ' + FIELD_ID + ' = :' + FIELD_ID,
    [Now, ID]
  );
end;

function TMyDataModule.ProxyExists(const AId: Integer): Boolean;
var
  Query: TFDQuery;
begin
  Result := False;
  if AId <= 0 then
    Exit;
    
  Query := TFDQuery.Create(nil);
  try
    Query.Connection := FDConnection;
    Query.SQL.Text := 'SELECT COUNT(*) FROM ' + TABLE_PROXIES + ' WHERE ' + FIELD_ID + ' = :' + FIELD_ID +
                      ' AND ' + FIELD_IS_DELETED + ' = 0';
    Query.ParamByName(FIELD_ID).AsInteger := AId;
    Query.Open;
    Result := Query.Fields[0].AsInteger > 0;
  finally
    Query.Free;
  end;
end;

function TMyDataModule.GetProxyById(const AId: Integer): TProxy;
var
  i: Integer;
begin
  Result := nil;
  for i := 0 to FProxyList.Count - 1 do
  begin
    if FProxyList[i].Id = AId then
    begin
      Result := FProxyList[i];
      Break;
    end;
  end;
end;

function TMyDataModule.GetProfileById(const AId: Integer): TProfile;
var
  i: Integer;
begin
  Result := nil;
  for i := 0 to FProfileList.Count - 1 do
  begin
    if FProfileList[i].ID = AId then
    begin
      Result := FProfileList[i];
      Break;
    end;
  end;
end;

procedure TMyDataModule.LoadDataBase;
begin
  // Загружаем списки прокси и профилей
  LoadProxyList;
  LoadProfileList;
end;

// Процедура для проверки и обновления/создания схемы базы данных при запуске
procedure TMyDataModule.EnsureDatabaseSchema;
var
  RequiredProxyColumns: TDictionary<string, string>; // Словарь: Имя колонки -> SQL определение для proxy_table
  RequiredProfileColumns: TDictionary<string, string>; // Словарь: Имя колонки -> SQL определение для profile_table
  ProxyCreationSQL: string; // SQL запрос для создания таблицы proxy_table
  ProfileCreationSQL: string; // SQL запрос для создания таблицы profile_table
begin
  // Определяем SQL для создания таблицы прокси (если она не существует)
  ProxyCreationSQL :=
    'CREATE TABLE IF NOT EXISTS ' + TABLE_PROXIES + ' (' +
    FIELD_ID + ' INTEGER PRIMARY KEY AUTOINCREMENT, ' +
    PROXY_FIELD_NAME + ' TEXT, ' +
    PROXY_FIELD_PROXY_TYPE + ' TEXT, ' +
    PROXY_FIELD_HOST + ' TEXT NOT NULL, ' +
    PROXY_FIELD_PORT + ' INTEGER, ' +
    PROXY_FIELD_USERNAME + ' TEXT, ' +
    PROXY_FIELD_PASSWORD + ' TEXT, ' +
    PROXY_FIELD_STATUS + ' TEXT, ' +
    PROXY_FIELD_COUNTRY + ' TEXT, ' +
    PROXY_FIELD_CITY + ' TEXT, ' +
    PROXY_FIELD_TIMEZONE + ' TEXT, ' +
    PROXY_FIELD_GEO + ' TEXT, ' +
    FIELD_IS_DELETED + ' BOOLEAN DEFAULT 0, ' +
    FIELD_CREATED_AT + ' DATETIME, ' +
    FIELD_UPDATED_AT + ' DATETIME, ' +
    FIELD_DELETED_AT + ' DATETIME)';

  // Определяем необходимые колонки и их определения для таблицы прокси
  RequiredProxyColumns := TDictionary<string, string>.Create;
  try
    RequiredProxyColumns.Add(FIELD_ID, FIELD_ID + ' INTEGER PRIMARY KEY AUTOINCREMENT');
    RequiredProxyColumns.Add(PROXY_FIELD_NAME, PROXY_FIELD_NAME + ' TEXT');
    RequiredProxyColumns.Add(PROXY_FIELD_PROXY_TYPE, PROXY_FIELD_PROXY_TYPE + ' TEXT');
    RequiredProxyColumns.Add(PROXY_FIELD_HOST, PROXY_FIELD_HOST + ' TEXT NOT NULL');
    RequiredProxyColumns.Add(PROXY_FIELD_PORT, PROXY_FIELD_PORT + ' INTEGER');
    RequiredProxyColumns.Add(PROXY_FIELD_USERNAME, PROXY_FIELD_USERNAME + ' TEXT');
    RequiredProxyColumns.Add(PROXY_FIELD_PASSWORD, PROXY_FIELD_PASSWORD + ' TEXT');
    RequiredProxyColumns.Add(PROXY_FIELD_STATUS, PROXY_FIELD_STATUS + ' TEXT');
    RequiredProxyColumns.Add(PROXY_FIELD_COUNTRY, PROXY_FIELD_COUNTRY + ' TEXT');
    RequiredProxyColumns.Add(PROXY_FIELD_CITY, PROXY_FIELD_CITY + ' TEXT');
    RequiredProxyColumns.Add(PROXY_FIELD_TIMEZONE, PROXY_FIELD_TIMEZONE + ' TEXT');
    RequiredProxyColumns.Add(PROXY_FIELD_GEO, PROXY_FIELD_GEO + ' TEXT');
    RequiredProxyColumns.Add(FIELD_IS_DELETED, FIELD_IS_DELETED + ' BOOLEAN DEFAULT 0');
    RequiredProxyColumns.Add(FIELD_CREATED_AT, FIELD_CREATED_AT + ' DATETIME');
    RequiredProxyColumns.Add(FIELD_UPDATED_AT, FIELD_UPDATED_AT + ' DATETIME');
    RequiredProxyColumns.Add(FIELD_DELETED_AT, FIELD_DELETED_AT + ' DATETIME');

    EnsureTableExistsAndHasColumns(TABLE_PROXIES, RequiredProxyColumns, ProxyCreationSQL);
  finally
    RequiredProxyColumns.Free;
  end;

  // Определяем SQL для создания таблицы профилей (если она не существует)
  ProfileCreationSQL :=
    'CREATE TABLE IF NOT EXISTS ' + TABLE_PROFILES + ' (' +
    FIELD_ID + ' INTEGER PRIMARY KEY AUTOINCREMENT, ' +
    PROFILE_FIELD_HASH + ' TEXT UNIQUE, ' +
    PROFILE_FIELD_PROFILE_ID + ' TEXT UNIQUE, ' +
    PROFILE_FIELD_PROFILE_NAME + ' TEXT NOT NULL, ' +
    PROFILE_FIELD_PROFILE_TYPE + ' INTEGER DEFAULT 0, ' +
    PROFILE_FIELD_PROXY_ID + ' INTEGER, ' +
    PROFILE_FIELD_PROXY_MODE + ' INTEGER DEFAULT 0, ' +
    PROFILE_FIELD_LANGUAGE_MODE + ' INTEGER DEFAULT 0, ' +
    PROFILE_FIELD_NOTE + ' TEXT, ' +
    PROFILE_FIELD_USER_AGENT + ' TEXT, ' +
    PROFILE_FIELD_LANGUAGE + ' TEXT, ' +
    PROFILE_FIELD_ACCEPT_LANGUAGE_MODE + ' INTEGER DEFAULT 0, ' +
    PROFILE_FIELD_ACCEPT_LANGUAGE + ' TEXT, ' +
    PROFILE_FIELD_PATH + ' TEXT, ' +
    PROFILE_FIELD_CHROME_ID + ' INTEGER DEFAULT 0, ' +
    PROFILE_FIELD_HOMEPAGE + ' TEXT, ' +
    PROFILE_FIELD_TIMEZONE + ' TEXT DEFAULT "Europe/London", ' +
    PROFILE_FIELD_AUTO_TIMEZONE + ' BOOLEAN DEFAULT 1, ' +
    PROFILE_FIELD_AUTO_USER_AGENT + ' BOOLEAN DEFAULT 1, ' +
    PROFILE_FIELD_AUTO_PATH + ' BOOLEAN DEFAULT 1, ' +
    FIELD_IS_DELETED + ' BOOLEAN DEFAULT 0, ' +
    FIELD_CREATED_AT + ' DATETIME, ' +
    FIELD_UPDATED_AT + ' DATETIME, ' +
    FIELD_DELETED_AT + ' DATETIME, ' +
    'FOREIGN KEY(' + PROFILE_FIELD_PROXY_ID + ') REFERENCES ' + TABLE_PROXIES + '(' + FIELD_ID + ') ON DELETE SET NULL)';

  // Определяем необходимые колонки и их определения для таблицы профилей
  RequiredProfileColumns := TDictionary<string, string>.Create;
  try
    RequiredProfileColumns.Add(FIELD_ID, FIELD_ID + ' INTEGER PRIMARY KEY AUTOINCREMENT');
    RequiredProfileColumns.Add(PROFILE_FIELD_HASH, PROFILE_FIELD_HASH + ' TEXT UNIQUE');
    RequiredProfileColumns.Add(PROFILE_FIELD_PROFILE_ID, PROFILE_FIELD_PROFILE_ID + ' TEXT UNIQUE');
    RequiredProfileColumns.Add(PROFILE_FIELD_PROFILE_NAME, PROFILE_FIELD_PROFILE_NAME + ' TEXT NOT NULL');
    RequiredProfileColumns.Add(PROFILE_FIELD_PROFILE_TYPE, PROFILE_FIELD_PROFILE_TYPE + ' INTEGER DEFAULT 0');
    RequiredProfileColumns.Add(PROFILE_FIELD_PROXY_ID, PROFILE_FIELD_PROXY_ID + ' INTEGER');
    RequiredProfileColumns.Add(PROFILE_FIELD_PROXY_MODE, PROFILE_FIELD_PROXY_MODE + ' INTEGER DEFAULT 0');
    RequiredProfileColumns.Add(PROFILE_FIELD_LANGUAGE_MODE, PROFILE_FIELD_LANGUAGE_MODE + ' INTEGER DEFAULT 0');
    RequiredProfileColumns.Add(PROFILE_FIELD_NOTE, PROFILE_FIELD_NOTE + ' TEXT');
    RequiredProfileColumns.Add(PROFILE_FIELD_USER_AGENT, PROFILE_FIELD_USER_AGENT + ' TEXT');
    RequiredProfileColumns.Add(PROFILE_FIELD_LANGUAGE, PROFILE_FIELD_LANGUAGE + ' TEXT');
    RequiredProfileColumns.Add(PROFILE_FIELD_ACCEPT_LANGUAGE_MODE, PROFILE_FIELD_ACCEPT_LANGUAGE_MODE + ' INTEGER DEFAULT 0');
    RequiredProfileColumns.Add(PROFILE_FIELD_ACCEPT_LANGUAGE, PROFILE_FIELD_ACCEPT_LANGUAGE + ' TEXT');
    RequiredProfileColumns.Add(PROFILE_FIELD_PATH, PROFILE_FIELD_PATH + ' TEXT');
    RequiredProfileColumns.Add(PROFILE_FIELD_CHROME_ID, PROFILE_FIELD_CHROME_ID + ' INTEGER DEFAULT 0');
    RequiredProfileColumns.Add(PROFILE_FIELD_HOMEPAGE, PROFILE_FIELD_HOMEPAGE + ' TEXT');
    RequiredProfileColumns.Add(PROFILE_FIELD_TIMEZONE, PROFILE_FIELD_TIMEZONE + ' TEXT DEFAULT "Europe/London"');
    RequiredProfileColumns.Add(PROFILE_FIELD_AUTO_TIMEZONE, PROFILE_FIELD_AUTO_TIMEZONE + ' BOOLEAN DEFAULT 1');
    RequiredProfileColumns.Add(PROFILE_FIELD_AUTO_USER_AGENT, PROFILE_FIELD_AUTO_USER_AGENT + ' BOOLEAN DEFAULT 1');
    RequiredProfileColumns.Add(PROFILE_FIELD_AUTO_PATH, PROFILE_FIELD_AUTO_PATH + ' BOOLEAN DEFAULT 1');
    RequiredProfileColumns.Add(FIELD_IS_DELETED, FIELD_IS_DELETED + ' BOOLEAN DEFAULT 0');
    RequiredProfileColumns.Add(FIELD_CREATED_AT, FIELD_CREATED_AT + ' DATETIME');
    RequiredProfileColumns.Add(FIELD_UPDATED_AT, FIELD_UPDATED_AT + ' DATETIME');
    RequiredProfileColumns.Add(FIELD_DELETED_AT, FIELD_DELETED_AT + ' DATETIME');

    EnsureTableExistsAndHasColumns(TABLE_PROFILES, RequiredProfileColumns, ProfileCreationSQL);
  finally
    RequiredProfileColumns.Free;
  end;

  // Создаем индексы (IF NOT EXISTS гарантирует безопасность повторного выполнения)
  FDConnection.ExecSQL('CREATE INDEX IF NOT EXISTS idx_profile_table_id ON ' + TABLE_PROFILES + '(' + PROFILE_FIELD_PROFILE_ID + ')');
  FDConnection.ExecSQL('CREATE INDEX IF NOT EXISTS idx_profile_table_proxy_id ON ' + TABLE_PROFILES + '(' + PROFILE_FIELD_PROXY_ID + ')');
  FDConnection.ExecSQL('CREATE INDEX IF NOT EXISTS idx_proxy_table_host ON ' + TABLE_PROXIES + '(' + PROXY_FIELD_HOST + ')');
  FDConnection.ExecSQL('CREATE INDEX IF NOT EXISTS idx_profile_deleted ON ' + TABLE_PROFILES + '(' + FIELD_IS_DELETED + ')');
  FDConnection.ExecSQL('CREATE INDEX IF NOT EXISTS idx_proxy_deleted ON ' + TABLE_PROXIES + '(' + FIELD_IS_DELETED + ')');
end;

// Вспомогательная процедура: проверяет существование таблицы и добавляет недостающие колонки
procedure TMyDataModule.EnsureTableExistsAndHasColumns(const ATableName: string; const ARequiredColumns: TDictionary<string, string>; const ACreationSQL: string);
var
  ExistingColumns: TStringList; // Список имен существующих колонок (в нижнем регистре)
  Query: TFDQuery; // Временный запрос для получения информации о таблице
  ColumnPair: TPair<string, string>; // Пара (Имя колонки, SQL определение) из словаря ARequiredColumns
  ColumnName: string; // Имя требуемой колонки (в нижнем регистре)
  ColumnDefinition: string; // Полное SQL определение требуемой колонки
begin
  // 1. Гарантируем существование таблицы, выполнив CREATE TABLE IF NOT EXISTS
  FDConnection.ExecSQL(ACreationSQL); // Выполняем SQL для создания таблицы (если ее нет)

  // 2. Получаем список существующих колонок таблицы
  ExistingColumns := TStringList.Create; // Создаем список для хранения имен колонок
  Query := TFDQuery.Create(nil); // Создаем временный объект запроса
  try // Используем try-finally для гарантированного освобождения Query
    Query.Connection := FDConnection; // Устанавливаем соединение для запроса
    Query.SQL.Text := 'PRAGMA table_info(' + ATableName + ')'; // SQLite команда для получения схемы таблицы
    Query.Open; // Выполняем запрос

    while not Query.Eof do // Перебираем все строки результата (каждая строка - одна колонка)
    begin
      ExistingColumns.Add(Query.FieldByName('name').AsString.ToLower); // Добавляем имя колонки в нижнем регистре в список
      Query.Next; // Переходим к следующей строке
    end; // Конец цикла while
  finally
    Query.Free; // Освобождаем память, занятую временным запросом
  end; // Конец блока try-finally

  // 3. Проверяем каждую необходимую колонку и добавляем ее, если она отсутствует
  try // Используем try-finally для гарантированного освобождения ExistingColumns
    FDConnection.StartTransaction; // Начинаем транзакцию для атомарного добавления колонок
    try // Используем try-except для отката транзакции в случае ошибки
      for ColumnPair in ARequiredColumns do // Перебираем все необходимые колонки из словаря
      begin
        ColumnName := ColumnPair.Key.ToLower; // Получаем имя необходимой колонки в нижнем регистре
        ColumnDefinition := ColumnPair.Value; // Получаем полное SQL определение необходимой колонки

        // Проверяем, существует ли колонка с таким именем в списке существующих
        if ExistingColumns.IndexOf(ColumnName) = -1 then
        begin
          // SQLite не позволяет добавлять PRIMARY KEY через ALTER TABLE,
          // поэтому пропускаем такие колонки (они должны создаваться через CREATE TABLE)
          if Pos('PRIMARY KEY', UpperCase(ColumnDefinition)) = 0 then
          begin
            // Выполняем SQL запрос для добавления недостающей колонки
            FDConnection.ExecSQL('ALTER TABLE ' + ATableName + ' ADD COLUMN ' + ColumnDefinition);
          end; // Конец условия проверки на PRIMARY KEY
        end; // Конец условия проверки отсутствия колонки
      end; // Конец цикла for по необходимым колонкам
      FDConnection.Commit; // Если все ALTER TABLE прошли успешно, подтверждаем транзакцию
    except
      FDConnection.Rollback; // Если произошла ошибка при добавлении колонки, откатываем транзакцию
      raise; // Передаем исключение наверх для обработки
    end; // Конец блока try-except
  finally
    ExistingColumns.Free; // Освобождаем память, занятую списком существующих колонок
  end; // Конец блока try-finally
end;

end.
