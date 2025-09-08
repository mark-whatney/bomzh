unit uProxyManagerForm;

interface

uses
  Winapi.Windows, Winapi.Messages, System.SysUtils, System.Variants, System.Classes,
  Vcl.Graphics, Vcl.Controls, Vcl.Forms, Vcl.Dialogs, Vcl.StdCtrls, Vcl.ComCtrls,
  Vcl.ExtCtrls, System.Actions, Vcl.ActnList, FireDAC.Comp.Client,
  Vcl.Buttons, System.StrUtils, System.UITypes,
  System.Net.HttpClient, System.Net.URLClient,
  System.Generics.Collections,
  uDataModule, Winapi.ShellAPI, System.ImageList, uProxyForm,
  IdHTTP, IdIOHandler, IdIOHandlerSocket, IdIOHandlerStack, IdSSL, IdSSLOpenSSL,
  IdBaseComponent, IdComponent, IdTCPConnection, IdTCPClient,
  IdSocks, IdSSLOpenSSLHeaders, IdGlobal, IdException, IdStack, IdSocketHandle, IdGlobalProtocols,
  IdExceptionCore, IdTCPServer, proxy_func, System.JSON,
  uTypes, Vcl.ImgList, bh_gost, System.DateUtils; // Используем bh_gost для доступа к TGost и DateUtils для MilliSecondsBetween

type
  TProxyTestThread = class(TThread)
  private
    FProxyId: Integer;
    FHost: string;
    FPort: Integer;
    FUsername: string;
    FPassword: string;
    FProxyType: string;
    FStatus: string;
    FListItem: TListItem;
    FProcessInfo: TProcessInformation;
    FStopping: Boolean;
    FGostProxy: TGost;
    procedure UpdateStatus;
  protected
    procedure Execute; override;
  public
    constructor Create(AListItem: TListItem; AProxyId: Integer; const AHost: string; APort: Integer;
      const AUsername, APassword, AProxyType: string);
    property ProcessInfo: TProcessInformation read FProcessInfo;
    property Stopping: Boolean read FStopping write FStopping;
    destructor Destroy; override;
  end;

type
  TProxyManagerForm = class(TForm)
    lvProxyList: TListView;
    ActionList: TActionList;
    actAdd: TAction;
    actEdit: TAction;
    actDelete: TAction;
    actTest: TAction;
    pnlTop: TPanel;
    btnAdd: TButton;
    btnEdit: TButton;
    btnDelete: TButton;
    btnImport: TButton;
    btnExport: TButton;
    btnNew: TButton;
    procedure actAddExecute(Sender: TObject);
    procedure actEditExecute(Sender: TObject);
    procedure actDeleteExecute(Sender: TObject);
    procedure actTestExecute(Sender: TObject);
    procedure lvProxyListSelectItem(Sender: TObject; Item: TListItem; Selected: Boolean);
    procedure lvProxiesDblClick(Sender: TObject);
    procedure FormShow(Sender: TObject);
  private
    FTestThreads: TList<TProxyTestThread>;
    procedure UpdateActions;
    procedure UpdateProxyList;
    procedure SelectProxyInList(AProxyId: Integer);
    procedure TestProxy(Item: TListItem);
    procedure ClearTestThreads;
    procedure FixFormDesignerBugs;
  protected
    procedure DoShow; override;
    procedure ReadState(Reader: TReader); override;
  public
    constructor Create(AOwner: TComponent); override;
    destructor Destroy; override;
  end;

var
  ProxyManagerForm: TProxyManagerForm;

implementation

{$R *.dfm}

uses uMainForm;

procedure TProxyManagerForm.UpdateActions;
begin
  actEdit.Enabled := lvProxyList.Selected <> nil;
  actDelete.Enabled := lvProxyList.SelCount > 0;
  actTest.Enabled := lvProxyList.SelCount > 0;
end;

procedure TProxyManagerForm.actAddExecute(Sender: TObject);
var
  Proxy: TProxy;
