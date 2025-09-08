unit bh_array;

interface

uses
  System.Classes, // Добавляем uses для TStrings
  System.SysUtils, // Добавляем uses для Format
  System.Types,    // <<< Добавляем для TStringDynArray
  System.StrUtils, // <<< Оставляем для SplitString
  System.Generics.Defaults, System.Generics.Collections, // Добавляем Generics
  bh_Types, bh_consts;

// --- Структура для сортировки --- 
Type
  TTimeZoneSortItem = record
    DisplayText: string; // Строка для отображения
    OffsetHours: Integer;
    OffsetMinutes: Integer;
    OriginalIndex: Integer;
  end;

// --- Переносим объявления в INTERFACE --- 

type
  TCountryInfo = record // Переименовываем тип
    CountryName: string;  // Country name
    CountryCode: string;  // Country code (2 chars)
    LanguageName: string; // Language name
    LanguageCode: string; // Language code (can include region)
    TimeZoneName: string; // Time Zone Name
    GMTOffset: string;    // GMT Offset (e.g., GMT +03:00)
  end;

// --- Подпрограммы --- 
procedure LoadLanguagesToStrings(AStrings: TStrings);
procedure LoadTimezonesToStrings(AStrings: TStrings);
// Функция получения имени языка по его коду
function GetLanguageName(const ALangCode: string): string;
// Вспомогательная функция для получения базового кода языка
function GetBaseLangCode(const LangCode: string): string;
// Новая функция: Получить код страны по коду языка
function GetCountryCodeByLanguageCode(const LangCode: string): string; // <<< Добавляем объявление
// Новая функция: Получить индекс таймзоны по имени
function GetTimezoneIndexByTimeZoneName(const ATimeZoneName: string): Integer; // <<< Переименовываем
// Новая функция: Получить имя таймзоны по индексу
function GetTimeZoneNameByIndex(Index: Integer): string;
// --- 

