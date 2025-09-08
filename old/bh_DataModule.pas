unit uDataModule;

interface

uses
  System.SysUtils, System.Classes, System.Variants, System.IOUtils,
  System.Generics.Collections, // Для TList
  System.StrUtils, // Для работы со строками
  FireDAC.Stan.Intf, FireDAC.Stan.Option,
  FireDAC.Stan.Error, FireDAC.UI.Intf, FireDAC.Phys.Intf, FireDAC.Stan.Def,
  FireDAC.Stan.Pool, FireDAC.Stan.Async, FireDAC.Phys, FireDAC.Phys.SQLite,
  FireDAC.Phys.SQLiteDef, FireDAC.Stan.ExprFuncs, FireDAC.VCLUI.Wait,
  FireDAC.Comp.Client, Data.DB, FireDAC.Stan.Param, FireDAC.DatS,
  FireDAC.DApt.Intf, FireDAC.DApt, FireDAC.Comp.DataSet,
  FireDAC.Phys.SQLiteWrapper.Stat, Winapi.Windows, Winapi.ShellAPI,
  uTypes, // Добавляем новый модуль // Добавляем использование модуля uProfile
  System.Hash, System.TimeSpan, System.DateUtils;

type
  TMyDataModule = class(TDataModule)
    FDConnection: TFDConnection;
    qryProfiles: TFDQuery;
    FDQuery: TFDQuery;
    procedure DataModuleCreate(Sender: TObject);
  private
    FProfileList: TObjectList<TProfile>;
    FProxyList: TObjectList<TProxy>;

    function TableExists(const TableName: string): Boolean;
    function FieldExists(const TableName, FieldName: string): Boolean;
    procedure InitProxyGeoFields;
    function GenerateProfileID: string;
    procedure GetTableColumns(const ATableName: string; AColumns: TStringList);
    procedure CreateTables;
  public
    constructor Create(AOwner: TComponent); override;
    destructor Destroy; override;

    function SaveProfile(const AProfile: TProfile): Boolean;
    function DeleteProfile(const AId: Integer): Boolean;
    function UpdateProxyGeoInfo(ProxyId: Integer; const GeoInfo: TGeoInfo): Boolean;
    function GetProxiesWithoutGeoInfo: TFDQuery;
    procedure AddProxy(const Host: string; Port: Integer; const Username, Password, ProxyType: string; const GeoInfo: TGeoInfo);
    procedure UpdateProfilesTable;
    function SaveProxy(const AProxy: TProxy): Boolean;
    procedure DeleteProxy(const ID: Integer);
    procedure UpdateProxyStatus(const ID: Integer; const Status: string);
    function ProxyExists(const AId: Integer): Boolean;

    procedure LoadProfileList;
    procedure LoadProxyList;

    function UpdateProxyTestResult(AProxyId: Integer; const Status, Country, City, ISP: string): Boolean;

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
  FProfileList.Clear;

  with FDQuery do
  begin
    Close;
    SQL.Text := 'SELECT * FROM profile_table WHERE is_deleted = 0';
    Open;

    while not Eof do
    begin
      Profile := TProfile.Create;

      Profile.ID := FieldByName('id').AsInteger;
      Profile.Hash:= FieldByName('hash').AsString;
      Profile.Profile_Id := FieldByName('profile_id').AsString;
      Profile.ProfileName := FieldByName('profile_name').AsString;
      Profile.ProfileType := FieldByName('profile_type').AsInteger;
      Profile.ProxyId := FieldByName('proxy_id').AsInteger;
      Profile.ProxyMode := TProxyMode(FieldByName('proxy_mode').AsInteger);
      Profile.Note := FieldByName('note').AsString;
      Profile.UserAgent := FieldByName('user_agent').AsString;
      Profile.Language := FieldByName('language').AsString;
      Profile.AcceptLanguage := FieldByName('accept_language').AsString;
      Profile.Path := FieldByName('path').AsString;
      Profile.ChromeProcessId := FieldByName('chrome_id').AsLongWord;
      Profile.HomePage := FieldByName('homepage').AsString;
      Profile.Timezone := FieldByName('timezone').AsString;
      Profile.AutoLanguage := FieldByName('auto_language').AsBoolean;
      Profile.AutoAcceptLanguage := FieldByName('auto_accept_language').AsBoolean;
      Profile.AutoTimezone := FieldByName('auto_timezone').AsBoolean;
      Profile.AutoUserAgent := FieldByName('auto_useragent').AsBoolean;
      Profile.AutoPath := FieldByName('auto_path').AsBoolean;

      FProfileList.Add(Profile);
      Next;
    end;

    Close;
  end;
