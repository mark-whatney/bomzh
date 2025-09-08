unit bh_ProfileManagerForm;

interface

uses
  Winapi.Windows, Winapi.Messages, System.SysUtils, System.Variants, System.Classes,
  Vcl.Graphics, Vcl.Controls, Vcl.Forms, Vcl.Dialogs, Vcl.StdCtrls, Vcl.ComCtrls,
  Vcl.ExtCtrls, System.Actions, Vcl.ActnList, Vcl.Buttons, System.JSON, System.IOUtils,
  System.StrUtils, System.Types, System.UITypes,
  bh_ProfileForm, bh_DataModule,
  bh_Types, bh_tools, bh_utils;

type
  TProfileManagerForm = class(TForm)
    pnlMain: TPanel;
    lvProfiles: TListView;
    pnlManagement: TPanel;
    btnAdd: TButton;
    btnEdit: TButton;
    btnDelete: TButton;
    StatusBar: TStatusBar;
    ActionList: TActionList;
    actAdd: TAction;
    actEdit: TAction;
    actDelete: TAction;
    btnImport: TButton;
    btnExport: TButton;
    actImport: TAction;
    actExport: TAction;
    btnNew: TButton;
    procedure actAddExecute(Sender: TObject);
    procedure actEditExecute(Sender: TObject);
    procedure actDeleteExecute(Sender: TObject);
    procedure lvProfilesDblClick(Sender: TObject);
    procedure actImportExecute(Sender: TObject);
    procedure actExportExecute(Sender: TObject);
    procedure actNewProfileExecute(Sender: TObject);
    procedure lvProfilesSelectItem(Sender: TObject; Item: TListItem; Selected: Boolean);
    procedure ProfileFormClosed(Sender: TObject);
    procedure FormShow(Sender: TObject);
  private
    procedure UpdateActions;
    procedure UpdateProfileList;
    procedure ExportProfiles(const AFileName: string);
    procedure ImportProfiles(const AFileName: string);
    procedure SelectProfileInList(AProfileId: Integer);
  end;

var
  ProfileManagerForm: TProfileManagerForm;

implementation

{$R *.dfm}

uses
  bh_AutoMode;

procedure TProfileManagerForm.FormShow(Sender: TObject);
begin
  UpdateProfileList; // Обновляем список профилей
  UpdateActions; // Обновляем состояние кнопок
  lvProfiles.SetFocus; // Фокус на список
end;

procedure TProfileManagerForm.UpdateProfileList;
var
  Item: TListItem;
  Profile: TProfile;
  Proxy: TProxy;
begin
  lvProfiles.Items.BeginUpdate;
  try
    lvProfiles.Items.Clear;

    // Перебираем профили из списка
    for Profile in MyDataModule.ProfileList do
    begin
      // Создаем элемент списка
      Item := lvProfiles.Items.Add;
      Item.Caption := IntToStr(lvProfiles.Items.Count); // Порядковый номер (#)
      Item.Data := Pointer(Profile.Id);

      // Заполняем SubItems в порядке колонок из .dfm файла
      with Item.SubItems do
      begin
        Add(Profile.ProfileName); // Name

        // Получаем имя прокси напрямую из объекта
        if Profile.ProxyId > 0 then
        begin
          Proxy := MyDataModule.GetProxyById(Profile.ProxyId);
          if Assigned(Proxy) then
            Add(Proxy.Name)
          else
            Add('');
        end
        else
          Add('');

        Add(Copy(Profile.Note, 1, 50) + IfThen(Length(Profile.Note) > 50, '...', '')); // Note
//        Add(GetLanguageNameByCode(Profile.Language)); // Language
        Add(Profile.AcceptLanguage); // Accept-Language
        Add(Profile.Timezone); // TimeZone

        // Geo - если нет данных, то пустая строка
        if (Profile.ProxyId > 0) then
        begin
          Proxy := MyDataModule.GetProxyById(Profile.ProxyId);
          if Assigned(Proxy) then
            Add(Proxy.Geo)
          else
            Add('');
        end
        else
          Add('');

        Add(Profile.Path); // Path
        Add(Profile.UserAgent); // User-Agent
      end;
    end;
  finally
    lvProfiles.Items.EndUpdate;
  end;

  // Обновляем состояние кнопок
  UpdateActions;
end;

procedure TProfileManagerForm.actAddExecute(Sender: TObject);
var
  Profile: TProfile;
  Proxy: TProxy;
  I: Integer;