// Переносим константу COUNTRY_INFOS в interface
const
  COUNTRY_INFOS: array[0..407] of TCountryInfo = (
    (CountryName: 'Afghanistan'; CountryCode: 'AF'; LanguageName: 'Pashto'; LanguageCode: 'ps'; TimeZoneName: 'Asia/Kabul'; GMTOffset: 'GMT +04:30'),
    (CountryName: 'Albania'; CountryCode: 'AL'; LanguageName: 'Albanian'; LanguageCode: 'sq'; TimeZoneName: 'Europe/Tirane'; GMTOffset: 'GMT +01:00'),
    (CountryName: 'Argentina'; CountryCode: 'AR'; LanguageName: 'Spanish'; LanguageCode: 'es-AR'; TimeZoneName: 'America/Argentina/Buenos_Aires'; GMTOffset: 'GMT -03:00'),
    (CountryName: 'Argentina'; CountryCode: 'AR'; LanguageName: 'Spanish'; LanguageCode: 'es-AR'; TimeZoneName: 'America/Argentina/Catamarca'; GMTOffset: 'GMT -03:00'),
    (CountryName: 'Argentina'; CountryCode: 'AR'; LanguageName: 'Spanish'; LanguageCode: 'es-AR'; TimeZoneName: 'America/Argentina/Cordoba'; GMTOffset: 'GMT -03:00'),
    (CountryName: 'Argentina'; CountryCode: 'AR'; LanguageName: 'Spanish'; LanguageCode: 'es-AR'; TimeZoneName: 'America/Argentina/Jujuy'; GMTOffset: 'GMT -03:00'),
    (CountryName: 'Argentina'; CountryCode: 'AR'; LanguageName: 'Spanish'; LanguageCode: 'es-AR'; TimeZoneName: 'America/Argentina/La_Rioja'; GMTOffset: 'GMT -03:00'),
    (CountryName: 'Argentina'; CountryCode: 'AR'; LanguageName: 'Spanish'; LanguageCode: 'es-AR'; TimeZoneName: 'America/Argentina/Mendoza'; GMTOffset: 'GMT -03:00'),
    (CountryName: 'Argentina'; CountryCode: 'AR'; LanguageName: 'Spanish'; LanguageCode: 'es-AR'; TimeZoneName: 'America/Argentina/Rio_Gallegos'; GMTOffset: 'GMT -03:00'),
    (CountryName: 'Argentina'; CountryCode: 'AR'; LanguageName: 'Spanish'; LanguageCode: 'es-AR'; TimeZoneName: 'America/Argentina/Salta'; GMTOffset: 'GMT -03:00'),
    (CountryName: 'Argentina'; CountryCode: 'AR'; LanguageName: 'Spanish'; LanguageCode: 'es-AR'; TimeZoneName: 'America/Argentina/San_Juan'; GMTOffset: 'GMT -03:00'),
    (CountryName: 'Argentina'; CountryCode: 'AR'; LanguageName: 'Spanish'; LanguageCode: 'es-AR'; TimeZoneName: 'America/Argentina/San_Luis'; GMTOffset: 'GMT -03:00'),
    (CountryName: 'Argentina'; CountryCode: 'AR'; LanguageName: 'Spanish'; LanguageCode: 'es-AR'; TimeZoneName: 'America/Argentina/Tucuman'; GMTOffset: 'GMT -03:00'),
    (CountryName: 'Argentina'; CountryCode: 'AR'; LanguageName: 'Spanish'; LanguageCode: 'es-AR'; TimeZoneName: 'America/Argentina/Ushuaia'; GMTOffset: 'GMT -03:00'),
    (CountryName: 'Armenia'; CountryCode: 'AM'; LanguageName: 'Armenian'; LanguageCode: 'hy'; TimeZoneName: 'Asia/Yerevan'; GMTOffset: 'GMT +04:00'),
    (CountryName: 'Australia'; CountryCode: 'AU'; LanguageName: 'English'; LanguageCode: 'en-AU'; TimeZoneName: 'Antarctica/Macquarie'; GMTOffset: 'GMT +11:00'),
    (CountryName: 'Australia'; CountryCode: 'AU'; LanguageName: 'English'; LanguageCode: 'en-AU'; TimeZoneName: 'Australia/Adelaide'; GMTOffset: 'GMT +10:30'),
    (CountryName: 'Australia'; CountryCode: 'AU'; LanguageName: 'English'; LanguageCode: 'en-AU'; TimeZoneName: 'Australia/Brisbane'; GMTOffset: 'GMT +10:00'),
    (CountryName: 'Australia'; CountryCode: 'AU'; LanguageName: 'English'; LanguageCode: 'en-AU'; TimeZoneName: 'Australia/Broken_Hill'; GMTOffset: 'GMT +10:30'),
    (CountryName: 'Australia'; CountryCode: 'AU'; LanguageName: 'English'; LanguageCode: 'en-AU'; TimeZoneName: 'Australia/Darwin'; GMTOffset: 'GMT +09:30'),
    (CountryName: 'Australia'; CountryCode: 'AU'; LanguageName: 'English'; LanguageCode: 'en-AU'; TimeZoneName: 'Australia/Eucla'; GMTOffset: 'GMT +08:45'),
    (CountryName: 'Australia'; CountryCode: 'AU'; LanguageName: 'English'; LanguageCode: 'en-AU'; TimeZoneName: 'Australia/Hobart'; GMTOffset: 'GMT +11:00'),
    (CountryName: 'Australia'; CountryCode: 'AU'; LanguageName: 'English'; LanguageCode: 'en-AU'; TimeZoneName: 'Australia/Lindeman'; GMTOffset: 'GMT +10:00'),
    (CountryName: 'Australia'; CountryCode: 'AU'; LanguageName: 'English'; LanguageCode: 'en-AU'; TimeZoneName: 'Australia/Lord_Howe'; GMTOffset: 'GMT +11:00'),
    (CountryName: 'Australia'; CountryCode: 'AU'; LanguageName: 'English'; LanguageCode: 'en-AU'; TimeZoneName: 'Australia/Melbourne'; GMTOffset: 'GMT +11:00'),
    (CountryName: 'Australia'; CountryCode: 'AU'; LanguageName: 'English'; LanguageCode: 'en-AU'; TimeZoneName: 'Australia/Perth'; GMTOffset: 'GMT +08:00'),
    (CountryName: 'Australia'; CountryCode: 'AU'; LanguageName: 'English'; LanguageCode: 'en-AU'; TimeZoneName: 'Australia/Sydney'; GMTOffset: 'GMT +11:00'),
    (CountryName: 'Austria'; CountryCode: 'AT'; LanguageName: 'German'; LanguageCode: 'de-AT'; TimeZoneName: 'Europe/Vienna'; GMTOffset: 'GMT +01:00'),
    (CountryName: 'Azerbaijan'; CountryCode: 'AZ'; LanguageName: 'Azerbaijani'; LanguageCode: 'az'; TimeZoneName: 'Asia/Baku'; GMTOffset: 'GMT +04:00'),
    (CountryName: 'Bangladesh'; CountryCode: 'BD'; LanguageName: 'Bengali'; LanguageCode: 'bn'; TimeZoneName: 'Asia/Dhaka'; GMTOffset: 'GMT +06:00'),
    (CountryName: 'Belarus'; CountryCode: 'BY'; LanguageName: 'Belarusian'; LanguageCode: 'be'; TimeZoneName: 'Europe/Minsk'; GMTOffset: 'GMT +03:00'),
    (CountryName: 'Belgium'; CountryCode: 'BE'; LanguageName: 'Walloon'; LanguageCode: 'wa'; TimeZoneName: 'Europe/Brussels'; GMTOffset: 'GMT +01:00'),
    (CountryName: 'Bosnia and Herzegovina'; CountryCode: 'BA'; LanguageName: 'Bosnian'; LanguageCode: 'bs'; TimeZoneName: 'Europe/Sarajevo'; GMTOffset: 'GMT +01:00'),
    (CountryName: 'Botswana'; CountryCode: 'BW'; LanguageName: 'Tswana'; LanguageCode: 'tn'; TimeZoneName: 'Africa/Gaborone'; GMTOffset: 'GMT +02:00'),
    (CountryName: 'Brazil'; CountryCode: 'BR'; LanguageName: 'Portuguese'; LanguageCode: 'pt-BR'; TimeZoneName: 'America/Araguaina'; GMTOffset: 'GMT -03:00'),
    (CountryName: 'Brazil'; CountryCode: 'BR'; LanguageName: 'Portuguese'; LanguageCode: 'pt-BR'; TimeZoneName: 'America/Bahia'; GMTOffset: 'GMT -03:00'),
    (CountryName: 'Brazil'; CountryCode: 'BR'; LanguageName: 'Portuguese'; LanguageCode: 'pt-BR'; TimeZoneName: 'America/Belem'; GMTOffset: 'GMT -03:00'),
    (CountryName: 'Brazil'; CountryCode: 'BR'; LanguageName: 'Portuguese'; LanguageCode: 'pt-BR'; TimeZoneName: 'America/Boa_Vista'; GMTOffset: 'GMT -04:00'),
    (CountryName: 'Brazil'; CountryCode: 'BR'; LanguageName: 'Portuguese'; LanguageCode: 'pt-BR'; TimeZoneName: 'America/Campo_Grande'; GMTOffset: 'GMT -04:00'),
    (CountryName: 'Brazil'; CountryCode: 'BR'; LanguageName: 'Portuguese'; LanguageCode: 'pt-BR'; TimeZoneName: 'America/Cuiaba'; GMTOffset: 'GMT -04:00'),
    (CountryName: 'Brazil'; CountryCode: 'BR'; LanguageName: 'Portuguese'; LanguageCode: 'pt-BR'; TimeZoneName: 'America/Eirunepe'; GMTOffset: 'GMT -05:00'),
    (CountryName: 'Brazil'; CountryCode: 'BR'; LanguageName: 'Portuguese'; LanguageCode: 'pt-BR'; TimeZoneName: 'America/Fortaleza'; GMTOffset: 'GMT -03:00'),
    (CountryName: 'Brazil'; CountryCode: 'BR'; LanguageName: 'Portuguese'; LanguageCode: 'pt-BR'; TimeZoneName: 'America/Maceio'; GMTOffset: 'GMT -03:00'),
    (CountryName: 'Brazil'; CountryCode: 'BR'; LanguageName: 'Portuguese'; LanguageCode: 'pt-BR'; TimeZoneName: 'America/Manaus'; GMTOffset: 'GMT -04:00'),
    (CountryName: 'Brazil'; CountryCode: 'BR'; LanguageName: 'Portuguese'; LanguageCode: 'pt-BR'; TimeZoneName: 'America/Noronha'; GMTOffset: 'GMT -02:00'),
    (CountryName: 'Brazil'; CountryCode: 'BR'; LanguageName: 'Portuguese'; LanguageCode: 'pt-BR'; TimeZoneName: 'America/Porto_Velho'; GMTOffset: 'GMT -04:00'),
    (CountryName: 'Brazil'; CountryCode: 'BR'; LanguageName: 'Portuguese'; LanguageCode: 'pt-BR'; TimeZoneName: 'America/Recife'; GMTOffset: 'GMT -03:00'),
    (CountryName: 'Brazil'; CountryCode: 'BR'; LanguageName: 'Portuguese'; LanguageCode: 'pt-BR'; TimeZoneName: 'America/Rio_Branco'; GMTOffset: 'GMT -05:00'),
    (CountryName: 'Brazil'; CountryCode: 'BR'; LanguageName: 'Portuguese'; LanguageCode: 'pt-BR'; TimeZoneName: 'America/Santarem'; GMTOffset: 'GMT -03:00'),
    (CountryName: 'Brazil'; CountryCode: 'BR'; LanguageName: 'Portuguese'; LanguageCode: 'pt-BR'; TimeZoneName: 'America/Sao_Paulo'; GMTOffset: 'GMT -03:00'),
    (CountryName: 'Bulgaria'; CountryCode: 'BG'; LanguageName: 'Bulgarian'; LanguageCode: 'bg'; TimeZoneName: 'Europe/Sofia'; GMTOffset: 'GMT +02:00'),
    (CountryName: 'Cambodia'; CountryCode: 'KH'; LanguageName: 'Cambodian'; LanguageCode: 'km'; TimeZoneName: 'Asia/Phnom_Penh'; GMTOffset: 'GMT +07:00'),
    (CountryName: 'Canada'; CountryCode: 'CA'; LanguageName: 'English'; LanguageCode: 'en-CA'; TimeZoneName: 'America/Atikokan'; GMTOffset: 'GMT -05:00'),
    (CountryName: 'Canada'; CountryCode: 'CA'; LanguageName: 'English'; LanguageCode: 'en-CA'; TimeZoneName: 'America/Blanc-Sablon'; GMTOffset: 'GMT -04:00'),
    (CountryName: 'Canada'; CountryCode: 'CA'; LanguageName: 'English'; LanguageCode: 'en-CA'; TimeZoneName: 'America/Cambridge_Bay'; GMTOffset: 'GMT -07:00'),
    (CountryName: 'Canada'; CountryCode: 'CA'; LanguageName: 'English'; LanguageCode: 'en-CA'; TimeZoneName: 'America/Creston'; GMTOffset: 'GMT -07:00'),
    (CountryName: 'Canada'; CountryCode: 'CA'; LanguageName: 'English'; LanguageCode: 'en-CA'; TimeZoneName: 'America/Dawson'; GMTOffset: 'GMT -07:00'),
    (CountryName: 'Canada'; CountryCode: 'CA'; LanguageName: 'English'; LanguageCode: 'en-CA'; TimeZoneName: 'America/Dawson_Creek'; GMTOffset: 'GMT -07:00'),
    (CountryName: 'Canada'; CountryCode: 'CA'; LanguageName: 'English'; LanguageCode: 'en-CA'; TimeZoneName: 'America/Edmonton'; GMTOffset: 'GMT -07:00'),
    (CountryName: 'Canada'; CountryCode: 'CA'; LanguageName: 'English'; LanguageCode: 'en-CA'; TimeZoneName: 'America/Fort_Nelson'; GMTOffset: 'GMT -07:00'),
    (CountryName: 'Canada'; CountryCode: 'CA'; LanguageName: 'English'; LanguageCode: 'en-CA'; TimeZoneName: 'America/Glace_Bay'; GMTOffset: 'GMT -04:00'),
    (CountryName: 'Canada'; CountryCode: 'CA'; LanguageName: 'English'; LanguageCode: 'en-CA'; TimeZoneName: 'America/Goose_Bay'; GMTOffset: 'GMT -04:00'),
    (CountryName: 'Canada'; CountryCode: 'CA'; LanguageName: 'English'; LanguageCode: 'en-CA'; TimeZoneName: 'America/Halifax'; GMTOffset: 'GMT -04:00'),
    (CountryName: 'Canada'; CountryCode: 'CA'; LanguageName: 'English'; LanguageCode: 'en-CA'; TimeZoneName: 'America/Inuvik'; GMTOffset: 'GMT -07:00'),
    (CountryName: 'Canada'; CountryCode: 'CA'; LanguageName: 'English'; LanguageCode: 'en-CA'; TimeZoneName: 'America/Iqaluit'; GMTOffset: 'GMT -05:00'),
    (CountryName: 'Canada'; CountryCode: 'CA'; LanguageName: 'English'; LanguageCode: 'en-CA'; TimeZoneName: 'America/Moncton'; GMTOffset: 'GMT -04:00'),
    (CountryName: 'Canada'; CountryCode: 'CA'; LanguageName: 'English'; LanguageCode: 'en-CA'; TimeZoneName: 'America/Rankin_Inlet'; GMTOffset: 'GMT -06:00'),
    (CountryName: 'Canada'; CountryCode: 'CA'; LanguageName: 'English'; LanguageCode: 'en-CA'; TimeZoneName: 'America/Regina'; GMTOffset: 'GMT -06:00'),
    (CountryName: 'Canada'; CountryCode: 'CA'; LanguageName: 'English'; LanguageCode: 'en-CA'; TimeZoneName: 'America/Resolute'; GMTOffset: 'GMT -06:00'),
    (CountryName: 'Canada'; CountryCode: 'CA'; LanguageName: 'English'; LanguageCode: 'en-CA'; TimeZoneName: 'America/St_Johns'; GMTOffset: 'GMT -03:30'),
    (CountryName: 'Canada'; CountryCode: 'CA'; LanguageName: 'English'; LanguageCode: 'en-CA'; TimeZoneName: 'America/Swift_Current'; GMTOffset: 'GMT -06:00'),
    (CountryName: 'Canada'; CountryCode: 'CA'; LanguageName: 'English'; LanguageCode: 'en-CA'; TimeZoneName: 'America/Toronto'; GMTOffset: 'GMT -05:00'),
    (CountryName: 'Canada'; CountryCode: 'CA'; LanguageName: 'English'; LanguageCode: 'en-CA'; TimeZoneName: 'America/Vancouver'; GMTOffset: 'GMT -08:00'),
    (CountryName: 'Canada'; CountryCode: 'CA'; LanguageName: 'English'; LanguageCode: 'en-CA'; TimeZoneName: 'America/Whitehorse'; GMTOffset: 'GMT -07:00'),
    (CountryName: 'Canada'; CountryCode: 'CA'; LanguageName: 'English'; LanguageCode: 'en-CA'; TimeZoneName: 'America/Winnipeg'; GMTOffset: 'GMT -06:00'),
    (CountryName: 'Canada'; CountryCode: 'CA'; LanguageName: 'French'; LanguageCode: 'fr-CA'; TimeZoneName: 'America/Atikokan'; GMTOffset: 'GMT -05:00'),
    (CountryName: 'Canada'; CountryCode: 'CA'; LanguageName: 'French'; LanguageCode: 'fr-CA'; TimeZoneName: 'America/Blanc-Sablon'; GMTOffset: 'GMT -04:00'),
    (CountryName: 'Canada'; CountryCode: 'CA'; LanguageName: 'French'; LanguageCode: 'fr-CA'; TimeZoneName: 'America/Cambridge_Bay'; GMTOffset: 'GMT -07:00'),
    (CountryName: 'Canada'; CountryCode: 'CA'; LanguageName: 'French'; LanguageCode: 'fr-CA'; TimeZoneName: 'America/Creston'; GMTOffset: 'GMT -07:00'),
    (CountryName: 'Canada'; CountryCode: 'CA'; LanguageName: 'French'; LanguageCode: 'fr-CA'; TimeZoneName: 'America/Dawson'; GMTOffset: 'GMT -07:00'),
    (CountryName: 'Canada'; CountryCode: 'CA'; LanguageName: 'French'; LanguageCode: 'fr-CA'; TimeZoneName: 'America/Dawson_Creek'; GMTOffset: 'GMT -07:00'),
    (CountryName: 'Canada'; CountryCode: 'CA'; LanguageName: 'French'; LanguageCode: 'fr-CA'; TimeZoneName: 'America/Edmonton'; GMTOffset: 'GMT -07:00'),
    (CountryName: 'Canada'; CountryCode: 'CA'; LanguageName: 'French'; LanguageCode: 'fr-CA'; TimeZoneName: 'America/Fort_Nelson'; GMTOffset: 'GMT -07:00'),
    (CountryName: 'Canada'; CountryCode: 'CA'; LanguageName: 'French'; LanguageCode: 'fr-CA'; TimeZoneName: 'America/Glace_Bay'; GMTOffset: 'GMT -04:00'),
    (CountryName: 'Canada'; CountryCode: 'CA'; LanguageName: 'French'; LanguageCode: 'fr-CA'; TimeZoneName: 'America/Goose_Bay'; GMTOffset: 'GMT -04:00'),
    (CountryName: 'Canada'; CountryCode: 'CA'; LanguageName: 'French'; LanguageCode: 'fr-CA'; TimeZoneName: 'America/Halifax'; GMTOffset: 'GMT -04:00'),
    (CountryName: 'Canada'; CountryCode: 'CA'; LanguageName: 'French'; LanguageCode: 'fr-CA'; TimeZoneName: 'America/Inuvik'; GMTOffset: 'GMT -07:00'),
    (CountryName: 'Canada'; CountryCode: 'CA'; LanguageName: 'French'; LanguageCode: 'fr-CA'; TimeZoneName: 'America/Iqaluit'; GMTOffset: 'GMT -05:00'),
    (CountryName: 'Canada'; CountryCode: 'CA'; LanguageName: 'French'; LanguageCode: 'fr-CA'; TimeZoneName: 'America/Moncton'; GMTOffset: 'GMT -04:00'),
    (CountryName: 'Canada'; CountryCode: 'CA'; LanguageName: 'French'; LanguageCode: 'fr-CA'; TimeZoneName: 'America/Rankin_Inlet'; GMTOffset: 'GMT -06:00'),
    (CountryName: 'Canada'; CountryCode: 'CA'; LanguageName: 'French'; LanguageCode: 'fr-CA'; TimeZoneName: 'America/Regina'; GMTOffset: 'GMT -06:00'),
    (CountryName: 'Canada'; CountryCode: 'CA'; LanguageName: 'French'; LanguageCode: 'fr-CA'; TimeZoneName: 'America/Resolute'; GMTOffset: 'GMT -06:00'),
    (CountryName: 'Canada'; CountryCode: 'CA'; LanguageName: 'French'; LanguageCode: 'fr-CA'; TimeZoneName: 'America/St_Johns'; GMTOffset: 'GMT -03:30'),
    (CountryName: 'Canada'; CountryCode: 'CA'; LanguageName: 'French'; LanguageCode: 'fr-CA'; TimeZoneName: 'America/Swift_Current'; GMTOffset: 'GMT -06:00'),
    (CountryName: 'Canada'; CountryCode: 'CA'; LanguageName: 'French'; LanguageCode: 'fr-CA'; TimeZoneName: 'America/Toronto'; GMTOffset: 'GMT -05:00'),
    (CountryName: 'Canada'; CountryCode: 'CA'; LanguageName: 'French'; LanguageCode: 'fr-CA'; TimeZoneName: 'America/Vancouver'; GMTOffset: 'GMT -08:00'),
    (CountryName: 'Canada'; CountryCode: 'CA'; LanguageName: 'French'; LanguageCode: 'fr-CA'; TimeZoneName: 'America/Whitehorse'; GMTOffset: 'GMT -07:00'),
    (CountryName: 'Canada'; CountryCode: 'CA'; LanguageName: 'French'; LanguageCode: 'fr-CA'; TimeZoneName: 'America/Winnipeg'; GMTOffset: 'GMT -06:00'),
    (CountryName: 'Chile'; CountryCode: 'CL'; LanguageName: 'Spanish'; LanguageCode: 'es-CL'; TimeZoneName: 'America/Punta_Arenas'; GMTOffset: 'GMT -03:00'),
    (CountryName: 'Chile'; CountryCode: 'CL'; LanguageName: 'Spanish'; LanguageCode: 'es-CL'; TimeZoneName: 'America/Santiago'; GMTOffset: 'GMT -03:00'),
    (CountryName: 'Chile'; CountryCode: 'CL'; LanguageName: 'Spanish'; LanguageCode: 'es-CL'; TimeZoneName: 'Pacific/Easter'; GMTOffset: 'GMT -05:00'),
    (CountryName: 'China'; CountryCode: 'CN'; LanguageName: 'Chinese'; LanguageCode: 'zh'; TimeZoneName: 'Asia/Shanghai'; GMTOffset: 'GMT +08:00'),
    (CountryName: 'China'; CountryCode: 'CN'; LanguageName: 'Chinese'; LanguageCode: 'zh'; TimeZoneName: 'Asia/Urumqi'; GMTOffset: 'GMT +06:00'),
    (CountryName: 'China'; CountryCode: 'CN'; LanguageName: 'Hmong'; LanguageCode: 'hmn'; TimeZoneName: 'Asia/Shanghai'; GMTOffset: 'GMT +08:00'),
    (CountryName: 'China'; CountryCode: 'CN'; LanguageName: 'Hmong'; LanguageCode: 'hmn'; TimeZoneName: 'Asia/Urumqi'; GMTOffset: 'GMT +06:00'),
    (CountryName: 'China'; CountryCode: 'CN'; LanguageName: 'Uyghur'; LanguageCode: 'ug'; TimeZoneName: 'Asia/Shanghai'; GMTOffset: 'GMT +08:00'),
    (CountryName: 'China'; CountryCode: 'CN'; LanguageName: 'Uyghur'; LanguageCode: 'ug'; TimeZoneName: 'Asia/Urumqi'; GMTOffset: 'GMT +06:00'),
    (CountryName: 'Colombia'; CountryCode: 'CO'; LanguageName: 'Spanish'; LanguageCode: 'es-CO'; TimeZoneName: 'America/Bogota'; GMTOffset: 'GMT -05:00'),
    (CountryName: 'Congo'; CountryCode: 'CG'; LanguageName: 'Lingala'; LanguageCode: 'ln'; TimeZoneName: 'Africa/Brazzaville'; GMTOffset: 'GMT +01:00'),
    (CountryName: 'Costa Rica'; CountryCode: 'CR'; LanguageName: 'Spanish'; LanguageCode: 'es-CR'; TimeZoneName: 'America/Costa_Rica'; GMTOffset: 'GMT -06:00'),
    (CountryName: 'Croatia'; CountryCode: 'HR'; LanguageName: 'Croatian'; LanguageCode: 'hr'; TimeZoneName: 'Europe/Zagreb'; GMTOffset: 'GMT +01:00'),
    (CountryName: 'Czech Republic'; CountryCode: 'CZ'; LanguageName: 'Czech'; LanguageCode: 'cs'; TimeZoneName: 'Europe/Prague'; GMTOffset: 'GMT +01:00'),
    (CountryName: 'Denmark'; CountryCode: 'DK'; LanguageName: 'Danish'; LanguageCode: 'da'; TimeZoneName: 'Europe/Copenhagen'; GMTOffset: 'GMT +01:00'),
    (CountryName: 'Eritrea'; CountryCode: 'ER'; LanguageName: 'Tigrinya'; LanguageCode: 'ti'; TimeZoneName: 'Africa/Asmara'; GMTOffset: 'GMT +03:00'),
    (CountryName: 'Estonia'; CountryCode: 'EE'; LanguageName: 'Estonian'; LanguageCode: 'et'; TimeZoneName: 'Europe/Tallinn'; GMTOffset: 'GMT +02:00'),
    (CountryName: 'Ethiopia'; CountryCode: 'ET'; LanguageName: 'Amharic'; LanguageCode: 'am'; TimeZoneName: 'Africa/Addis_Ababa'; GMTOffset: 'GMT +03:00'),
    (CountryName: 'Ethiopia'; CountryCode: 'ET'; LanguageName: 'Oromo'; LanguageCode: 'om'; TimeZoneName: 'Africa/Addis_Ababa'; GMTOffset: 'GMT +03:00'),
    (CountryName: 'Faroe Islands'; CountryCode: 'FO'; LanguageName: 'Faroese'; LanguageCode: 'fo'; TimeZoneName: 'Atlantic/Faroe'; GMTOffset: 'GMT +00:00'),
    (CountryName: 'Finland'; CountryCode: 'FI'; LanguageName: 'Finnish'; LanguageCode: 'fi'; TimeZoneName: 'Europe/Helsinki'; GMTOffset: 'GMT +02:00'),
    (CountryName: 'France'; CountryCode: 'FR'; LanguageName: 'Breton'; LanguageCode: 'br'; TimeZoneName: 'Europe/Paris'; GMTOffset: 'GMT +01:00'),
    (CountryName: 'France'; CountryCode: 'FR'; LanguageName: 'Corsican'; LanguageCode: 'co'; TimeZoneName: 'Europe/Paris'; GMTOffset: 'GMT +01:00'),
    (CountryName: 'France'; CountryCode: 'FR'; LanguageName: 'French'; LanguageCode: 'fr'; TimeZoneName: 'Europe/Paris'; GMTOffset: 'GMT +01:00'),
    (CountryName: 'France'; CountryCode: 'FR'; LanguageName: 'Occitan'; LanguageCode: 'oc'; TimeZoneName: 'Europe/Paris'; GMTOffset: 'GMT +01:00'),
    (CountryName: 'Georgia'; CountryCode: 'GE'; LanguageName: 'Georgian'; LanguageCode: 'ka'; TimeZoneName: 'Asia/Tbilisi'; GMTOffset: 'GMT +04:00'),
    (CountryName: 'Germany'; CountryCode: 'DE'; LanguageName: 'German'; LanguageCode: 'de'; TimeZoneName: 'Europe/Berlin'; GMTOffset: 'GMT +01:00'),
    (CountryName: 'Germany'; CountryCode: 'DE'; LanguageName: 'German'; LanguageCode: 'de'; TimeZoneName: 'Europe/Busingen'; GMTOffset: 'GMT +01:00'),
    (CountryName: 'Ghana'; CountryCode: 'GH'; LanguageName: 'Ewe'; LanguageCode: 'ee'; TimeZoneName: 'Africa/Accra'; GMTOffset: 'GMT +00:00'),
    (CountryName: 'Ghana'; CountryCode: 'GH'; LanguageName: 'Twi'; LanguageCode: 'ak'; TimeZoneName: 'Africa/Accra'; GMTOffset: 'GMT +00:00'),
    (CountryName: 'Greece'; CountryCode: 'GR'; LanguageName: 'Greek'; LanguageCode: 'el'; TimeZoneName: 'Europe/Athens'; GMTOffset: 'GMT +02:00'),
    (CountryName: 'Haiti'; CountryCode: 'HT'; LanguageName: 'Haitian Creole'; LanguageCode: 'ht'; TimeZoneName: 'America/Port-au-Prince'; GMTOffset: 'GMT -05:00'),
    (CountryName: 'Honduras'; CountryCode: 'HN'; LanguageName: 'Spanish'; LanguageCode: 'es-HN'; TimeZoneName: 'America/Tegucigalpa'; GMTOffset: 'GMT -06:00'),
    (CountryName: 'Hong Kong'; CountryCode: 'HK'; LanguageName: 'Chinese'; LanguageCode: 'zh-HK'; TimeZoneName: 'Asia/Hong_Kong'; GMTOffset: 'GMT +08:00'),
    (CountryName: 'Hungary'; CountryCode: 'HU'; LanguageName: 'Hungarian'; LanguageCode: 'hu'; TimeZoneName: 'Europe/Budapest'; GMTOffset: 'GMT +01:00'),
    (CountryName: 'Iceland'; CountryCode: 'IS'; LanguageName: 'Icelandic'; LanguageCode: 'is'; TimeZoneName: 'Atlantic/Reykjavik'; GMTOffset: 'GMT +00:00'),
    (CountryName: 'India'; CountryCode: 'IN'; LanguageName: 'Assamese'; LanguageCode: 'as'; TimeZoneName: 'Asia/Kolkata'; GMTOffset: 'GMT +05:30'),
    (CountryName: 'India'; CountryCode: 'IN'; LanguageName: 'Bhojpuri'; LanguageCode: 'bho'; TimeZoneName: 'Asia/Kolkata'; GMTOffset: 'GMT +05:30'),
    (CountryName: 'India'; CountryCode: 'IN'; LanguageName: 'Dogri'; LanguageCode: 'doi'; TimeZoneName: 'Asia/Kolkata'; GMTOffset: 'GMT +05:30'),
    (CountryName: 'India'; CountryCode: 'IN'; LanguageName: 'English'; LanguageCode: 'en-IN'; TimeZoneName: 'Asia/Kolkata'; GMTOffset: 'GMT +05:30'),
    (CountryName: 'India'; CountryCode: 'IN'; LanguageName: 'Gujarati'; LanguageCode: 'gu'; TimeZoneName: 'Asia/Kolkata'; GMTOffset: 'GMT +05:30'),
    (CountryName: 'India'; CountryCode: 'IN'; LanguageName: 'Hindi'; LanguageCode: 'hi'; TimeZoneName: 'Asia/Kolkata'; GMTOffset: 'GMT +05:30'),
    (CountryName: 'India'; CountryCode: 'IN'; LanguageName: 'Kannada'; LanguageCode: 'kn'; TimeZoneName: 'Asia/Kolkata'; GMTOffset: 'GMT +05:30'),
    (CountryName: 'India'; CountryCode: 'IN'; LanguageName: 'Konkani'; LanguageCode: 'kok'; TimeZoneName: 'Asia/Kolkata'; GMTOffset: 'GMT +05:30'),
    (CountryName: 'India'; CountryCode: 'IN'; LanguageName: 'Maithili'; LanguageCode: 'mai'; TimeZoneName: 'Asia/Kolkata'; GMTOffset: 'GMT +05:30'),
    (CountryName: 'India'; CountryCode: 'IN'; LanguageName: 'Malayalam'; LanguageCode: 'ml'; TimeZoneName: 'Asia/Kolkata'; GMTOffset: 'GMT +05:30'),
    (CountryName: 'India'; CountryCode: 'IN'; LanguageName: 'Manipuri (Meitei Mayek)'; LanguageCode: 'mni-Mtei'; TimeZoneName: 'Asia/Kolkata'; GMTOffset: 'GMT +05:30'),
    (CountryName: 'India'; CountryCode: 'IN'; LanguageName: 'Marathi'; LanguageCode: 'mr'; TimeZoneName: 'Asia/Kolkata'; GMTOffset: 'GMT +05:30'),
    (CountryName: 'India'; CountryCode: 'IN'; LanguageName: 'Mizo'; LanguageCode: 'lus'; TimeZoneName: 'Asia/Kolkata'; GMTOffset: 'GMT +05:30'),
    (CountryName: 'India'; CountryCode: 'IN'; LanguageName: 'Odia (Oriya)'; LanguageCode: 'or'; TimeZoneName: 'Asia/Kolkata'; GMTOffset: 'GMT +05:30'),
    (CountryName: 'India'; CountryCode: 'IN'; LanguageName: 'Punjabi'; LanguageCode: 'pa'; TimeZoneName: 'Asia/Kolkata'; GMTOffset: 'GMT +05:30'),
    (CountryName: 'India'; CountryCode: 'IN'; LanguageName: 'Sanskrit'; LanguageCode: 'sa'; TimeZoneName: 'Asia/Kolkata'; GMTOffset: 'GMT +05:30'),
    (CountryName: 'India'; CountryCode: 'IN'; LanguageName: 'Tamil'; LanguageCode: 'ta'; TimeZoneName: 'Asia/Kolkata'; GMTOffset: 'GMT +05:30'),
    (CountryName: 'India'; CountryCode: 'IN'; LanguageName: 'Telugu'; LanguageCode: 'te'; TimeZoneName: 'Asia/Kolkata'; GMTOffset: 'GMT +05:30'),
    (CountryName: 'Indonesia'; CountryCode: 'ID'; LanguageName: 'Indonesian'; LanguageCode: 'id'; TimeZoneName: 'Asia/Jakarta'; GMTOffset: 'GMT +07:00'),
    (CountryName: 'Indonesia'; CountryCode: 'ID'; LanguageName: 'Indonesian'; LanguageCode: 'id'; TimeZoneName: 'Asia/Jayapura'; GMTOffset: 'GMT +09:00'),
    (CountryName: 'Indonesia'; CountryCode: 'ID'; LanguageName: 'Indonesian'; LanguageCode: 'id'; TimeZoneName: 'Asia/Makassar'; GMTOffset: 'GMT +08:00'),
    (CountryName: 'Indonesia'; CountryCode: 'ID'; LanguageName: 'Indonesian'; LanguageCode: 'id'; TimeZoneName: 'Asia/Pontianak'; GMTOffset: 'GMT +07:00'),
    (CountryName: 'Indonesia'; CountryCode: 'ID'; LanguageName: 'Javanese'; LanguageCode: 'jv'; TimeZoneName: 'Asia/Jakarta'; GMTOffset: 'GMT +07:00'),
    (CountryName: 'Indonesia'; CountryCode: 'ID'; LanguageName: 'Javanese'; LanguageCode: 'jv'; TimeZoneName: 'Asia/Jayapura'; GMTOffset: 'GMT +09:00'),
    (CountryName: 'Indonesia'; CountryCode: 'ID'; LanguageName: 'Javanese'; LanguageCode: 'jv'; TimeZoneName: 'Asia/Makassar'; GMTOffset: 'GMT +08:00'),
    (CountryName: 'Indonesia'; CountryCode: 'ID'; LanguageName: 'Javanese'; LanguageCode: 'jv'; TimeZoneName: 'Asia/Pontianak'; GMTOffset: 'GMT +07:00'),
    (CountryName: 'Indonesia'; CountryCode: 'ID'; LanguageName: 'Sundanese'; LanguageCode: 'su'; TimeZoneName: 'Asia/Jakarta'; GMTOffset: 'GMT +07:00'),
    (CountryName: 'Indonesia'; CountryCode: 'ID'; LanguageName: 'Sundanese'; LanguageCode: 'su'; TimeZoneName: 'Asia/Jayapura'; GMTOffset: 'GMT +09:00'),
    (CountryName: 'Indonesia'; CountryCode: 'ID'; LanguageName: 'Sundanese'; LanguageCode: 'su'; TimeZoneName: 'Asia/Makassar'; GMTOffset: 'GMT +08:00'),
    (CountryName: 'Indonesia'; CountryCode: 'ID'; LanguageName: 'Sundanese'; LanguageCode: 'su'; TimeZoneName: 'Asia/Pontianak'; GMTOffset: 'GMT +07:00'),
    (CountryName: 'Iraq'; CountryCode: 'IQ'; LanguageName: 'Kurdish (Arabic), Sorani'; LanguageCode: 'ckb'; TimeZoneName: 'Asia/Baghdad'; GMTOffset: 'GMT +03:00'),
    (CountryName: 'Ireland'; CountryCode: 'IE'; LanguageName: 'English'; LanguageCode: 'en-IE'; TimeZoneName: 'Europe/Dublin'; GMTOffset: 'GMT +00:00'),
    (CountryName: 'Ireland'; CountryCode: 'IE'; LanguageName: 'Irish'; LanguageCode: 'ga'; TimeZoneName: 'Europe/Dublin'; GMTOffset: 'GMT +00:00'),
    (CountryName: 'Israel'; CountryCode: 'IL'; LanguageName: 'Hebrew'; LanguageCode: 'he'; TimeZoneName: 'Asia/Jerusalem'; GMTOffset: 'GMT +02:00'),
    (CountryName: 'Israel'; CountryCode: 'IL'; LanguageName: 'Yiddish'; LanguageCode: 'yi'; TimeZoneName: 'Asia/Jerusalem'; GMTOffset: 'GMT +02:00'),
    (CountryName: 'Italy'; CountryCode: 'IT'; LanguageName: 'Italian'; LanguageCode: 'it'; TimeZoneName: 'Europe/Rome'; GMTOffset: 'GMT +01:00'),
    (CountryName: 'Japan'; CountryCode: 'JP'; LanguageName: 'Japanese'; LanguageCode: 'ja'; TimeZoneName: 'Asia/Tokyo'; GMTOffset: 'GMT +09:00'),
    (CountryName: 'Kazakhstan'; CountryCode: 'KZ'; LanguageName: 'Kazakh'; LanguageCode: 'kk'; TimeZoneName: 'Asia/Almaty'; GMTOffset: 'GMT +05:00'),
    (CountryName: 'Kazakhstan'; CountryCode: 'KZ'; LanguageName: 'Kazakh'; LanguageCode: 'kk'; TimeZoneName: 'Asia/Aqtau'; GMTOffset: 'GMT +05:00'),
    (CountryName: 'Kazakhstan'; CountryCode: 'KZ'; LanguageName: 'Kazakh'; LanguageCode: 'kk'; TimeZoneName: 'Asia/Aqtobe'; GMTOffset: 'GMT +05:00'),
    (CountryName: 'Kazakhstan'; CountryCode: 'KZ'; LanguageName: 'Kazakh'; LanguageCode: 'kk'; TimeZoneName: 'Asia/Atyrau'; GMTOffset: 'GMT +05:00'),
    (CountryName: 'Kazakhstan'; CountryCode: 'KZ'; LanguageName: 'Kazakh'; LanguageCode: 'kk'; TimeZoneName: 'Asia/Oral'; GMTOffset: 'GMT +05:00'),
    (CountryName: 'Kazakhstan'; CountryCode: 'KZ'; LanguageName: 'Kazakh'; LanguageCode: 'kk'; TimeZoneName: 'Asia/Qostanay'; GMTOffset: 'GMT +05:00'),
    (CountryName: 'Kazakhstan'; CountryCode: 'KZ'; LanguageName: 'Kazakh'; LanguageCode: 'kk'; TimeZoneName: 'Asia/Qyzylorda'; GMTOffset: 'GMT +05:00'),
    (CountryName: 'Kyrgyzstan'; CountryCode: 'KG'; LanguageName: 'Kyrgyz'; LanguageCode: 'ky'; TimeZoneName: 'Asia/Bishkek'; GMTOffset: 'GMT +06:00'),
    (CountryName: 'Latvia'; CountryCode: 'LV'; LanguageName: 'Latvian'; LanguageCode: 'lv'; TimeZoneName: 'Europe/Riga'; GMTOffset: 'GMT +02:00'),
    (CountryName: 'Lesotho'; CountryCode: 'LS'; LanguageName: 'Sesotho'; LanguageCode: 'st'; TimeZoneName: 'Africa/Maseru'; GMTOffset: 'GMT +02:00'),
    (CountryName: 'Liechtenstein'; CountryCode: 'LI'; LanguageName: 'German'; LanguageCode: 'de-LI'; TimeZoneName: 'Europe/Vaduz'; GMTOffset: 'GMT +01:00'),
    (CountryName: 'Lithuania'; CountryCode: 'LT'; LanguageName: 'Lithuanian'; LanguageCode: 'lt'; TimeZoneName: 'Europe/Vilnius'; GMTOffset: 'GMT +02:00'),
    (CountryName: 'Luxembourg'; CountryCode: 'LU'; LanguageName: 'Luxembourgish'; LanguageCode: 'lb'; TimeZoneName: 'Europe/Luxembourg'; GMTOffset: 'GMT +01:00'),
    (CountryName: 'Madagascar'; CountryCode: 'MG'; LanguageName: 'Malagasy'; LanguageCode: 'mg'; TimeZoneName: 'Indian/Antananarivo'; GMTOffset: 'GMT +03:00'),
    (CountryName: 'Malawi'; CountryCode: 'MW'; LanguageName: 'Nyanja'; LanguageCode: 'ny'; TimeZoneName: 'Africa/Blantyre'; GMTOffset: 'GMT +02:00'),
    (CountryName: 'Malaysia'; CountryCode: 'MY'; LanguageName: 'Malay'; LanguageCode: 'ms'; TimeZoneName: 'Asia/Kuala_Lumpur'; GMTOffset: 'GMT +08:00'),
    (CountryName: 'Malaysia'; CountryCode: 'MY'; LanguageName: 'Malay'; LanguageCode: 'ms'; TimeZoneName: 'Asia/Kuching'; GMTOffset: 'GMT +08:00'),
    (CountryName: 'Maldives'; CountryCode: 'MV'; LanguageName: 'Dhivehi'; LanguageCode: 'dv'; TimeZoneName: 'Indian/Maldives'; GMTOffset: 'GMT +05:00'),
    (CountryName: 'Mali'; CountryCode: 'ML'; LanguageName: 'Bambara'; LanguageCode: 'bm'; TimeZoneName: 'Africa/Bamako'; GMTOffset: 'GMT +00:00'),
    (CountryName: 'Malta'; CountryCode: 'MT'; LanguageName: 'Maltese'; LanguageCode: 'mt'; TimeZoneName: 'Europe/Malta'; GMTOffset: 'GMT +01:00'),
    (CountryName: 'Mexico'; CountryCode: 'MX'; LanguageName: 'Spanish'; LanguageCode: 'es-MX'; TimeZoneName: 'America/Bahia_Banderas'; GMTOffset: 'GMT -06:00'),
    (CountryName: 'Mexico'; CountryCode: 'MX'; LanguageName: 'Spanish'; LanguageCode: 'es-MX'; TimeZoneName: 'America/Cancun'; GMTOffset: 'GMT -05:00'),
    (CountryName: 'Mexico'; CountryCode: 'MX'; LanguageName: 'Spanish'; LanguageCode: 'es-MX'; TimeZoneName: 'America/Chihuahua'; GMTOffset: 'GMT -06:00'),
    (CountryName: 'Mexico'; CountryCode: 'MX'; LanguageName: 'Spanish'; LanguageCode: 'es-MX'; TimeZoneName: 'America/Ciudad_Juarez'; GMTOffset: 'GMT -07:00'),
    (CountryName: 'Mexico'; CountryCode: 'MX'; LanguageName: 'Spanish'; LanguageCode: 'es-MX'; TimeZoneName: 'America/Hermosillo'; GMTOffset: 'GMT -07:00'),
    (CountryName: 'Mexico'; CountryCode: 'MX'; LanguageName: 'Spanish'; LanguageCode: 'es-MX'; TimeZoneName: 'America/Matamoros'; GMTOffset: 'GMT -06:00'),
    (CountryName: 'Mexico'; CountryCode: 'MX'; LanguageName: 'Spanish'; LanguageCode: 'es-MX'; TimeZoneName: 'America/Mazatlan'; GMTOffset: 'GMT -07:00'),
    (CountryName: 'Mexico'; CountryCode: 'MX'; LanguageName: 'Spanish'; LanguageCode: 'es-MX'; TimeZoneName: 'America/Merida'; GMTOffset: 'GMT -06:00'),
    (CountryName: 'Mexico'; CountryCode: 'MX'; LanguageName: 'Spanish'; LanguageCode: 'es-MX'; TimeZoneName: 'America/Mexico_City'; GMTOffset: 'GMT -06:00'),
    (CountryName: 'Mexico'; CountryCode: 'MX'; LanguageName: 'Spanish'; LanguageCode: 'es-MX'; TimeZoneName: 'America/Monterrey'; GMTOffset: 'GMT -06:00'),
    (CountryName: 'Mexico'; CountryCode: 'MX'; LanguageName: 'Spanish'; LanguageCode: 'es-MX'; TimeZoneName: 'America/Ojinaga'; GMTOffset: 'GMT -06:00'),
    (CountryName: 'Mexico'; CountryCode: 'MX'; LanguageName: 'Spanish'; LanguageCode: 'es-MX'; TimeZoneName: 'America/Tijuana'; GMTOffset: 'GMT -08:00'),
    (CountryName: 'Mongolia'; CountryCode: 'MN'; LanguageName: 'Mongolian'; LanguageCode: 'mn'; TimeZoneName: 'Asia/Hovd'; GMTOffset: 'GMT +07:00'),
    (CountryName: 'Mongolia'; CountryCode: 'MN'; LanguageName: 'Mongolian'; LanguageCode: 'mn'; TimeZoneName: 'Asia/Ulaanbaatar'; GMTOffset: 'GMT +08:00'),
    (CountryName: 'Myanmar'; CountryCode: 'MM'; LanguageName: 'Burmese'; LanguageCode: 'my'; TimeZoneName: 'Asia/Yangon'; GMTOffset: 'GMT +06:30'),
    (CountryName: 'Nepal'; CountryCode: 'NP'; LanguageName: 'Nepali'; LanguageCode: 'ne'; TimeZoneName: 'Asia/Kathmandu'; GMTOffset: 'GMT +05:45'),
    (CountryName: 'Netherlands'; CountryCode: 'NL'; LanguageName: 'Dutch'; LanguageCode: 'nl'; TimeZoneName: 'Europe/Amsterdam'; GMTOffset: 'GMT +01:00'),
    (CountryName: 'Netherlands'; CountryCode: 'NL'; LanguageName: 'Frisian'; LanguageCode: 'fy'; TimeZoneName: 'Europe/Amsterdam'; GMTOffset: 'GMT +01:00'),
    (CountryName: 'New Zealand'; CountryCode: 'NZ'; LanguageName: 'English'; LanguageCode: 'en-NZ'; TimeZoneName: 'Pacific/Auckland'; GMTOffset: 'GMT +13:00'),
    (CountryName: 'New Zealand'; CountryCode: 'NZ'; LanguageName: 'English'; LanguageCode: 'en-NZ'; TimeZoneName: 'Pacific/Chatham'; GMTOffset: 'GMT +13:45'),
    (CountryName: 'New Zealand'; CountryCode: 'NZ'; LanguageName: 'Maori'; LanguageCode: 'mi'; TimeZoneName: 'Pacific/Auckland'; GMTOffset: 'GMT +13:00'),
    (CountryName: 'New Zealand'; CountryCode: 'NZ'; LanguageName: 'Maori'; LanguageCode: 'mi'; TimeZoneName: 'Pacific/Chatham'; GMTOffset: 'GMT +13:45'),
    (CountryName: 'Nigeria'; CountryCode: 'NG'; LanguageName: 'Hausa'; LanguageCode: 'ha'; TimeZoneName: 'Africa/Lagos'; GMTOffset: 'GMT +01:00'),
    (CountryName: 'Nigeria'; CountryCode: 'NG'; LanguageName: 'Igbo'; LanguageCode: 'ig'; TimeZoneName: 'Africa/Lagos'; GMTOffset: 'GMT +01:00'),
    (CountryName: 'Nigeria'; CountryCode: 'NG'; LanguageName: 'Yoruba'; LanguageCode: 'yo'; TimeZoneName: 'Africa/Lagos'; GMTOffset: 'GMT +01:00'),
    (CountryName: 'North Macedonia'; CountryCode: 'MK'; LanguageName: 'Macedonian'; LanguageCode: 'mk'; TimeZoneName: 'Europe/Skopje'; GMTOffset: 'GMT +01:00'),
    (CountryName: 'Norway'; CountryCode: 'NO'; LanguageName: 'Norwegian'; LanguageCode: 'no'; TimeZoneName: 'Europe/Oslo'; GMTOffset: 'GMT +01:00'),
    (CountryName: 'Norway'; CountryCode: 'NO'; LanguageName: 'Norwegian (Bokmal)'; LanguageCode: 'nb'; TimeZoneName: 'Europe/Oslo'; GMTOffset: 'GMT +01:00'),
    (CountryName: 'Norway'; CountryCode: 'NO'; LanguageName: 'Norwegian (Nynorsk)'; LanguageCode: 'nn'; TimeZoneName: 'Europe/Oslo'; GMTOffset: 'GMT +01:00'),
    (CountryName: 'Pakistan'; CountryCode: 'PK'; LanguageName: 'Sindhi'; LanguageCode: 'sd'; TimeZoneName: 'Asia/Karachi'; GMTOffset: 'GMT +05:00'),
    (CountryName: 'Pakistan'; CountryCode: 'PK'; LanguageName: 'Urdu'; LanguageCode: 'ur'; TimeZoneName: 'Asia/Karachi'; GMTOffset: 'GMT +05:00'),
    (CountryName: 'Paraguay'; CountryCode: 'PY'; LanguageName: 'Guarani'; LanguageCode: 'gn'; TimeZoneName: 'America/Asuncion'; GMTOffset: 'GMT -03:00'),
    (CountryName: 'Peru'; CountryCode: 'PE'; LanguageName: 'Quechua'; LanguageCode: 'qu'; TimeZoneName: 'America/Lima'; GMTOffset: 'GMT -05:00'),
    (CountryName: 'Peru'; CountryCode: 'PE'; LanguageName: 'Spanish'; LanguageCode: 'es-PE'; TimeZoneName: 'America/Lima'; GMTOffset: 'GMT -05:00'),
    (CountryName: 'Philippines'; CountryCode: 'PH'; LanguageName: 'Cebuano'; LanguageCode: 'ceb'; TimeZoneName: 'Asia/Manila'; GMTOffset: 'GMT +08:00'),
    (CountryName: 'Philippines'; CountryCode: 'PH'; LanguageName: 'Filipino'; LanguageCode: 'fil'; TimeZoneName: 'Asia/Manila'; GMTOffset: 'GMT +08:00'),
    (CountryName: 'Philippines'; CountryCode: 'PH'; LanguageName: 'Ilocano'; LanguageCode: 'ilo'; TimeZoneName: 'Asia/Manila'; GMTOffset: 'GMT +08:00'),
    (CountryName: 'Poland'; CountryCode: 'PL'; LanguageName: 'Polish'; LanguageCode: 'pl'; TimeZoneName: 'Europe/Warsaw'; GMTOffset: 'GMT +01:00'),
    (CountryName: 'Portugal'; CountryCode: 'PT'; LanguageName: 'Portuguese'; LanguageCode: 'pt'; TimeZoneName: 'Atlantic/Azores'; GMTOffset: 'GMT -01:00'),
    (CountryName: 'Portugal'; CountryCode: 'PT'; LanguageName: 'Portuguese'; LanguageCode: 'pt'; TimeZoneName: 'Atlantic/Madeira'; GMTOffset: 'GMT +00:00'),
    (CountryName: 'Portugal'; CountryCode: 'PT'; LanguageName: 'Portuguese'; LanguageCode: 'pt'; TimeZoneName: 'Europe/Lisbon'; GMTOffset: 'GMT +00:00'),
    (CountryName: 'Romania'; CountryCode: 'RO'; LanguageName: 'Romanian'; LanguageCode: 'ro'; TimeZoneName: 'Europe/Bucharest'; GMTOffset: 'GMT +02:00'),
    (CountryName: 'Rwanda'; CountryCode: 'RW'; LanguageName: 'Kinyarwanda'; LanguageCode: 'rw'; TimeZoneName: 'Africa/Kigali'; GMTOffset: 'GMT +02:00'),
    (CountryName: 'Samoa'; CountryCode: 'WS'; LanguageName: 'Samoan'; LanguageCode: 'sm'; TimeZoneName: 'Pacific/Apia'; GMTOffset: 'GMT +13:00'),
    (CountryName: 'Saudi Arabia'; CountryCode: 'SA'; LanguageName: 'Arabic'; LanguageCode: 'ar'; TimeZoneName: 'Asia/Riyadh'; GMTOffset: 'GMT +03:00'),
    (CountryName: 'Senegal'; CountryCode: 'SN'; LanguageName: 'Wolof'; LanguageCode: 'wo'; TimeZoneName: 'Africa/Dakar'; GMTOffset: 'GMT +00:00'),
    (CountryName: 'Serbia'; CountryCode: 'RS'; LanguageName: 'Serbian'; LanguageCode: 'sr'; TimeZoneName: 'Europe/Belgrade'; GMTOffset: 'GMT +01:00'),
    (CountryName: 'Serbia'; CountryCode: 'RS'; LanguageName: 'Serbo-Croatian'; LanguageCode: 'sh'; TimeZoneName: 'Europe/Belgrade'; GMTOffset: 'GMT +01:00'),
    (CountryName: 'Sierra Leone'; CountryCode: 'SL'; LanguageName: 'Krio'; LanguageCode: 'kri'; TimeZoneName: 'Africa/Freetown'; GMTOffset: 'GMT +00:00'),
    (CountryName: 'Slovakia'; CountryCode: 'SK'; LanguageName: 'Slovak'; LanguageCode: 'sk'; TimeZoneName: 'Europe/Bratislava'; GMTOffset: 'GMT +01:00'),
    (CountryName: 'Slovenia'; CountryCode: 'SI'; LanguageName: 'Slovenian'; LanguageCode: 'sl'; TimeZoneName: 'Europe/Ljubljana'; GMTOffset: 'GMT +01:00'),
    (CountryName: 'Somalia'; CountryCode: 'SO'; LanguageName: 'Somali'; LanguageCode: 'so'; TimeZoneName: 'Africa/Mogadishu'; GMTOffset: 'GMT +03:00'),
    (CountryName: 'South Africa'; CountryCode: 'ZA'; LanguageName: 'Afrikaans'; LanguageCode: 'af'; TimeZoneName: 'Africa/Johannesburg'; GMTOffset: 'GMT +02:00'),
    (CountryName: 'South Africa'; CountryCode: 'ZA'; LanguageName: 'English'; LanguageCode: 'en-ZA'; TimeZoneName: 'Africa/Johannesburg'; GMTOffset: 'GMT +02:00'),
    (CountryName: 'South Africa'; CountryCode: 'ZA'; LanguageName: 'Sepedi'; LanguageCode: 'nso'; TimeZoneName: 'Africa/Johannesburg'; GMTOffset: 'GMT +02:00'),
    (CountryName: 'South Africa'; CountryCode: 'ZA'; LanguageName: 'Tsonga'; LanguageCode: 'ts'; TimeZoneName: 'Africa/Johannesburg'; GMTOffset: 'GMT +02:00'),
    (CountryName: 'South Africa'; CountryCode: 'ZA'; LanguageName: 'Xhosa'; LanguageCode: 'xh'; TimeZoneName: 'Africa/Johannesburg'; GMTOffset: 'GMT +02:00'),
    (CountryName: 'South Africa'; CountryCode: 'ZA'; LanguageName: 'Zulu'; LanguageCode: 'zu'; TimeZoneName: 'Africa/Johannesburg'; GMTOffset: 'GMT +02:00'),
    (CountryName: 'South Korea'; CountryCode: 'KR'; LanguageName: 'Korean'; LanguageCode: 'ko'; TimeZoneName: 'Asia/Seoul'; GMTOffset: 'GMT +09:00'),
    (CountryName: 'Spain'; CountryCode: 'ES'; LanguageName: 'Aragonese'; LanguageCode: 'an'; TimeZoneName: 'Africa/Ceuta'; GMTOffset: 'GMT +01:00'),
    (CountryName: 'Spain'; CountryCode: 'ES'; LanguageName: 'Aragonese'; LanguageCode: 'an'; TimeZoneName: 'Atlantic/Canary'; GMTOffset: 'GMT +00:00'),
    (CountryName: 'Spain'; CountryCode: 'ES'; LanguageName: 'Aragonese'; LanguageCode: 'an'; TimeZoneName: 'Europe/Madrid'; GMTOffset: 'GMT +01:00'),
    (CountryName: 'Spain'; CountryCode: 'ES'; LanguageName: 'Asturian'; LanguageCode: 'ast'; TimeZoneName: 'Africa/Ceuta'; GMTOffset: 'GMT +01:00'),
    (CountryName: 'Spain'; CountryCode: 'ES'; LanguageName: 'Asturian'; LanguageCode: 'ast'; TimeZoneName: 'Atlantic/Canary'; GMTOffset: 'GMT +00:00'),
    (CountryName: 'Spain'; CountryCode: 'ES'; LanguageName: 'Asturian'; LanguageCode: 'ast'; TimeZoneName: 'Europe/Madrid'; GMTOffset: 'GMT +01:00'),
    (CountryName: 'Spain'; CountryCode: 'ES'; LanguageName: 'Basque'; LanguageCode: 'eu'; TimeZoneName: 'Africa/Ceuta'; GMTOffset: 'GMT +01:00'),
    (CountryName: 'Spain'; CountryCode: 'ES'; LanguageName: 'Basque'; LanguageCode: 'eu'; TimeZoneName: 'Atlantic/Canary'; GMTOffset: 'GMT +00:00'),
    (CountryName: 'Spain'; CountryCode: 'ES'; LanguageName: 'Basque'; LanguageCode: 'eu'; TimeZoneName: 'Europe/Madrid'; GMTOffset: 'GMT +01:00'),
    (CountryName: 'Spain'; CountryCode: 'ES'; LanguageName: 'Catalan'; LanguageCode: 'ca'; TimeZoneName: 'Africa/Ceuta'; GMTOffset: 'GMT +01:00'),
    (CountryName: 'Spain'; CountryCode: 'ES'; LanguageName: 'Catalan'; LanguageCode: 'ca'; TimeZoneName: 'Atlantic/Canary'; GMTOffset: 'GMT +00:00'),
    (CountryName: 'Spain'; CountryCode: 'ES'; LanguageName: 'Catalan'; LanguageCode: 'ca'; TimeZoneName: 'Europe/Madrid'; GMTOffset: 'GMT +01:00'),
    (CountryName: 'Spain'; CountryCode: 'ES'; LanguageName: 'Galician'; LanguageCode: 'gl'; TimeZoneName: 'Africa/Ceuta'; GMTOffset: 'GMT +01:00'),
    (CountryName: 'Spain'; CountryCode: 'ES'; LanguageName: 'Galician'; LanguageCode: 'gl'; TimeZoneName: 'Atlantic/Canary'; GMTOffset: 'GMT +00:00'),
    (CountryName: 'Spain'; CountryCode: 'ES'; LanguageName: 'Galician'; LanguageCode: 'gl'; TimeZoneName: 'Europe/Madrid'; GMTOffset: 'GMT +01:00'),
    (CountryName: 'Spain'; CountryCode: 'ES'; LanguageName: 'Spanish'; LanguageCode: 'es'; TimeZoneName: 'Africa/Ceuta'; GMTOffset: 'GMT +01:00'),
    (CountryName: 'Spain'; CountryCode: 'ES'; LanguageName: 'Spanish'; LanguageCode: 'es'; TimeZoneName: 'Atlantic/Canary'; GMTOffset: 'GMT +00:00'),
    (CountryName: 'Spain'; CountryCode: 'ES'; LanguageName: 'Spanish'; LanguageCode: 'es'; TimeZoneName: 'Europe/Madrid'; GMTOffset: 'GMT +01:00'),
    (CountryName: 'Sri Lanka'; CountryCode: 'LK'; LanguageName: 'Sinhalese'; LanguageCode: 'si'; TimeZoneName: 'Asia/Colombo'; GMTOffset: 'GMT +05:30'),
    (CountryName: 'Sweden'; CountryCode: 'SE'; LanguageName: 'Swedish'; LanguageCode: 'sv'; TimeZoneName: 'Europe/Stockholm'; GMTOffset: 'GMT +01:00'),
    (CountryName: 'Switzerland'; CountryCode: 'CH'; LanguageName: 'French'; LanguageCode: 'fr-CH'; TimeZoneName: 'Europe/Zurich'; GMTOffset: 'GMT +01:00'),
    (CountryName: 'Switzerland'; CountryCode: 'CH'; LanguageName: 'German'; LanguageCode: 'de-CH'; TimeZoneName: 'Europe/Zurich'; GMTOffset: 'GMT +01:00'),
    (CountryName: 'Switzerland'; CountryCode: 'CH'; LanguageName: 'Italian'; LanguageCode: 'it-CH'; TimeZoneName: 'Europe/Zurich'; GMTOffset: 'GMT +01:00'),
    (CountryName: 'Switzerland'; CountryCode: 'CH'; LanguageName: 'Romansh'; LanguageCode: 'rm'; TimeZoneName: 'Europe/Zurich'; GMTOffset: 'GMT +01:00'),
    (CountryName: 'Tajikistan'; CountryCode: 'TJ'; LanguageName: 'Tajik'; LanguageCode: 'tg'; TimeZoneName: 'Asia/Dushanbe'; GMTOffset: 'GMT +05:00'),
    (CountryName: 'Thailand'; CountryCode: 'TH'; LanguageName: 'Thai'; LanguageCode: 'th'; TimeZoneName: 'Asia/Bangkok'; GMTOffset: 'GMT +07:00'),
    (CountryName: 'Tonga'; CountryCode: 'TO'; LanguageName: 'Tonga'; LanguageCode: 'to'; TimeZoneName: 'Pacific/Tongatapu'; GMTOffset: 'GMT +13:00'),
    (CountryName: 'Turkey'; CountryCode: 'TR'; LanguageName: 'Kurdish'; LanguageCode: 'ku'; TimeZoneName: 'Europe/Istanbul'; GMTOffset: 'GMT +03:00'),
    (CountryName: 'Turkey'; CountryCode: 'TR'; LanguageName: 'Turkish'; LanguageCode: 'tr'; TimeZoneName: 'Europe/Istanbul'; GMTOffset: 'GMT +03:00'),
    (CountryName: 'Turkmenistan'; CountryCode: 'TM'; LanguageName: 'Turkmen'; LanguageCode: 'tk'; TimeZoneName: 'Asia/Ashgabat'; GMTOffset: 'GMT +05:00'),
    (CountryName: 'Uganda'; CountryCode: 'UG'; LanguageName: 'Luganda'; LanguageCode: 'lg'; TimeZoneName: 'Africa/Kampala'; GMTOffset: 'GMT +03:00'),
    (CountryName: 'Ukraine'; CountryCode: 'UA'; LanguageName: 'Ukrainian'; LanguageCode: 'uk'; TimeZoneName: 'Europe/Kyiv'; GMTOffset: 'GMT +02:00'),
    (CountryName: 'Ukraine'; CountryCode: 'UA'; LanguageName: 'Ukrainian'; LanguageCode: 'uk'; TimeZoneName: 'Europe/Simferopol'; GMTOffset: 'GMT +03:00'),
    (CountryName: 'United Kingdom'; CountryCode: 'GB'; LanguageName: 'English'; LanguageCode: 'en-GB'; TimeZoneName: 'Europe/London'; GMTOffset: 'GMT +00:00'),
    (CountryName: 'United Kingdom'; CountryCode: 'GB'; LanguageName: 'Scots Gaelic'; LanguageCode: 'gd'; TimeZoneName: 'Europe/London'; GMTOffset: 'GMT +00:00'),
    (CountryName: 'United Kingdom'; CountryCode: 'GB'; LanguageName: 'Welsh'; LanguageCode: 'cy'; TimeZoneName: 'Europe/London'; GMTOffset: 'GMT +00:00'),
    (CountryName: 'United Kingdom (OED)'; CountryCode: 'GB'; LanguageName: 'English'; LanguageCode: 'en-GB-oxendict'; TimeZoneName: 'Europe/London'; GMTOffset: 'GMT +00:00'),
    (CountryName: 'United States'; CountryCode: 'US'; LanguageName: 'Cherokee'; LanguageCode: 'chr'; TimeZoneName: 'America/Adak'; GMTOffset: 'GMT -10:00'),
    (CountryName: 'United States'; CountryCode: 'US'; LanguageName: 'Cherokee'; LanguageCode: 'chr'; TimeZoneName: 'America/Anchorage'; GMTOffset: 'GMT -09:00'),
    (CountryName: 'United States'; CountryCode: 'US'; LanguageName: 'Cherokee'; LanguageCode: 'chr'; TimeZoneName: 'America/Boise'; GMTOffset: 'GMT -07:00'),
    (CountryName: 'United States'; CountryCode: 'US'; LanguageName: 'Cherokee'; LanguageCode: 'chr'; TimeZoneName: 'America/Chicago'; GMTOffset: 'GMT -06:00'),
    (CountryName: 'United States'; CountryCode: 'US'; LanguageName: 'Cherokee'; LanguageCode: 'chr'; TimeZoneName: 'America/Denver'; GMTOffset: 'GMT -07:00'),
    (CountryName: 'United States'; CountryCode: 'US'; LanguageName: 'Cherokee'; LanguageCode: 'chr'; TimeZoneName: 'America/Detroit'; GMTOffset: 'GMT -05:00'),
    (CountryName: 'United States'; CountryCode: 'US'; LanguageName: 'Cherokee'; LanguageCode: 'chr'; TimeZoneName: 'America/Indiana/Indianapolis'; GMTOffset: 'GMT -05:00'),
    (CountryName: 'United States'; CountryCode: 'US'; LanguageName: 'Cherokee'; LanguageCode: 'chr'; TimeZoneName: 'America/Indiana/Knox'; GMTOffset: 'GMT -06:00'),
    (CountryName: 'United States'; CountryCode: 'US'; LanguageName: 'Cherokee'; LanguageCode: 'chr'; TimeZoneName: 'America/Indiana/Marengo'; GMTOffset: 'GMT -05:00'),
    (CountryName: 'United States'; CountryCode: 'US'; LanguageName: 'Cherokee'; LanguageCode: 'chr'; TimeZoneName: 'America/Indiana/Petersburg'; GMTOffset: 'GMT -05:00'),
    (CountryName: 'United States'; CountryCode: 'US'; LanguageName: 'Cherokee'; LanguageCode: 'chr'; TimeZoneName: 'America/Indiana/Tell_City'; GMTOffset: 'GMT -06:00'),
    (CountryName: 'United States'; CountryCode: 'US'; LanguageName: 'Cherokee'; LanguageCode: 'chr'; TimeZoneName: 'America/Indiana/Vevay'; GMTOffset: 'GMT -05:00'),
    (CountryName: 'United States'; CountryCode: 'US'; LanguageName: 'Cherokee'; LanguageCode: 'chr'; TimeZoneName: 'America/Indiana/Vincennes'; GMTOffset: 'GMT -05:00'),
    (CountryName: 'United States'; CountryCode: 'US'; LanguageName: 'Cherokee'; LanguageCode: 'chr'; TimeZoneName: 'America/Indiana/Winamac'; GMTOffset: 'GMT -05:00'),
    (CountryName: 'United States'; CountryCode: 'US'; LanguageName: 'Cherokee'; LanguageCode: 'chr'; TimeZoneName: 'America/Juneau'; GMTOffset: 'GMT -09:00'),
    (CountryName: 'United States'; CountryCode: 'US'; LanguageName: 'Cherokee'; LanguageCode: 'chr'; TimeZoneName: 'America/Kentucky/Louisville'; GMTOffset: 'GMT -05:00'),
    (CountryName: 'United States'; CountryCode: 'US'; LanguageName: 'Cherokee'; LanguageCode: 'chr'; TimeZoneName: 'America/Kentucky/Monticello'; GMTOffset: 'GMT -05:00'),
    (CountryName: 'United States'; CountryCode: 'US'; LanguageName: 'Cherokee'; LanguageCode: 'chr'; TimeZoneName: 'America/Los_Angeles'; GMTOffset: 'GMT -08:00'),
    (CountryName: 'United States'; CountryCode: 'US'; LanguageName: 'Cherokee'; LanguageCode: 'chr'; TimeZoneName: 'America/Menominee'; GMTOffset: 'GMT -06:00'),
    (CountryName: 'United States'; CountryCode: 'US'; LanguageName: 'Cherokee'; LanguageCode: 'chr'; TimeZoneName: 'America/Metlakatla'; GMTOffset: 'GMT -09:00'),
    (CountryName: 'United States'; CountryCode: 'US'; LanguageName: 'Cherokee'; LanguageCode: 'chr'; TimeZoneName: 'America/New_York'; GMTOffset: 'GMT -05:00'),
    (CountryName: 'United States'; CountryCode: 'US'; LanguageName: 'Cherokee'; LanguageCode: 'chr'; TimeZoneName: 'America/Nome'; GMTOffset: 'GMT -09:00'),
    (CountryName: 'United States'; CountryCode: 'US'; LanguageName: 'Cherokee'; LanguageCode: 'chr'; TimeZoneName: 'America/North_Dakota/Beulah'; GMTOffset: 'GMT -06:00'),
    (CountryName: 'United States'; CountryCode: 'US'; LanguageName: 'Cherokee'; LanguageCode: 'chr'; TimeZoneName: 'America/North_Dakota/Center'; GMTOffset: 'GMT -06:00'),
    (CountryName: 'United States'; CountryCode: 'US'; LanguageName: 'Cherokee'; LanguageCode: 'chr'; TimeZoneName: 'America/North_Dakota/New_Salem'; GMTOffset: 'GMT -06:00'),
    (CountryName: 'United States'; CountryCode: 'US'; LanguageName: 'Cherokee'; LanguageCode: 'chr'; TimeZoneName: 'America/Phoenix'; GMTOffset: 'GMT -07:00'),
    (CountryName: 'United States'; CountryCode: 'US'; LanguageName: 'Cherokee'; LanguageCode: 'chr'; TimeZoneName: 'America/Sitka'; GMTOffset: 'GMT -09:00'),
    (CountryName: 'United States'; CountryCode: 'US'; LanguageName: 'Cherokee'; LanguageCode: 'chr'; TimeZoneName: 'America/Yakutat'; GMTOffset: 'GMT -09:00'),
    (CountryName: 'United States'; CountryCode: 'US'; LanguageName: 'Cherokee'; LanguageCode: 'chr'; TimeZoneName: 'Pacific/Honolulu'; GMTOffset: 'GMT -10:00'),
    (CountryName: 'United States'; CountryCode: 'US'; LanguageName: 'English'; LanguageCode: 'en'; TimeZoneName: 'America/Adak'; GMTOffset: 'GMT -10:00'),
    (CountryName: 'United States'; CountryCode: 'US'; LanguageName: 'English'; LanguageCode: 'en'; TimeZoneName: 'America/Anchorage'; GMTOffset: 'GMT -09:00'),
    (CountryName: 'United States'; CountryCode: 'US'; LanguageName: 'English'; LanguageCode: 'en'; TimeZoneName: 'America/Boise'; GMTOffset: 'GMT -07:00'),
    (CountryName: 'United States'; CountryCode: 'US'; LanguageName: 'English'; LanguageCode: 'en'; TimeZoneName: 'America/Chicago'; GMTOffset: 'GMT -06:00'),
    (CountryName: 'United States'; CountryCode: 'US'; LanguageName: 'English'; LanguageCode: 'en'; TimeZoneName: 'America/Denver'; GMTOffset: 'GMT -07:00'),
    (CountryName: 'United States'; CountryCode: 'US'; LanguageName: 'English'; LanguageCode: 'en'; TimeZoneName: 'America/Detroit'; GMTOffset: 'GMT -05:00'),
    (CountryName: 'United States'; CountryCode: 'US'; LanguageName: 'English'; LanguageCode: 'en'; TimeZoneName: 'America/Indiana/Indianapolis'; GMTOffset: 'GMT -05:00'),
    (CountryName: 'United States'; CountryCode: 'US'; LanguageName: 'English'; LanguageCode: 'en'; TimeZoneName: 'America/Indiana/Knox'; GMTOffset: 'GMT -06:00'),
    (CountryName: 'United States'; CountryCode: 'US'; LanguageName: 'English'; LanguageCode: 'en'; TimeZoneName: 'America/Indiana/Marengo'; GMTOffset: 'GMT -05:00'),
    (CountryName: 'United States'; CountryCode: 'US'; LanguageName: 'English'; LanguageCode: 'en'; TimeZoneName: 'America/Indiana/Petersburg'; GMTOffset: 'GMT -05:00'),
    (CountryName: 'United States'; CountryCode: 'US'; LanguageName: 'English'; LanguageCode: 'en'; TimeZoneName: 'America/Indiana/Tell_City'; GMTOffset: 'GMT -06:00'),
    (CountryName: 'United States'; CountryCode: 'US'; LanguageName: 'English'; LanguageCode: 'en'; TimeZoneName: 'America/Indiana/Vevay'; GMTOffset: 'GMT -05:00'),
    (CountryName: 'United States'; CountryCode: 'US'; LanguageName: 'English'; LanguageCode: 'en'; TimeZoneName: 'America/Indiana/Vincennes'; GMTOffset: 'GMT -05:00'),
    (CountryName: 'United States'; CountryCode: 'US'; LanguageName: 'English'; LanguageCode: 'en'; TimeZoneName: 'America/Indiana/Winamac'; GMTOffset: 'GMT -05:00'),
    (CountryName: 'United States'; CountryCode: 'US'; LanguageName: 'English'; LanguageCode: 'en'; TimeZoneName: 'America/Juneau'; GMTOffset: 'GMT -09:00'),
    (CountryName: 'United States'; CountryCode: 'US'; LanguageName: 'English'; LanguageCode: 'en'; TimeZoneName: 'America/Kentucky/Louisville'; GMTOffset: 'GMT -05:00'),
    (CountryName: 'United States'; CountryCode: 'US'; LanguageName: 'English'; LanguageCode: 'en'; TimeZoneName: 'America/Kentucky/Monticello'; GMTOffset: 'GMT -05:00'),
    (CountryName: 'United States'; CountryCode: 'US'; LanguageName: 'English'; LanguageCode: 'en'; TimeZoneName: 'America/Los_Angeles'; GMTOffset: 'GMT -08:00'),
    (CountryName: 'United States'; CountryCode: 'US'; LanguageName: 'English'; LanguageCode: 'en'; TimeZoneName: 'America/Menominee'; GMTOffset: 'GMT -06:00'),
    (CountryName: 'United States'; CountryCode: 'US'; LanguageName: 'English'; LanguageCode: 'en'; TimeZoneName: 'America/Metlakatla'; GMTOffset: 'GMT -09:00'),
    (CountryName: 'United States'; CountryCode: 'US'; LanguageName: 'English'; LanguageCode: 'en'; TimeZoneName: 'America/New_York'; GMTOffset: 'GMT -05:00'),
    (CountryName: 'United States'; CountryCode: 'US'; LanguageName: 'English'; LanguageCode: 'en'; TimeZoneName: 'America/Nome'; GMTOffset: 'GMT -09:00'),
    (CountryName: 'United States'; CountryCode: 'US'; LanguageName: 'English'; LanguageCode: 'en'; TimeZoneName: 'America/North_Dakota/Beulah'; GMTOffset: 'GMT -06:00'),
    (CountryName: 'United States'; CountryCode: 'US'; LanguageName: 'English'; LanguageCode: 'en'; TimeZoneName: 'America/North_Dakota/Center'; GMTOffset: 'GMT -06:00'),
    (CountryName: 'United States'; CountryCode: 'US'; LanguageName: 'English'; LanguageCode: 'en'; TimeZoneName: 'America/North_Dakota/New_Salem'; GMTOffset: 'GMT -06:00'),
    (CountryName: 'United States'; CountryCode: 'US'; LanguageName: 'English'; LanguageCode: 'en'; TimeZoneName: 'America/Phoenix'; GMTOffset: 'GMT -07:00'),
    (CountryName: 'United States'; CountryCode: 'US'; LanguageName: 'English'; LanguageCode: 'en'; TimeZoneName: 'America/Sitka'; GMTOffset: 'GMT -09:00'),
    (CountryName: 'United States'; CountryCode: 'US'; LanguageName: 'English'; LanguageCode: 'en'; TimeZoneName: 'America/Yakutat'; GMTOffset: 'GMT -09:00'),
    (CountryName: 'United States'; CountryCode: 'US'; LanguageName: 'English'; LanguageCode: 'en'; TimeZoneName: 'Pacific/Honolulu'; GMTOffset: 'GMT -10:00'),
    (CountryName: 'United States'; CountryCode: 'US'; LanguageName: 'Hawaiian'; LanguageCode: 'haw'; TimeZoneName: 'America/Adak'; GMTOffset: 'GMT -10:00'),
    (CountryName: 'United States'; CountryCode: 'US'; LanguageName: 'Hawaiian'; LanguageCode: 'haw'; TimeZoneName: 'America/Anchorage'; GMTOffset: 'GMT -09:00'),
    (CountryName: 'United States'; CountryCode: 'US'; LanguageName: 'Hawaiian'; LanguageCode: 'haw'; TimeZoneName: 'America/Boise'; GMTOffset: 'GMT -07:00'),
    (CountryName: 'United States'; CountryCode: 'US'; LanguageName: 'Hawaiian'; LanguageCode: 'haw'; TimeZoneName: 'America/Chicago'; GMTOffset: 'GMT -06:00'),
    (CountryName: 'United States'; CountryCode: 'US'; LanguageName: 'Hawaiian'; LanguageCode: 'haw'; TimeZoneName: 'America/Denver'; GMTOffset: 'GMT -07:00'),
    (CountryName: 'United States'; CountryCode: 'US'; LanguageName: 'Hawaiian'; LanguageCode: 'haw'; TimeZoneName: 'America/Detroit'; GMTOffset: 'GMT -05:00'),
    (CountryName: 'United States'; CountryCode: 'US'; LanguageName: 'Hawaiian'; LanguageCode: 'haw'; TimeZoneName: 'America/Indiana/Indianapolis'; GMTOffset: 'GMT -05:00'),
    (CountryName: 'United States'; CountryCode: 'US'; LanguageName: 'Hawaiian'; LanguageCode: 'haw'; TimeZoneName: 'America/Indiana/Knox'; GMTOffset: 'GMT -06:00'),
    (CountryName: 'United States'; CountryCode: 'US'; LanguageName: 'Hawaiian'; LanguageCode: 'haw'; TimeZoneName: 'America/Indiana/Marengo'; GMTOffset: 'GMT -05:00'),
    (CountryName: 'United States'; CountryCode: 'US'; LanguageName: 'Hawaiian'; LanguageCode: 'haw'; TimeZoneName: 'America/Indiana/Petersburg'; GMTOffset: 'GMT -05:00'),
    (CountryName: 'United States'; CountryCode: 'US'; LanguageName: 'Hawaiian'; LanguageCode: 'haw'; TimeZoneName: 'America/Indiana/Tell_City'; GMTOffset: 'GMT -06:00'),
    (CountryName: 'United States'; CountryCode: 'US'; LanguageName: 'Hawaiian'; LanguageCode: 'haw'; TimeZoneName: 'America/Indiana/Vevay'; GMTOffset: 'GMT -05:00'),
    (CountryName: 'United States'; CountryCode: 'US'; LanguageName: 'Hawaiian'; LanguageCode: 'haw'; TimeZoneName: 'America/Indiana/Vincennes'; GMTOffset: 'GMT -05:00'),
    (CountryName: 'United States'; CountryCode: 'US'; LanguageName: 'Hawaiian'; LanguageCode: 'haw'; TimeZoneName: 'America/Indiana/Winamac'; GMTOffset: 'GMT -05:00'),
    (CountryName: 'United States'; CountryCode: 'US'; LanguageName: 'Hawaiian'; LanguageCode: 'haw'; TimeZoneName: 'America/Juneau'; GMTOffset: 'GMT -09:00'),
    (CountryName: 'United States'; CountryCode: 'US'; LanguageName: 'Hawaiian'; LanguageCode: 'haw'; TimeZoneName: 'America/Kentucky/Louisville'; GMTOffset: 'GMT -05:00'),
    (CountryName: 'United States'; CountryCode: 'US'; LanguageName: 'Hawaiian'; LanguageCode: 'haw'; TimeZoneName: 'America/Kentucky/Monticello'; GMTOffset: 'GMT -05:00'),
    (CountryName: 'United States'; CountryCode: 'US'; LanguageName: 'Hawaiian'; LanguageCode: 'haw'; TimeZoneName: 'America/Los_Angeles'; GMTOffset: 'GMT -08:00'),
    (CountryName: 'United States'; CountryCode: 'US'; LanguageName: 'Hawaiian'; LanguageCode: 'haw'; TimeZoneName: 'America/Menominee'; GMTOffset: 'GMT -06:00'),
    (CountryName: 'United States'; CountryCode: 'US'; LanguageName: 'Hawaiian'; LanguageCode: 'haw'; TimeZoneName: 'America/Metlakatla'; GMTOffset: 'GMT -09:00'),
    (CountryName: 'United States'; CountryCode: 'US'; LanguageName: 'Hawaiian'; LanguageCode: 'haw'; TimeZoneName: 'America/New_York'; GMTOffset: 'GMT -05:00'),
    (CountryName: 'United States'; CountryCode: 'US'; LanguageName: 'Hawaiian'; LanguageCode: 'haw'; TimeZoneName: 'America/Nome'; GMTOffset: 'GMT -09:00'),
    (CountryName: 'United States'; CountryCode: 'US'; LanguageName: 'Hawaiian'; LanguageCode: 'haw'; TimeZoneName: 'America/North_Dakota/Beulah'; GMTOffset: 'GMT -06:00'),
    (CountryName: 'United States'; CountryCode: 'US'; LanguageName: 'Hawaiian'; LanguageCode: 'haw'; TimeZoneName: 'America/North_Dakota/Center'; GMTOffset: 'GMT -06:00'),
    (CountryName: 'United States'; CountryCode: 'US'; LanguageName: 'Hawaiian'; LanguageCode: 'haw'; TimeZoneName: 'America/North_Dakota/New_Salem'; GMTOffset: 'GMT -06:00'),
    (CountryName: 'United States'; CountryCode: 'US'; LanguageName: 'Hawaiian'; LanguageCode: 'haw'; TimeZoneName: 'America/Phoenix'; GMTOffset: 'GMT -07:00'),
    (CountryName: 'United States'; CountryCode: 'US'; LanguageName: 'Hawaiian'; LanguageCode: 'haw'; TimeZoneName: 'America/Sitka'; GMTOffset: 'GMT -09:00'),
    (CountryName: 'United States'; CountryCode: 'US'; LanguageName: 'Hawaiian'; LanguageCode: 'haw'; TimeZoneName: 'America/Yakutat'; GMTOffset: 'GMT -09:00'),
    (CountryName: 'United States'; CountryCode: 'US'; LanguageName: 'Hawaiian'; LanguageCode: 'haw'; TimeZoneName: 'Pacific/Honolulu'; GMTOffset: 'GMT -10:00'),
    (CountryName: 'United States'; CountryCode: 'US'; LanguageName: 'Spanish'; LanguageCode: 'es-US'; TimeZoneName: 'America/Adak'; GMTOffset: 'GMT -10:00'),
    (CountryName: 'United States'; CountryCode: 'US'; LanguageName: 'Spanish'; LanguageCode: 'es-US'; TimeZoneName: 'America/Anchorage'; GMTOffset: 'GMT -09:00'),
    (CountryName: 'United States'; CountryCode: 'US'; LanguageName: 'Spanish'; LanguageCode: 'es-US'; TimeZoneName: 'America/Boise'; GMTOffset: 'GMT -07:00'),
    (CountryName: 'United States'; CountryCode: 'US'; LanguageName: 'Spanish'; LanguageCode: 'es-US'; TimeZoneName: 'America/Chicago'; GMTOffset: 'GMT -06:00'),
    (CountryName: 'United States'; CountryCode: 'US'; LanguageName: 'Spanish'; LanguageCode: 'es-US'; TimeZoneName: 'America/Denver'; GMTOffset: 'GMT -07:00'),
    (CountryName: 'United States'; CountryCode: 'US'; LanguageName: 'Spanish'; LanguageCode: 'es-US'; TimeZoneName: 'America/Detroit'; GMTOffset: 'GMT -05:00'),
    (CountryName: 'United States'; CountryCode: 'US'; LanguageName: 'Spanish'; LanguageCode: 'es-US'; TimeZoneName: 'America/Indiana/Indianapolis'; GMTOffset: 'GMT -05:00'),
    (CountryName: 'United States'; CountryCode: 'US'; LanguageName: 'Spanish'; LanguageCode: 'es-US'; TimeZoneName: 'America/Indiana/Knox'; GMTOffset: 'GMT -06:00'),
    (CountryName: 'United States'; CountryCode: 'US'; LanguageName: 'Spanish'; LanguageCode: 'es-US'; TimeZoneName: 'America/Indiana/Marengo'; GMTOffset: 'GMT -05:00'),
    (CountryName: 'United States'; CountryCode: 'US'; LanguageName: 'Spanish'; LanguageCode: 'es-US'; TimeZoneName: 'America/Indiana/Petersburg'; GMTOffset: 'GMT -05:00'),
    (CountryName: 'United States'; CountryCode: 'US'; LanguageName: 'Spanish'; LanguageCode: 'es-US'; TimeZoneName: 'America/Indiana/Tell_City'; GMTOffset: 'GMT -06:00'),
    (CountryName: 'United States'; CountryCode: 'US'; LanguageName: 'Spanish'; LanguageCode: 'es-US'; TimeZoneName: 'America/Indiana/Vevay'; GMTOffset: 'GMT -05:00'),
    (CountryName: 'United States'; CountryCode: 'US'; LanguageName: 'Spanish'; LanguageCode: 'es-US'; TimeZoneName: 'America/Indiana/Vincennes'; GMTOffset: 'GMT -05:00'),
    (CountryName: 'United States'; CountryCode: 'US'; LanguageName: 'Spanish'; LanguageCode: 'es-US'; TimeZoneName: 'America/Indiana/Winamac'; GMTOffset: 'GMT -05:00'),
    (CountryName: 'United States'; CountryCode: 'US'; LanguageName: 'Spanish'; LanguageCode: 'es-US'; TimeZoneName: 'America/Juneau'; GMTOffset: 'GMT -09:00'),
    (CountryName: 'United States'; CountryCode: 'US'; LanguageName: 'Spanish'; LanguageCode: 'es-US'; TimeZoneName: 'America/Kentucky/Louisville'; GMTOffset: 'GMT -05:00'),
    (CountryName: 'United States'; CountryCode: 'US'; LanguageName: 'Spanish'; LanguageCode: 'es-US'; TimeZoneName: 'America/Kentucky/Monticello'; GMTOffset: 'GMT -05:00'),
    (CountryName: 'United States'; CountryCode: 'US'; LanguageName: 'Spanish'; LanguageCode: 'es-US'; TimeZoneName: 'America/Los_Angeles'; GMTOffset: 'GMT -08:00'),
    (CountryName: 'United States'; CountryCode: 'US'; LanguageName: 'Spanish'; LanguageCode: 'es-US'; TimeZoneName: 'America/Menominee'; GMTOffset: 'GMT -06:00'),
    (CountryName: 'United States'; CountryCode: 'US'; LanguageName: 'Spanish'; LanguageCode: 'es-US'; TimeZoneName: 'America/Metlakatla'; GMTOffset: 'GMT -09:00'),
    (CountryName: 'United States'; CountryCode: 'US'; LanguageName: 'Spanish'; LanguageCode: 'es-US'; TimeZoneName: 'America/New_York'; GMTOffset: 'GMT -05:00'),
    (CountryName: 'United States'; CountryCode: 'US'; LanguageName: 'Spanish'; LanguageCode: 'es-US'; TimeZoneName: 'America/Nome'; GMTOffset: 'GMT -09:00'),
    (CountryName: 'United States'; CountryCode: 'US'; LanguageName: 'Spanish'; LanguageCode: 'es-US'; TimeZoneName: 'America/North_Dakota/Beulah'; GMTOffset: 'GMT -06:00'),
    (CountryName: 'United States'; CountryCode: 'US'; LanguageName: 'Spanish'; LanguageCode: 'es-US'; TimeZoneName: 'America/North_Dakota/Center'; GMTOffset: 'GMT -06:00'),
    (CountryName: 'United States'; CountryCode: 'US'; LanguageName: 'Spanish'; LanguageCode: 'es-US'; TimeZoneName: 'America/North_Dakota/New_Salem'; GMTOffset: 'GMT -06:00'),
    (CountryName: 'United States'; CountryCode: 'US'; LanguageName: 'Spanish'; LanguageCode: 'es-US'; TimeZoneName: 'America/Phoenix'; GMTOffset: 'GMT -07:00'),
    (CountryName: 'United States'; CountryCode: 'US'; LanguageName: 'Spanish'; LanguageCode: 'es-US'; TimeZoneName: 'America/Sitka'; GMTOffset: 'GMT -09:00'),
    (CountryName: 'United States'; CountryCode: 'US'; LanguageName: 'Spanish'; LanguageCode: 'es-US'; TimeZoneName: 'America/Yakutat'; GMTOffset: 'GMT -09:00'),
    (CountryName: 'United States'; CountryCode: 'US'; LanguageName: 'Spanish'; LanguageCode: 'es-US'; TimeZoneName: 'Pacific/Honolulu'; GMTOffset: 'GMT -10:00'),
    (CountryName: 'Uruguay'; CountryCode: 'UY'; LanguageName: 'Spanish'; LanguageCode: 'es-UY'; TimeZoneName: 'America/Montevideo'; GMTOffset: 'GMT -03:00'),
    (CountryName: 'Uzbekistan'; CountryCode: 'UZ'; LanguageName: 'Uzbek'; LanguageCode: 'uz'; TimeZoneName: 'Asia/Samarkand'; GMTOffset: 'GMT +05:00'),
    (CountryName: 'Uzbekistan'; CountryCode: 'UZ'; LanguageName: 'Uzbek'; LanguageCode: 'uz'; TimeZoneName: 'Asia/Tashkent'; GMTOffset: 'GMT +05:00'),
    (CountryName: 'Vatican'; CountryCode: 'VA'; LanguageName: 'Latin'; LanguageCode: 'la'; TimeZoneName: 'Europe/Vatican'; GMTOffset: 'GMT +01:00'),
    (CountryName: 'Zimbabwe'; CountryCode: 'ZW'; LanguageName: 'Shona'; LanguageCode: 'sn'; TimeZoneName: 'Africa/Harare'; GMTOffset: 'GMT +02:00')
  );


