unit bh_ProfileForm;

interface

uses
  // WinAPI
  Winapi.Windows, Winapi.Messages,

  // System
  System.SysUtils, System.Variants, System.Classes,

  // VCL - основные
  Vcl.Graphics, Vcl.Controls, Vcl.Forms, Vcl.Dialogs, Vcl.StdCtrls,
  Vcl.ExtCtrls, Vcl.Mask, Vcl.ComCtrls,

  // Пользовательские модули
  bh_DataModule, bh_Types, bh_tools,
  bh_AutoMode,
  bh_array;

type
  TProfileFormCloseEvent = procedure(Sender: TObject) of object;

  TProfileForm = class(TForm)
    pnlButtons: TPanel;
    btnSave: TButton;
    btnCancel: TButton;
    ScrollBox1: TScrollBox;
    pnlSystem: TPanel;
    pnlMACAdress: TPanel;
    Panel3: TPanel;
    Label2: TLabel;
    ComboBox2: TComboBox;
    pnlMemory: TPanel;
    Panel5: TPanel;
    Label3: TLabel;
    ComboBox3: TComboBox;
    pnlProcessor: TPanel;
    Panel7: TPanel;
    Label4: TLabel;
    ComboBox4: TComboBox;
    pnlOS: TPanel;
    Panel9: TPanel;
    Label5: TLabel;
    ComboBox5: TComboBox;
    pnlNameAndType: TPanel;
    pnlProfileName: TPanel;
    edtProfileName: TLabeledEdit;
    pnlProfileType: TPanel;
    lblProfileType: TLabel;
    cmbProfileType: TComboBox;
    edtNote: TLabeledEdit;
    edtHomePage: TLabeledEdit;
    pnlSystemHeader: TPanel;
    Shape1: TShape;
    Label6: TLabel;
    pnlMain: TPanel;
    pnlMainHeader: TPanel;
    lblMainHeader: TLabel;
    pnlLocation: TPanel;
    pnlLocationHeader: TPanel;
    shpLocationHeader: TShape;
    lblLocationHeader: TLabel;
    pnlGeo: TPanel;
    PanelOther: TPanel;
    pnlOtherHeader: TPanel;
    Shape4: TShape;
    Label7: TLabel;
    Panel13: TPanel;
    Panel17: TPanel;
    Label9: TLabel;
    Panel18: TPanel;
    ComboBox8: TComboBox;
    Panel19: TPanel;
    Panel20: TPanel;
    Label11: TLabel;
    ComboBox9: TComboBox;
    scrlParams: TScrollBox;
    pnlParamsHeader: TPanel;
    Shape5: TShape;
    Label13: TLabel;
    pnlLanguage: TPanel;
    pnlLanguageHeader: TPanel;
    lblLanguageHeader: TLabel;
    cmbLanguage: TComboBox;
    shpMainHeader: TShape;
    shpLanguageHeader: TShape;
    pnlLanguageMode: TPanel;
    lblLanguage: TLabel;
    rbLanguageManual: TRadioButton;
    rbLanguageAuto: TRadioButton;
    rbLanguageReal: TRadioButton;
    cmbProxy: TComboBox;
    pnlProxyMode: TPanel;
    lblProxy: TLabel;
    rbProxyManual: TRadioButton;
    rbProxyAuto: TRadioButton;
    rbProxyReal: TRadioButton;
    pnlAcceptLanguageMode: TPanel;
    lblAcceptLanguage: TLabel;
    rbAcceptLanguageAuto: TRadioButton;
    rbAcceptLanguageReal: TRadioButton;
    rbAcceptLanguageManual: TRadioButton;
    cmbTimezone: TComboBox;
    pnlTimezoneMode: TPanel;
    rbTimezoneManual: TRadioButton;
    rbTimezoneAuto: TRadioButton;
    rbTimezoneReal: TRadioButton;
    lblTimezone: TLabel;
    pnlGeoMode: TPanel;
    lblGeo: TLabel;
    RadioButton4: TRadioButton;
    RadioButton5: TRadioButton;
    RadioButton6: TRadioButton;
    lvParamsInfo: TListView;
    edtAcceptLanguage: TEdit;
    edtLongtitude: TLabeledEdit;
    edtLatitude: TLabeledEdit;

    procedure ScrollBoxMouseWheel(Sender: TObject; Shift: TShiftState; WheelDelta: Integer; MousePos: TPoint;
      var Handled: Boolean);

    procedure UpdateProxyList;
    procedure cmbProxyChange(Sender: TObject);
    procedure btnSaveClick(Sender: TObject);
    procedure rbModeClick(Sender: TObject);
    procedure cmbLanguageChange(Sender: TObject);

    procedure ProxyModeClick(Sender: TObject);
    procedure AcceptLanguageModeClick(Sender: TObject);
    procedure TimezoneModeClick(Sender: TObject);
    procedure FormCreate(Sender: TObject);
    procedure LanguageModeClick(Sender: TObject);
    procedure edtProfileNameChange(Sender: TObject);
    procedure cmbProfileTypeChange(Sender: TObject);
    procedure cmbTimezoneChange(Sender: TObject);

  private
    FId: Integer; // ID записи в БД (id)

    FOnClose: TProfileFormCloseEvent;
    FProfile: TProfile;
    FUpdatingControls: Boolean; // <<< Флаг для предотвращения рекурсивных вызовов

    procedure UpdateProxyDisplay;
    procedure UpdateLanguageDisplay;
    procedure UpdateAcceptLanguageDisplay;
    procedure UpdateTimezoneDisplay;
    procedure LoadProfile;

    procedure UpdateProfileData;
    procedure UpdateParamsListView;
  public
    function EditProfile(AId: Integer = 0): Integer;
    property OnClose: TProfileFormCloseEvent read FOnClose write FOnClose;

  end;

