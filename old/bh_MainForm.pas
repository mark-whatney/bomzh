unit uMainForm;

interface

uses
  // Winapi модули
  Winapi.Windows, Winapi.ShellAPI, Winapi.PsAPI,
  
  // System модули
  System.SysUtils, System.Classes, System.StrUtils, 
  System.IOUtils, System.Generics.Collections,
  
  // Vcl модули
  Vcl.Forms, Vcl.Controls, Vcl.StdCtrls, Vcl.Dialogs,
  Vcl.ExtCtrls, Vcl.ComCtrls, Vcl.ActnList,
  
  // Пользовательские модули
  uTypes, uDataModule, bh_gost,
  uProfileManagerForm, uProxyManagerForm, System.Actions;

type
  TMainForm = class(TForm)
    pnlLeft: TPanel;
    pnlMain: TPanel;
    ListView: TListView;
    ActionList: TActionList;
    StatusBar: TStatusBar;
    actLaunchProfile: TAction;
    actProxyList: TAction;
    btnProfiles: TButton;
    btnProxy: TButton;
    btnSettings: TButton;
    actProfileManager: TAction;
    procedure ListViewDblClick(Sender: TObject);
    procedure actProfileManagerExecute(Sender: TObject);
    procedure actProxyListExecute(Sender: TObject);
  private
    FProxyParams: string;
    FGostProcesses: TDictionary<Integer, TGost>;
    FLastStatuses: TDictionary<Integer, Boolean>;
    FChromePath: string;
    FRunningProfiles: TDictionary<Integer, Cardinal>;
    FTimer: TMyTimer;
    procedure UpdateProfileList;
    procedure UpdateActions;
    procedure UpdateProfileStatus;
    function IsProcessRunning(ProcessID: Cardinal): Boolean;

    procedure ActivateProfileWindow(ProfileId: Integer);
    function FindMainChromeWindow(ProcessID: DWORD): HWND;

    function LaunchProfile(const AProfile: TProfile): Boolean;
    procedure LaunchProxy(const AProfile: TProfile);
  public
    constructor Create(AOwner: TComponent); override;
    destructor Destroy; override;
  end;

var
  MainForm: TMainForm;

implementation

{$R *.dfm}

uses
  bh_func;

constructor TMainForm.Create(AOwner: TComponent);
var
  ExtensionsPath: string;
begin
  inherited;
  FGostProcesses := TDictionary<Integer, TGost>.Create;
  FLastStatuses := TDictionary<Integer, Boolean>.Create;
  FRunningProfiles := TDictionary<Integer, Cardinal>.Create;

  // Создаем папку для расширений Chrome если её нет
  ExtensionsPath := ExtractFilePath(Application.ExeName) + 'chrome_extensions';
  if not DirectoryExists(ExtensionsPath) then
    ForceDirectories(ExtensionsPath);

  UpdateProfileList;

  UpdateActions;

  // Создаем и настраиваем таймер
  FTimer := TMyTimer.Create;
  FTimer.Interval := 5000; // 5 секунд
  FTimer.OnTimer := procedure
    begin
      // UpdateProfileStatus;
    end;
  FTimer.Start;
end;

destructor TMainForm.Destroy;
var
  Gost: TGost;
begin
  for Gost in FGostProcesses.Values do
  begin
    Gost.Stop;
  end;
  FGostProcesses.Free;
  FLastStatuses.Free;
  FRunningProfiles.Free;
  FTimer.Free;
  inherited;
end;

procedure TMainForm.UpdateProfileList;
var
  Item: TListItem;
  Profile: TProfile;
  I: Integer;
  ProxyInfo: string;
  Proxy: TProxy;
  ProxyFound: Boolean;