end;

procedure TMyDataModule.LoadProxyList;
var
  Proxy: TProxy;
  HasCountryField, HasCityField, HasISPField, HasStatusField: Boolean;
begin
  FProxyList.Clear;

  with FDQuery do
  begin
    Close;
    SQL.Text := 'SELECT * FROM proxy_table WHERE is_deleted = 0';
    Open;
    
    // Проверяем наличие полей для геоинформации
    HasCountryField := FindField('country') <> nil;
    HasCityField := FindField('city') <> nil;
    HasISPField := FindField('isp') <> nil;
    HasStatusField := FindField('status') <> nil;
    
    // Если не хватает каких-то полей, добавляем их
    if not (HasCountryField and HasCityField and HasISPField and HasStatusField) then
    begin
      Close;
      InitProxyGeoFields; // Добавляем отсутствующие поля
      SQL.Text := 'SELECT * FROM proxy_table WHERE is_deleted = 0';
      Open;
      
      // Проверяем наличие полей после добавления
      HasCountryField := FindField('country') <> nil;
      HasCityField := FindField('city') <> nil;
      HasISPField := FindField('isp') <> nil;
      HasStatusField := FindField('status') <> nil;
    end;

    while not Eof do
    begin
      Proxy := TProxy.Create;

      Proxy.ID := FieldByName('id').AsInteger;
      Proxy.Name := FieldByName('name').AsString;
      Proxy.Host := FieldByName('host').AsString;
      Proxy.Port := FieldByName('port').AsInteger;
      Proxy.Username := FieldByName('username').AsString;
      Proxy.Password := FieldByName('password').AsString;
      Proxy.ProxyType := StrToProxyType(FieldByName('proxy_type').AsString);
      
      // Загружаем статус и геоинформацию, если поля доступны
      if HasStatusField and not FieldByName('status').IsNull then
        Proxy.Status := FieldByName('status').AsString;
        
      if HasCountryField and not FieldByName('country').IsNull then
        Proxy.Country := FieldByName('country').AsString;
        
      if HasCityField and not FieldByName('city').IsNull then
        Proxy.City := FieldByName('city').AsString;
        
      if HasISPField and not FieldByName('isp').IsNull then
        Proxy.ISP := FieldByName('isp').AsString;

      FProxyList.Add(Proxy);
      Next;
    end;

    Close;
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

  FDQuery.Connection := FDConnection;

  try
    FDConnection.Connected := True;
    CreateTables;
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

function TMyDataModule.TableExists(const TableName: string): Boolean;
var
  Query: TFDQuery;
begin
  Result := False;
  Query := TFDQuery.Create(nil);
  try
    Query.Connection := FDConnection;
    Query.SQL.Text := 'SELECT COUNT(*) FROM sqlite_master WHERE type=''table'' AND name=:name';
    Query.ParamByName('name').AsString := TableName;
    Query.Open;
    Result := Query.Fields[0].AsInteger > 0;
  finally
    Query.Free;
  end;
end;

function TMyDataModule.FieldExists(const TableName, FieldName: string): Boolean;
var
  Query: TFDQuery;
begin
  Result := False;
  Query := TFDQuery.Create(nil);
  try
    Query.Connection := FDConnection;
    Query.SQL.Text := 'SELECT COUNT(*) FROM pragma_table_info(:table) WHERE name=:field';
    Query.ParamByName('table').AsString := TableName;
    Query.ParamByName('field').AsString := FieldName;
    Query.Open;
    Result := Query.Fields[0].AsInteger > 0;
  finally
    Query.Free;
  end;
end;