var
  ProfileForm: TProfileForm; // Добавляем глобальную переменную

implementation

{$R *.dfm}

function TProfileForm.EditProfile(AId: Integer = 0): Integer;
begin
  FId := AId;

  UpdateProxyList;

  LoadProfile;
  UpdateProfileData;

  Result := ShowModal;
end;

procedure TProfileForm.edtProfileNameChange(Sender: TObject);
begin
  FProfile.ProfileName := edtProfileName.Text;

  UpdateParamsListView;
end;

procedure TProfileForm.FormCreate(Sender: TObject);
begin
  LoadLanguagesToStrings(cmbLanguage.Items);
  LoadTimezonesToStrings(cmbTimezone.Items);
end;

procedure TProfileForm.LoadProfile;
begin
  // Если это существующий профиль (ID > 0)
  if FId > 0 then
  begin
    // Получаем профиль по ID
    FProfile := MyDataModule.GetProfileById(FId);

    // Если профиль не найден, создаём пустой
    if not Assigned(FProfile) then
    begin
      FProfile := TProfile.Create;
      FId := 0; // Сбрасываем ID (новый профиль)
    end;
  end
  else
  begin
    // Создаём новый пустой профиль
    FProfile := TProfile.Create;
  end;
end;

procedure TProfileForm.UpdateProfileData;
var
  I: Integer;
  OriginalIndex: Integer;
  TimeZoneCode: string;
  LanguageCode: string;
  StoredLanguageCode: string;
  // StoredTimeZoneName: string; // Не используется
begin
  if not Assigned(FProfile) then
    Exit;

  // Заполняем поля формы данными из профиля
  edtProfileName.Text := FProfile.ProfileName;
  edtNote.Text := FProfile.Note;
  edtHomePage.Text := FProfile.HomePage;

  // Устанавливаем тип профиля
  if (FProfile.ProfileType >= 0) and (FProfile.ProfileType < cmbProfileType.Items.Count) then
    cmbProfileType.ItemIndex := FProfile.ProfileType
  else
    cmbProfileType.ItemIndex := 0;

  // Обновляем состояние ВСЕХ контролов прокси
  UpdateProxyDisplay;

  // Обновляем состояние ВСЕХ контролов языка
  UpdateLanguageDisplay;

  // Обновляем состояние ВСЕХ контролов Accept-Language
  UpdateAcceptLanguageDisplay;

  // Обновляем состояние ВСЕХ контролов Timezone
  UpdateTimezoneDisplay;

  // Вызываем заполнение ListView в конце
  UpdateParamsListView;
end;

procedure TProfileForm.ScrollBoxMouseWheel(Sender: TObject; Shift: TShiftState; WheelDelta: Integer; MousePos: TPoint;
  var Handled: Boolean);
const
  WHEEL_DELTA = 48; // Шаг прокрутки в пикселях
begin
  with ScrollBox1.VertScrollBar do
  begin
    // Прокручиваем вверх или вниз в зависимости от направления колеса
    Position := Position - (WheelDelta div 120 * WHEEL_DELTA);
    Handled := True;
  end;
end;

procedure TProfileForm.UpdateProxyList;
var
  Proxy: TProxy;
  I: Integer;
begin
  cmbProxy.Items.Clear;

  // Добавляем все прокси из списка в комбобокс
  I := 1;
  for Proxy in MyDataModule.ProxyList do
  begin
    cmbProxy.Items.AddObject(Format('%d [ID:%d] %s (%s:%d, %s)', [I, // Порядковый номер через переменную i
      Proxy.Id, Proxy.Name, Proxy.Host, Proxy.Port, ProxyTypeToStr(Proxy.ProxyType)]), TObject(Proxy.Id));
    Inc(I);
  end;

  // Выбираем первый элемент если список не пуст
  if cmbProxy.Items.Count > 0 then
    cmbProxy.ItemIndex := 0;
