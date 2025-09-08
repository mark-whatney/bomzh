unit bh_DBConsts;

interface

const
  // --- Имена таблиц ---
  TABLE_PROFILES = 'profile_table'; // Имя таблицы профилей
  TABLE_PROXIES = 'proxy_table';   // Имя таблицы прокси

  // --- Общие поля ---
  FIELD_ID = 'id';                 // Поле ID (первичный ключ)
  FIELD_IS_DELETED = 'is_deleted';     // Поле флага удаления
  FIELD_CREATED_AT = 'created_at';     // Поле даты создания
  FIELD_UPDATED_AT = 'updated_at';     // Поле даты обновления
  FIELD_DELETED_AT = 'deleted_at';     // Поле даты удаления

  // --- Поля таблицы profile_table ---
  PROFILE_FIELD_HASH = 'hash';               // Поле хеша профиля
  PROFILE_FIELD_PROFILE_ID = 'profile_id';     // Поле ID профиля (строка)
  PROFILE_FIELD_PROFILE_NAME = 'profile_name';   // Поле имени профиля
  PROFILE_FIELD_PROFILE_TYPE = 'profile_type';   // Поле типа профиля
  PROFILE_FIELD_PROXY_ID = 'proxy_id';         // Поле ID связанного прокси
  PROFILE_FIELD_PROXY_MODE = 'proxy_mode';       // Поле режима использования прокси
  PROFILE_FIELD_LANGUAGE_MODE = 'language_mode'; // Поле режима языка
  PROFILE_FIELD_NOTE = 'note';               // Поле заметки
  PROFILE_FIELD_USER_AGENT = 'user_agent';       // Поле User-Agent
  PROFILE_FIELD_LANGUAGE = 'language';         // Поле языка браузера
  PROFILE_FIELD_ACCEPT_LANGUAGE = 'accept_language'; // Поле Accept-Language
  PROFILE_FIELD_PATH = 'path';               // Поле пути к профилю
  PROFILE_FIELD_CHROME_ID = 'chrome_id';         // Поле ID процесса Chrome
  PROFILE_FIELD_HOMEPAGE = 'homepage';         // Поле домашней страницы
  PROFILE_FIELD_TIMEZONE = 'timezone';         // Поле часового пояса
  PROFILE_FIELD_AUTO_LANGUAGE = 'auto_language';       // Поле автоопределения языка
  PROFILE_FIELD_ACCEPT_LANGUAGE_MODE = 'accept_language_mode'; // Поле режима Accept-Language
  PROFILE_FIELD_AUTO_TIMEZONE = 'auto_timezone';       // Поле автоопределения часового пояса
  PROFILE_FIELD_AUTO_USER_AGENT = 'auto_useragent';     // Поле автоопределения User-Agent
  PROFILE_FIELD_AUTO_PATH = 'auto_path';           // Поле автоопределения пути

  // --- Поля таблицы proxy_table ---
  PROXY_FIELD_NAME = 'name';               // Поле имени прокси
  PROXY_FIELD_PROXY_TYPE = 'proxy_type';       // Поле типа прокси
  PROXY_FIELD_HOST = 'host';               // Поле хоста прокси
  PROXY_FIELD_PORT = 'port';               // Поле порта прокси
  PROXY_FIELD_USERNAME = 'username';         // Поле имени пользователя
  PROXY_FIELD_PASSWORD = 'password';         // Поле пароля
  PROXY_FIELD_STATUS = 'status';             // Поле статуса прокси
  PROXY_FIELD_COUNTRY = 'country';           // Поле страны
  PROXY_FIELD_CITY = 'city';               // Поле города
  PROXY_FIELD_TIMEZONE = 'timezone';         // Поле часового пояса (дублирует профиль, но для прокси)
  PROXY_FIELD_GEO = 'geo';                 // Поле гео-координат

implementation

end. 