implementation

uses System.IOUtils; // <<< Убираем StrUtils отсюда

// --- Объединенная функция парсинга смещения (Упрощенная) --- 
function ExtractOffset(const GMTOffset: string; out Hours: Integer; out Minutes: Integer): Boolean; // Возвращаем старое имя
var
  TrimmedOffset, NumPart: string;
  ColonPos, Sign: Integer; // <<< Переименовали P_Colon
  // Len, SignPos, DigitPos больше не нужны в этой версии
begin
  Hours := 0;
  Minutes := 0;
  // Result := False; // TryStrToInt вернет False при ошибке

  TrimmedOffset := Trim(GMTOffset);

  // Частный случай "GMT" (если вдруг он есть)
  if Length(TrimmedOffset) = 3 then
    Exit(True); // Hours=0, Minutes=0

  // Определяем знак по 5-му символу (1-based index)
  Sign := 1;
  if TrimmedOffset[5] = '-' then // Позиция знака
    Sign := -1;

  // Извлекаем числовую часть после знака (начиная с 6-го символа)
  NumPart := Copy(TrimmedOffset, 6, MaxInt);

  // Разделяем на часы и минуты
  ColonPos := Pos(':', NumPart); // <<< Используем новое имя
  if ColonPos > 0 then // <<< Используем новое имя
  begin
    // Формат HH:MM
    Result := TryStrToInt(Copy(NumPart, 1, ColonPos - 1), Hours) and // <<< Используем новое имя
              TryStrToInt(Copy(NumPart, ColonPos + 1, MaxInt), Minutes); // <<< Используем новое имя
  end
  else
  begin
    // Формат HH
    Result := TryStrToInt(NumPart, Hours);
    // Minutes остаются 0
  end;

  // Применяем знак, если парсинг был успешен
  if Result then
  begin
    Hours := Hours * Sign;
    Minutes := Minutes * Sign;
  end;