function TMyDataModule.GenerateProfileID: string;
var
  Input: string;
  ComputerName: array [0 .. MAX_COMPUTERNAME_LENGTH] of Char;
  Size: DWORD;
begin
  // Получаем имя компьютера
  Size := MAX_COMPUTERNAME_LENGTH + 1;
  GetComputerName(ComputerName, Size);

  // Формируем входные данные для хеша
  Input := Format('%s.%d.%d.%s', [ComputerName, // Имя компьютера
    GetCurrentProcessId, // ID процесса
    GetTickCount, // Время с запуска
    FormatDateTime('yyyymmddhhnnsszzz', Now)]); // Дата/время с миллисекундами

  Result := THashMD5.GetHashString(Input).ToLower;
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
      SQL := 'INSERT INTO profile_table (profile_name, profile_type, proxy_id, proxy_mode, ' +
             'note, user_agent, language, accept_language, path, chrome_id, ' +
             'homepage, timezone, auto_language, auto_accept_language, auto_timezone, ' +
             'auto_useragent, auto_path, hash, created_at, updated_at) VALUES ' +
             '(:profile_name, :profile_type, :proxy_id, :proxy_mode, :note, ' +
             ':user_agent, :language, :accept_language, :path, :chrome_id, ' +
             ':homepage, :timezone, :auto_language, :auto_accept_language, :auto_timezone, ' +
             ':auto_useragent, :auto_path, :hash, :created_at, :updated_at)';
    end
    else
    begin
      SQL := 'UPDATE profile_table SET profile_name = :profile_name, ' +
             'profile_type = :profile_type, proxy_id = :proxy_id, proxy_mode = :proxy_mode, ' +
             'note = :note, user_agent = :user_agent, language = :language, ' +
             'accept_language = :accept_language, path = :path, chrome_id = :chrome_id, ' +
             'homepage = :homepage, timezone = :timezone, auto_language = :auto_language, ' + 
             'auto_accept_language = :auto_accept_language, auto_timezone = :auto_timezone, ' +
             'auto_useragent = :auto_useragent, auto_path = :auto_path, ' +
             'hash = :hash, updated_at = :updated_at WHERE id = :id';
    end;
    
    // Устанавливаем SQL запрос
    Query.SQL.Text := SQL;
    
    // Заполняем параметры
    with Query.Params do
    begin
      // Базовые параметры профиля
      ParamByName('profile_name').AsString := AProfile.ProfileName;
      ParamByName('profile_type').AsInteger := AProfile.ProfileType;
      
      // Устанавливаем proxy_id с учетом проверки существования
      if ActualProxyId > 0 then
        ParamByName('proxy_id').AsInteger := ActualProxyId
      else
      begin
        // Явно указываем тип данных перед установкой NULL
        ParamByName('proxy_id').DataType := ftInteger;
        ParamByName('proxy_id').Clear; // Устанавливаем NULL для proxy_id
      end;
      
      ParamByName('proxy_mode').AsInteger := Ord(AProfile.ProxyMode);
      ParamByName('note').AsString := AProfile.Note;
      ParamByName('user_agent').AsString := AProfile.UserAgent;
      ParamByName('language').AsString := AProfile.Language;
      ParamByName('accept_language').AsString := AProfile.AcceptLanguage;
      ParamByName('path').AsString := AProfile.Path;
      ParamByName('chrome_id').AsInteger := AProfile.ChromeProcessId;
      ParamByName('homepage').AsString := AProfile.HomePage;
      ParamByName('timezone').AsString := AProfile.Timezone;
      
      // Автоматические настройки
      ParamByName('auto_language').AsBoolean := AProfile.AutoLanguage;
      ParamByName('auto_accept_language').AsBoolean := AProfile.AutoAcceptLanguage;
      ParamByName('auto_timezone').AsBoolean := AProfile.AutoTimezone;
      ParamByName('auto_useragent').AsBoolean := AProfile.AutoUserAgent;
      ParamByName('auto_path').AsBoolean := AProfile.AutoPath;
      
      // Хэш и даты
      ParamByName('hash').AsString := AProfile.Hash;
      ParamByName('updated_at').AsDateTime := CurrentTime;
      
      // Для нового профиля - дата создания
      if AProfile.ID = 0 then
        ParamByName('created_at').AsDateTime := CurrentTime
      else
        ParamByName('id').AsInteger := AProfile.ID;
    end;
    
    // Выполняем запрос
    Query.ExecSQL;
    Result := True;
    
    // Получаем ID нового профиля
    if AProfile.ID = 0 then
      AProfile.ID := FDConnection.GetLastAutoGenValue('profile_table');
      
  finally
    Query.Free;
  end;
