unit uProfileForm;

interface

uses
  // WinAPI
  Winapi.Windows, Winapi.Messages,
  
  // System
  System.SysUtils, System.Classes,
  
  // VCL - основные
  Vcl.Graphics, Vcl.Controls, Vcl.Forms, Vcl.Dialogs, Vcl.StdCtrls,
  Vcl.ExtCtrls, Vcl.Mask, Vcl.ComCtrls,
  
  // Пользовательские модули
  uDataModule, uTypes, bh_func, bh_timezones, bh_languages;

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
    pnlNote: TPanel;
    edtNote: TLabeledEdit;
    pnlHomePage: TPanel;
    edtHomePage: TLabeledEdit;
    pnlSystemHeader: TPanel;
    Shape1: TShape;
    Label6: TLabel;
    pnlMain: TPanel;
    pnlMainHeader: TPanel;
    Shape2: TShape;
    lblMainHeader: TLabel;
    pnlProxy: TPanel;
    pnlProxyTop: TPanel;
    lblProxy: TLabel;
    cmbProxy: TComboBox;
    pnlLocation: TPanel;
    pnlLocationHeader: TPanel;
    Shape3: TShape;
    Label8: TLabel;
    pnlGeolocation: TPanel;
    Panel2: TPanel;
    Label1: TLabel;
    ComboBox1: TComboBox;
    pnlTimezone: TPanel;
    pnlTimezoneTop: TPanel;
    lblTimezone: TLabel;
    cmbTimezone: TComboBox;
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
    pnlProxyMode: TPanel;
    rbProxyManual: TRadioButton;
    rbProxyAuto: TRadioButton;
    rbProxyReal: TRadioButton;
    scrlParams: TScrollBox;
    pnlParamsProxy: TPanel;
    lblProxyCaption: TLabel;
    lblProxyValue: TLabel;
    pnlParamsHeader: TPanel;
    Shape5: TShape;
    Label13: TLabel;
    Panel4: TPanel;
    Label14: TLabel;
    Label15: TLabel;
    pnlTimezoneMode: TPanel;
    rbTimezoneManual: TRadioButton;
    rbTimezoneAuto: TRadioButton;
    rbTimezoneReal: TRadioButton;
    pnlLanguage: TPanel;
    pnlLanguageHeader: TPanel;
    Shape6: TShape;
    lblLanguageHeader: TLabel;
    pnlAcceptLanguage: TPanel;
    pnlAcceptLanguageTop: TPanel;
    lblAcceptLanguage: TLabel;
    cmbAcceptLanguage: TComboBox;
    pnlLanguageMode: TPanel;
    rbLanguageManual: TRadioButton;
    rbLanguageAuto: TRadioButton;
    rbLanguageReal: TRadioButton;
    cmbLanguage: TComboBox;
    lblLanguage: TLabel;

    procedure ScrollBoxMouseWheel(Sender: TObject; Shift: TShiftState; WheelDelta: Integer; MousePos: TPoint;
      var Handled: Boolean);

    procedure UpdateProxyList;
    procedure UpdateProxyInfo;
    procedure cmbProxyChange(Sender: TObject);
    procedure btnSaveClick(Sender: TObject);
    procedure rbModeClick(Sender: TObject);
    procedure cmbLanguageChange(Sender: TObject);
  private
    FId: Integer; // ID записи в БД (id)

    FOnClose: TProfileFormCloseEvent;
    FProfile: TProfile;

    procedure LoadProfile;
    procedure SaveProfile;

    procedure UpdateProfileData;
    procedure UpdateTimezoneList;
    procedure UpdateLanguageList;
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

  if Assigned(FProfile) then
    FreeAndNil(FProfile);

  // Обновляем список прокси перед загрузкой профиля
  UpdateProxyList;
  
  // Обновляем список часовых поясов
  UpdateTimezoneList;
  
  // Обновляем список языков
  UpdateLanguageList;

  LoadProfile;
  UpdateProfileData;

  Result := ShowModal;
end;

procedure TProfileForm.LoadProfile;
var
  Profile: TProfile;
  Found: Boolean;
