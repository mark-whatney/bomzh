unit bh_languages;

interface

uses
  System.Classes, System.SysUtils;

type
  // Структура для хранения информации о языке
  TLanguageInfo = record
    LanguageName: string; // Название языка
    LanguageCode: string; // Код языка
    CountryName: string;  // Название страны
  end;

// Массив с информацией о языках (отсортирован по названию языка)
const
  LANGUAGES: array[0..182] of TLanguageInfo = (
    (LanguageName: 'Afrikaans'; LanguageCode: 'af'; CountryName: 'South Africa'),
    (LanguageName: 'Albanian'; LanguageCode: 'sq'; CountryName: 'Albania'),
    (LanguageName: 'Amharic'; LanguageCode: 'am'; CountryName: 'Ethiopia'),
    (LanguageName: 'Arabic'; LanguageCode: 'ar'; CountryName: 'Saudi Arabia'),
    (LanguageName: 'Aragonese'; LanguageCode: 'an'; CountryName: 'Spain'),
    (LanguageName: 'Armenian'; LanguageCode: 'hy'; CountryName: 'Armenia'),
    (LanguageName: 'Assamese'; LanguageCode: 'as'; CountryName: 'India'),
    (LanguageName: 'Asturian'; LanguageCode: 'ast'; CountryName: 'Spain'),
    (LanguageName: 'Aymara'; LanguageCode: 'ay'; CountryName: 'Bolivia'),
    (LanguageName: 'Azerbaijani'; LanguageCode: 'az'; CountryName: 'Azerbaijan'),
    (LanguageName: 'Bambara'; LanguageCode: 'bm'; CountryName: 'Mali'),
    (LanguageName: 'Basque'; LanguageCode: 'eu'; CountryName: 'Spain'),
    (LanguageName: 'Belarusian'; LanguageCode: 'be'; CountryName: 'Belarus'),
    (LanguageName: 'Bengali'; LanguageCode: 'bn'; CountryName: 'Bangladesh'),
    (LanguageName: 'Bhojpuri'; LanguageCode: 'bho'; CountryName: 'India'),
    (LanguageName: 'Bosnian'; LanguageCode: 'bs'; CountryName: 'Bosnia and Herzegovina'),
    (LanguageName: 'Breton'; LanguageCode: 'br'; CountryName: 'France'),
    (LanguageName: 'Bulgarian'; LanguageCode: 'bg'; CountryName: 'Bulgaria'),
    (LanguageName: 'Burmese'; LanguageCode: 'my'; CountryName: 'Myanmar'),
    (LanguageName: 'Cambodian'; LanguageCode: 'km'; CountryName: 'Cambodia'),
    (LanguageName: 'Catalan'; LanguageCode: 'ca'; CountryName: 'Spain'),
    (LanguageName: 'Cebuano'; LanguageCode: 'ceb'; CountryName: 'Philippines'),
    (LanguageName: 'Cherokee'; LanguageCode: 'chr'; CountryName: 'United States'),
    (LanguageName: 'Chinese'; LanguageCode: 'zh'; CountryName: 'China'),
    (LanguageName: 'Chinese'; LanguageCode: 'zh-CN'; CountryName: 'China'),
    (LanguageName: 'Chinese'; LanguageCode: 'zh-HK'; CountryName: 'Hong Kong'),
    (LanguageName: 'Chinese'; LanguageCode: 'zh-TW'; CountryName: 'Taiwan'),
    (LanguageName: 'Corsican'; LanguageCode: 'co'; CountryName: 'France'),
    (LanguageName: 'Croatian'; LanguageCode: 'hr'; CountryName: 'Croatia'),
    (LanguageName: 'Czech'; LanguageCode: 'cs'; CountryName: 'Czech Republic'),
    (LanguageName: 'Danish'; LanguageCode: 'da'; CountryName: 'Denmark'),
    (LanguageName: 'Dhivehi'; LanguageCode: 'dv'; CountryName: 'Maldives'),
    (LanguageName: 'Dutch'; LanguageCode: 'nl'; CountryName: 'Netherlands'),
    (LanguageName: 'Dogri'; LanguageCode: 'doi'; CountryName: 'India'),
    (LanguageName: 'English'; LanguageCode: 'en'; CountryName: 'United States'),
    (LanguageName: 'English'; LanguageCode: 'en-AU'; CountryName: 'Australia'),
    (LanguageName: 'English'; LanguageCode: 'en-CA'; CountryName: 'Canada'),
    (LanguageName: 'English'; LanguageCode: 'en-GB'; CountryName: 'United Kingdom'),
    (LanguageName: 'English'; LanguageCode: 'en-GB-oxendict'; CountryName: 'United Kingdom (OED)'),
    (LanguageName: 'English'; LanguageCode: 'en-IE'; CountryName: 'Ireland'),
    (LanguageName: 'English'; LanguageCode: 'en-IN'; CountryName: 'India'),
    (LanguageName: 'English'; LanguageCode: 'en-NZ'; CountryName: 'New Zealand'),
    (LanguageName: 'English'; LanguageCode: 'en-US'; CountryName: 'United States'),
    (LanguageName: 'English'; LanguageCode: 'en-ZA'; CountryName: 'South Africa'),
    (LanguageName: 'Esperanto'; LanguageCode: 'eo'; CountryName: 'International'),
    (LanguageName: 'Estonian'; LanguageCode: 'et'; CountryName: 'Estonia'),
    (LanguageName: 'Ewe'; LanguageCode: 'ee'; CountryName: 'Ghana'),
    (LanguageName: 'Faroese'; LanguageCode: 'fo'; CountryName: 'Faroe Islands'),
    (LanguageName: 'Filipino'; LanguageCode: 'fil'; CountryName: 'Philippines'),
    (LanguageName: 'Finnish'; LanguageCode: 'fi'; CountryName: 'Finland'),
    (LanguageName: 'French'; LanguageCode: 'fr'; CountryName: 'France'),
    (LanguageName: 'French'; LanguageCode: 'fr-CA'; CountryName: 'Canada'),
    (LanguageName: 'French'; LanguageCode: 'fr-CH'; CountryName: 'Switzerland'),
    (LanguageName: 'French'; LanguageCode: 'fr-FR'; CountryName: 'France'),
    (LanguageName: 'Frisian'; LanguageCode: 'fy'; CountryName: 'Netherlands'),
    (LanguageName: 'Galician'; LanguageCode: 'gl'; CountryName: 'Spain'),
    (LanguageName: 'Georgian'; LanguageCode: 'ka'; CountryName: 'Georgia'),
    (LanguageName: 'German'; LanguageCode: 'de'; CountryName: 'Germany'),
    (LanguageName: 'German'; LanguageCode: 'de-AT'; CountryName: 'Austria'),
    (LanguageName: 'German'; LanguageCode: 'de-CH'; CountryName: 'Switzerland'),
    (LanguageName: 'German'; LanguageCode: 'de-DE'; CountryName: 'Germany'),
    (LanguageName: 'German'; LanguageCode: 'de-LI'; CountryName: 'Liechtenstein'),
    (LanguageName: 'Greek'; LanguageCode: 'el'; CountryName: 'Greece'),
    (LanguageName: 'Guarani'; LanguageCode: 'gn'; CountryName: 'Paraguay'),
    (LanguageName: 'Gujarati'; LanguageCode: 'gu'; CountryName: 'India'),
    (LanguageName: 'Haitian Creole'; LanguageCode: 'ht'; CountryName: 'Haiti'),
    (LanguageName: 'Hausa'; LanguageCode: 'ha'; CountryName: 'Nigeria'),
    (LanguageName: 'Hawaiian'; LanguageCode: 'haw'; CountryName: 'United States'),
    (LanguageName: 'Hebrew'; LanguageCode: 'he'; CountryName: 'Israel'),
    (LanguageName: 'Hindi'; LanguageCode: 'hi'; CountryName: 'India'),
    (LanguageName: 'Hmong'; LanguageCode: 'hmn'; CountryName: 'China'),
    (LanguageName: 'Hungarian'; LanguageCode: 'hu'; CountryName: 'Hungary'),
    (LanguageName: 'Icelandic'; LanguageCode: 'is'; CountryName: 'Iceland'),
    (LanguageName: 'Igbo'; LanguageCode: 'ig'; CountryName: 'Nigeria'),
    (LanguageName: 'Ilocano'; LanguageCode: 'ilo'; CountryName: 'Philippines'),
    (LanguageName: 'Indonesian'; LanguageCode: 'id'; CountryName: 'Indonesia'),
    (LanguageName: 'Interlingua'; LanguageCode: 'ia'; CountryName: 'International'),
    (LanguageName: 'Irish'; LanguageCode: 'ga'; CountryName: 'Ireland'),
    (LanguageName: 'Italian'; LanguageCode: 'it'; CountryName: 'Italy'),
    (LanguageName: 'Italian'; LanguageCode: 'it-CH'; CountryName: 'Switzerland'),
    (LanguageName: 'Italian'; LanguageCode: 'it-IT'; CountryName: 'Italy'),
    (LanguageName: 'Japanese'; LanguageCode: 'ja'; CountryName: 'Japan'),
    (LanguageName: 'Javanese'; LanguageCode: 'jv'; CountryName: 'Indonesia'),
    (LanguageName: 'Kannada'; LanguageCode: 'kn'; CountryName: 'India'),
    (LanguageName: 'Kazakh'; LanguageCode: 'kk'; CountryName: 'Kazakhstan'),
    (LanguageName: 'Kinyarwanda'; LanguageCode: 'rw'; CountryName: 'Rwanda'),
    (LanguageName: 'Konkani'; LanguageCode: 'kok'; CountryName: 'India'),
    (LanguageName: 'Korean'; LanguageCode: 'ko'; CountryName: 'South Korea'),
    (LanguageName: 'Krio'; LanguageCode: 'kri'; CountryName: 'Sierra Leone'),
    (LanguageName: 'Kurdish'; LanguageCode: 'ku'; CountryName: 'Turkey'),
    (LanguageName: 'Kurdish (Arabic), Sorani'; LanguageCode: 'ckb'; CountryName: 'Iraq'),
    (LanguageName: 'Kyrgyz'; LanguageCode: 'ky'; CountryName: 'Kyrgyzstan'),
    (LanguageName: 'Laothian'; LanguageCode: 'lo'; CountryName: 'Laos'),
    (LanguageName: 'Latin'; LanguageCode: 'la'; CountryName: 'Vatican'),
    (LanguageName: 'Latvian'; LanguageCode: 'lv'; CountryName: 'Latvia'),
    (LanguageName: 'Lingala'; LanguageCode: 'ln'; CountryName: 'Congo'),
    (LanguageName: 'Lithuanian'; LanguageCode: 'lt'; CountryName: 'Lithuania'),
    (LanguageName: 'Luganda'; LanguageCode: 'lg'; CountryName: 'Uganda'),
    (LanguageName: 'Luxembourgish'; LanguageCode: 'lb'; CountryName: 'Luxembourg'),
    (LanguageName: 'Macedonian'; LanguageCode: 'mk'; CountryName: 'North Macedonia'),
    (LanguageName: 'Maithili'; LanguageCode: 'mai'; CountryName: 'India'),
    (LanguageName: 'Malagasy'; LanguageCode: 'mg'; CountryName: 'Madagascar'),
    (LanguageName: 'Malay'; LanguageCode: 'ms'; CountryName: 'Malaysia'),
    (LanguageName: 'Malayalam'; LanguageCode: 'ml'; CountryName: 'India'),
    (LanguageName: 'Maltese'; LanguageCode: 'mt'; CountryName: 'Malta'),
    (LanguageName: 'Manipuri (Meitei Mayek)'; LanguageCode: 'mni-Mtei'; CountryName: 'India'),
    (LanguageName: 'Maori'; LanguageCode: 'mi'; CountryName: 'New Zealand'),
    (LanguageName: 'Marathi'; LanguageCode: 'mr'; CountryName: 'India'),
    (LanguageName: 'Mizo'; LanguageCode: 'lus'; CountryName: 'India'),
    (LanguageName: 'Moldavian'; LanguageCode: 'mo'; CountryName: 'Moldova'),
    (LanguageName: 'Mongolian'; LanguageCode: 'mn'; CountryName: 'Mongolia'),
    (LanguageName: 'Nepali'; LanguageCode: 'ne'; CountryName: 'Nepal'),
    (LanguageName: 'Norwegian'; LanguageCode: 'no'; CountryName: 'Norway'),
    (LanguageName: 'Norwegian (Bokmal)'; LanguageCode: 'nb'; CountryName: 'Norway'),
    (LanguageName: 'Norwegian (Nynorsk)'; LanguageCode: 'nn'; CountryName: 'Norway'),
    (LanguageName: 'Nyanja'; LanguageCode: 'ny'; CountryName: 'Malawi'),
    (LanguageName: 'Occitan'; LanguageCode: 'oc'; CountryName: 'France'),
    (LanguageName: 'Odia (Oriya)'; LanguageCode: 'or'; CountryName: 'India'),
    (LanguageName: 'Oromo'; LanguageCode: 'om'; CountryName: 'Ethiopia'),
    (LanguageName: 'Pashto'; LanguageCode: 'ps'; CountryName: 'Afghanistan'),
    (LanguageName: 'Persian'; LanguageCode: 'fa'; CountryName: 'Iran'),
    (LanguageName: 'Polish'; LanguageCode: 'pl'; CountryName: 'Poland'),
    (LanguageName: 'Portuguese'; LanguageCode: 'pt'; CountryName: 'Portugal'),
    (LanguageName: 'Portuguese'; LanguageCode: 'pt-BR'; CountryName: 'Brazil'),
    (LanguageName: 'Portuguese'; LanguageCode: 'pt-PT'; CountryName: 'Portugal'),
    (LanguageName: 'Punjabi'; LanguageCode: 'pa'; CountryName: 'India'),
    (LanguageName: 'Quechua'; LanguageCode: 'qu'; CountryName: 'Peru'),
    (LanguageName: 'Romansh'; LanguageCode: 'rm'; CountryName: 'Switzerland'),
    (LanguageName: 'Romanian'; LanguageCode: 'ro'; CountryName: 'Romania'),
    (LanguageName: 'Russian'; LanguageCode: 'ru'; CountryName: 'Russia'),
    (LanguageName: 'Samoan'; LanguageCode: 'sm'; CountryName: 'Samoa'),
    (LanguageName: 'Sanskrit'; LanguageCode: 'sa'; CountryName: 'India'),
    (LanguageName: 'Scots Gaelic'; LanguageCode: 'gd'; CountryName: 'United Kingdom'),
    (LanguageName: 'Serbian'; LanguageCode: 'sr'; CountryName: 'Serbia'),
    (LanguageName: 'Serbo-Croatian'; LanguageCode: 'sh'; CountryName: 'Serbia'),
    (LanguageName: 'Sesotho'; LanguageCode: 'st'; CountryName: 'Lesotho'),
    (LanguageName: 'Sepedi'; LanguageCode: 'nso'; CountryName: 'South Africa'),
    (LanguageName: 'Shona'; LanguageCode: 'sn'; CountryName: 'Zimbabwe'),
    (LanguageName: 'Sindhi'; LanguageCode: 'sd'; CountryName: 'Pakistan'),
    (LanguageName: 'Sinhalese'; LanguageCode: 'si'; CountryName: 'Sri Lanka'),
    (LanguageName: 'Slovak'; LanguageCode: 'sk'; CountryName: 'Slovakia'),
    (LanguageName: 'Slovenian'; LanguageCode: 'sl'; CountryName: 'Slovenia'),
    (LanguageName: 'Somali'; LanguageCode: 'so'; CountryName: 'Somalia'),
    (LanguageName: 'Spanish'; LanguageCode: 'es'; CountryName: 'Spain'),
    (LanguageName: 'Spanish'; LanguageCode: 'es-419'; CountryName: 'Latin America'),
    (LanguageName: 'Spanish'; LanguageCode: 'es-AR'; CountryName: 'Argentina'),
    (LanguageName: 'Spanish'; LanguageCode: 'es-CL'; CountryName: 'Chile'),
    (LanguageName: 'Spanish'; LanguageCode: 'es-CO'; CountryName: 'Colombia'),
    (LanguageName: 'Spanish'; LanguageCode: 'es-CR'; CountryName: 'Costa Rica'),
    (LanguageName: 'Spanish'; LanguageCode: 'es-ES'; CountryName: 'Spain'),
    (LanguageName: 'Spanish'; LanguageCode: 'es-HN'; CountryName: 'Honduras'),
    (LanguageName: 'Spanish'; LanguageCode: 'es-MX'; CountryName: 'Mexico'),
    (LanguageName: 'Spanish'; LanguageCode: 'es-PE'; CountryName: 'Peru'),
    (LanguageName: 'Spanish'; LanguageCode: 'es-US'; CountryName: 'United States'),
    (LanguageName: 'Spanish'; LanguageCode: 'es-UY'; CountryName: 'Uruguay'),
    (LanguageName: 'Spanish'; LanguageCode: 'es-VE'; CountryName: 'Venezuela'),
    (LanguageName: 'Sundanese'; LanguageCode: 'su'; CountryName: 'Indonesia'),
    (LanguageName: 'Swahili'; LanguageCode: 'sw'; CountryName: 'Tanzania'),
    (LanguageName: 'Swedish'; LanguageCode: 'sv'; CountryName: 'Sweden'),
    (LanguageName: 'Tajik'; LanguageCode: 'tg'; CountryName: 'Tajikistan'),
    (LanguageName: 'Tamil'; LanguageCode: 'ta'; CountryName: 'India'),
    (LanguageName: 'Tatar'; LanguageCode: 'tt'; CountryName: 'Russia'),
    (LanguageName: 'Telugu'; LanguageCode: 'te'; CountryName: 'India'),
    (LanguageName: 'Thai'; LanguageCode: 'th'; CountryName: 'Thailand'),
    (LanguageName: 'Tigrinya'; LanguageCode: 'ti'; CountryName: 'Eritrea'),
    (LanguageName: 'Tonga'; LanguageCode: 'to'; CountryName: 'Tonga'),
    (LanguageName: 'Tsonga'; LanguageCode: 'ts'; CountryName: 'South Africa'),
    (LanguageName: 'Tswana'; LanguageCode: 'tn'; CountryName: 'Botswana'),
    (LanguageName: 'Turkish'; LanguageCode: 'tr'; CountryName: 'Turkey'),
    (LanguageName: 'Turkmen'; LanguageCode: 'tk'; CountryName: 'Turkmenistan'),
    (LanguageName: 'Twi'; LanguageCode: 'ak'; CountryName: 'Ghana'),
    (LanguageName: 'Ukrainian'; LanguageCode: 'uk'; CountryName: 'Ukraine'),
    (LanguageName: 'Urdu'; LanguageCode: 'ur'; CountryName: 'Pakistan'),
    (LanguageName: 'Uyghur'; LanguageCode: 'ug'; CountryName: 'China'),
    (LanguageName: 'Uzbek'; LanguageCode: 'uz'; CountryName: 'Uzbekistan'),
    (LanguageName: 'Vietnamese'; LanguageCode: 'vi'; CountryName: 'Vietnam'),
    (LanguageName: 'Walloon'; LanguageCode: 'wa'; CountryName: 'Belgium'),
    (LanguageName: 'Welsh'; LanguageCode: 'cy'; CountryName: 'United Kingdom'),
    (LanguageName: 'Wolof'; LanguageCode: 'wo'; CountryName: 'Senegal'),
    (LanguageName: 'Xhosa'; LanguageCode: 'xh'; CountryName: 'South Africa'),
    (LanguageName: 'Yiddish'; LanguageCode: 'yi'; CountryName: 'Israel'),
    (LanguageName: 'Yoruba'; LanguageCode: 'yo'; CountryName: 'Nigeria'),
    (LanguageName: 'Zulu'; LanguageCode: 'zu'; CountryName: 'South Africa')
  );

