unit uProfileManagerForm;

interface

uses
  Winapi.Windows, Winapi.Messages, System.SysUtils, System.Variants, System.Classes,
  Vcl.Graphics, Vcl.Controls, Vcl.Forms, Vcl.Dialogs, Vcl.StdCtrls, Vcl.ComCtrls,
  Vcl.ExtCtrls, System.Actions, Vcl.ActnList, Vcl.Buttons, System.JSON, System.IOUtils,
  System.StrUtils,
  uProfileForm, uDataModule,
  uTypes;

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
  bh_func;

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
  I: Integer;
  ProxyInfo: string;
  ProxyFound: Boolean;
  Proxy: TProxy;
begin
  lvProfiles.Items.BeginUpdate;
  try
    lvProfiles.Items.Clear;

    // Загружаем актуальный список профилей
    MyDataModule.LoadProfileList;
    
    // Загружаем список прокси для отображения
    MyDataModule.LoadProxyList;

    for Profile in MyDataModule.ProfileList do
    begin
      Item := lvProfiles.Items.Add;
      Item.Data := Pointer(Profile.Id);
      Item.Caption := IntToStr(lvProfiles.Items.Count); // Порядковый номер

      // Получаем информацию о прокси для профиля
      ProxyInfo := 'Нет прокси';
      ProxyFound := False;
      
      if Profile.ProxyId > 0 then
      begin
        // Ищем прокси с соответствующим ID в списке прокси
        for Proxy in MyDataModule.ProxyList do
        begin
          if Proxy.ID = Profile.ProxyId then
          begin
            ProxyInfo := Format('%s (%s:%d)', [Proxy.Name, Proxy.Host, Proxy.Port]);
            ProxyFound := True;
            Break;
          end;
        end;
        
        if not ProxyFound then
          ProxyInfo := Format('ID:%d (не найден)', [Profile.ProxyId]);
      end;

      // Заполняем колонки по их названиям
      for I := 1 to lvProfiles.Columns.Count - 1 do
      begin
        if lvProfiles.Columns[I].Caption = 'Name' then
          Item.SubItems.Add(Profile.ProfileName)
        else if lvProfiles.Columns[I].Caption = 'Type' then
        begin
          case Profile.ProfileType of
            0: Item.SubItems.Add('Стандартный');
            1: Item.SubItems.Add('Приватный');
            2: Item.SubItems.Add('Служебный');
            else Item.SubItems.Add('Неизвестный');
          end;
        end
        else if lvProfiles.Columns[I].Caption = 'Proxy' then
          Item.SubItems.Add(ProxyInfo)
        else if lvProfiles.Columns[I].Caption = 'Статус' then
          Item.SubItems.Add(IfThen(Profile.ChromeProcessId <> 0, 'Запущен', 'Остановлен'))
        else if lvProfiles.Columns[I].Caption = 'Note' then
          Item.SubItems.Add(Copy(Profile.Note, 1, 50) + IfThen(Length(Profile.Note) > 50, '...', ''))
        else if lvProfiles.Columns[I].Caption = 'Path' then
          Item.SubItems.Add(Profile.Path)
        else
          Item.SubItems.Add('');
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
  AutoProxyId: Integer;
begin
  // Обновляем списки профилей и прокси для правильного выбора прокси
  MyDataModule.LoadProfileList;
  MyDataModule.LoadProxyList;
  
  Profile := TProfile.Create;
  try
    // Заполняем значения по умолчанию
    Profile.ProfileName := 'bomzh_' + FormatDateTime('yyyy-mm-dd_hh:nn:ss', Now);

    Profile.Hash := GenProfileHash;
    Profile.ProfileType := 0;
    
    // Устанавливаем режим прокси как Авто
    Profile.ProxyMode := pmAuto;
    
    // Получаем автоматически подходящий прокси-сервер
    AutoProxyId := GetAutoProxy(MyDataModule.ProfileList, MyDataModule.ProxyList);
    if AutoProxyId > 0 then
      Profile.ProxyId := AutoProxyId
    else
      Profile.ProxyId := 0; // Если подходящего прокси нет, устанавливаем NULL
    
    Profile.Note := '';
    Profile.UserAgent := '';
    Profile.Language := 'en'; // Устанавливаем английский язык по умолчанию
    Profile.AcceptLanguage := '';
    Profile.Path := TPath.Combine(GetChromeProfilesPath, Profile.Hash);
    Profile.ChromeProcessId := 0;
    Profile.Homepage := '';
    Profile.Timezone := 'Etc/GMT'; // Устанавливаем стандартный часовой пояс
    Profile.TimezoneMode := tmManual; // Ручной режим часового пояса
    Profile.AutoLanguage := True;
    Profile.AutoAcceptLanguage := True;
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
    with MyDataModule.qryProfiles do
    begin
      First;
      while not Eof do
      begin
        // Profile := MyDataModule.GetProfileById(FieldByName('id').AsInteger);
        try
          JsonObject := TJSONObject.Create;
          JsonObject.AddPair('profile_name', Profile.ProfileName);
          JsonObject.AddPair('profile_type', TJSONNumber.Create(Profile.ProfileType));
          JsonObject.AddPair('proxy_id', TJSONNumber.Create(Profile.ProxyId));
          JsonObject.AddPair('note', Profile.Note);
          JsonObject.AddPair('user_agent', Profile.UserAgent);
          JsonObject.AddPair('language', Profile.Language);
          JsonObject.AddPair('path', Profile.Path);
          JsonArray.AddElement(JsonObject);
        finally
          Profile.Free;
        end;
        Next;
      end;
    end;

    TFile.WriteAllText(AFileName, JsonArray.ToString);
  finally
    JsonArray.Free;
  end;
