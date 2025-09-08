unit bh_ProxyManagerForm;

interface

uses
  Winapi.Windows, Winapi.Messages, System.SysUtils, System.Variants, System.Classes,
  Vcl.Graphics, Vcl.Controls, Vcl.Forms, Vcl.Dialogs, Vcl.StdCtrls, Vcl.ComCtrls,
  Vcl.ExtCtrls, System.Actions, Vcl.ActnList, FireDAC.Comp.Client,
  Vcl.Buttons, System.StrUtils, System.UITypes,
  System.Net.HttpClient, System.Net.URLClient,
  System.Generics.Collections,
  Winapi.ShellAPI, System.ImageList, bh_ProxyForm,
  bh_Types, Vcl.ImgList, bh_ProxyTools, bh_consts;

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
    procedure SelectProxyInList(AProxyId: Integer);
    procedure ClearTestThreads;
  protected
    procedure DoShow; override;
  public
    constructor Create(AOwner: TComponent); override;
    destructor Destroy; override;
    procedure UpdateListView;
  end;

var
  ProxyManagerForm: TProxyManagerForm;

implementation

{$R *.dfm}

uses bh_MainForm, bh_DataModule;

const
  COLUMN_INDEX_STATUS = 6;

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
      UpdateListView;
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
    UpdateListView;
end;

procedure TProxyManagerForm.actDeleteExecute(Sender: TObject);
var
  I: Integer;
  ProxyIds: TArray<Integer>;
  SelectedCount: Integer;
  Item: TListItem;
begin
  if lvProxyList.SelCount = 0 then
    Exit;

  SetLength(ProxyIds, lvProxyList.SelCount);
  SelectedCount := 0;

  // Получаем ID выбранных прокси с помощью for..in
  for Item in lvProxyList.Items do
  begin
    if Item.Selected then
    begin
      ProxyIds[SelectedCount] := Integer(Item.Data);
      Inc(SelectedCount);
    end;
  end;

  if MessageDlg(Format('Delete %d selected proxies?', [Length(ProxyIds)]), mtConfirmation, [mbYes, mbNo], 0) = mrYes
  then
  begin
    for I := 0 to High(ProxyIds) do
    begin
      MyDataModule.DeleteProxy(ProxyIds[I]);
    end;

    UpdateListView;
  end;
end;

procedure TProxyManagerForm.actTestExecute(Sender: TObject);
var
  TestThread: TProxyTestThread;
  Proxy: TProxy;
  Item: TListItem;
begin
  if lvProxyList.SelCount = 0 then
    Exit;

  Screen.Cursor := crHourGlass;
  try
    // Останавливаем все текущие тесты
    ClearTestThreads;

    // Тестируем все выделенные прокси с использованием for..in
    for Item in lvProxyList.Items do
    begin
      if Item.Selected then
      begin
        Proxy := MyDataModule.GetProxyById(Integer(Item.Data));

        // Отмечаем прокси как проверяемый только в ListView
        Item.SubItems[COLUMN_INDEX_STATUS] := 'Test';

        // Создаем поток для тестирования прокси
        TestThread := TProxyTestThread.Create(Proxy);
        FTestThreads.Add(TestThread);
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
      FTestThreads[I].Stop;

  // Удаляем список (потоки освободятся сами благодаря FreeOnTerminate=True)
  FTestThreads.Clear;
end;

procedure TProxyManagerForm.UpdateListView;
var
  Item: TListItem;
  Proxy: TProxy;
begin
  lvProxyList.Items.BeginUpdate;
  try
    lvProxyList.Items.Clear;

    // Перебираем прокси из списка с использованием for..in
    for Proxy in MyDataModule.ProxyList do
    begin
      // Создаем элемент списка
      Item := lvProxyList.Items.Add;
      Item.Caption := IntToStr(lvProxyList.Items.Count);
      Item.Data := Pointer(Proxy.ID);

      // Заполняем SubItems в порядке колонок
      with Item.SubItems do
      begin
        Add(Proxy.Name);
        Add(ProxyTypeToStr(Proxy.ProxyType));
        Add(Proxy.Host);
        Add(IntToStr(Proxy.Port));
        Add(Proxy.Username);
        Add(Proxy.Password);
        Add(IfThen(Proxy.Status = '', '-', Proxy.Status));
        Add(Proxy.TimeZone);
        Add(Proxy.Country);
        Add(Proxy.City);
        Add(Proxy.Geo);
      end;
    end;
  finally
    lvProxyList.Items.EndUpdate;
  end;

  if Assigned(lvProxyList.Selected) then
    lvProxyListSelectItem(nil, lvProxyList.Selected, False);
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
begin
  // Завершаем все запущенные потоки тестирования
  ClearTestThreads;

  FTestThreads.Free;
  inherited;
end;

procedure TProxyManagerForm.DoShow;
begin
  inherited;
  UpdateListView; // Загружаем один раз при показе формы
end;

procedure TProxyManagerForm.FormShow(Sender: TObject);
begin
  UpdateListView; // Обновляем список прокси
  UpdateActions; // Обновляем состояние кнопок
  lvProxyList.SetFocus; // Фокус на список
end;

procedure TProxyManagerForm.SelectProxyInList(AProxyId: Integer);
var
  Item: TListItem;
begin
  // Ищем элемент с нужным ID, используя for..in
  for Item in lvProxyList.Items do
  begin
    if Integer(Item.Data) = AProxyId then
    begin
      Item.Selected := True;
      Item.MakeVisible(False);
      Break;
    end;
  end;
end;

procedure TProxyManagerForm.lvProxiesDblClick(Sender: TObject);
begin
  actEditExecute(Sender);
end;

end.