end;

// --- Старые функции парсинга (УДАЛИТЬ) --- 
// function ExtractOffsetHours(const GMTOffset: string): Integer; ... end;
// function ExtractOffsetMinutes(const GMTOffset: string): Integer; ... end;

// --- Компаратор для сортировки TTimeZoneSortItem --- 
function CompareTimeZones(const Item1, Item2: TTimeZoneSortItem): Integer;
begin
  // Сначала по часам
  Result := Item1.OffsetHours - Item2.OffsetHours;
  if Result = 0 then
  begin
    // Потом по минутам
    Result := Item1.OffsetMinutes - Item2.OffsetMinutes;
    if Result = 0 then
    begin
      // Затем по отображаемому имени (алфавитно)
      Result := CompareText(Item1.DisplayText, Item2.DisplayText);
    end;
  end;
end;

{ Загружает уникальный список языков в компонент TStrings }
procedure LoadLanguagesToStrings(AStrings: TStrings);
var
  I: Integer;
  AddedCodes: TStringList;
  LangCode: string;
begin
  if not Assigned(AStrings) then
    Exit;

  AStrings.BeginUpdate;
  try
    AStrings.Clear;
    AddedCodes := TStringList.Create;
    try
      AddedCodes.Sorted := True;
      AddedCodes.Duplicates := dupIgnore;

      for I := 0 to High(COUNTRY_INFOS) do
      begin
        LangCode := Trim(COUNTRY_INFOS[I].LanguageCode);
        if (LangCode <> '') then
        begin
          if AddedCodes.IndexOf(LangCode) = -1 then
          begin
            AddedCodes.Add(LangCode); 
            AStrings.AddObject(Trim(COUNTRY_INFOS[I].LanguageName) + ' (' + Trim(COUNTRY_INFOS[I].CountryName) + ')', TObject(I)); // Новый формат
          end;
        end;
      end;
      // Сортировка здесь тоже не нужна, если она будет в вызывающем коде
      // AStrings.Sort;
    finally
      AddedCodes.Free;
    end;
  finally
    AStrings.EndUpdate;
  end;