begin
  Profile := TProfile.Create;
  try
    // Заполняем значения по умолчанию
    Profile.ProfileName := 'bomzh_' + FormatDateTime('yyyy-mm-dd_hh:nn:ss', Now);

    Profile.Hash := GenHash;
    Profile.ProfileType := 0;
    Profile.Note := '';

    // Устанавливаем режим прокси как Авто
    Profile.ProxyMode := pmAuto;

    // Получаем автоматически подходящий прокси-сервер
    Proxy := GetAutoModeProxy;
    if Assigned(Proxy) and (Proxy.Id > 0) then
      Profile.ProxyId := Proxy.Id
    else
      Profile.ProxyId := 0; // Если подходящего прокси нет, устанавливаем NULL

    // Определяем язык по ID прокси (если прокси нет, вернется 'en')
    Profile.Language := GetAutoModeLanguage(Profile.ProxyId);

    // Определяем часовой пояс по ID прокси (если прокси нет, вернется 'Etc/GMT')
    Profile.Timezone := GetAutoModeTimeZone(Profile.ProxyId);

    Profile.UserAgent := '';
    Profile.AcceptLanguage := '';
    Profile.Path := TPath.Combine(GetChromeProfilesDir, Profile.Hash);
    Profile.ChromeProcessId := 0;
    Profile.Homepage := '';
    Profile.TimezoneMode := tmManual; // Ручной режим часового пояса
    Profile.AcceptLanguageMode := almAuto;
    Profile.AutoTimezone := True;
    Profile.AutoUseragent := True;
    Profile.AutoPath := True;

    // Сохраняем профиль
    if MyDataModule.SaveProfile(Profile) then
    begin
      UpdateProfileList;
      SelectProfileInList(Profile.Id);
    end;
  finally
    Profile.Free;
  end;
end;

procedure TProfileManagerForm.actEditExecute(Sender: TObject);
begin
  if lvProfiles.Selected = nil then
    Exit;

  if ProfileForm.EditProfile(Integer(lvProfiles.Selected.Data)) = mrOk then
    UpdateProfileList;
end;

procedure TProfileManagerForm.actDeleteExecute(Sender: TObject);
var
  I: Integer;
  ProfileIds: TArray<Integer>;
  SelectedCount: Integer;
begin
  if lvProfiles.SelCount = 0 then
    Exit;

  SetLength(ProfileIds, lvProfiles.SelCount);
  SelectedCount := 0;

  for I := 0 to lvProfiles.Items.Count - 1 do
  begin
    if lvProfiles.Items[I].Selected then
    begin
      ProfileIds[SelectedCount] := Integer(lvProfiles.Items[I].Data);
      Inc(SelectedCount);
    end;
  end;

  if MessageDlg(Format('Delete %d selected profile%s?', [Length(ProfileIds), IfThen(Length(ProfileIds) > 1, 's', '')]),
    mtConfirmation, [mbYes, mbNo], 0) = mrYes then
  begin
    for I := 0 to High(ProfileIds) do
    begin
      MyDataModule.DeleteProfile(ProfileIds[I]);
    end;

    UpdateProfileList;
  end;
end;

procedure TProfileManagerForm.UpdateActions;
begin
  actEdit.Enabled := lvProfiles.Selected <> nil;
  actDelete.Enabled := lvProfiles.SelCount > 0;
end;

procedure TProfileManagerForm.lvProfilesDblClick(Sender: TObject);
begin
  actEditExecute(Sender);
end;

procedure TProfileManagerForm.actImportExecute(Sender: TObject);
var
  OpenDialog: TOpenDialog;
begin
  OpenDialog := TOpenDialog.Create(nil);
  try
    OpenDialog.Filter := 'JSON files (*.json)|*.json|All files (*.*)|*.*';
    OpenDialog.DefaultExt := 'json';
    OpenDialog.Title := 'Import Profiles';

    if OpenDialog.Execute then
    begin
      ImportProfiles(OpenDialog.FileName);
      UpdateProfileList; // Обновляем список после импорта
    end;
  finally
    OpenDialog.Free;
  end;
end;

procedure TProfileManagerForm.actExportExecute(Sender: TObject);
var
  SaveDialog: TSaveDialog;
begin
  SaveDialog := TSaveDialog.Create(nil);
  try
    SaveDialog.Filter := 'JSON files (*.json)|*.json|All files (*.*)|*.*';
    SaveDialog.DefaultExt := 'json';
    SaveDialog.Title := 'Export Profiles';

    if SaveDialog.Execute then
    begin
      ExportProfiles(SaveDialog.FileName);
    end;
  finally
    SaveDialog.Free;
  end;
end;

procedure TProfileManagerForm.ExportProfiles(const AFileName: string);
var
  JsonArray: TJSONArray;
  JsonObject: TJSONObject;
  Profile: TProfile;
  I: Integer;
begin
  JsonArray := TJSONArray.Create;
  try
    // Загружаем все профили для экспорта
    for Profile in MyDataModule.ProfileList do 
    begin
      JsonObject := TJSONObject.Create;
      try
        JsonObject.AddPair('profile_name', Profile.ProfileName);
        JsonObject.AddPair('profile_type', TJSONNumber.Create(Profile.ProfileType));
        JsonObject.AddPair('proxy_mode', TJSONNumber.Create(Integer(Profile.ProxyMode)));
        JsonObject.AddPair('proxy_id', TJSONNumber.Create(Profile.ProxyId)); // Сохраняем ID, даже если режим Auto/Real
        JsonObject.AddPair('language_mode', TJSONNumber.Create(Integer(Profile.LanguageMode)));
        JsonObject.AddPair('language', Profile.Language); // Сохраняем текущий язык
        JsonObject.AddPair('accept_language_mode', TJSONNumber.Create(Integer(Profile.AcceptLanguageMode)));
        JsonObject.AddPair('accept_language', Profile.AcceptLanguage); // Сохраняем текущий заголовок
        JsonObject.AddPair('timezone_mode', TJSONNumber.Create(Integer(Profile.TimezoneMode)));
        JsonObject.AddPair('timezone', Profile.Timezone); // Сохраняем текущий часовой пояс
        JsonObject.AddPair('note', Profile.Note);
        JsonObject.AddPair('user_agent', Profile.UserAgent);
        JsonObject.AddPair('path', Profile.Path);
        JsonObject.AddPair('homepage', Profile.HomePage);
        JsonArray.AddElement(JsonObject);
      except
        JsonObject.Free;
        raise;
      end;
    end;
    TFile.WriteAllText(AFileName, JsonArray.ToString, TEncoding.UTF8); // Указываем кодировку UTF8
  finally
    JsonArray.Free;
  end;