end;

function TMyDataModule.SaveProxy(const AProxy: TProxy): Boolean;
const
  FIELDS = 'name, proxy_type, host, port, username, password, is_deleted, created_at, updated_at';
  PARAMS = ':name, :proxy_type, :host, :port, :username, :password, 0, :created_at, :updated_at';
  UPDATES = 'name = :name, proxy_type = :proxy_type, host = :host, port = :port, ' +
           'username = :username, password = :password, updated_at = :updated_at';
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
      Query.SQL.Text := 'INSERT INTO proxy_table (' + FIELDS + ') VALUES (' + PARAMS + ')'
    else
      Query.SQL.Text := 'UPDATE proxy_table SET ' + UPDATES + ' WHERE id = :id';
    
    // Заполняем параметры
    with Query.Params do
    begin
      ParamByName('name').AsString := AProxy.Name;
      ParamByName('proxy_type').AsString := ProxyTypeToStr(AProxy.ProxyType);
      ParamByName('host').AsString := AProxy.Host;
      ParamByName('port').AsInteger := AProxy.Port;
      ParamByName('username').AsString := AProxy.Username;
      ParamByName('password').AsString := AProxy.Password;
      ParamByName('updated_at').AsDateTime := CurrentTime;
      
      if AProxy.ID = 0 then
        ParamByName('created_at').AsDateTime := CurrentTime;
      
      if AProxy.ID > 0 then
        ParamByName('id').AsInteger := AProxy.ID;
    end;
    
    Query.ExecSQL;
    
    if AProxy.ID = 0 then
      AProxy.ID := FDConnection.GetLastAutoGenValue('proxy_table');
      
    Result := True;
  finally
    Query.Free;
  end;
end;

function TMyDataModule.DeleteProfile(const AId: Integer): Boolean;
begin
  FDConnection.ExecSQL(
    'UPDATE profile_table SET is_deleted = 1, deleted_at = :deleted_at WHERE id = :id',
    [Now, AId]
  );
  Result := True;
end;