begin
  Found := False;

  // Если это существующий профиль (ID > 0)
  if FId > 0 then
  begin
    // Ищем профиль в списке загруженных профилей
    for Profile in MyDataModule.ProfileList do
    begin
      if Profile.Id = FId then
      begin
        // Создаём копию существующего профиля
        FProfile := TProfile.Create;
        FProfile.Assign(Profile);
        Found := True;
        Break;
      end;
    end;

    // Если профиль не найден в списке, создаём пустой
    if not Found then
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
  TimeZoneCode: string;
  TZIndex: Integer;
  LanguageCode: string;
  LangIndex: Integer;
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

  // Устанавливаем режим прокси
  case FProfile.ProxyMode of
    pmAuto:
      rbProxyAuto.Checked := True;
    pmReal:
      rbProxyReal.Checked := True;
    pmManual:
      rbProxyManual.Checked := True;
  else
    rbProxyManual.Checked := True; // По умолчанию
  end;

  // Устанавливаем режим часового пояса
  case FProfile.TimezoneMode of
    tmAuto:
      rbTimezoneAuto.Checked := True;
    tmReal:
      rbTimezoneReal.Checked := True;
    tmManual:
      rbTimezoneManual.Checked := True;
  else
    rbTimezoneManual.Checked := True; // По умолчанию
  end;

  // Обновляем доступность комбобокса прокси в зависимости от режима
  cmbProxy.Enabled := rbProxyManual.Checked;
  
  // Обновляем доступность комбобокса часового пояса в зависимости от режима
  cmbTimezone.Enabled := rbTimezoneManual.Checked;

  // Устанавливаем прокси
  for I := 0 to cmbProxy.Items.Count - 1 do
    if Integer(cmbProxy.Items.Objects[I]) = FProfile.ProxyId then
    begin
      cmbProxy.ItemIndex := I;
      Break;
    end;

  // Устанавливаем часовой пояс
  TimeZoneCode := FProfile.Timezone;
  if TimeZoneCode <> '' then
  begin
    // Если режим не ручной или это специальные значения, просто оставляем как есть
    if (FProfile.TimezoneMode <> tmManual) or 
       (TimeZoneCode = 'auto') or (TimeZoneCode = 'real') then
    begin
      // Ничего не делаем с комбобоксом
    end
    else
    begin
      // Ищем часовой пояс по имени
      for I := 0 to cmbTimezone.Items.Count - 1 do
      begin
        // Проверяем, что индекс в допустимом диапазоне
        if Integer(cmbTimezone.Items.Objects[I]) < Length(TIME_ZONES) then
        begin
          // Получаем информацию о часовом поясе
          TZIndex := Integer(cmbTimezone.Items.Objects[I]);
          // Если имена совпадают
          if SameText(TIME_ZONES[TZIndex].TimeZoneName, TimeZoneCode) then
          begin
            cmbTimezone.ItemIndex := I;
            Break;
          end;
        end;
      end;
    end;
  end;

  // Если не смогли найти по имени, выберем первый элемент
  if (TimeZoneCode <> '') and (cmbTimezone.ItemIndex < 0) and (cmbTimezone.Items.Count > 0) then
  begin
    cmbTimezone.ItemIndex := 0;
  end;

  // Устанавливаем язык
  LanguageCode := FProfile.Language;
  if LanguageCode <> '' then
  begin
    // Ищем язык по коду
    for I := 0 to cmbLanguage.Items.Count - 1 do
    begin
      // Проверяем, что индекс в допустимом диапазоне
      if Integer(cmbLanguage.Items.Objects[I]) < Length(LANGUAGES) then
      begin
        // Получаем информацию о языке
        LangIndex := Integer(cmbLanguage.Items.Objects[I]);
        // Если коды совпадают
        if SameText(LANGUAGES[LangIndex].LanguageCode, LanguageCode) then
        begin
          cmbLanguage.ItemIndex := I;
          Break;
        end;
      end;
    end;
  end;

  // Если не смогли найти по коду, выберем первый элемент
  if (LanguageCode <> '') and (cmbLanguage.ItemIndex < 0) and (cmbLanguage.Items.Count > 0) then
  begin
    cmbLanguage.ItemIndex := 0;
  end;

  // Обновляем информацию о прокси после установки выбранного элемента
  UpdateProxyInfo;