begin
  ListView.Items.BeginUpdate;
  try
    ListView.Items.Clear;

    MyDataModule.LoadProfileList;
    
    // Загружаем список прокси для получения информации
    MyDataModule.LoadProxyList;

    for Profile in MyDataModule.ProfileList do
    begin
      Item := ListView.Items.Add;
      Item.Data := Pointer(Profile.Id);
      Item.Caption := IntToStr(ListView.Items.Count); // Порядковый номер

      // Формируем информацию о прокси в зависимости от режима
      case Profile.ProxyMode of
        pmAuto:
          ProxyInfo := 'Автоматически';
          
        pmReal:
          ProxyInfo := 'Без прокси';
          
        pmManual:
          begin
            if Profile.ProxyId <= 0 then
              ProxyInfo := 'Нет прокси'
            else
            begin
              // Ищем прокси по ID
              ProxyFound := False;
              for Proxy in MyDataModule.ProxyList do
              begin
                if Proxy.Id = Profile.ProxyId then
                begin
                  ProxyInfo := Format('%s (%s:%d)', [Proxy.Name, Proxy.Host, Proxy.Port]);
                  ProxyFound := True;
                  Break;
                end;
              end;
              
              if not ProxyFound then
                ProxyInfo := Format('ID:%d (не найден)', [Profile.ProxyId]);
            end;
          end;
      end;

      // Заполняем колонки
      for I := 1 to ListView.Columns.Count - 1 do
      begin
        if ListView.Columns[I].Caption = 'Profile' then
          Item.SubItems.Add(Profile.ProfileName)
        else if ListView.Columns[I].Caption = 'Proxy' then
          Item.SubItems.Add(ProxyInfo)
        else if ListView.Columns[I].Caption = 'Status' then
          Item.SubItems.Add(IfThen(Profile.ChromeProcessId <> 0, 'Running', 'Stopped'))
        else if ListView.Columns[I].Caption = 'Notes' then
          Item.SubItems.Add(Copy(Profile.Note, 1, 50) + IfThen(Length(Profile.Note) > 50, '...', ''))
        else
          Item.SubItems.Add('');
      end;
    end;

  finally
    ListView.Items.EndUpdate;
  end;
  UpdateActions;
end;

function TMainForm.LaunchProfile(const AProfile: TProfile): Boolean;
var
  ChromeProcessId: Cardinal;
begin
  Result := False;

  try
    // Проверяем, не запущен ли уже профиль
    if AProfile.ChromeProcessId <> 0 then
    begin
      if IsProcessRunning(AProfile.ChromeProcessId) then
      begin
        // ActivateProfileWindow(ProfileId);
        Result := True;
        Exit;
      end;
      // Если процесс не работает, но ChromeID остался - очищаем его
      AProfile.ChromeProcessId := 0;
    end;

    // Настраиваем прокси если есть
    LaunchProxy(AProfile);

    // Запускаем Chrome
    ChromeProcessId := LaunchChrome(AProfile);
    if ChromeProcessId > 0 then
    begin
      AProfile.ChromeProcessId := ChromeProcessId;
      UpdateProfileStatus;
      Result := True;
    end;

  except
    on E: Exception do
    begin
      ShowMessage('Failed to launch profile: ' + E.Message);
      if FGostProcesses.ContainsKey(AProfile.Id) then
      begin
        FGostProcesses[AProfile.Id].Stop;
        FGostProcesses.Remove(AProfile.Id);
      end;
    end;
  end;
  Exit;

  ShowMessage('Profile not found');
end;

procedure TMainForm.UpdateProfileStatus;
var
  Profile: TProfile;
  Gost: TGost;
  Item: TListItem;
  I: Integer;
  OldStatus, NewStatus: String;
begin
  for Profile in MyDataModule.ProfileList do
  begin
    Item := ListView.FindData(0, Pointer(Profile.Id), True, True);
    if Item = nil then
      Continue;

    // if (Profile.ChromeID <> 0) and (not IsProcessRunning(Profile.ChromeID)) then
    begin
      // MyDataModule.UpdateChromeID(Profile.Id, 0);
      // Profile.ChromeID := 0;

      if FGostProcesses.ContainsKey(Profile.Id) then
      begin
        Gost := FGostProcesses[Profile.Id];
        Gost.Stop;
        FGostProcesses.Remove(Profile.Id);
      end;
    end;

    // if Profile.ChromeID <> 0 then
    // NewStatus := 'Running'
    // else
    // NewStatus := 'Stopped';

    // for I := 1 to ListView.Columns.Count - 1 do
    if ListView.Columns[I].Caption = 'Status' then
    begin
      OldStatus := Item.SubItems[I - 1];
      if OldStatus <> NewStatus then
        Item.SubItems[I - 1] := NewStatus;
      Break;
    end;
  end;
end;

procedure TMainForm.ListViewDblClick(Sender: TObject);
var
  SavedCursor: TCursor;
  Profile: TProfile;
  ProfileId: Integer;
