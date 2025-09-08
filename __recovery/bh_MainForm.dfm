object MainForm: TMainForm
  Left = 0
  Top = 0
  Margins.Left = 0
  Margins.Top = 0
  Margins.Right = 0
  Margins.Bottom = 0
  Caption = 'Bomzh'
  ClientHeight = 620
  ClientWidth = 1000
  Color = clBtnFace
  DoubleBuffered = True
  Font.Charset = DEFAULT_CHARSET
  Font.Color = clWindowText
  Font.Height = -16
  Font.Name = 'Roboto'
  Font.Style = []
  Position = poScreenCenter
  TextHeight = 19
  object pnlLeft: TPanel
    Left = 0
    Top = 0
    Width = 100
    Height = 601
    Align = alLeft
    BevelOuter = bvLowered
    Padding.Left = 10
    Padding.Top = 10
    Padding.Right = 10
    Padding.Bottom = 10
    TabOrder = 0
    object btnProfiles: TButton
      AlignWithMargins = True
      Left = 11
      Top = 11
      Width = 78
      Height = 50
      Margins.Left = 0
      Margins.Top = 0
      Margins.Right = 0
      Margins.Bottom = 10
      Action = actProfileManager
      Align = alTop
      Caption = 'Profile Manager'
      TabOrder = 0
      WordWrap = True
      ExplicitLeft = 10
      ExplicitTop = 10
      ExplicitWidth = 80
    end
    object btnProxy: TButton
      AlignWithMargins = True
      Left = 11
      Top = 71
      Width = 78
      Height = 50
      Margins.Left = 0
      Margins.Top = 0
      Margins.Right = 0
      Margins.Bottom = 10
      Action = actProxyManager
      Align = alTop
      Caption = 'Proxy Manager'
      TabOrder = 1
      WordWrap = True
      ExplicitLeft = 10
      ExplicitTop = 70
      ExplicitWidth = 80
    end
    object btnSettings: TButton
      AlignWithMargins = True
      Left = 11
      Top = 535
      Width = 78
      Height = 50
      Margins.Left = 0
      Margins.Top = 0
      Margins.Right = 0
      Margins.Bottom = 5
      Align = alBottom
      Caption = 'Settings'
      TabOrder = 2
      WordWrap = True
      ExplicitLeft = 10
      ExplicitTop = 536
      ExplicitWidth = 80
    end
  end
  object pnlMain: TPanel
    Left = 100
    Top = 0
    Width = 900
    Height = 601
    Align = alClient
    BevelOuter = bvNone
    TabOrder = 1
    object ListView: TListView
      Left = 0
      Top = 0
      Width = 900
      Height = 601
      Align = alClient
      BevelOuter = bvNone
      Columns = <
        item
          Caption = '#'
        end
        item
          Caption = 'Profile'
          Width = 200
        end
        item
          Caption = 'Status'
          Width = 100
        end
        item
          Caption = 'Proxy'
          Width = 200
        end
        item
          Caption = 'Notes'
          Width = 200
        end>
      Font.Charset = DEFAULT_CHARSET
      Font.Color = clWindowText
      Font.Height = -16
      Font.Name = 'Verdana'
      Font.Style = []
      ReadOnly = True
      RowSelect = True
      ParentFont = False
      TabOrder = 0
      ViewStyle = vsReport
      OnDblClick = actLaunchProfileExecute
    end
  end
  object StatusBar: TStatusBar
    Left = 0
    Top = 601
    Width = 1000
    Height = 19
    Panels = <>
    SimplePanel = True
  end
  object ActionList: TActionList
    Left = 400
    Top = 200
    object actLaunchProfile: TAction
      Caption = 'LaunchProfile'
      OnExecute = actLaunchProfileExecute
    end
    object actProfileManager: TAction
      Caption = 'ProfileManager'
      OnExecute = actProfileManagerExecute
    end
    object actProxyManager: TAction
      Caption = 'ProxyManager'
      OnExecute = actProxyManagerExecute
    end
  end
end