end;

procedure TProfileForm.cmbProfileTypeChange(Sender: TObject);
begin
  FProfile.ProfileType := cmbProfileType.ItemIndex;
  UpdateParamsListView;
end;

procedure TProfileForm.cmbProxyChange(Sender: TObject);
begin
  if FUpdatingControls then
    Exit; // <<< Проверка флага (на всякий случай)

  // Обновляем информацию при изменении выбранного прокси
  UpdateParamsListView;
end;

procedure TProfileForm.rbModeClick(Sender: TObject);
begin
  cmbTimezone.Enabled := rbTimezoneManual.Checked;
end;

procedure TProfileForm.cmbLanguageChange(Sender: TObject);
var
  SelectedIndex: Integer;
  OriginalIndex: Integer;
begin
  if FUpdatingControls then
    Exit; // <<< Проверка флага

  // Реагируем на изменение только в режиме Manual
  if rbLanguageManual.Checked then
  begin
    // Проверяем, что профиль существует
    if not Assigned(FProfile) then
      Exit;

    SelectedIndex := cmbLanguage.ItemIndex;
    if SelectedIndex >= 0 then
    begin
      // Получаем исходный индекс из объекта элемента списка
      OriginalIndex := Integer(cmbLanguage.Items.Objects[SelectedIndex]);
      // Записываем КОД языка в профиль
      FProfile.Language := COUNTRY_INFOS[OriginalIndex].LanguageCode;
    end
    else
    begin
      // Если ничего не выбрано, очищаем язык в профиле
      FProfile.Language := '';
    end;

    // Обновляем список параметров, чтобы показать изменение
    UpdateParamsListView;
  end;
  // Если режим не Manual, ничего не делаем при изменении комбо-бокса
end;

// Вспомогательные функции для преобразования Enum в строку (если их еще нет)
function ModeToStr(ModeValue: Integer; ModeType: string = ''): string;
begin
  case ModeValue of
    0:
      Result := 'Auto';
    1:
      Result := 'Real';
    2:
      Result := 'Manual';
  else
    // Добавь здесь обработку специфичных режимов (Noise, Masked, Blocked)
    // Пример:
    // if ModeType = 'Geo' then case ModeValue of 3: Result := 'Blocked' end;
    // if ModeType = 'Canvas' then case ModeValue of 3: Result := 'Noise' end;
    if Result = '' then
      Result := 'Unknown (' + IntToStr(ModeValue) + ')';
  end;
end;

// Функция для получения строки прокси (нужно адаптировать под твою логику)
function GetProxyDisplayString(AProfile: TProfile): string;
begin
  if not Assigned(AProfile) then
    Exit('');
  case AProfile.ProxyMode of
    pmAuto:
      Result := 'Auto';
    pmReal:
      Result := '(System Proxy)'; // или 'Disabled'
    pmManual:
      begin
        if AProfile.ProxyId > 0 then
        begin
          // TODO: Заменить на получение реального имени прокси по ID
          // var Proxy: TProxy := MyDataModule.GetProxyById(AProfile.ProxyId);
          // if Assigned(Proxy) then Result := Proxy.Name else Result := 'Manual (ID: ' + IntToStr(AProfile.ProxyId) + ')';
          Result := 'Manual (ID: ' + IntToStr(AProfile.ProxyId) + ')';
        end
        else
          Result := 'Manual (None Selected)';
      end;
  else
    Result := 'Unknown';
  end;
end;

// ██████  ██████   ██████  ██   ██ ██    ██  █████   ██████  ███████
// ██   ██ ██   ██ ██    ██  ██ ██   ██  ██
// ██████  ██████  ██    ██   ███     ████
// ██      ██   ██ ██    ██  ██ ██     ██
// ██      ██   ██  ██████  ██   ██    ██

{ Proxy begin }

procedure TProfileForm.UpdateProxyDisplay;
var
  FoundIndex: Integer;
