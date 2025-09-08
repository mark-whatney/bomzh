unit bh_AutoMode;

interface

uses
  // System
  System.SysUtils, System.Classes, System.Generics.Collections,
  System.StrUtils, System.Math, System.Types,

  // User modules
  bh_Types, bh_DataModule, bh_array;

// Функция для получения прокси в автоматическом режиме
function GetAutoModeProxy: TProxy;
// Функция для определения языка по ID прокси
function GetAutoModeLanguage(const ProxyId: Integer): string;
// Функция для определения часового пояса по ID прокси
function GetAutoModeTimeZone(const ProxyId: Integer): string;
// --- Функция для генерации Accept-Language ---
// Принимает только основной язык, остальное определяется константами
function GetAutoModeAcceptLanguage(const PrimaryLangCode: string): string;

implementation

const
  PROXY_STATUS_GOOD = 'Good'; // Статус рабочего прокси
  PROXY_STATUS_BAD = 'Bad'; // Статус нерабочего прокси
  // --- Константы, определяющие логику генерации Accept-Language (Короткие имена) ---
  DEF_LANG_2 = ''; // Второй язык по умолчанию
  DEF_LANG_3 = ''; // Третий язык по умолчанию
  CHANCE_LANG_2 = 0.8; // Шанс включения второго языка
  CHANCE_LANG_3 = 0.5; // Шанс включения третьего языка
  CHANCE_WILDCARD = 0.2; // Шанс включения *
  Q_BASE_MIN = 0.85;
  Q_BASE_MAX = 0.95; // Диапазон q для базового варианта основного языка
  Q_ENG_FALLBACK_MIN = 0.7;
  Q_ENG_FALLBACK_MAX = 0.85; // Диапазон q для англ. (если основной не англ.)
  Q_LANG2_MIN = 0.7;
  Q_LANG2_MAX = 0.8; // Диапазон q для второго языка
  Q_LANG2_BASE_MIN = 0.6;
  Q_LANG2_BASE_MAX = 0.7; // Диапазон q для базы второго языка
  Q_LANG3_MIN = 0.5;
  Q_LANG3_MAX = 0.65; // Диапазон q для третьего языка
  Q_WILD_MIN = 0.3;
  Q_WILD_MAX = 0.5; // Диапазон q для *

function GetAutoModeProxy: TProxy;
var
  UsageProxyDict: TDictionary<Integer, Integer>;
  MinUsageCount: Integer;
  AvailableProxyList: TList<Integer>;
  Profile: TProfile;
  Proxy: TProxy;
  ProxyId: Integer;
begin
  Result := nil;
  ProxyId := 0;

  // Если список прокси пуст, выходим
  if MyDataModule.ProxyList.Count = 0 then
    Exit;

  // Создаем словарь для подсчета использования прокси
  UsageProxyDict := TDictionary<Integer, Integer>.Create;
  AvailableProxyList := TList<Integer>.Create;
  try
    // Инициализируем счетчики использования для всех прокси
    for Proxy in MyDataModule.ProxyList do
      UsageProxyDict.Add(Proxy.ID, 0);

    // Подсчитываем количество профилей для каждого прокси
    for Profile in MyDataModule.ProfileList do
    begin
      if (Profile.ProxyId > 0) and UsageProxyDict.ContainsKey(Profile.ProxyId) then
        UsageProxyDict[Profile.ProxyId] := UsageProxyDict[Profile.ProxyId] + 1;
    end;

    // Находим минимальное количество использований среди рабочих прокси
    MinUsageCount := High(Integer);
    for Proxy in MyDataModule.ProxyList do
    begin
      if (Proxy.Status = PROXY_STATUS_GOOD) and (UsageProxyDict[Proxy.ID] < MinUsageCount) then
      begin
        MinUsageCount := UsageProxyDict[Proxy.ID];
      end;
    end;

    // Собираем все рабочие прокси с минимальным использованием
    for Proxy in MyDataModule.ProxyList do
    begin
      if (Proxy.Status = PROXY_STATUS_GOOD) and (UsageProxyDict[Proxy.ID] = MinUsageCount) then
      begin
        AvailableProxyList.Add(Proxy.ID);
      end;
    end;

    // Выбираем случайный прокси из доступных с минимальным использованием
    if AvailableProxyList.Count > 0 then
    begin
      ProxyId := AvailableProxyList[Random(AvailableProxyList.Count)];
    end;

    // Получаем объект прокси по ID
    if ProxyId > 0 then
      Result := MyDataModule.GetProxyById(ProxyId);

  finally
    UsageProxyDict.Free;
    AvailableProxyList.Free;
  end;
end;