end;


{ Загружает уникальный список часовых поясов в компонент TStrings }
procedure LoadTimezonesToStrings(AStrings: TStrings);
var
  I, J, N: Integer; // Добавляем J и N сюда
  AddedNames: TStringList; 
  TempList: TList<TTimeZoneSortItem>; 
  SortItem, TempItem: TTimeZoneSortItem; // Добавляем TempItem сюда
  TZName, GMTOffset, DisplayText: string;
  Swapped: Boolean; // Добавляем Swapped сюда
begin
  if not Assigned(AStrings) then
    Exit;

  AStrings.BeginUpdate;
  // Убираем создание NegativeList, ZeroList, PositiveList, ReversedNegativeList
  TempList := TList<TTimeZoneSortItem>.Create; // Создаем дженерик список
  AddedNames := TStringList.Create;
  try
    AStrings.Clear;
    AddedNames.Sorted := True; // Для быстрой проверки уникальности имен
    AddedNames.Duplicates := dupIgnore;

    // 1. Заполняем TempList уникальными значениями
    for I := 0 to High(COUNTRY_INFOS) do
    begin
      TZName := Trim(COUNTRY_INFOS[I].TimeZoneName);
      GMTOffset := Trim(COUNTRY_INFOS[I].GMTOffset);
      
      if (TZName <> '') and (AddedNames.IndexOf(TZName) = -1) then
      begin
        AddedNames.Add(TZName); // Отмечаем имя как добавленное
        
        // Формируем строку и элемент для сортировки
        DisplayText := Format('(%s) %s', [GMTOffset, TZName]);
        SortItem.DisplayText := DisplayText;
        SortItem.OriginalIndex := I;
        
        // !!! Используем функцию с правильным именем !!!
        if ExtractOffset(GMTOffset, SortItem.OffsetHours, SortItem.OffsetMinutes) then 
        begin
          // Парсинг успешен, добавляем элемент
          TempList.Add(SortItem); 
        end
        else
        begin
          // Ошибка парсинга (маловероятно с упрощенной версией, но оставим)
          // TFile.AppendAllText('debug_parse_errors.log', 'Error parsing (simplified): ' + GMTOffset + #13#10);
        end;
      end;
    end;

    // 2. Сортируем TempList с помощью кастомного компаратора
    TempList.Sort(TComparer<TTimeZoneSortItem>.Construct(CompareTimeZones)); // <<< Возвращаем стандартную сортировку

    // !!! Ручная пузырьковая сортировка для диагностики !!!
    // N := TempList.Count; // ... (весь блок пузырьковой сортировки комментируем или удаляем)
    // ...
    // !!! Конец ручной сортировки !!!

    // 3. Заполняем итоговый список AStrings из отсортированного TempList
    for SortItem in TempList do
    begin
        AStrings.AddObject(SortItem.DisplayText, TObject(SortItem.OriginalIndex));
    end;

  finally
    AddedNames.Free;
    TempList.Free; // Освобождаем дженерик список
    AStrings.EndUpdate;
  end;