begin
  if not Assigned(FProfile) then
    Exit;

  FUpdatingControls := True; // <<< Устанавливаем флаг
  try
    // 1. Устанавливаем значения по умолчанию
    cmbProxy.Enabled := False;
    cmbProxy.ItemIndex := -1;

    // 2. Устанавливаем RadioButton и Enabled для Manual
    case FProfile.ProxyMode of
      pmAuto:
        rbProxyAuto.Checked := True;
      pmReal:
        rbProxyReal.Checked := True;
      pmManual:
        begin
          rbProxyManual.Checked := True;
          cmbProxy.Enabled := True;
        end;
    else // Неизвестный режим
      rbProxyManual.Checked := True;
      cmbProxy.Enabled := True;
    end; // case

    // 3. Ищем и устанавливаем ItemIndex для Auto и Manual, если есть ProxyId
    if ((FProfile.ProxyMode = pmAuto) or (FProfile.ProxyMode = pmManual)) and (FProfile.ProxyId > 0) then
    begin
      for FoundIndex := 0 to cmbProxy.Items.Count - 1 do
      begin
        if Integer(cmbProxy.Items.Objects[FoundIndex]) = FProfile.ProxyId then
        begin
          cmbProxy.ItemIndex := FoundIndex;
          Break;
        end;
      end;
      // Если не найден, ItemIndex остается -1
    end;
  finally
    FUpdatingControls := False; // <<< Сбрасываем флаг
  end;
end;

// --- ProxyModeClick устанавливает FProfile и вызывает UpdateProxyDisplay ---
procedure TProfileForm.ProxyModeClick(Sender: TObject);
var
  AutoProxy: TProxy;
  ManualProxyId: Integer;
begin
  if FUpdatingControls then
    Exit; // <<< Проверка флага

  if not Assigned(FProfile) then
    Exit;

  if rbProxyAuto.Checked then
  begin
    FProfile.ProxyMode := pmAuto;
    AutoProxy := GetAutoModeProxy;
    if Assigned(AutoProxy) then
      FProfile.ProxyId := AutoProxy.Id
    else
      FProfile.ProxyId := -1;
  end
  else if rbProxyReal.Checked then
  begin
    FProfile.ProxyMode := pmReal;
    FProfile.ProxyId := 0;
  end
  else if rbProxyManual.Checked then
  begin
    FProfile.ProxyMode := pmManual;
    if cmbProxy.ItemIndex >= 0 then
      ManualProxyId := Integer(cmbProxy.Items.Objects[cmbProxy.ItemIndex])
    else
      ManualProxyId := 0;
    FProfile.ProxyId := ManualProxyId;
  end;

  UpdateProxyDisplay; // Обновляем отображение контролов прокси

  UpdateParamsListView; // Обновляем общий список параметров
end;

{ Proxy end }

// ██       █████  ███    ██  ██████  ██    ██  █████   ██████  ███████
// ██      ██   ██ ████   ██ ██       ██    ██ ██   ██ ██       ██
// ██      ███████ ██ ██  ██ ██   ███ ██    ██ ███████ ██   ███ █████
// ██      ██   ██ ██  ██ ██ ██    ██ ██    ██ ██   ██ ██    ██ ██
// ███████ ██   ██ ██   ████  ██████   ██████  ██   ██  ██████  ███████

{ Language begin }

procedure TProfileForm.UpdateLanguageDisplay;
var
  FoundIndex, OriginalIndex: Integer;
  StoredLanguageCode: string;
  LanguageToFind: string;
begin
  if not Assigned(FProfile) then
    Exit;

  // Временно отключаем обработчик события OnClick для радиокнопок
  FUpdatingControls := True; // <<< Устанавливаем флаг

  try
    // 1. Устанавливаем значения по умолчанию
    cmbLanguage.ItemIndex := -1;

    // 2. Устанавливаем RadioButton и Enabled для Manual
    case FProfile.LanguageMode of
      lmAuto:
        begin
          rbLanguageAuto.Checked := True;
          cmbLanguage.Enabled := False;
          // В режиме Auto определяем язык, чтобы показать его в комбобоксе
          LanguageToFind := FProfile.Language;
          if (LanguageToFind = 'auto') then
            LanguageToFind := GetAutoModeLanguage(FProfile.ProxyId);
        end;
      lmReal:
        begin
          rbLanguageReal.Checked := True;
          cmbLanguage.Enabled := False;
          // В будущем можно получить реальный системный язык
          LanguageToFind := ''; // Пока оставляем пустым
        end;
      lmManual:
        begin
          rbLanguageManual.Checked := True;
          cmbLanguage.Enabled := True;
          LanguageToFind := FProfile.Language;
        end;
    else // Неизвестный режим
      rbLanguageManual.Checked := True;
      cmbLanguage.Enabled := True;
      LanguageToFind := FProfile.Language;
    end; // case

    // 3. Ищем и устанавливаем ItemIndex для соответствующего языка
    if (LanguageToFind <> '') and (LanguageToFind <> 'auto') and (LanguageToFind <> 'real') then
    begin
      for FoundIndex := 0 to cmbLanguage.Items.Count - 1 do
      begin
        OriginalIndex := Integer(cmbLanguage.Items.Objects[FoundIndex]);
        if (OriginalIndex >= Low(COUNTRY_INFOS)) and (OriginalIndex <= High(COUNTRY_INFOS)) then
        begin
          StoredLanguageCode := COUNTRY_INFOS[OriginalIndex].LanguageCode;
          if SameText(StoredLanguageCode, LanguageToFind) then
          begin
            cmbLanguage.ItemIndex := FoundIndex;
            Break;
          end;
        end;
      end;
      // Если не найден, ItemIndex остается -1
    end;
  finally
    // Восстанавливаем обработчик события
    FUpdatingControls := False; // <<< Сбрасываем флаг
  end;
