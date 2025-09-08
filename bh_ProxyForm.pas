unit bh_ProxyForm;

interface

uses
  Winapi.Windows, Winapi.Messages, System.SysUtils, System.Variants, System.Classes,
  Vcl.Graphics, Vcl.Controls, Vcl.Forms, Vcl.Dialogs, Vcl.StdCtrls, Vcl.ExtCtrls,
  Vcl.Buttons,
  System.Net.HttpClient, System.Net.URLClient, System.RegularExpressions,
  FireDAC.Stan.Intf, FireDAC.Stan.Option, FireDAC.Stan.Param,
  FireDAC.Stan.Error, FireDAC.DatS, FireDAC.Phys.Intf, FireDAC.DApt.Intf,
  FireDAC.Stan.Async, FireDAC.DApt, FireDAC.Comp.DataSet, FireDAC.Comp.Client, Vcl.Mask,
  bh_Types, bh_DataModule;

type
  TProxyForm = class(TForm)
    pnlButtons: TPanel;
    btnOk: TButton;
    btnCancel: TButton;
    pnlType: TPanel;
    pnlQuickInput: TPanel;
    edtQuickInput: TLabeledEdit;
    pnlHostPort: TPanel;
    edtHost: TLabeledEdit;
    edtPort: TLabeledEdit;
    pnlAuth: TPanel;
    edtUsername: TLabeledEdit;
    edtPassword: TLabeledEdit;
    pnlName: TPanel;
    edtName: TLabeledEdit;
    rbTypeSOCKS5: TRadioButton;
    rbTypeHTTP: TRadioButton;
    pnlNote: TPanel;
    edtNote: TLabeledEdit;
    procedure edtQuickInputChange(Sender: TObject);
    procedure btnOkClick(Sender: TObject);
  private
    FId: Integer;
    FProxy: TProxy;
    FUpdating: Boolean;

    procedure LoadProxy;
    procedure SaveProxy;

    procedure UpdateProxyData;

    function ParseProxyString(const ProxyStr: string; out Host, Port, Username, Password: string): Boolean;
  public
    function EditProxy(AId: Integer = 0): Integer;
  end;

var
  ProxyForm: TProxyForm;

implementation

{$R *.dfm}

function TProxyForm.ParseProxyString(const ProxyStr: string; out Host, Port, Username, Password: string): Boolean;
var
  RegEx: TRegEx;
  Match: TMatch;
  PortNum: Integer;
  IPParts: TArray<string>;
begin
  Result := False;
  Host := '';
  Port := '';
  Username := '';
  Password := '';

  // Формат: [username:password@]host:port
  RegEx := TRegEx.Create('^(?:([^:]+):([^@]+)@)?([0-9.]+):(\d+)$');
  Match := RegEx.Match(ProxyStr);

  if Match.Success then
  begin
    if Match.Groups.Count >= 5 then
    begin
      Username := Match.Groups[1].Value;
      Password := Match.Groups[2].Value;
      Host := Match.Groups[3].Value;
      Port := Match.Groups[4].Value;

      // Проверяем IP адрес
      IPParts := Host.Split(['.']);
      if Length(IPParts) <> 4 then
        Exit;

      for var Part in IPParts do
      begin
        var
          IPNum: Integer;
        if not TryStrToInt(Part, IPNum) or (IPNum < 0) or (IPNum > 255) then
          Exit;
      end;

      if TryStrToInt(Port, PortNum) and (PortNum > 0) and (PortNum <= 65535) then
      begin
        Result := True;
      end;
    end;
  end;
end;

procedure TProxyForm.btnOkClick(Sender: TObject);
begin
  SaveProxy;
end;

function TProxyForm.EditProxy(AId: Integer = 0): Integer;
begin
  FId := AId;

  if Assigned(FProxy) then
    FreeAndNil(FProxy);

  LoadProxy;
  UpdateProxyData;

  Result := ShowModal;
end;

procedure TProxyForm.LoadProxy;
var
  Found: Boolean;
begin
  Found := False;

  FProxy := TProxy.Create;
  // Если это редактирование существующего прокси
  if FId > 0 then
  begin
    // Найдем прокси в списке
    for var Proxy in MyDataModule.ProxyList do
    begin
      if Proxy.Id = FId then
      begin
        FProxy.Assign(Proxy);
        Found := True;
        Break;
      end;
    end;

    // Если прокси не был найден
    if not Found then
      FId := 0; // Сбрасываем ID, будем создавать новый прокси
  end;