procedure TMyDataModule.CreateTables;
begin
  // Создаем таблицу профилей
  FDConnection.ExecSQL(
    'CREATE TABLE IF NOT EXISTS profile_table (' +
    'id INTEGER PRIMARY KEY AUTOINCREMENT, ' +
    'hash TEXT UNIQUE, ' +
    'profile_id TEXT UNIQUE, ' +
    'profile_name TEXT NOT NULL, ' +
    'profile_type INTEGER DEFAULT 0, ' +
    'proxy_id INTEGER, ' +
    'proxy_mode INTEGER DEFAULT 0, ' +  // Добавляем новое поле proxy_mode
    'note TEXT, ' +
    'user_agent TEXT, ' +
    'language TEXT, ' +
    'accept_language TEXT, ' +
    'path TEXT, ' +
    'chrome_id INTEGER DEFAULT 0, ' +
    'homepage TEXT, ' +
    'timezone TEXT DEFAULT "Europe/London", ' +
    'auto_language BOOLEAN DEFAULT 1, ' +
    'auto_accept_language BOOLEAN DEFAULT 1, ' +
    'auto_timezone BOOLEAN DEFAULT 1, ' +
    'auto_useragent BOOLEAN DEFAULT 1, ' +
    'auto_path BOOLEAN DEFAULT 1, ' +
    'is_deleted BOOLEAN DEFAULT 0, ' +     // Флаг удаления
    'created_at DATETIME, ' +              // Дата создания (без DEFAULT)
    'updated_at DATETIME, ' +              // Дата обновления (без DEFAULT)
    'deleted_at DATETIME, ' +              // Дата удаления
    'FOREIGN KEY(proxy_id) REFERENCES proxy_table(id) ON DELETE SET NULL)'
  );

  // Создаем таблицу прокси
  FDConnection.ExecSQL(
    'CREATE TABLE IF NOT EXISTS proxy_table (' +
    'id INTEGER PRIMARY KEY AUTOINCREMENT, ' +
    'name TEXT, ' +
    'proxy_type TEXT, ' +
    'host TEXT NOT NULL, ' +
    'port INTEGER, ' +
    'username TEXT, ' +
    'password TEXT, ' +
    'country TEXT, ' +
    'city TEXT, ' +
    'isp TEXT, ' +
    'status TEXT, ' +
    'is_deleted BOOLEAN DEFAULT 0, ' +     // Флаг удаления
    'created_at DATETIME, ' +              // Дата создания (без DEFAULT)
    'updated_at DATETIME, ' +              // Дата обновления (без DEFAULT)
    'deleted_at DATETIME)'                 // Дата удаления
  );

  // Индексы
  FDConnection.ExecSQL('CREATE INDEX IF NOT EXISTS idx_profile_table_id ON profile_table(profile_id)');
  FDConnection.ExecSQL('CREATE INDEX IF NOT EXISTS idx_profile_table_proxy_id ON profile_table(proxy_id)');
  FDConnection.ExecSQL('CREATE INDEX IF NOT EXISTS idx_proxy_table_host ON proxy_table(host)');
  FDConnection.ExecSQL('CREATE INDEX IF NOT EXISTS idx_profile_deleted ON profile_table(is_deleted)');
  FDConnection.ExecSQL('CREATE INDEX IF NOT EXISTS idx_proxy_deleted ON proxy_table(is_deleted)');

  // Проверяем наличие поля proxy_mode в таблице профилей
  if not FieldExists('profile_table', 'proxy_mode') then
  begin
    // Добавляем поле, если его нет
    FDConnection.ExecSQL('ALTER TABLE profile_table ADD COLUMN proxy_mode INTEGER DEFAULT 0');
  end;
end;

procedure TMyDataModule.GetTableColumns(const ATableName: string; AColumns: TStringList);
var
  Query: TFDQuery;
begin
  Query := TFDQuery.Create(nil);
  try
    Query.Connection := FDConnection;
    Query.SQL.Text := 'PRAGMA table_info(' + ATableName + ')';
    Query.Open;

    while not Query.Eof do
    begin
      AColumns.Add(Query.FieldByName('name').AsString.ToLower);
      Query.Next;
    end;
  finally
    Query.Free;
  end;
end;

procedure TMyDataModule.InitProxyGeoFields;
var
  Query: TFDQuery;
begin
  Query := TFDQuery.Create(nil);
  try
    Query.Connection := FDConnection;
    
    // Проверяем и добавляем поле status если его нет
    if not FieldExists('proxy_table', 'status') then
    begin
      Query.SQL.Text := 'ALTER TABLE proxy_table ADD COLUMN status TEXT';
      Query.ExecSQL;
    end;
    
    // Проверяем и добавляем поле country если его нет
    if not FieldExists('proxy_table', 'country') then
    begin
      Query.SQL.Text := 'ALTER TABLE proxy_table ADD COLUMN country TEXT';
      Query.ExecSQL;
    end;
    
    // Проверяем и добавляем поле city если его нет
    if not FieldExists('proxy_table', 'city') then
    begin
      Query.SQL.Text := 'ALTER TABLE proxy_table ADD COLUMN city TEXT';
      Query.ExecSQL;
    end;
    
    // Проверяем и добавляем поле isp если его нет
    if not FieldExists('proxy_table', 'isp') then
    begin
      Query.SQL.Text := 'ALTER TABLE proxy_table ADD COLUMN isp TEXT';
      Query.ExecSQL;
    end;
  finally
    Query.Free;
  end;
end;

function TMyDataModule.UpdateProxyGeoInfo(ProxyId: Integer; const GeoInfo: TGeoInfo): Boolean;
var
  SQL: string;
  HasTimezoneField, HasCountryField, HasCityField: Boolean;
  Query: TFDQuery;