// ██       █████  ███    ██  ██████  ██    ██  █████   ██████  ███████
// ██      ██   ██ ████   ██ ██       ██    ██ ██   ██ ██       ██
// ██      ███████ ██ ██  ██ ██   ███ ██    ██ ███████ ██   ███ █████
// ██      ██   ██ ██  ██ ██ ██    ██ ██    ██ ██   ██ ██    ██ ██
// ███████ ██   ██ ██   ████  ██████   ██████  ██   ██  ██████  ███████

function GetAutoModeLanguage(const ProxyId: Integer): string;
var
  Proxy: TProxy;
  I: Integer;
  CountryName: string;
begin
  Result := 'en'; // Английский по умолчанию

  Proxy := MyDataModule.GetProxyById(ProxyId);
  if not Assigned(Proxy) then
    Exit;

  CountryName := Trim(Proxy.Country); // Получаем название страны из прокси
  if CountryName = '' then
    Exit;

  // Ищем страну в COUNTRY_INFOS по полному названию
  for I := Low(COUNTRY_INFOS) to High(COUNTRY_INFOS) do
  begin
    // Сравниваем названия стран (регистронезависимо)
    if SameText(COUNTRY_INFOS[I].CountryName, CountryName) then
    begin
      // Нашли совпадение - берем язык для этой страны
      Result := COUNTRY_INFOS[I].LanguageCode;
      Break;
    end;
  end;
  // Если совпадений не найдено, остается Result = 'en'
end;

function GetAutoModeTimeZone(const ProxyId: Integer): string;
var
  Proxy: TProxy;
begin
  // Значение по умолчанию - GMT
  Result := 'Etc/GMT';

  // Получаем прокси по ID
  Proxy := MyDataModule.GetProxyById(ProxyId);
  if not Assigned(Proxy) then
    Exit;

  // Получаем часовой пояс прокси
  if Proxy.TimeZone <> '' then
    Result := Proxy.TimeZone;
end;

// --- Вспомогательные функции ---

// Убираем inline
function GetBaseLangCode(const LangCode: string): string;
var
  Parts: TStringDynArray;
begin
  Parts := SplitString(LangCode, '-');
  if Length(Parts) > 0 then
    Result := Parts[0].ToLower
  else
    Result := LangCode.ToLower;
end;

// Убираем inline
function RandomQStr(MinQ, MaxQ: Double): string;
var
  Q: Double;
  FS: TFormatSettings; // Добавляем настройки форматирования
begin
  // Получаем инвариантные настройки (где разделитель - точка)
  FS := TFormatSettings.Invariant;
  Q := MinQ + Random * (MaxQ - MinQ);
  // Используем настройки при форматировании
  Result := ';q=' + FormatFloat('0.0', Q, FS);
end;

/// █████   ██████  ██████ ███████ ██████  ████████       ██       █████  ███    ██  ██████
// ██   ██ ██      ██      ██      ██   ██    ██          ██      ██   ██ ████   ██ ██
// ███████ ██      ██      █████   ██████     ██    █████ ██      ███████ ██ ██  ██ ██   ███
// ██   ██ ██      ██      ██      ██         ██          ██      ██   ██ ██  ██ ██ ██    ██
// ██   ██  ██████  ██████ ███████ ██         ██          ███████ ██   ██ ██   ████  ██████

{ AcceptLanguage begin }

function GetAutoModeAcceptLanguage(const PrimaryLangCode: string): string;
var
  LowerLangCode: string;
  FullCode: string;
  ResultList: TStringList;
  CountryCode: string;
begin
  // 1. Определяем FullCode (ll-CC), предполагая, что на вход всегда базовый код
  LowerLangCode := Trim(LowerCase(PrimaryLangCode));
  if LowerLangCode = '' then LowerLangCode := 'en';

  CountryCode := GetCountryCodeByLanguageCode(LowerLangCode);

  // Формируем FullCode на основе результата функции
  if CountryCode <> '' then
    FullCode := LowerLangCode + '-' + CountryCode
  else
    // Если функция не нашла точного совпадения, используем fallback ll-LL
    FullCode := LowerLangCode + '-' + UpperCase(LowerLangCode);

  // 2. Формируем заголовок
  ResultList := TStringList.Create;
  try
    // Добавляем полный код (ll-CC)
    ResultList.Add(FullCode);

    // Добавляем базовый код (ll)
    ResultList.Add(LowerLangCode);

    // Добавляем английский (en-US, en), если основной не английский
    if LowerLangCode <> 'en' then
    begin
      ResultList.Add('en-US');
      ResultList.Add('en');
    end;

    // Собираем результат
    Result := ResultList.CommaText;
  finally
    ResultList.Free;
  end;
end;

{ AcceptLanguage end }

initialization

Randomize;

end.