end;

// Функция получения имени языка по его коду
function GetLanguageName(const ALangCode: string): string;
var
  J: Integer;
  BaseCode: string;
  Parts: TStringDynArray; // <<< Оставляем короткое имя
begin
  Result := ALangCode; // По умолчанию вернём код
  
  // Если код пустой или специальный, вернём его как есть
  if (ALangCode = '') or (ALangCode = 'auto') or (ALangCode = 'real') then
    Exit;

  // Получаем базовый код языка (первую часть до дефиса)
  BaseCode := GetBaseLangCode(ALangCode);

  // Ищем соответствие в массиве COUNTRY_INFOS
  for J := Low(COUNTRY_INFOS) to High(COUNTRY_INFOS) do
  begin
    if SameText(GetBaseLangCode(COUNTRY_INFOS[J].LanguageCode), BaseCode) then
    begin
      // Нашли язык, возвращаем его название и код страны в скобках, если он есть
      Result := COUNTRY_INFOS[J].LanguageName;
      // Если в коде языка есть страна (например, en-US), добавляем её в скобках
      Parts := SplitString(ALangCode, '-'); // <<< Оставляем короткое имя
      if Length(Parts) > 1 then
        Result := Result + ' (' + Parts[1] + ')';
      Exit;
    end;
  end;
