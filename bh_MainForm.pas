unit bh_MainForm;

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
  bh_Types, bh_DataModule, bh_gost,
  bh_ProfileManagerForm, bh_ProxyManagerForm, System.Actions,
  bh_ProfileForm, bh_tools, bh_utils;

type
  TMainForm = class(TForm)
    pnlLeft: TPanel;
    pnlMain: TPanel;
    ListView: TListView;
    ActionList: TActionList;
    StatusBar: TStatusBar;
    actLaunchProfile: TAction;
    actProxyManager: TAction;
    btnProfiles: TButton;
    btnProxy: TButton;
    btnSettings: TButton;
    actProfileManager: TAction;
    procedure actProfileManagerExecute(Sender: TObject);
    procedure actProxyManagerExecute(Sender: TObject);
    procedure actLaunchProfileExecute(Sender: TObject);
  private
    FLastStatuses: TDictionary<Integer, Boolean>;
    FRunningProfiles: TDictionary<Integer, Cardinal>;
    FTimer: TMyTimer;
    procedure UpdateProfileList;
    procedure UpdateActions;
    procedure UpdateProfileStatus;
    procedure ActivateProfileWindow(ProfileId: Integer);
    function FindMainChromeWindow(ProcessID: DWORD): HWND;
  public
    constructor Create(AOwner: TComponent); override;
    destructor Destroy; override;
  end;

var
  MainForm: TMainForm;

implementation

{$R *.dfm}

constructor TMainForm.Create(AOwner: TComponent);
var
  ExtensionsPath: string;
begin
  inherited;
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
begin
  FLastStatuses.Free;
  FRunningProfiles.Free;
  FTimer.Free;
  inherited;
end;

procedure TMainForm.UpdateProfileList;
var
  Item: TListItem;
  Profile: TProfile;
begin
  ListView.Items.BeginUpdate;
  try
    ListView.Items.Clear;

    for Profile in MyDataModule.ProfileList do
    begin
      Item := ListView.Items.Add;
      Item.Data := Pointer(Profile.Id);
      Item.Caption := IntToStr(ListView.Items.Count); // Порядковый номер

      // Заполняем колонки напрямую
      with Item.SubItems do
      begin
        Add(Profile.ProfileName);
                Add(IfThen(Profile.ChromeProcessId <> 0, 'Running', 'Stopped'));
        
        // Получаем имя прокси напрямую из объекта
        if Profile.ProxyId > 0 then
        begin
          var Proxy := MyDataModule.GetProxyById(Profile.ProxyId);
          if Assigned(Proxy) then
            Add(Proxy.Name)
          else
            Add('');
        end
        else
          Add('');

        Add(Copy(Profile.Note, 1, 50) + IfThen(Length(Profile.Note) > 50, '...', ''));
      end;
    end;

  finally
    ListView.Items.EndUpdate;
  end;
  UpdateActions;
end;

procedure TMainForm.UpdateProfileStatus;
var
  Profile: TProfile;
  Item: TListItem;
  I: Integer;
  OldStatus, NewStatus: String;
begin
  for Profile in MyDataModule.ProfileList do
  begin
    Item := ListView.FindData(0, Pointer(Profile.Id), True, True);
    if Item = nil then
      Continue;

    NewStatus := IfThen(Profile.ChromeProcessId <> 0, 'Running', 'Stopped');

    for I := 1 to ListView.Columns.Count - 1 do
      if ListView.Columns[I].Caption = 'Status' then
      begin
        OldStatus := Item.SubItems[I - 1];
        if OldStatus <> NewStatus then
          Item.SubItems[I - 1] := NewStatus;
        Break;
      end;
  end;
end;

procedure TMainForm.UpdateActions;
var
  HasSelected: Boolean;
begin
  HasSelected := ListView.Selected <> nil;
  actLaunchProfile.Enabled := HasSelected;
end;

procedure TMainForm.actLaunchProfileExecute(Sender: TObject);
var
  ProfileId: Integer;
  Profile: TProfile;
begin
  if ListView.Selected = nil then
    Exit;

  ProfileId := Integer(ListView.Selected.Data);
  Profile := MyDataModule.GetProfileById(ProfileId);
  
  if Assigned(Profile) then
  begin
    try
      if LaunchProfile(Profile) then
      begin
        FRunningProfiles.AddOrSetValue(Profile.Id, Profile.ChromeProcessId);
//        UpdateProfileStatus;
      end;
    except
      on E: Exception do
        ShowMessage('Failed to launch profile: ' + E.Message);
    end;
  end
  else
    ShowMessage('Profile not found');
end;

procedure TMainForm.actProfileManagerExecute(Sender: TObject);
begin
  // Вызываем форму менеджера профилей
  ProfileManagerForm.ShowModal;
  
  // После закрытия формы обновляем список профилей
  UpdateProfileList;
end;

procedure TMainForm.actProxyManagerExecute(Sender: TObject);
begin
  ProxyManagerForm.ShowModal;
  
  // После закрытия формы обновляем список профилей
  UpdateProfileList; 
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

end.