begin
  Result := False;
  
  if ProxyId <= 0 then
    Exit;
    
  // Проверяем существует ли таблица
  if not TableExists('proxy_table') then
    Exit;
    
  // Проверяем, существуют ли столбцы для геоинформации, если нет - добавляем их
  InitProxyGeoFields;
  
  Query := TFDQuery.Create(nil);
  try
    Query.Connection := FDConnection;
    
    // Проверяем наличие полей после инициализации
    Query.SQL.Text := 'PRAGMA table_info(proxy_table)';
    Query.Open;
    
    HasTimezoneField := False;
    HasCountryField := False;
    HasCityField := False;
    
    while not Query.Eof do
    begin
      if CompareText(Query.FieldByName('name').AsString, 'timezone') = 0 then
        HasTimezoneField := True
      else if CompareText(Query.FieldByName('name').AsString, 'country') = 0 then
        HasCountryField := True
      else if CompareText(Query.FieldByName('name').AsString, 'city') = 0 then
        HasCityField := True;
        
      Query.Next;
    end;
    
    Query.Close;
    
    // Формируем SQL запрос в зависимости от доступных полей
    SQL := 'UPDATE proxy_table SET ';
    
    if HasTimezoneField then
      SQL := SQL + 'timezone = :timezone';
    
    if HasCountryField then
    begin
      if HasTimezoneField then
        SQL := SQL + ', ';
      SQL := SQL + 'country = :country';
    end;
    
    if HasCityField then
    begin
      if HasTimezoneField or HasCountryField then
        SQL := SQL + ', ';
      SQL := SQL + 'city = :city';
    end;
    
    SQL := SQL + ' WHERE id = :id';
    
    // Выполняем запрос
    Query.SQL.Text := SQL;
    Query.ParamByName('id').AsInteger := ProxyId;
    
    if HasTimezoneField then
      Query.ParamByName('timezone').AsString := GeoInfo.Timezone;
      
    if HasCountryField then
      Query.ParamByName('country').AsString := GeoInfo.Country;
      
    if HasCityField then
      Query.ParamByName('city').AsString := GeoInfo.City;
    
    Query.ExecSQL;
    Result := Query.RowsAffected > 0;
    
    // Обновляем геоинформацию в списке
    if Result then
    begin
      for var Proxy in ProxyList do
      begin
        if Proxy.Id = ProxyId then
        begin
          Proxy.Country := GeoInfo.Country;
          Proxy.City := GeoInfo.City;
          Break;
        end;
      end;
    end;
  finally
    Query.Free;
  end;
end;

function TMyDataModule.GetProxiesWithoutGeoInfo: TFDQuery;
begin
  Result := TFDQuery.Create(nil);
  Result.Connection := FDConnection;
  Result.SQL.Text := 'SELECT id, host FROM proxy_table ' + 
                     'WHERE country IS NULL OR city IS NULL OR isp IS NULL';
  Result.Open;
end;

procedure TMyDataModule.AddProxy(const Host: string; Port: Integer; const Username, Password, ProxyType: string; const GeoInfo: TGeoInfo);
begin
  FDConnection.ExecSQL(
    'INSERT INTO proxy_table (host, port, username, password, proxy_type, country, city, isp) ' +
    'VALUES (:host, :port, :username, :password, :type, :country, :city, :isp)',
    [
      Host, 
      Port, 
      Username, 
      Password, 
      ProxyType, 
      GeoInfo.Country, 
      GeoInfo.City, 
      '' // ISP - пустой, так как в GeoInfo нет этого поля
    ]
  );
end;

procedure TMyDataModule.UpdateProfilesTable;
begin
  FDConnection.ExecSQL('ALTER TABLE profiles ADD COLUMN auto_language BOOLEAN DEFAULT 1;' +
    'ALTER TABLE profiles ADD COLUMN auto_accept_language BOOLEAN DEFAULT 1;' +
    'ALTER TABLE profiles ADD COLUMN auto_timezone BOOLEAN DEFAULT 1;' + 'ALTER TABLE profiles ADD COLUMN auto_useragent BOOLEAN DEFAULT 1;'
    + 'ALTER TABLE profiles ADD COLUMN auto_path BOOLEAN DEFAULT 1;');