end;

procedure TProfileManagerForm.ImportProfiles(const AFileName: string);
var
  JsonArray: TJSONArray;
  JsonValue: TJSONValue;
  Profile: TProfile;
  JsonStr: string;
  ProxyMode: Integer;
  AutoProxyId: Integer;
begin
  // Обновляем списки профилей и прокси для правильного выбора прокси
  MyDataModule.LoadProfileList;
  MyDataModule.LoadProxyList;

  JsonStr := TFile.ReadAllText(AFileName);
  JsonArray := TJSONObject.ParseJSONValue(JsonStr) as TJSONArray;
  if JsonArray = nil then
    Exit;

  try
    for JsonValue in JsonArray do
    begin
      Profile := TProfile.Create;
      try
        Profile.ProfileName := JsonValue.GetValue<string>('profile_name', 'New Profile');
        Profile.ProfileType := JsonValue.GetValue<Integer>('profile_type', 0);
        
        // Получаем режим прокси из JSON или устанавливаем Auto по умолчанию
        ProxyMode := JsonValue.GetValue<Integer>('proxy_mode', Ord(pmAuto));
        Profile.ProxyMode := TProxyMode(ProxyMode);
        
        // Обрабатываем прокси в зависимости от режима
        if Profile.ProxyMode = pmAuto then
        begin
          // Для режима Авто - выбираем прокси автоматически
          AutoProxyId := GetAutoProxy(MyDataModule.ProfileList, MyDataModule.ProxyList);
          if AutoProxyId > 0 then
            Profile.ProxyId := AutoProxyId
          else
            Profile.ProxyId := 0; // Если подходящего прокси нет, устанавливаем NULL
        end
        else if Profile.ProxyMode = pmReal then
        begin
          // Для режима Real - не используем прокси
          Profile.ProxyId := 0;
        end
        else
        begin
          // Для режима Manual - проверяем указанный proxy_id
          Profile.ProxyId := JsonValue.GetValue<Integer>('proxy_id', 0);
          
          // Проверяем, существует ли прокси с таким ID в базе данных
          if (Profile.ProxyId > 0) and not MyDataModule.ProxyExists(Profile.ProxyId) then
          begin
            Profile.ProxyId := 0; // NULL для базы данных
            Profile.ProxyMode := pmReal; // Если прокси не существует, переключаемся на режим Real
          end;
        end;
        
        Profile.Note := JsonValue.GetValue<string>('note', '');
        Profile.UserAgent := JsonValue.GetValue<string>('user_agent', '');
        
        // Устанавливаем язык и часовой пояс с режимами
        Profile.Language := JsonValue.GetValue<string>('language', 'en');
        Profile.TimezoneMode := tmManual;
        Profile.Timezone := JsonValue.GetValue<string>('timezone', 'Etc/GMT');
        
        Profile.Path := JsonValue.GetValue<string>('path', '');

        // Устанавливаем значения по умолчанию для других полей
        Profile.AutoLanguage := JsonValue.GetValue<Boolean>('auto_language', True);
        Profile.AutoAcceptLanguage := JsonValue.GetValue<Boolean>('auto_accept_language', True);
        Profile.AutoTimezone := JsonValue.GetValue<Boolean>('auto_timezone', True);
        Profile.AutoUseragent := JsonValue.GetValue<Boolean>('auto_useragent', True);
        Profile.AutoPath := JsonValue.GetValue<Boolean>('auto_path', True);

        MyDataModule.SaveProfile(Profile);
        
        // После сохранения обновляем список профилей для правильного распределения прокси
        MyDataModule.LoadProfileList;
      finally
        Profile.Free;
      end;
    end;
  finally
    JsonArray.Free;
  end;
  
  // Обновляем отображение списка профилей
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