end;

procedure TProxyForm.UpdateProxyData;
begin
  try
    FUpdating := True;
    if not Assigned(FProxy) then
      Exit;

    // Заполняем поля формы данными из прокси
    edtName.Text := FProxy.Name;
    edtHost.Text := FProxy.Host;
    edtPort.Text := IntToStr(FProxy.Port);
    edtUsername.Text := FProxy.Username;
    edtPassword.Text := FProxy.Password;

    // Устанавливаем тип прокси
    case FProxy.ProxyType of
      ptHTTP:
        rbTypeHTTP.Checked := True;
      ptSOCKS5:
        rbTypeSOCKS5.Checked := True;
    end;

    // Формируем строку для быстрого ввода в формате socks5://127.0.0.1:8080@username:pass
    if (FProxy.Host <> '') and (FProxy.Port > 0) then
    begin
      if (FProxy.Username <> '') and (FProxy.Password <> '') then
        edtQuickInput.Text := Format('%s://%s:%d@%s:%s', [ProxyTypeToStr(FProxy.ProxyType), FProxy.Host, FProxy.Port,
          FProxy.Username, FProxy.Password])
      else
        edtQuickInput.Text := Format('%s://%s:%d', [ProxyTypeToStr(FProxy.ProxyType), FProxy.Host, FProxy.Port]);
    end
    else
      edtQuickInput.Text := '';

  finally
    FUpdating := False;
  end;
end;

procedure TProxyForm.SaveProxy;
begin
  // Заполняем объект прокси данными из формы
  FProxy.Id := FId; // Используем существующий ID или 0 для нового прокси
  FProxy.Name := edtName.Text;
  FProxy.Host := edtHost.Text;
  FProxy.Port := StrToIntDef(edtPort.Text, 0);
  FProxy.Username := edtUsername.Text;
  FProxy.Password := edtPassword.Text;

  // Определяем тип прокси по выбранной радиокнопке
  if rbTypeSOCKS5.Checked then
    FProxy.ProxyType := ptSOCKS5
  else
    FProxy.ProxyType := ptHTTP;

  // Сохраняем прокси через модуль данных
  MyDataModule.SaveProxy(FProxy);
end;

procedure TProxyForm.edtQuickInputChange(Sender: TObject);
var
  InputText: string;
  TypeParts, HostParts, AuthParts: TArray<string>;
  ProxyType: string;
  Host, Port, Username, Password: string;
begin
  // Проверяем флаг обновления для избежания рекурсивных вызовов
  if FUpdating then
    Exit;

  InputText := Trim(edtQuickInput.Text);
  if InputText = '' then
    Exit;

  // Сначала разбираем по "://" чтобы получить тип прокси
  TypeParts := InputText.Split(['://']);
  if Length(TypeParts) >= 2 then
  begin
    ProxyType := LowerCase(TypeParts[0]);
    InputText := TypeParts[1];

    // Устанавливаем тип прокси
    if ProxyType = 'socks5' then
      rbTypeSOCKS5.Checked := True
    else
      rbTypeHTTP.Checked := True;

    // Проверяем есть ли аутентификация (содержит @)
    if InputText.Contains('@') then
    begin
      // Формат host:port@username:password
      AuthParts := InputText.Split(['@']);
      if Length(AuthParts) >= 2 then
      begin
        // Парсим host:port
        HostParts := AuthParts[0].Split([':']);
        if Length(HostParts) >= 2 then
        begin
          Host := HostParts[0];
          Port := HostParts[1];
        end;

        // Парсим username:password
        TypeParts := AuthParts[1].Split([':']);
        if Length(TypeParts) >= 2 then
        begin
          Username := TypeParts[0];
          Password := TypeParts[1];
        end;
      end;
    end
    else
    begin
      // Формат без аутентификации - host:port
      HostParts := InputText.Split([':']);
      if Length(HostParts) >= 2 then
      begin
        Host := HostParts[0];
        Port := HostParts[1];
        Username := '';
        Password := '';
      end;
    end;

    // Обновляем поля формы
    edtHost.Text := Host;
    edtPort.Text := Port;
    edtUsername.Text := Username;
    edtPassword.Text := Password;
  end;
end;

end.