begin
  if ListView.Selected = nil then
    Exit;

  ProfileId := Integer(ListView.Selected.Data);

  // Ищем профиль в списке
  for Profile in MyDataModule.ProfileList do
  begin
    if Profile.Id = ProfileId then
    begin
      SavedCursor := Screen.Cursor;
      Screen.Cursor := crHourGlass;
      try
        LaunchProfile(Profile);
      except
        on E: Exception do
          ShowMessage('Failed to launch profile: ' + E.Message);
      end;
      Screen.Cursor := SavedCursor;
      Exit;
    end;
  end;

  ShowMessage('Profile not found');
end;

procedure TMainForm.UpdateActions;
var
  HasSelected: Boolean;
begin
  HasSelected := ListView.Selected <> nil;
  actLaunchProfile.Enabled := HasSelected;
end;

procedure TMainForm.actProfileManagerExecute(Sender: TObject);
begin
  // Вызываем форму менеджера профилей
  ProfileManagerForm.ShowModal;
  
  // После закрытия формы обновляем список профилей
  UpdateProfileList;
end;

procedure TMainForm.actProxyListExecute(Sender: TObject);
begin
  ProxyManagerForm.ShowModal;
  
  // После закрытия формы обновляем список профилей
  UpdateProfileList; 
end;

function TMainForm.IsProcessRunning(ProcessID: DWORD): Boolean;
var
  ProcessHandle: THandle;
  ExitCode: DWORD;
begin
  Result := False;
  if ProcessID = 0 then
    Exit;

  ProcessHandle := OpenProcess(PROCESS_QUERY_INFORMATION, False, ProcessID);
  if ProcessHandle <> 0 then
    try
      if GetExitCodeProcess(ProcessHandle, ExitCode) then
        Result := ExitCode = STILL_ACTIVE;
    finally
      CloseHandle(ProcessHandle);
    end;
end;

procedure TMainForm.ActivateProfileWindow(ProfileId: Integer);
var
  ProcessID: Cardinal;
  WindowHandle: HWND;
begin
  if FRunningProfiles.TryGetValue(ProfileId, ProcessID) then
  begin
    WindowHandle := FindMainChromeWindow(ProcessID);
    if WindowHandle <> 0 then
    begin
      if IsIconic(WindowHandle) then
        ShowWindow(WindowHandle, SW_RESTORE);
      SetForegroundWindow(WindowHandle);
    end;
  end;
end;

function TMainForm.FindMainChromeWindow(ProcessID: DWORD): HWND;
type
  TWindowInfo = record
    ProcessID: DWORD;
    WindowHandle: HWND;
  end;

  function EnumWindowsProc(Wnd: HWND; Data: LPARAM): BOOL; stdcall;
  var
    WndProcessID: DWORD;
    Info: ^TWindowInfo;
  begin
    Result := True;
    GetWindowThreadProcessId(Wnd, @WndProcessID);
    if WndProcessID = TWindowInfo(Pointer(Data)^).ProcessID then
    begin
      if IsWindowVisible(Wnd) then
      begin
        TWindowInfo(Pointer(Data)^).WindowHandle := Wnd;
        Result := False; // Прекращаем поиск
      end;
    end;
  end;

var
  Info: TWindowInfo;
begin
  Info.ProcessID := ProcessID;
  Info.WindowHandle := 0;
  EnumWindows(@EnumWindowsProc, LPARAM(@Info));
  Result := Info.WindowHandle;
end;

procedure TMainForm.LaunchProxy(const AProfile: TProfile);
var
  Gost: TGost;
begin
  FProxyParams := '';

  if (AProfile.ProxyHost = '') or (AProfile.ProxyPort <= 0) then
    Exit;

  Gost.Init;
  try
    Gost.TypeForward := LowerCase(AProfile.ProxyType);
    Gost.HostForward := AProfile.ProxyHost;
    Gost.PortForward := AProfile.ProxyPort;
    Gost.Username := AProfile.ProxyUsername;
    Gost.Password := AProfile.ProxyPassword;

    if Gost.Start then
    begin
      // Останавливаем старый GOST если был
      if FGostProcesses.ContainsKey(AProfile.Id) then
      begin
        FGostProcesses[AProfile.Id].Stop;
        FGostProcesses.Remove(AProfile.Id);
      end;

      FGostProcesses.AddOrSetValue(AProfile.Id, Gost);
      FProxyParams := Format('--proxy-server=http://127.0.0.1:%d', [Gost.PortListen]);
    end
    else
    begin
      raise Exception.Create('Failed to start proxy: ' + Gost.LastError);
    end;
  except
    raise;
  end;
end;

end.