end;

procedure TProfileForm.LanguageModeClick(Sender: TObject);
var
  SelectedMode: TLanguageMode;
  SelectedIndex: Integer;
  OriginalIndex: Integer;
  SelectedLangCode: string;
begin
  if FUpdatingControls then
    Exit; // <<< Проверка флага

  if not Assigned(FProfile) then
    Exit;

  // 1. Определяем выбранный режим
  if rbLanguageAuto.Checked then
    SelectedMode := lmAuto
  else if rbLanguageReal.Checked then
    SelectedMode := lmReal
  else if rbLanguageManual.Checked then
    SelectedMode := lmManual
  else
    SelectedMode := lmManual; // По умолчанию

  // 2. Устанавливаем режим и язык в FProfile
  FProfile.LanguageMode := SelectedMode;

  case SelectedMode of
    lmAuto:
      FProfile.Language := GetAutoModeLanguage(FProfile.ProxyId);
    lmReal:
      FProfile.Language := '';
    lmManual:
      begin
        SelectedIndex := cmbLanguage.ItemIndex;
        if SelectedIndex >= 0 then
        begin
          OriginalIndex := Integer(cmbLanguage.Items.Objects[SelectedIndex]);
          if (OriginalIndex >= Low(COUNTRY_INFOS)) and (OriginalIndex <= High(COUNTRY_INFOS)) then
            SelectedLangCode := COUNTRY_INFOS[OriginalIndex].LanguageCode
          else
            SelectedLangCode := 'en'; // Ошибка индекса
        end
        else
          SelectedLangCode := 'en'; // Ничего не выбрано
        FProfile.Language := SelectedLangCode;
      end;
  end;

  // 3. Обновляем отображение контролов языка
  UpdateLanguageDisplay;

  // 4. Обновляем ListView
  UpdateParamsListView;
end;

{ Language end }

/// █████   ██████  ██████ ███████ ██████  ████████       ██       █████  ███    ██  ██████
// ██   ██ ██      ██      ██      ██   ██    ██          ██      ██   ██ ████   ██ ██
// ███████ ██      ██      █████   ██████     ██    █████ ██      ███████ ██ ██  ██ ██   ███
// ██   ██ ██      ██      ██      ██         ██          ██      ██   ██ ██  ██ ██ ██    ██
// ██   ██  ██████  ██████ ███████ ██         ██          ███████ ██   ██ ██   ████  ██████

{ AcceptLanguage begin }

// --- Обновляет состояние контролов Accept-Language ---
procedure TProfileForm.UpdateAcceptLanguageDisplay;
var
  FUpdatingControls: Boolean;
begin
  if not Assigned(FProfile) then
    Exit;

  FUpdatingControls := True; // <<< Устанавливаем флаг

  try
    // Устанавливаем RadioButton
    case FProfile.AcceptLanguageMode of
      almAuto:
        rbAcceptLanguageAuto.Checked := True;
      almReal:
        rbAcceptLanguageReal.Checked := True;
      almManual:
        rbAcceptLanguageManual.Checked := True;
    else
      rbAcceptLanguageManual.Checked := True; // По умолчанию
    end;

    // Устанавливаем Enabled и Text для edtAcceptLanguage
    edtAcceptLanguage.Enabled := (FProfile.AcceptLanguageMode = almManual);

    if FProfile.AcceptLanguageMode = almReal then
      edtAcceptLanguage.Text := '(Uses real system value)'
    else
      edtAcceptLanguage.Text := FProfile.AcceptLanguage;

  finally
    FUpdatingControls := False; // <<< Сбрасываем флаг
  end;
end;

procedure TProfileForm.AcceptLanguageModeClick(Sender: TObject);
var
  SelectedMode: TAcceptLanguageMode;
  LangCode: string;