end;

// Вспомогательная функция для получения базового кода языка
function GetBaseLangCode(const LangCode: string): string;
var
  Parts: TStringDynArray; // <<< Оставляем короткое имя
begin
  Parts := SplitString(LangCode, '-'); // <<< Оставляем короткое имя
  if Length(Parts) > 0 then
    Result := Parts[0].ToLower
  else
    Result := LangCode.ToLower;
end;

// --- Новая функция: Получить код страны по коду языка ---
function GetCountryCodeByLanguageCode(const LangCode: string): string;
var
  LowerLangCode: string;
  I: Integer;
begin
  Result := '';

  if LangCode = '' then
    Exit;

  LowerLangCode := Trim(LowerCase(LangCode));

  for I := Low(COUNTRY_INFOS) to High(COUNTRY_INFOS) do
  begin
    if SameText(COUNTRY_INFOS[I].LanguageCode, LowerLangCode) then
    begin
      Result := COUNTRY_INFOS[I].CountryCode;
      Exit;
    end;
  end;

end;

// --- Новая функция: Получить индекс таймзоны по имени ---
function GetTimezoneIndexByTimeZoneName(const ATimeZoneName: string): Integer; // <<< Переименовываем
var
  I: Integer;
  TrimmedName: string;
begin
  Result := -1; // По умолчанию не найдено
  TrimmedName := Trim(ATimezoneName);

  if TrimmedName = '' then
    Exit; // Не ищем пустую строку

  for I := Low(COUNTRY_INFOS) to High(COUNTRY_INFOS) do
  begin
    if SameText(Trim(COUNTRY_INFOS[I].TimeZoneName), TrimmedName) then
    begin
      Result := I;
      Exit; // Нашли первое совпадение, выходим
    end;
  end;
end;

// --- Новая функция: Получить имя таймзоны по индексу ---
function GetTimeZoneNameByIndex(Index: Integer): string;
begin
  Result := ''; // По умолчанию пустая строка

  // Проверяем, находится ли индекс в допустимых границах массива
  if (Index >= Low(COUNTRY_INFOS)) and (Index <= High(COUNTRY_INFOS)) then
  begin
    Result := Trim(COUNTRY_INFOS[Index].TimeZoneName);
  end;
end;

end.