begin
  Proxy := TProxy.Create;
  try
    // Заполняем значения по умолчанию
    Proxy.Name := 'proxy_' + FormatDateTime('yyyy-mm-dd_hh:nn:ss', Now);
    Proxy.Host := '127.0.0.1';
    Proxy.Port := 8080;
    Proxy.Username := '';
    Proxy.Password := '';
    Proxy.ProxyType := ptSOCKS5;

    // Сохраняем прокси
    if MyDataModule.SaveProxy(Proxy) then
    begin
      UpdateProxyList;
      SelectProxyInList(Proxy.ID);
    end;
  finally
    Proxy.Free;
  end;
end;

procedure TProxyManagerForm.actEditExecute(Sender: TObject);
begin
  if lvProxyList.Selected = nil then
    Exit;

  // Открываем модальную форму для редактирования
  if ProxyForm.EditProxy(Integer(lvProxyList.Selected.Data)) = mrOk then
    // Если форма закрыта с ОК, обновляем список
    UpdateProxyList;
end;

procedure TProxyManagerForm.actDeleteExecute(Sender: TObject);
var
  I: Integer;
  ProxyIds: TArray<Integer>;
  SelectedCount: Integer;
begin
  if lvProxyList.SelCount = 0 then
    Exit;

  SetLength(ProxyIds, lvProxyList.SelCount);
  SelectedCount := 0;

  for I := 0 to lvProxyList.Items.Count - 1 do
  begin
    if lvProxyList.Items[I].Selected then
    begin
      ProxyIds[SelectedCount] := Integer(lvProxyList.Items[I].Data);
      Inc(SelectedCount);
    end;
  end;

  if MessageDlg(Format('Delete %d selected proxies?', [Length(ProxyIds)]),
    mtConfirmation, [mbYes, mbNo], 0) = mrYes then
  begin
    for I := 0 to High(ProxyIds) do
    begin
      MyDataModule.DeleteProxy(ProxyIds[I]);
    end;

    UpdateProxyList;
  end;
end;

procedure TProxyManagerForm.TestProxy(Item: TListItem);
var
  TestThread: TProxyTestThread;
  ProxyId: Integer;
  Proxy: TProxy;
  I: Integer;
begin
  if Item = nil then Exit;
  
  // Получаем ID прокси из Item.Data
  ProxyId := Integer(Item.Data);
  
  // Ищем прокси в списке MyDataModule.ProxyList
  Proxy := nil;
  for I := 0 to MyDataModule.ProxyList.Count - 1 do
  begin
    if MyDataModule.ProxyList[I].Id = ProxyId then
    begin
      Proxy := MyDataModule.ProxyList[I];
      Break;
    end;
  end;
  
  if Proxy = nil then Exit; // Прокси не найден в списке
  
  // Отмечаем прокси как проверяемый
  Item.SubItems[6] := 'Checking...';
  // Отрисовка цвета будет выполнена через событие OnCustomDrawItem
    
  // Создаем поток для тестирования одного прокси, используя данные из Proxy
  TestThread := TProxyTestThread.Create(
    Item, 
    Proxy.Id, 
    Proxy.Host,
    Proxy.Port,
    Proxy.Username,
    Proxy.Password,
    ProxyTypeToStr(Proxy.ProxyType)
  );
  
  FTestThreads.Add(TestThread);
end;

procedure TProxyManagerForm.actTestExecute(Sender: TObject);
var
  I: Integer;
begin
  if lvProxyList.SelCount = 0 then
    Exit;

  Screen.Cursor := crHourGlass;
  try
    // Останавливаем все текущие тесты
    ClearTestThreads;
    
    // Тестируем все выделенные прокси
    for I := 0 to lvProxyList.Items.Count - 1 do
    begin
      if lvProxyList.Items[I].Selected then
      begin
        TestProxy(lvProxyList.Items[I]);
        Sleep(100); // Небольшая задержка между запусками потоков
      end;
    end;
  finally
    Screen.Cursor := crDefault;
  end;
end;

procedure TProxyManagerForm.ClearTestThreads;
var
  I: Integer;