// Вспомогательные функции для работы с массивом языков
function GetLanguageNameByCode(const ACode: string): string;
function GetLanguageInfoByCode(const ACode: string): TLanguageInfo;
procedure LoadLanguagesToStrings(AStrings: TStrings);

implementation

{ Возвращает название языка по его коду }
function GetLanguageNameByCode(const ACode: string): string;
var
  I: Integer;
begin
  Result := '';
  
  for I := Low(LANGUAGES) to High(LANGUAGES) do
    if SameText(LANGUAGES[I].LanguageCode, ACode) then
    begin
      Result := LANGUAGES[I].LanguageName;
      Break;
    end;
end;

{ Возвращает информацию о языке по его коду }
function GetLanguageInfoByCode(const ACode: string): TLanguageInfo;
var
  I: Integer;
begin
  // По умолчанию - первый язык в списке
  Result := LANGUAGES[0];
  
  for I := Low(LANGUAGES) to High(LANGUAGES) do
    if SameText(LANGUAGES[I].LanguageCode, ACode) then
    begin
      Result := LANGUAGES[I];
      Break;
    end;
end;

{ Загружает список языков в компонент TStrings }
procedure LoadLanguagesToStrings(AStrings: TStrings);
var
  I: Integer;
begin
  if AStrings = nil then
    Exit;
    
  AStrings.Clear;
  
  for I := Low(LANGUAGES) to High(LANGUAGES) do
    AStrings.AddObject(
      Format('%s (%s)', [LANGUAGES[I].LanguageName, LANGUAGES[I].CountryName]),
      TObject(I)
    );
end;

end. 