begin
  if FUpdatingControls then
    Exit; // <<< Проверка флага

  if not Assigned(FProfile) then
    Exit;

  // 1. Определяем выбранный режим
  if rbAcceptLanguageAuto.Checked then
    SelectedMode := almAuto
  else if rbAcceptLanguageReal.Checked then
    SelectedMode := almReal
  else if rbAcceptLanguageManual.Checked then
    SelectedMode := almManual
  else
    SelectedMode := almManual; // По умолчанию

  // 2. Устанавливаем режим в FProfile
  FProfile.AcceptLanguageMode := SelectedMode;

  // 3. Устанавливаем значение AcceptLanguage в FProfile для Auto и Real
  case SelectedMode of
    almAuto:
      begin
        FProfile.AcceptLanguage := GetAutoModeAcceptLanguage(FProfile.Language);
      end;
    almReal:
      FProfile.AcceptLanguage := '\'; // Специальное значение для Real
    almManual:
      // Оставляем текущее значение FProfile.AcceptLanguage
      // Оно будет взято из edtAcceptLanguage при сохранении
      FProfile.AcceptLanguage := edtAcceptLanguage.Text;
    // Сразу обновляем на случай, если пользователь переключится обратно

  end;

  // 4. Обновляем отображение контролов Accept-Language
  UpdateAcceptLanguageDisplay;

  // 5. Обновляем ListView
  UpdateParamsListView;
end;

{ AcceptLanguage end }

/// ████████ ██ ███    ███ ███████ ███████  ██████  ███    ██ ███████
/// /  ██    ██ ████  ████ ██         ███  ██    ██ ████   ██ ██
/// /  ██    ██ ██ ████ ██ █████     ███   ██    ██ ██ ██  ██ █████
/// /  ██    ██ ██  ██  ██ ██       ███    ██    ██ ██  ██ ██ ██
/// /  ██    ██ ██      ██ ███████ ███████  ██████  ██   ████ ███████

{ Timezone begin }

// --- Обновляет состояние контролов Timezone ---
procedure TProfileForm.UpdateTimezoneDisplay;
var
  Timezone: String;
  I: Integer;
begin
  if FUpdatingControls then
    Exit; // <<< Проверка флага

  if not Assigned(FProfile) then
    Exit;

  Timezone := FProfile.Timezone;
  try
    // 1. Устанавливаем значения по умолчанию
    cmbTimezone.ItemIndex := -1;

    // 2. Устанавливаем RadioButton и Enabled для Manual
    case FProfile.TimezoneMode of
      tmAuto:
        rbTimezoneAuto.Checked := True;
      tmReal:
        rbTimezoneReal.Checked := True;
      tmManual:
        rbTimezoneManual.Checked := True;
    end; // case

    cmbTimezone.Enabled := (FProfile.TimezoneMode = tmManual);

    // 3. Ищем и устанавливаем ItemIndex для соответствующей таймзоны
    // Используем новую функцию для поиска целевого OriginalIndex
    var TargetOriginalIndex := GetTimezoneIndexByTimeZoneName(Timezone);

    if TargetOriginalIndex >= 0 then // Если таймзона найдена в COUNTRY_INFOS
    begin
      for I := 0 to cmbTimezone.Items.Count - 1 do
      begin
        // Сравниваем OriginalIndex из объекта элемента с целевым индексом
        if Integer(cmbTimezone.Items.Objects[I]) = TargetOriginalIndex then
        begin
          cmbTimezone.ItemIndex := I;
          Break; // Нашли, выходим из цикла
        end;
      end;
    end;
    // Если TargetOriginalIndex = -1 или элемент не найден в комбобоксе,
    // то cmbTimezone.ItemIndex останется -1 (установлено по умолчанию в начале)

  finally
    FUpdatingControls := False; // <<< Сбрасываем флаг
  end;
end;

// --- Обработчик клика по RadioButton режима Timezone ---
procedure TProfileForm.TimezoneModeClick(Sender: TObject);
var
  SelectedMode: TTimezoneMode;
  SelectedIndex: Integer;
  SelectedTimeZone: string;
begin
  if FUpdatingControls then
    Exit; // <<< Проверка флага

  if not Assigned(FProfile) then
    Exit;

  // 1. Определяем выбранный режим
  if rbTimezoneAuto.Checked then
    SelectedMode := tmAuto
  else if rbTimezoneReal.Checked then
    SelectedMode := tmReal
  else if rbTimezoneManual.Checked then
    SelectedMode := tmManual
  else
    SelectedMode := tmManual; // По умолчанию

  // 2. Устанавливаем режим в FProfile
  FProfile.TimezoneMode := SelectedMode;

  // 3. Устанавливаем значение Timezone в FProfile для Auto и Real
  case SelectedMode of
    tmAuto:
      FProfile.Timezone := GetAutoModeTimeZone(FProfile.ProxyId);
    tmReal:
      FProfile.Timezone := '\'; // Специальное значение для Real
    tmManual:
      begin
        SelectedIndex := cmbTimezone.ItemIndex;
        if SelectedIndex >= 0 then
          SelectedTimeZone := cmbTimezone.Items[SelectedIndex]
        else if cmbTimezone.Items.Count > 0 then
          SelectedTimeZone := cmbTimezone.Items[0] // Берем первый, если ничего не выбрано
        else
          SelectedTimeZone := 'Etc/GMT'; // Значение по умолчанию, если список пуст

        FProfile.Timezone := SelectedTimeZone;
      end;
  end;

  // 4. Обновляем отображение контролов Timezone
  UpdateTimezoneDisplay;

  // 5. Обновляем ListView
  UpdateParamsListView;