end;

procedure TProfileForm.SaveProfile;
var
  ProxyId: Integer;
  TimeZoneIndex: Integer;
  TimeZoneCode: string;
  LanguageIndex: Integer;
  LanguageCode: string;
begin
  // Проверка наличия профиля
  if not Assigned(FProfile) then
    Exit;

  // Сохраняем базовые поля из формы в объект профиля
  FProfile.ProfileName := Trim(edtProfileName.Text);
  FProfile.ProfileType := cmbProfileType.ItemIndex;
  FProfile.Note := Trim(edtNote.Text);
  FProfile.HomePage := Trim(edtHomePage.Text);

  // Обработка прокси в зависимости от выбранного режима
  if rbProxyManual.Checked then
  begin
    FProfile.ProxyMode := pmManual; // Устанавливаем режим прокси
    // Получаем ID выбранного прокси из комбобокса
    if (cmbProxy.ItemIndex >= 0) and (cmbProxy.Items.Count > 0) then
      ProxyId := Integer(cmbProxy.Items.Objects[cmbProxy.ItemIndex])
    else
      ProxyId := 0;

    FProfile.ProxyId := ProxyId;
  end
  else if rbProxyAuto.Checked then
  begin
    FProfile.ProxyMode := pmAuto; // Устанавливаем режим прокси
    // Автоматический режим - прокси будет выбран системой
    FProfile.ProxyId := -1; // Или другое специальное значение для auto
  end
  else if rbProxyReal.Checked then
  begin
    FProfile.ProxyMode := pmReal; // Устанавливаем режим прокси
    // Реальный режим - без прокси
    FProfile.ProxyId := 0;
  end;

  // Сохраняем режим часового пояса
  if rbTimezoneManual.Checked then
  begin
    FProfile.TimezoneMode := tmManual;
    
    // Получаем выбранный часовой пояс
    TimeZoneIndex := cmbTimezone.ItemIndex;
    if (TimeZoneIndex >= 0) and (cmbTimezone.Items.Count > 0) then
    begin
      // Получаем индекс часового пояса из объекта
      TimeZoneIndex := Integer(cmbTimezone.Items.Objects[TimeZoneIndex]);
      
      // Проверяем, что индекс в допустимом диапазоне
      if TimeZoneIndex < Length(TIME_ZONES) then
      begin
        // Получаем имя часового пояса
        TimeZoneCode := TIME_ZONES[TimeZoneIndex].TimeZoneName;
        FProfile.Timezone := TimeZoneCode;
      end
      else
        FProfile.Timezone := 'Etc/GMT'; // Значение по умолчанию
    end
    else
      FProfile.Timezone := 'Etc/GMT'; // Значение по умолчанию если ничего не выбрано
  end
  else if rbTimezoneAuto.Checked then
  begin
    FProfile.TimezoneMode := tmAuto;
    FProfile.Timezone := 'auto'; // Автоматический режим
  end
  else if rbTimezoneReal.Checked then
  begin
    FProfile.TimezoneMode := tmReal;
    FProfile.Timezone := 'real'; // Реальный часовой пояс системы
  end;

  // Сохраняем выбранный язык
  LanguageIndex := cmbLanguage.ItemIndex;
  if (LanguageIndex >= 0) and (cmbLanguage.Items.Count > 0) then
  begin
    // Получаем индекс языка из объекта
    LanguageIndex := Integer(cmbLanguage.Items.Objects[LanguageIndex]);
    
    // Проверяем, что индекс в допустимом диапазоне
    if LanguageIndex < Length(LANGUAGES) then
    begin
      // Получаем код языка
      LanguageCode := LANGUAGES[LanguageIndex].LanguageCode;
      FProfile.Language := LanguageCode;
    end
    else
      FProfile.Language := 'en'; // Значение по умолчанию
  end
  else
    FProfile.Language := 'en'; // Значение по умолчанию если ничего не выбрано

  // Сохраняем профиль в базу данных
  if MyDataModule.SaveProfile(FProfile) then
  begin
    // Если это новый профиль, обновляем FId
    if FId = 0 then
      FId := FProfile.Id;

    // Уведомляем о закрытии формы и возвращаем ModalResult
    if Assigned(FOnClose) then
      FOnClose(Self);

    ModalResult := mrOK;
  end
  else
  begin
    // Если ошибка сохранения
    ShowMessage('Ошибка при сохранении профиля!');
  end;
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

  // Загружаем актуальный список прокси из базы данных
  MyDataModule.LoadProxyList;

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

