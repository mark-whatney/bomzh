object MyDataModule: TMyDataModule
  OnCreate = DataModuleCreate
  Height = 150
  Width = 215
  object FDConnection: TFDConnection
    Params.Strings = (
      'DriverID=SQLite')
    LoginPrompt = False
    Left = 48
    Top = 24
  end
  object qryProfiles: TFDQuery
    Connection = FDConnection
    SQL.Strings = (
      'SELECT p.*, pr.host as proxy_host, pr.port as proxy_port,'
      'pr.username as proxy_username, pr.password as proxy_password'
      'FROM profiles p'
      'LEFT JOIN proxies pr ON p.proxy_id = pr.id'
      'ORDER BY p.profile_name')
    Left = 48
    Top = 88
  end
  object FDQuery: TFDQuery
    Connection = FDConnection
    Left = 120
    Top = 24
  end
end
