unit bh_ProxyTools;

interface

uses
  Winapi.Windows, System.SysUtils, System.Classes, Vcl.ComCtrls,
  System.Net.HttpClient, System.Net.URLClient, System.JSON,
  System.Generics.Collections, System.SyncObjs, System.DateUtils,
  bh_Types, bh_gost, bh_consts;

type
  TProxyTestThread = class(TThread)
  private
    FProxy: TProxy;
    FStatus: string;
    FGostProxy: TGost;
    FStopping: Boolean;
    class var FStartProxyLock: TCriticalSection;
  public
    constructor Create(AProxy: TProxy);
    destructor Destroy; override;
    procedure Execute; override;
    procedure Stop;
    property Stopping: Boolean read FStopping write FStopping;
    property Status: string read FStatus;
    class constructor Create;
    class destructor Destroy;
  end;

implementation

uses bh_DataModule, bh_ProxyManagerForm;

{ TProxyTestThread }

constructor TProxyTestThread.Create(AProxy: TProxy);
begin
  inherited Create(False);
  FreeOnTerminate := True;

  FProxy := TProxy.Create;
  FProxy.Assign(AProxy);
  FStatus := 'Test';
  FStopping := False;

  FillChar(FGostProxy, SizeOf(TGost), 0);
end;

procedure TProxyTestThread.Execute;
var
  HttpClient: THTTPClient;
  Response: IHTTPResponse;
  IpJson: TJSONObject;
  StartTime, EndTime: TDateTime;
  ResponseTime: Integer;
  IpInfoStr: string;
  FormatSettings: TFormatSettings;

begin
  HttpClient := nil;
  Response := nil;
  IpJson := nil;

  FormatSettings := TFormatSettings.Create;
  FormatSettings.DecimalSeparator := '.';

  try
    if FStopping then
      Exit;

    // Инициализируем и запускаем GOST прокси
    try
      FGostProxy.Init;
      FStartProxyLock.Enter;
      try
        if not FGostProxy.Start(FProxy.Host, FProxy.Port, ProxyTypeToStr(FProxy.ProxyType), 
          FProxy.Username, FProxy.Password) then
        begin
          FStatus := 'Bad';
          Exit;
        end;
      finally
        FStartProxyLock.Leave;
      end;
    except
      on E: Exception do
      begin
        FStatus := 'Bad';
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
      HttpClient.ProxySettings := TProxySettings.Create('127.0.0.1', FGostProxy.PortListen, 'http');
      HttpClient.ConnectionTimeout := 15000;
      HttpClient.ResponseTimeout := 15000;

      // Проверяем IP адрес через прокси
      try
        StartTime := Now;
        try
          Response := HttpClient.Get('http://ip-api.com/json/?fields=status,message,country,city,timezone,lat,lon');
          EndTime := Now;
          ResponseTime := MilliSecondsBetween(EndTime, StartTime);
        except
          on E: Exception do
          begin
            FStatus := 'Bad';
            Exit;
          end;
        end;

        if Response.StatusCode <> 200 then
        begin
          FStatus := 'Bad';
          Exit;
        end;

        if Response.ContentAsString.Trim.IsEmpty then
        begin
          FStatus := 'Bad';
          Exit;
        end;

        try
          var JSONValue := TJSONObject.ParseJSONValue(Response.ContentAsString);
          try
            if not Assigned(JSONValue) or not(JSONValue is TJSONObject) then
            begin
              FStatus := 'Bad';
              Exit;
            end;

            IpJson := JSONValue as TJSONObject;
            JSONValue := nil;

            if IpJson.GetValue('status').Value = 'success' then
            begin
              // Обновляем данные прокси
              FStatus := 'Good';
              FProxy.Status := FStatus;
              FProxy.Country := IpJson.GetValue('country').Value;
              FProxy.City := IpJson.GetValue('city').Value;
              FProxy.TimeZone := IpJson.GetValue('timezone').Value;
              var Geo: TGeo;
              Geo.Latitude := StrToFloat(IpJson.GetValue('lat').Value, FormatSettings);
              Geo.Longitude := StrToFloat(IpJson.GetValue('lon').Value, FormatSettings);
//              FProxy.Geo := Geo;
            end
            else
            begin
              FStatus := 'Bad';
            end;
          finally
            JSONValue.Free;
          end;
        except
          on E: Exception do
          begin
            FStatus := 'Bad';
          end;
        end;

      except
        FStatus := 'Bad';
      end;

    finally
      // Сохраняем в базу и обновляем ListView
      FProxy.Status := FStatus;
      MyDataModule.SaveProxy(FProxy);
      Synchronize(ProxyManagerForm.UpdateListView);

      if Assigned(HttpClient) then
        FreeAndNil(HttpClient);

      if FGostProxy.IsConnected then
        FGostProxy.Stop;
    end;

  except
    on E: Exception do
    begin
      FStatus := 'Bad';
      FProxy.Status := FStatus;
      MyDataModule.SaveProxy(FProxy);
      Synchronize(ProxyManagerForm.UpdateListView);
    end;
  end;
end;

class constructor TProxyTestThread.Create;
begin
  FStartProxyLock := TCriticalSection.Create;
end;

class destructor TProxyTestThread.Destroy;
begin
  FStartProxyLock.Free;
end;

procedure TProxyTestThread.Stop;
begin
  FStopping := True;
  if FGostProxy.IsConnected then
    FGostProxy.Stop;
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

  // Освобождаем копию прокси
  FProxy.Free;

  inherited;
end;

end.
