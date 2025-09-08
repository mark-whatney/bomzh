object ProfileManagerForm: TProfileManagerForm
  Left = 0
  Top = 0
  Caption = 'Profile Manager'
  ClientHeight = 600
  ClientWidth = 1200
  Color = clBtnFace
  DoubleBuffered = True
  Font.Charset = DEFAULT_CHARSET
  Font.Color = clWindowText
  Font.Height = -16
  Font.Name = 'Roboto'
  Font.Style = []
  Position = poMainFormCenter
  OnShow = FormShow
  TextHeight = 19
  object pnlTop: TPanel
    Left = 0
    Top = 0
    Width = 1200
    Height = 60
    Align = alTop
    BevelOuter = bvNone
    Color = 3155225
    ParentBackground = False
    TabOrder = 0
    object pnlManagement: TPanel
      Left = 0
      Top = 0
      Width = 1200
      Height = 60
      Align = alTop
      BevelOuter = bvNone
      Color = 3155225
      Font.Charset = DEFAULT_CHARSET
      Font.Color = clWindowText
      Font.Height = -13
      Font.Name = 'Roboto'
      Font.Style = [fsBold]
      Padding.Top = 10
      Padding.Bottom = 10
      ParentBackground = False
      ParentFont = False
      TabOrder = 0
      object btnAdd: TButton
        AlignWithMargins = True
        Left = 60
        Top = 10
        Width = 50
        Height = 40
        Margins.Left = 0
        Margins.Top = 0
        Margins.Right = 10
        Margins.Bottom = 0
        Action = actAdd
        Align = alLeft
        Caption = 'Add'
        TabOrder = 0
        TabStop = False
      end
      object btnEdit: TButton
        AlignWithMargins = True
        Left = 120
        Top = 10
        Width = 50
        Height = 40
        Margins.Left = 0
        Margins.Top = 0
        Margins.Right = 10
        Margins.Bottom = 0
        Action = actEdit
        Align = alLeft
        Caption = 'Edit'
        TabOrder = 1
        TabStop = False
      end
      object btnDelete: TButton
        AlignWithMargins = True
        Left = 180
        Top = 10
        Width = 50
        Height = 40
        Margins.Left = 0
        Margins.Top = 0
        Margins.Right = 10
        Margins.Bottom = 0
        Action = actDelete
        Align = alLeft
        Caption = 'Delete'
        Font.Charset = RUSSIAN_CHARSET
        Font.Color = clWindowText
        Font.Height = -13
        Font.Name = 'Roboto'
        Font.Style = [fsBold]
        ParentFont = False
        TabOrder = 2
        TabStop = False
      end
      object btnImport: TButton
        AlignWithMargins = True
        Left = 1090
        Top = 10
        Width = 50
        Height = 40
        Margins.Left = 10
        Margins.Top = 0
        Margins.Right = 0
        Margins.Bottom = 0
        Action = actImport
        Align = alRight
        Caption = 'Import'
        TabOrder = 3
        TabStop = False
      end
      object btnExport: TButton
        AlignWithMargins = True
        Left = 1150
        Top = 10
        Width = 50
        Height = 40
        Margins.Left = 10
        Margins.Top = 0
        Margins.Right = 0
        Margins.Bottom = 0
        Action = actExport
        Align = alRight
        Caption = 'Export'
        TabOrder = 4
        TabStop = False
      end
      object btnNew: TButton
        AlignWithMargins = True
        Left = 0
        Top = 10
        Width = 50
        Height = 40
        Margins.Left = 0
        Margins.Top = 0
        Margins.Right = 10
        Margins.Bottom = 0
        Align = alLeft
        Caption = 'New'
        TabOrder = 5
      end
    end
  end
  object pnlMain: TPanel
    Left = 0
    Top = 60
    Width = 1200
    Height = 521
    Align = alClient
    BevelOuter = bvNone
    TabOrder = 1
    object lvProfiles: TListView
      AlignWithMargins = True
      Left = 0
      Top = 0
      Width = 1200
      Height = 521
      Margins.Left = 0
      Margins.Top = 0
      Margins.Right = 0
      Margins.Bottom = 0
      Align = alClient
      Color = clWhite
      Columns = <
        item
          Caption = '#'
        end
        item
          Caption = 'Name'
          Width = 150
        end
        item
          Caption = 'Proxy'
          Width = 150
        end
        item
          Caption = 'Note'
          Width = 150
        end
        item
          Caption = 'Language'
          Width = 100
        end
        item
          Caption = 'Accept-Language'
          Width = 200
        end
        item
          Caption = 'TimeZone'
        end
        item
          Caption = 'Geo'
        end
        item
          Caption = 'OS'
        end
        item
          Caption = 'CPU'
        end
        item
          Caption = 'Memory'
        end
        item
          Caption = 'Path'
          Width = 200
        end
        item
          Caption = 'User-Agent'
          Width = 150
        end>
      MultiSelect = True
      ReadOnly = True
      RowSelect = True
      TabOrder = 0
      ViewStyle = vsReport
      OnDblClick = lvProfilesDblClick
      OnSelectItem = lvProfilesSelectItem
    end
  end
  object StatusBar: TStatusBar
    Left = 0
    Top = 581
    Width = 1200
    Height = 19
    Color = 3155225
    Panels = <
      item
        Width = 200
      end>
  end
  object ActionList: TActionList
    Left = 400
    Top = 200
    object actAdd: TAction
      Caption = '+'
      Hint = 'Add Profile'
      OnExecute = actAddExecute
    end
    object actEdit: TAction
      Caption = 'E'
      Hint = 'Edit Profile'
      OnExecute = actEditExecute
    end
    object actDelete: TAction
      Caption = 'X'
      Hint = 'Delete Profile'
      OnExecute = actDeleteExecute
    end
    object actImport: TAction
      Caption = 'I'
      Hint = 'Import Profiles'
      OnExecute = actImportExecute
    end
    object actExport: TAction
      Caption = 'S'
      Hint = 'Export Profiles'
      OnExecute = actExportExecute
    end
  end
end