end;

procedure TMyDataModule.DeleteProxy(const ID: Integer);
begin
  FDConnection.ExecSQL(
    'UPDATE proxy_table SET is_deleted = 1, deleted_at = :deleted_at WHERE id = :id',
    [Now, ID]
  );
end;

procedure TMyDataModule.UpdateProxyStatus(const ID: Integer; const Status: string);
begin
  FDConnection.ExecSQL('UPDATE proxy_table SET status = :status WHERE id = :id', [Status, ID]);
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
    Query.SQL.Text := 'SELECT COUNT(*) FROM proxy_table WHERE id = :id AND is_deleted = 0';
    Query.ParamByName('id').AsInteger := AId;
    Query.Open;
    Result := Query.Fields[0].AsInteger > 0;
  finally
    Query.Free;
  end;
end;

function TMyDataModule.UpdateProxyTestResult(AProxyId: Integer; const Status, Country, City, ISP: string): Boolean;
var
  Query: TFDQuery;
  SQL: string;
  HasCountryField, HasCityField, HasISPField, HasStatusField: Boolean;
begin
  Result := False;
  
  if AProxyId <= 0 then
    Exit;
    
  Query := TFDQuery.Create(nil);
  try
    Query.Connection := FDConnection;
    
    // Проверяем существует ли таблица
    if not TableExists('proxy_table') then
      Exit;
      
    // Проверяем, существуют ли столбцы для геоинформации, если нет - добавляем их
    InitProxyGeoFields;
    
    // Проверяем наличие полей после инициализации
    Query.SQL.Text := 'PRAGMA table_info(proxy_table)';
    Query.Open;
    
    HasCountryField := False;
    HasCityField := False;
    HasISPField := False;
    HasStatusField := False;
    
    while not Query.Eof do
    begin
      if CompareText(Query.FieldByName('name').AsString, 'country') = 0 then
        HasCountryField := True
      else if CompareText(Query.FieldByName('name').AsString, 'city') = 0 then
        HasCityField := True
      else if CompareText(Query.FieldByName('name').AsString, 'isp') = 0 then
        HasISPField := True
      else if CompareText(Query.FieldByName('name').AsString, 'status') = 0 then
        HasStatusField := True;
        
      Query.Next;
    end;
    
    Query.Close;
    
    // Формируем SQL запрос в зависимости от доступных полей
    SQL := 'UPDATE proxy_table SET ';
    
    if HasStatusField then
      SQL := SQL + 'status = :status';
    
    if HasCountryField then
    begin
      if HasStatusField then
        SQL := SQL + ', ';
      SQL := SQL + 'country = :country';
    end;
    
    if HasCityField then
    begin
      if HasStatusField or HasCountryField then
        SQL := SQL + ', ';
      SQL := SQL + 'city = :city';
    end;
    
    if HasISPField then
    begin
      if HasStatusField or HasCountryField or HasCityField then
        SQL := SQL + ', ';
      SQL := SQL + 'isp = :isp';
    end;
    
    SQL := SQL + ', updated_at = :updated_at WHERE id = :id';
    
    // Выполняем запрос
    Query.SQL.Text := SQL;
    Query.ParamByName('id').AsInteger := AProxyId;
    Query.ParamByName('updated_at').AsDateTime := Now;
    
    if HasStatusField then
      Query.ParamByName('status').AsString := Status;
      
    if HasCountryField then
      Query.ParamByName('country').AsString := Country;
      
    if HasCityField then
      Query.ParamByName('city').AsString := City;
      
    if HasISPField then
      Query.ParamByName('isp').AsString := ISP;
    
    Query.ExecSQL;
    Result := Query.RowsAffected > 0;
    
    // Обновляем прокси в списке
    if Result then
    begin
      for var Proxy in ProxyList do
      begin
        if Proxy.Id = AProxyId then
        begin
          Proxy.Status := Status;
          Proxy.Country := Country;
          Proxy.City := City;
          Proxy.ISP := ISP;
          Break;
        end;
      end;
    end;
  finally
    Query.Free;
  end;
end;

end.