begin
  // Отмечаем все потоки на остановку
  for I := 0 to FTestThreads.Count - 1 do
    if Assigned(FTestThreads[I]) then
      FTestThreads[I].Stopping := True;
      
  // Удаляем список (потоки освободятся сами благодаря FreeOnTerminate=True)
  FTestThreads.Clear;
end;

procedure TProxyManagerForm.UpdateProxyList;
var
  Item: TListItem;
  Proxy: TProxy;
  I: Integer;
begin
  lvProxyList.Items.BeginUpdate;
  try
    lvProxyList.Items.Clear;

    // Обновляем список прокси из базы
    MyDataModule.LoadProxyList;

    // Перебираем прокси из списка
    for I := 0 to MyDataModule.ProxyList.Count - 1 do
    begin
      Proxy := MyDataModule.ProxyList[I];
      Item := lvProxyList.Items.Add;
      Item.Caption := IntToStr(I + 1);
      Item.Data := Pointer(Proxy.Id);

      // Добавляем основную информацию о прокси
      Item.SubItems.Add(Proxy.Name);
      Item.SubItems.Add(ProxyTypeToStr(Proxy.ProxyType));
      Item.SubItems.Add(Proxy.Host);
      Item.SubItems.Add(IntToStr(Proxy.Port));
      Item.SubItems.Add(Proxy.Username);
      Item.SubItems.Add(Proxy.Password);
      
      // Статус и геоинформация
      if Proxy.Status = '' then
        Item.SubItems.Add('Not checked')
      else
        Item.SubItems.Add(Proxy.Status);
      
      // Добавляем геоинформацию (если доступна)
      Item.SubItems.Add(Proxy.Country);
      Item.SubItems.Add(Proxy.City);
      Item.SubItems.Add(Proxy.ISP);
      
      // Цвета будут установлены через событие OnCustomDrawItem
    end;
  finally
    lvProxyList.Items.EndUpdate;
  end;

  if Assigned(lvProxyList.Selected) then
    lvProxyListSelectItem(nil, lvProxyList.Selected, False);
end;

constructor TProxyTestThread.Create(AListItem: TListItem; AProxyId: Integer; const AHost: string; APort: Integer;
  const AUsername, APassword, AProxyType: string);
begin
  inherited Create(False); // Создаем поток, который сразу запускается
  FreeOnTerminate := True;

  FListItem := AListItem;
  FProxyId := AProxyId;
  FHost := AHost;
  FPort := APort;
  FUsername := AUsername;
  FPassword := APassword;
  FProxyType := AProxyType;
  FStatus := 'Checking...';
  FStopping := False;

  // TProcessInformation это record, просто обнуляем
  FillChar(FProcessInfo, SizeOf(FProcessInfo), 0);
  FillChar(FGostProxy, SizeOf(TGost), 0);

  // Убираем вызов Start, так как поток уже запущен при Create(False)
end;

procedure TProxyTestThread.Execute;
var
  HttpClient: THTTPClient;
  Response: IHTTPResponse;
  IpJson: TJSONObject;
  StartTime, EndTime: TDateTime;
  ResponseTime: Integer;
  IpInfoStr: string;
  // Переменные для сохранения гео-информации
  Country, City, ISP: string;