procedure TProfileForm.UpdateProxyInfo;
var
  ProxyId: Integer;
  Proxy: TProxy;
  Found: Boolean;
  CaptionText: string;
  ValueText: string;
  ModeText: string;
begin
  // Устанавливаем заголовок с режимом
  CaptionText := Format('Proxy (%s):', [ModeText]);
  lblProxyCaption.Caption := CaptionText;

  // Получаем ID выбранного прокси
  if (cmbProxy.ItemIndex >= 0) and (cmbProxy.Items.Count > 0) then
    ProxyId := Integer(cmbProxy.Items.Objects[cmbProxy.ItemIndex])
  else
    ProxyId := 0;

  // Если ID равен 0 или нет выбранного элемента
  if ProxyId = 0 then
  begin
    ValueText := 'No proxy selected';
    lblProxyValue.Caption := ValueText;
    Exit;
  end;

  // Ищем прокси в списке по ID
  Found := False;
  for Proxy in MyDataModule.ProxyList do
  begin
    if Proxy.Id = ProxyId then
    begin
      // Форматируем информацию о прокси без режима
      ValueText := Format('%s (%s://%s:%d)', [Proxy.Name, ProxyTypeToStr(Proxy.ProxyType), Proxy.Host, Proxy.Port]);

      lblProxyValue.Caption := ValueText;
      Found := True;
      Break;
    end;
  end;

  // Если прокси не найден в списке
  if not Found then
  begin
    ValueText := Format('Not found (ID:%d)', [ProxyId]);
    lblProxyValue.Caption := ValueText;
  end;
end;

procedure TProfileForm.btnSaveClick(Sender: TObject);
begin
  SaveProfile;
end;

procedure TProfileForm.cmbProxyChange(Sender: TObject);
begin
  // Обновляем информацию при изменении выбранного прокси
  UpdateProxyInfo;
end;

procedure TProfileForm.rbModeClick(Sender: TObject);
begin
  cmbProxy.Enabled := rbProxyManual.Checked;
  cmbTimezone.Enabled := rbTimezoneManual.Checked;
end;

procedure TProfileForm.UpdateTimezoneList;
var
  I: Integer;
  DisplayText: string;
begin
  cmbTimezone.Items.Clear;
  
  // Загружаем часовые пояса в комбобокс
  for I := 0 to High(TIME_ZONES) do
  begin
    // Формируем текст в формате "Имя временной зоны (GMT смещение)"
    DisplayText := Format('%s (%s)', [
      TIME_ZONES[I].TimeZoneName,
      TIME_ZONES[I].GMT
    ]);
    
    // Сохраняем индекс часового пояса в объекте
    cmbTimezone.Items.AddObject(DisplayText, TObject(I));
  end;
  
  // Выбираем первый элемент если список не пуст
  if cmbTimezone.Items.Count > 0 then
    cmbTimezone.ItemIndex := 0;
end;

procedure TProfileForm.cmbLanguageChange(Sender: TObject);
begin
  // Событие при изменении выбранного языка
  // Здесь можно добавить логику обработки, если необходимо
end;

procedure TProfileForm.UpdateLanguageList;
begin
  cmbLanguage.Items.Clear;
  
  // Загружаем языки в комбобокс
  LoadLanguagesToStrings(cmbLanguage.Items);
  
  // Выбираем первый элемент если список не пуст
  if cmbLanguage.Items.Count > 0 then
    cmbLanguage.ItemIndex := 0;
end;

end.