end;

// --- Обработчик изменения выбора в cmbTimezone ---
procedure TProfileForm.cmbTimezoneChange(Sender: TObject);
begin
  if FUpdatingControls then
    Exit; // <<< Проверка флага

  // Реагируем на изменение только в режиме Manual
  if Assigned(FProfile) and (FProfile.TimezoneMode = tmManual) then
  begin
    if cmbTimezone.ItemIndex >= 0 then
      FProfile.Timezone := GetTimeZoneNameByIndex(Integer(cmbTimezone.Items.Objects[cmbTimezone.ItemIndex]))
    else
      FProfile.Timezone := ''; // Если ничего не выбрано

    // Обновляем список параметров
    UpdateParamsListView;
  end;
end;

{ Timezone end }

// --- Обработчик кнопки Сохранить ---
procedure TProfileForm.btnSaveClick(Sender: TObject);
begin
  // Сохраняем профиль в базу данных
  if MyDataModule.SaveProfile(FProfile) then
  begin
    if FId = 0 then
      FId := FProfile.Id;
    if Assigned(FOnClose) then
      FOnClose(Self);
    ModalResult := mrOK;
  end
  else
  begin
    ShowMessage('Ошибка при сохранении профиля!');
  end;

end;

// --- Процедура для заполнения ListView ---
procedure TProfileForm.UpdateParamsListView;
var
  Item: TListItem;
  ProfileTypeStr: string;
  ProxyName: string;
  ProxyModeStr: string; // Строка для режима прокси
  ProxyValueStr: string; // Строка для значения прокси
  LanguageModeStr: string; // Строка для режима языка
  LanguageValueStr: string; // Строка для значения языка
  AcceptLanguageModeStr: string; // Строка для режима Accept-Language
  AcceptLanguageValueStr: string; // Строка для значения Accept-Language
  TimezoneModeStr: string; // Строка для режима Timezone
  TimeZoneValueStr: string; // Строка для значения Timezone
  GeoModeStr: string; // Строка для режима геолокации
  GeoValueStr: string; // Строка для значения геолокации
  I: Integer;

  // Локальная процедура: Добавляет строку с режимом во вторую колонку и значением в третью
  procedure AddParam(const ACaption, AMode, AValue: string);
  begin
    Item := lvParamsInfo.Items.Add;
    Item.Caption := ACaption;      // Первая колонка (Параметр)
    Item.SubItems.Add(AMode);      // Вторая колонка (Режим)
    Item.SubItems.Add(AValue);     // Третья колонка (Значение)
  end;