begin
  HttpClient := nil;
  Response := nil;
  IpJson := nil;
  
  try
    FStatus := Format('Testing %s:%d...', [FHost, FPort]);
    Synchronize(UpdateStatus);

    try
      if FStopping then
        Exit;

      // Инициализируем и запускаем GOST прокси
      try
        FGostProxy.Init;
        if not FGostProxy.Start(FHost, FPort, FProxyType, FUsername, FPassword) then
        begin
          FStatus := 'Error: ' + FGostProxy.LastError;
          Synchronize(UpdateStatus);
          
          // Сохраняем статус ошибки в базу данных
          MyDataModule.UpdateProxyTestResult(FProxyId, FStatus, '', '', '');
          Exit;
        end;
      except
        on E: Exception do
        begin
          FStatus := 'Error: ' + E.Message;
          Synchronize(UpdateStatus);
          
          // Сохраняем статус ошибки в базу данных
          MyDataModule.UpdateProxyTestResult(FProxyId, FStatus, '', '', '');
          Exit;
        end;
      end;

      if FStopping then
      begin
        if FGostProxy.IsConnected then 
          FGostProxy.Stop;
        Exit;
      end;

      // Тестируем через локальный GOST прокси
      HttpClient := THTTPClient.Create;
      try
        HttpClient.ProxySettings := TProxySettings.Create(Format('http://127.0.0.1:%d', [FGostProxy.PortListen]));
        HttpClient.ConnectionTimeout := 15000;  // Увеличиваем таймаут для медленных прокси
        HttpClient.ResponseTimeout := 15000;

        HttpClient.UserAgent :=
          'Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/120.0.0.0 Safari/537.36';

        // Шаг 1: Проверяем доступность через запрос к example.com, измеряем время отклика
        try
          StartTime := Now;
          Response := HttpClient.Get('http://example.com');
          EndTime := Now;
          ResponseTime := MilliSecondsBetween(EndTime, StartTime);
          
          if Response.StatusCode <> 200 then
          begin
            FStatus := Format('Not working (HTTP %d)', [Response.StatusCode]);
            Synchronize(UpdateStatus);
            
            // Сохраняем статус ошибки в базу данных
            MyDataModule.UpdateProxyTestResult(FProxyId, FStatus, '', '', '');
            Exit;
          end;
        except
          on E: Exception do
          begin
            FStatus := 'Not working: ' + E.Message;
            Synchronize(UpdateStatus);
            
            // Сохраняем статус ошибки в базу данных
            MyDataModule.UpdateProxyTestResult(FProxyId, FStatus, '', '', '');
            Exit;
          end;
        end;
          
        // Шаг 2: Проверяем IP адрес через прокси
        try
          StartTime := Now;
          Response := HttpClient.Get('http://ip-api.com/json/');
          EndTime := Now;
          
          // Парсим JSON ответ
          IpJson := TJSONObject.ParseJSONValue(Response.ContentAsString) as TJSONObject;
          try
            if Assigned(IpJson) and (IpJson.GetValue('status').Value = 'success') then
            begin
              // Сохраняем гео-информацию
              Country := IpJson.GetValue('country').Value;
              City := IpJson.GetValue('city').Value;
              ISP := IpJson.GetValue('isp').Value;
              
              IpInfoStr := Format('%s, %s (%s)',
                [IpJson.GetValue('query').Value,
                 Country,
                 IpJson.GetValue('countryCode').Value]);
              
              FStatus := Format('Working (%d ms) - %s', [ResponseTime, IpInfoStr]);
            end
            else
            begin
              FStatus := Format('Working (%d ms)', [ResponseTime]);
              Country := '';
              City := '';
              ISP := '';
            end;
          finally
            if Assigned(IpJson) then
            begin 
              IpJson.Free;
              IpJson := nil;
            end;
          end;
        except
          // Если проверка IP не удалась, просто показываем что прокси работает
          FStatus := Format('Working (%d ms)', [ResponseTime]);
          Country := '';
          City := '';
          ISP := '';
        end;
        
        // Сохраняем результаты тестирования в базу данных
        MyDataModule.UpdateProxyTestResult(FProxyId, FStatus, Country, City, ISP);
        
      finally
        // Обязательно освобождаем все ресурсы
        if Assigned(HttpClient) then
        begin
          FreeAndNil(HttpClient);
        end;
        
        // Останавливаем прокси если он всё еще запущен
        if FGostProxy.IsConnected then
        begin
          FGostProxy.Stop;
        end;
      end;
    except
      on E: Exception do
      begin
        FStatus := 'Error: ' + E.Message;
        // Сохраняем статус ошибки в базу данных
        MyDataModule.UpdateProxyTestResult(FProxyId, FStatus, '', '', '');
      end;
    end;
  except
    on E: Exception do
    begin
      FStatus := 'Error: ' + E.Message;
      // Сохраняем статус ошибки в базу данных
      MyDataModule.UpdateProxyTestResult(FProxyId, FStatus, '', '', '');
    end;
  end;

  if not FStopping then
    Synchronize(UpdateStatus);
