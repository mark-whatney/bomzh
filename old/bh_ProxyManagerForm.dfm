object ProxyManagerForm: TProxyManagerForm
  Left = 0
  Top = 0
  BorderStyle = bsSingle
  Caption = 'Proxy Manager'
  ClientHeight = 600
  ClientWidth = 1200
  Color = clBtnFace
  Font.Charset = DEFAULT_CHARSET
  Font.Color = clWindowText
  Font.Height = -16
  Font.Name = 'Roboto'
  Font.Style = []
  Position = poScreenCenter
  OnShow = FormShow
  TextHeight = 19
  object lvProxyList: TListView
    Left = 0
    Top = 60
    Width = 1200
    Height = 540
    Align = alClient
    Columns = <
      item
        Caption = '#'
        Width = 30
      end
      item
        Caption = 'Name'
        Width = 150
      end
      item
        Caption = 'Type'
        Width = 70
      end
      item
        Caption = 'Host'
        Width = 120
      end
      item
        Caption = 'Port'
      end
      item
        Caption = 'Username'
        Width = 80
      end
      item
        Caption = 'Password'
        Width = 80
      end
      item
        Caption = 'Status'
        Width = 100
      end>
    ReadOnly = True
    RowSelect = True
    TabOrder = 0
    ViewStyle = vsReport
    OnDblClick = actEditExecute
    OnSelectItem = lvProxyListSelectItem
    ExplicitWidth = 796
    ExplicitHeight = 539
  end
  object pnlTop: TPanel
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
    TabOrder = 1
    ExplicitWidth = 796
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
    object btnTest: TButton
      Left = 255
      Top = 16
      Width = 75
      Height = 25
      Action = actTest
      TabOrder = 3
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
      Align = alRight
      Caption = 'Import'
      TabOrder = 5
      TabStop = False
      ExplicitLeft = 686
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
      Align = alRight
      Caption = 'Export'
      TabOrder = 6
      TabStop = False
      ExplicitLeft = 746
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
      TabOrder = 7
    end
  end
  object ActionList: TActionList
    Left = 328
    Top = 200
    object actAdd: TAction
      Caption = '+'
      Hint = 'Add new proxy'
      OnExecute = actAddExecute
    end
    object actEdit: TAction
      Caption = 'E'
      Hint = 'Edit selected proxy'
      OnExecute = actEditExecute
    end
    object actDelete: TAction
      Caption = 'X'
      Hint = 'Delete selected proxy'
      OnExecute = actDeleteExecute
    end
    object actTest: TAction
      Caption = 'Test'
      Hint = 'Test selected proxy'
      OnExecute = actTestExecute
    end
  end
end