begin
  if not Assigned(lvParamsInfo) or not Assigned(FProfile) then
    Exit;

  // --- Определяем строки режима и значения для каждого параметра ---

  // Тип профиля (нет режима)
  if (FProfile.ProfileType >= 0) and (FProfile.ProfileType < cmbProfileType.Items.Count) then
    ProfileTypeStr := cmbProfileType.Items[FProfile.ProfileType]
  else
    ProfileTypeStr := 'Unknown';

  // Прокси
  case FProfile.ProxyMode of
    pmAuto:
      begin
        ProxyModeStr := 'Auto';
        if FProfile.ProxyId > 0 then
        begin
          var Proxy := MyDataModule.GetProxyById(FProfile.ProxyId);
          if Assigned(Proxy) then ProxyValueStr := Proxy.Name else ProxyValueStr := '(Invalid ID: ' + IntToStr(FProfile.ProxyId) + ')';
        end
        else ProxyValueStr := '(No proxy determined)';
      end;
    pmReal:
      begin
        ProxyModeStr := 'Real';
        ProxyValueStr := 'System Proxy';
      end;
    pmManual:
      begin
        ProxyModeStr := 'Manual';
        if FProfile.ProxyId > 0 then
        begin
          var Proxy := MyDataModule.GetProxyById(FProfile.ProxyId);
          if Assigned(Proxy) then ProxyValueStr := Proxy.Name else ProxyValueStr := '(Invalid ID: ' + IntToStr(FProfile.ProxyId) + ')';
        end
        else ProxyValueStr := 'None selected';
      end;
  else
    begin
      ProxyModeStr := 'Unknown';
      ProxyValueStr := '';
    end;
  end;

  // Язык
  case FProfile.LanguageMode of
    lmAuto:
      begin
        LanguageModeStr := 'Auto';
        var LanguageCode := FProfile.Language;
        if (LanguageCode = '') or (LanguageCode = 'auto') then // Если пустой или 'auto', получаем актуальный
           LanguageCode := GetAutoModeLanguage(FProfile.ProxyId);
        LanguageValueStr := GetLanguageName(LanguageCode) + ' (' + LanguageCode + ')'; // Показываем имя и код
      end;
    lmReal:
      begin
        LanguageModeStr := 'Real';
        LanguageValueStr := 'System Language'; // TODO: Получать реальный язык
      end;
    lmManual:
      begin
        LanguageModeStr := 'Manual';
        LanguageValueStr := GetLanguageName(FProfile.Language) + ' (' + FProfile.Language + ')';
      end;
  else
    begin
      LanguageModeStr := 'Unknown';
      LanguageValueStr := FProfile.Language;
    end;
  end;

  // Accept-Language
  case FProfile.AcceptLanguageMode of
    almAuto:
      begin
        AcceptLanguageModeStr := 'Auto';
        AcceptLanguageValueStr := FProfile.AcceptLanguage; // Уже сгенерировано
      end;
    almReal:
      begin
        AcceptLanguageModeStr := 'Real';
        AcceptLanguageValueStr := 'System Value'; // TODO: Получать реальное значение
      end;
    almManual:
      begin
        AcceptLanguageModeStr := 'Manual';
        AcceptLanguageValueStr := FProfile.AcceptLanguage;
      end;
  else
      begin
        AcceptLanguageModeStr := 'Unknown';
        AcceptLanguageValueStr := FProfile.AcceptLanguage;
      end;
  end;

  // Часовой пояс (Timezone)
  case FProfile.TimezoneMode of
    tmAuto:
      begin
        TimezoneModeStr := 'Auto';
        TimeZoneValueStr := FProfile.Timezone; // Уже определено
      end;
    tmReal:
      begin
        TimezoneModeStr := 'Real';
        TimeZoneValueStr := 'System Timezone'; // TODO: Получать реальную таймзону
      end;
    tmManual:
      begin
        TimezoneModeStr := 'Manual';
        TimeZoneValueStr := FProfile.Timezone;
      end;
  else
    begin
      TimezoneModeStr := 'Unknown';
      TimeZoneValueStr := FProfile.Timezone;
    end;
  end;

  // Геолокация (пример, адаптируйте под вашу структуру GeoMode)
  // case FProfile.GeoMode of ... end;
  // Заглушка, если поля GeoMode нет
  GeoModeStr := '-';
  GeoValueStr := FProfile.Geolocation;
  // Конец заглушки

  // --- Заполняем ListView --- 
  lvParamsInfo.Items.BeginUpdate;
  try
    lvParamsInfo.Items.Clear;

    // Параметры без специального режима ("-" во второй колонке)
    AddParam('Profile Name:', '-', FProfile.ProfileName);
    AddParam('Profile Type:', '-', ProfileTypeStr);
    AddParam('Note:', '-', FProfile.Note);
    AddParam('Home Page:', '-', FProfile.HomePage);
    AddParam('OS:', '-', FProfile.OS);
    AddParam('CPU Architecture:', '-', FProfile.CPUArch);
    AddParam('CPU Threads:', '-', IntToStr(FProfile.CPUThreads));
    AddParam('Memory (RAM):', '-', FProfile.Memory);
    AddParam('MAC Address:', '-', FProfile.MacAddress);
    AddParam('Screen Resolution:', '-', FProfile.ScreenResolution);
    AddParam('Color Depth:', '-', FProfile.ColorDepth);
    AddParam('Device Pixel Ratio:', '-', FloatToStr(FProfile.PixelRatio));
    AddParam('User-Agent:', '-', FProfile.UserAgent);
    AddParam('Profile Path:', '-', FProfile.Path);

    // Параметры с режимом
    AddParam('Proxy:', ProxyModeStr, ProxyValueStr);
    AddParam('Language:', LanguageModeStr, LanguageValueStr);
    AddParam('Accept-Language:', AcceptLanguageModeStr, AcceptLanguageValueStr);
    AddParam('Timezone:', TimezoneModeStr, TimeZoneValueStr);
    AddParam('Geolocation:', GeoModeStr, GeoValueStr); // Используем режим и значение геолокации

    // Добавьте сюда остальные параметры, если у них есть режим

  finally
    lvParamsInfo.Items.EndUpdate;
  end;
end;

end.

