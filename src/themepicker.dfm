object VCLThemepickerDlg: TVCLThemepickerDlg
  Left = 0
  Top = 0
  Caption = 'VCL Theme Picker'
  ClientHeight = 520
  ClientWidth = 620
  Color = clBtnFace
  Constraints.MinHeight = 480
  Constraints.MinWidth = 550
  Font.Charset = DEFAULT_CHARSET
  Font.Color = clWindowText
  Font.Height = -12
  Font.Name = 'Segoe UI'
  Font.Style = []
  OldCreateOrder = False
  Position = poScreenCenter
  OnCreate = FormCreate
  OnDestroy = FormDestroy
  PixelsPerInch = 96
  TextHeight = 15
  object MainPanel: TPanel
    Left = 0
    Top = 0
    Width = 620
    Height = 520
    Align = alClient
    BevelOuter = bvNone
    Padding.Left = 12
    Padding.Top = 12
    Padding.Right = 12
    Padding.Bottom = 12
    ShowCaption = False
    TabOrder = 0
    object SplitterVertical: TSplitter
      Left = 282
      Top = 53
      Width = 5
      Height = 414
      ExplicitLeft = 290
      ExplicitTop = 56
      ExplicitHeight = 400
    end
    object TopPanel: TPanel
      Left = 12
      Top = 12
      Width = 596
      Height = 41
      Align = alTop
      BevelOuter = bvNone
      ShowCaption = False
      TabOrder = 0
      object ThemeLocationLbl: TLabel
        Left = 130
        Top = 7
        Width = 150
        Height = 25
        AutoSize = False
        Caption = 'No folder selected'
        EllipsisPosition = epPathEllipsis
        Layout = tlCenter
      end
      object SetThemeLocationBtn: TBitBtn
        Left = 0
        Top = 4
        Width = 124
        Height = 29
        Caption = 'Select Folder...'
        TabOrder = 0
        OnClick = SetThemeLocationBtnClick
      end
      object SearchEdit: TEdit
        AlignWithMargins = True
        Left = 420
        Top = 5
        Width = 176
        Height = 25
        Anchors = [akTop, akRight]
        TabOrder = 1
        TextHint = 'Filter themes...'
        OnChange = SearchEditChange
      end
    end
    object LeftPanel: TPanel
      Left = 12
      Top = 53
      Width = 270
      Height = 414
      Align = alLeft
      BevelOuter = bvNone
      ShowCaption = False
      TabOrder = 1
      object ThemeCountLbl: TLabel
        Left = 0
        Top = 399
        Width = 270
        Height = 15
        Align = alBottom
        Caption = '0 themes available'
        ExplicitWidth = 104
      end
      object ThemeListBox: TListBox
        Left = 0
        Top = 0
        Width = 270
        Height = 399
        Align = alClient
        ItemHeight = 15
        Sorted = True
        TabOrder = 0
        OnClick = ThemeListBoxClick
        OnDblClick = ThemeListBoxDblClick
      end
    end
    object RightPanel: TPanel
      Left = 287
      Top = 53
      Width = 321
      Height = 414
      Align = alClient
      BevelOuter = bvNone
      ShowCaption = False
      TabOrder = 2
      Padding.Left = 8
      object PreviewGroupBox: TGroupBox
        Left = 8
        Top = 0
        Width = 313
        Height = 414
        Align = alClient
        Caption = ' Preview '
        Padding.Left = 8
        Padding.Top = 4
        Padding.Right = 8
        Padding.Bottom = 8
        TabOrder = 0
        object PreviewLabel: TLabel
          Left = 20
          Top = 28
          Width = 100
          Height = 15
          Caption = 'Sample label text'
        end
        object PreviewEdit: TEdit
          Left = 20
          Top = 52
          Width = 273
          Height = 25
          TabOrder = 0
          Text = 'Sample edit text'
        end
        object PreviewMemo: TMemo
          Left = 20
          Top = 86
          Width = 273
          Height = 75
          Lines.Strings = (
            'This is a sample memo.'
            'It shows how multi-line text'
            'will look with this theme.')
          TabOrder = 1
        end
        object PreviewCheckBox: TCheckBox
          Left = 20
          Top = 174
          Width = 130
          Height = 17
          Caption = 'Sample checkbox'
          Checked = True
          State = cbChecked
          TabOrder = 2
        end
        object PreviewRadioButton: TRadioButton
          Left = 160
          Top = 174
          Width = 130
          Height = 17
          Caption = 'Sample radio'
          Checked = True
          TabOrder = 3
        end
        object PreviewComboBox: TComboBox
          Left = 20
          Top = 200
          Width = 273
          Height = 23
          Style = csDropDownList
          ItemIndex = 0
          TabOrder = 4
          Items.Strings = (
            'Sample combo item 1'
            'Sample combo item 2'
            'Sample combo item 3')
        end
        object PreviewProgressBar: TProgressBar
          Left = 20
          Top = 236
          Width = 273
          Height = 20
          Position = 65
          TabOrder = 5
        end
        object PreviewButton: TButton
          Left = 20
          Top = 270
          Width = 130
          Height = 30
          Caption = 'Sample Button'
          TabOrder = 6
        end
        object PreviewBitBtn: TBitBtn
          Left = 160
          Top = 270
          Width = 133
          Height = 30
          Caption = 'Sample BitBtn'
          TabOrder = 7
        end
        object ActiveThemeLbl: TLabel
          Left = 20
          Top = 380
          Width = 273
          Height = 15
          Alignment = taCenter
          AutoSize = False
          Caption = 'Current: Windows'
          Font.Charset = DEFAULT_CHARSET
          Font.Color = clGrayText
          Font.Height = -12
          Font.Name = 'Segoe UI'
          Font.Style = [fsItalic]
          ParentFont = False
        end
      end
    end
    object BottomPanel: TPanel
      Left = 12
      Top = 467
      Width = 596
      Height = 41
      Align = alBottom
      BevelOuter = bvNone
      ShowCaption = False
      TabOrder = 3
      object ConfirmBtn: TBitBtn
        Left = 0
        Top = 8
        Width = 120
        Height = 33
        Caption = 'Confirm'
        Default = True
        ModalResult = 1
        TabOrder = 0
      end
      object ExitBtn: TBitBtn
        Left = 476
        Top = 8
        Width = 120
        Height = 33
        Anchors = [akTop, akRight]
        Cancel = True
        Caption = 'Cancel'
        ModalResult = 2
        TabOrder = 1
      end
      object RevertBtn: TBitBtn
        Left = 238
        Top = 8
        Width = 120
        Height = 33
        Anchors = [akTop]
        Caption = 'Revert'
        TabOrder = 2
        OnClick = RevertBtnClick
      end
    end
  end
end