end;

procedure TProfileManagerForm.ImportProfiles(const AFileName: string);
var
  JsonArray: TJSONArray;
  JsonValue: TJSONValue;
  Profile: TProfile;
  Proxy: TProxy;
  JsonStr: string;
  ModeValue: Integer;
begin
  JsonStr := TFile.ReadAllText(AFileName, TEncoding.UTF8); // Читаем в UTF8
  JsonArray := TJSONObject.ParseJSONValue(JsonStr) as TJSONArray;
  if JsonArray = nil then Exit;

  try
    for JsonValue in JsonArray do
    begin
      Profile := TProfile.Create;
      try
        Profile.ProfileName := JsonValue.GetValue<string>('profile_name', 'Imported Profile ' + FormatDateTime('nnsszzz', Now));
        Profile.ProfileType := JsonValue.GetValue<Integer>('profile_type', 0);

        ModeValue := JsonValue.GetValue<Integer>('proxy_mode', Integer(pmAuto));
        Profile.ProxyMode := TProxyMode(ModeValue);
        Profile.ProxyId := JsonValue.GetValue<Integer>('proxy_id', 0);

        ModeValue := JsonValue.GetValue<Integer>('language_mode', Integer(lmAuto));
        Profile.LanguageMode := TLanguageMode(ModeValue);
        Profile.Language := JsonValue.GetValue<string>('language', 'auto');

        ModeValue := JsonValue.GetValue<Integer>('accept_language_mode', Integer(almAuto));
        Profile.AcceptLanguageMode := TAcceptLanguageMode(ModeValue);
        Profile.AcceptLanguage := JsonValue.GetValue<string>('accept_language', '');

        ModeValue := JsonValue.GetValue<Integer>('timezone_mode', Integer(tmAuto));
        Profile.TimezoneMode := TTimezoneMode(ModeValue);
        Profile.Timezone := JsonValue.GetValue<string>('timezone', 'auto');

        Profile.Note := JsonValue.GetValue<string>('note', '');
        Profile.UserAgent := JsonValue.GetValue<string>('user_agent', '');
        Profile.Path := JsonValue.GetValue<string>('path', '');
        Profile.Homepage := JsonValue.GetValue<string>('homepage', '');

        Profile.Hash := GenHash;

        if Profile.Path = '' then
           Profile.Path := TPath.Combine(GetChromeProfilesDir, Profile.Hash);

        if (Profile.AcceptLanguage = '') and (Profile.AcceptLanguageMode <> almManual) then
        begin
           if (Profile.Language <> '') and (Profile.Language <> 'auto') and (Profile.Language <> 'real') then
              Profile.AcceptLanguage := GetAutoModeAcceptLanguage(Profile.Language)
           else
              Profile.AcceptLanguage := GetAutoModeAcceptLanguage(GetAutoModeLanguage(Profile.ProxyId));
        end;

        if (Profile.ProxyMode = pmManual) and (Profile.ProxyId > 0) and not MyDataModule.ProxyExists(Profile.ProxyId) then
        begin
          Profile.ProxyId := 0;
          Profile.ProxyMode := pmAuto; 
        end;

        MyDataModule.SaveProfile(Profile);
      finally
        Profile.Free;
      end;
    end;
  finally
    JsonArray.Free;
  end;

  UpdateProfileList;
end;

procedure TProfileManagerForm.actNewProfileExecute(Sender: TObject);
begin
  ProfileForm.EditProfile(0);
end;

// Добавим новый метод для выбора профиля в списке
procedure TProfileManagerForm.SelectProfileInList(AProfileId: Integer);
var
  I: Integer;
begin
  for I := 0 to lvProfiles.Items.Count - 1 do
  begin
    if Integer(lvProfiles.Items[I].Data) = AProfileId then
    begin
      lvProfiles.Items[I].Selected := True;
      lvProfiles.Items[I].MakeVisible(False);
      Break;
    end;
  end;
end;

procedure TProfileManagerForm.lvProfilesSelectItem(Sender: TObject; Item: TListItem; Selected: Boolean);
begin
  UpdateActions;
end;

procedure TProfileManagerForm.ProfileFormClosed(Sender: TObject);
begin
  UpdateProfileList; // Обновляем список профилей
end;

end.