end;

procedure TProxyManagerForm.lvProxyListSelectItem(Sender: TObject; Item: TListItem; Selected: Boolean);
begin
  UpdateActions;
end;

constructor TProxyManagerForm.Create(AOwner: TComponent);
begin
  inherited;
  FTestThreads := TList<TProxyTestThread>.Create;
  
  // Отключаем привязку SmallImages к ListView, если она была
  if Assigned(lvProxyList) then
    lvProxyList.SmallImages := nil;
end;

destructor TProxyManagerForm.Destroy;
var
  I: Integer;
begin
  // Завершаем все запущенные потоки тестирования
  for I := 0 to FTestThreads.Count - 1 do
    FTestThreads[I].Stopping := True;
    
  FTestThreads.Free;
  inherited;
end;

procedure TProxyManagerForm.DoShow;
begin
  inherited;
  UpdateProxyList; // Загружаем один раз при показе формы
end;

procedure TProxyManagerForm.FormShow(Sender: TObject);
begin
  UpdateProxyList; // Обновляем список прокси
  UpdateActions; // Обновляем состояние кнопок
  lvProxyList.SetFocus; // Фокус на список
end;

procedure TProxyManagerForm.SelectProxyInList(AProxyId: Integer);
var
  I: Integer;
begin
  for I := 0 to lvProxyList.Items.Count - 1 do
  begin
    if Integer(lvProxyList.Items[I].Data) = AProxyId then
    begin
      lvProxyList.Items[I].Selected := True;
      lvProxyList.Items[I].MakeVisible(False);
      Break;
    end;
  end;
end;

destructor TProxyTestThread.Destroy;
begin
  // Устанавливаем флаг остановки, чтобы метод Execute мог корректно завершиться
  FStopping := True;
  
  // Останавливаем GOST прокси если он запущен
  try
    if FGostProxy.IsConnected then
      FGostProxy.Stop;
  except
    // Игнорируем ошибки при завершении
  end;
  
  // Закрываем все оставшиеся дескрипторы процесса
  if FProcessInfo.hProcess <> 0 then
  begin
    try
      TerminateProcess(FProcessInfo.hProcess, 0);
    except
      // Игнорируем ошибки при завершении
    end;
    
    CloseHandle(FProcessInfo.hProcess);
    FProcessInfo.hProcess := 0;
  end;
  
  if FProcessInfo.hThread <> 0 then
  begin
    CloseHandle(FProcessInfo.hThread);
    FProcessInfo.hThread := 0;
  end;
    
  inherited;
end;

procedure TProxyManagerForm.lvProxiesDblClick(Sender: TObject);
begin
  actEditExecute(Sender);
end;

procedure TProxyTestThread.UpdateStatus;
begin
  if Assigned(FListItem) and (FListItem.SubItems.Count > 6) then
  begin
    FListItem.SubItems[6] := FStatus;
  end;
end;

procedure TProxyManagerForm.ReadState(Reader: TReader);
begin
  // Перехватываем процесс чтения формы из .dfm
  // Любые ошибки при загрузке будут обработаны здесь
  try
    inherited ReadState(Reader);
  except
    on E: EReadError do
    begin
      // Игнорируем ошибки чтения свойств (обычно связаны с удаленными компонентами)
      Reader.SkipValue;
    end;
    on E: Exception do
      // Остальные ошибки игнорируем
  end;
  
  // После загрузки формы исправляем возможные проблемы
  FixFormDesignerBugs;
end;

procedure TProxyManagerForm.FixFormDesignerBugs;
begin
  // Отключаем привязку к несуществующему ImageList у ListView
  if Assigned(lvProxyList) then
    lvProxyList.SmallImages := nil;
end;

end.
