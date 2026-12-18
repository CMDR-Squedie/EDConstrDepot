object SystemInfoForm: TSystemInfoForm
  Left = 0
  Top = 0
  Caption = 'System Info'
  ClientHeight = 861
  ClientWidth = 1383
  Color = clBlack
  DoubleBuffered = True
  Font.Charset = DEFAULT_CHARSET
  Font.Color = clWindowText
  Font.Height = -13
  Font.Name = 'Bahnschrift SemiCondensed'
  Font.Style = []
  Position = poDesigned
  OnClose = FormClose
  OnCloseQuery = FormCloseQuery
  OnCreate = FormCreate
  OnShow = FormShow
  TextHeight = 16
  object RightBox: TPanel
    Left = 300
    Top = 0
    Width = 1083
    Height = 861
    Align = alClient
    BevelOuter = bvNone
    Caption = 'RightBox'
    ParentColor = True
    TabOrder = 0
    object Splitter1: TSplitter
      Left = 0
      Top = 303
      Width = 1083
      Height = 5
      Cursor = crVSplit
      Align = alTop
      ResizeStyle = rsUpdate
      ExplicitLeft = -8
      ExplicitTop = 518
      ExplicitWidth = 1384
    end
    object NextPictLabel: TLabel
      Left = 0
      Top = 0
      Width = 1083
      Height = 19
      Align = alTop
      Alignment = taCenter
      Caption = '( next picture label )'
      Font.Charset = DEFAULT_CHARSET
      Font.Color = clSilver
      Font.Height = -16
      Font.Name = 'Bahnschrift SemiCondensed'
      Font.Style = []
      ParentFont = False
      Visible = False
      ExplicitWidth = 129
    end
    object ListView: TListView
      Left = 0
      Top = 341
      Width = 1083
      Height = 520
      Align = alClient
      BevelInner = bvNone
      BevelOuter = bvNone
      BorderStyle = bsNone
      Color = clSilver
      Columns = <
        item
          Caption = 'Body'
        end
        item
          Caption = 'Type'
        end
        item
          Caption = 'Comment'
        end
        item
          Caption = 'Economy'
        end
        item
          Caption = 'Features'
        end
        item
          Alignment = taRightJustify
          Caption = 'Dist. (Ls)'
        end
        item
          Alignment = taCenter
          Caption = 'Land.'
        end
        item
          Caption = 'Atmosphere'
        end
        item
          Caption = 'Signals'
        end
        item
          Caption = 'Volcanism'
        end
        item
          Alignment = taRightJustify
          Caption = 'Grav.'
        end
        item
          Alignment = taCenter
          Caption = 'T.Lock'
        end
        item
          Alignment = taCenter
          Caption = 'Terr.'
        end
        item
          Alignment = taRightJustify
          Caption = ' Orb.Incl.'
          Width = 70
        end
        item
          Alignment = taRightJustify
          Caption = 'Radius'
        end
        item
          Alignment = taRightJustify
          Caption = 'Rot.Per.'
        end
        item
          Alignment = taRightJustify
          Caption = 'Orb.Per.'
        end
        item
          Alignment = taRightJustify
          Caption = 'Ax.Tilt'
        end
        item
          Alignment = taRightJustify
          Caption = 'S/Axis  (Mm)'
        end>
      ReadOnly = True
      RowSelect = True
      TabOrder = 0
      ViewStyle = vsReport
      OnClick = ListViewClick
      OnCompare = ListViewCompare
      OnCustomDrawItem = ListViewCustomDrawItem
      OnDblClick = ListViewDblClick
      OnMouseDown = ListViewMouseDown
      OnSelectItem = ListViewSelectItem
    end
    object ScrollBox: TScrollBox
      Left = 0
      Top = 19
      Width = 1083
      Height = 197
      HorzScrollBar.Smooth = True
      HorzScrollBar.Tracking = True
      VertScrollBar.Smooth = True
      VertScrollBar.Tracking = True
      Align = alTop
      BevelInner = bvNone
      BevelOuter = bvNone
      Color = clBlack
      Ctl3D = False
      ParentColor = False
      ParentCtl3D = False
      PopupMenu = PopupMenu
      TabOrder = 1
      UseWheelForScrolling = True
      object SysImage: TImage
        Left = 0
        Top = 0
        Width = 481
        Height = 145
        AutoSize = True
        PopupMenu = PopupMenu
        OnClick = SysImageClick
        OnDblClick = SysImageDblClick
        OnMouseDown = SysImageMouseDown
        OnMouseMove = SysImageMouseMove
        OnMouseUp = SysImageMouseUp
      end
      object NoPictureLabel: TLabel
        Left = 22
        Top = 16
        Width = 413
        Height = 16
        Caption = 
          'No picture. Use Windows Snipping Tool to capture (Win + Shift + ' +
          'S) and paste here.'
        Color = clBlack
        Font.Charset = DEFAULT_CHARSET
        Font.Color = clSilver
        Font.Height = -13
        Font.Name = 'Bahnschrift SemiCondensed'
        Font.Style = []
        ParentColor = False
        ParentFont = False
      end
      object NoLabelsLabel: TLabel
        Left = 3
        Top = 5
        Width = 166
        Height = 16
        Caption = 'No body labels, click here to add.'
        Color = clBlack
        Font.Charset = DEFAULT_CHARSET
        Font.Color = clSilver
        Font.Height = -13
        Font.Name = 'Bahnschrift SemiCondensed'
        Font.Style = []
        ParentColor = False
        ParentFont = False
        Visible = False
        OnClick = AddLabelsMenuItemClick
      end
      object BodyInfoPanel: TPanel
        Left = 189
        Top = 62
        Width = 337
        Height = 152
        BevelOuter = bvNone
        Color = clBlack
        Font.Charset = DEFAULT_CHARSET
        Font.Color = clSilver
        Font.Height = -13
        Font.Name = 'Bahnschrift SemiCondensed'
        Font.Style = []
        ParentBackground = False
        ParentFont = False
        TabOrder = 0
        object BodyInfoFrame: TShape
          Left = 0
          Top = 0
          Width = 337
          Height = 152
          Align = alClient
          Brush.Color = clBlack
          Pen.Color = clSilver
          ExplicitLeft = 24
          ExplicitTop = -8
          ExplicitHeight = 161
        end
        object BodyInfoLabel: TLabel
          Left = 2
          Top = 2
          Width = 60
          Height = 13
          Caption = 'BodyInfoLabel'
          Color = clBlack
          Font.Charset = DEFAULT_CHARSET
          Font.Color = clSilver
          Font.Height = -11
          Font.Name = 'Bahnschrift SemiCondensed'
          Font.Style = []
          ParentColor = False
          ParentFont = False
          Transparent = False
        end
        object BodyStationsLabel: TLabel
          Left = 51
          Top = 80
          Width = 78
          Height = 13
          Caption = 'BodyStationsLabel'
          Color = clBlack
          Font.Charset = DEFAULT_CHARSET
          Font.Color = clSilver
          Font.Height = -11
          Font.Name = 'Bahnschrift SemiCondensed'
          Font.Style = []
          ParentColor = False
          ParentFont = False
          Transparent = False
        end
        object BodySlotsPanel: TPanel
          Left = 1
          Top = 79
          Width = 61
          Height = 39
          BevelOuter = bvNone
          Color = 2105376
          Font.Charset = DEFAULT_CHARSET
          Font.Color = clSilver
          Font.Height = -15
          Font.Name = 'Bahnschrift SemiCondensed'
          Font.Style = []
          ParentBackground = False
          ParentFont = False
          TabOrder = 0
          object Label23: TLabel
            Left = 1
            Top = 0
            Width = 30
            Height = 18
            Caption = ' '#9898#8226' '
            OnClick = OrbSlotsLabelClick
          end
          object OrbSlotsLabel: TLabel
            Left = 30
            Top = 0
            Width = 14
            Height = 18
            AutoSize = False
            Caption = '0'
            OnClick = OrbSlotsLabelClick
          end
          object SurfSlotsLabel: TLabel
            Left = 30
            Top = 20
            Width = 15
            Height = 18
            AutoSize = False
            Caption = '0'
            OnClick = OrbSlotsLabelClick
          end
          object Label18: TLabel
            Left = 2
            Top = 20
            Width = 26
            Height = 18
            Caption = ' '#55356#57325' '
            OnClick = OrbSlotsLabelClick
          end
          object Label16: TLabel
            Left = 48
            Top = 0
            Width = 14
            Height = 18
            Alignment = taCenter
            AutoSize = False
            Caption = '0'
            Color = clGray
            ParentColor = False
            Transparent = False
            OnClick = Label16Click
          end
          object Label19: TLabel
            Left = 64
            Top = 0
            Width = 14
            Height = 18
            Alignment = taCenter
            AutoSize = False
            Caption = '1'
            Color = clGray
            ParentColor = False
            Transparent = False
            OnClick = Label16Click
          end
          object Label21: TLabel
            Left = 80
            Top = 0
            Width = 14
            Height = 18
            Alignment = taCenter
            AutoSize = False
            Caption = '2'
            Color = clGray
            ParentColor = False
            Transparent = False
            OnClick = Label16Click
          end
          object Label24: TLabel
            Left = 96
            Top = 0
            Width = 14
            Height = 18
            Alignment = taCenter
            AutoSize = False
            Caption = '3'
            Color = clGray
            ParentColor = False
            Transparent = False
            OnClick = Label16Click
          end
          object Label30: TLabel
            Left = 112
            Top = 0
            Width = 14
            Height = 18
            Alignment = taCenter
            AutoSize = False
            Caption = '4'
            Color = clGray
            ParentColor = False
            Transparent = False
            OnClick = Label16Click
          end
          object Label33: TLabel
            Left = 128
            Top = 0
            Width = 14
            Height = 18
            Alignment = taCenter
            AutoSize = False
            Caption = '5'
            Color = clGray
            ParentColor = False
            Transparent = False
            OnClick = Label16Click
          end
          object Label34: TLabel
            Left = 144
            Top = 0
            Width = 14
            Height = 18
            Alignment = taCenter
            AutoSize = False
            Caption = '6'
            Color = clGray
            ParentColor = False
            Transparent = False
            OnClick = Label16Click
          end
          object Label35: TLabel
            Left = 160
            Top = 0
            Width = 14
            Height = 18
            Alignment = taCenter
            AutoSize = False
            Caption = '7'
            Color = clGray
            ParentColor = False
            Transparent = False
            OnClick = Label16Click
          end
          object Label36: TLabel
            Left = 176
            Top = 0
            Width = 14
            Height = 18
            Alignment = taCenter
            AutoSize = False
            Caption = '8'
            Color = clGray
            ParentColor = False
            Transparent = False
            OnClick = Label16Click
          end
          object Label37: TLabel
            Left = 48
            Top = 20
            Width = 14
            Height = 18
            Alignment = taCenter
            AutoSize = False
            Caption = '0'
            Color = clGray
            ParentColor = False
            Transparent = False
            OnClick = Label37Click
          end
          object Label38: TLabel
            Left = 64
            Top = 20
            Width = 14
            Height = 18
            Alignment = taCenter
            AutoSize = False
            Caption = '1'
            Color = clGray
            ParentColor = False
            Transparent = False
            OnClick = Label37Click
          end
          object Label39: TLabel
            Left = 80
            Top = 20
            Width = 14
            Height = 18
            Alignment = taCenter
            AutoSize = False
            Caption = '2'
            Color = clGray
            ParentColor = False
            Transparent = False
            OnClick = Label37Click
          end
          object Label40: TLabel
            Left = 96
            Top = 20
            Width = 14
            Height = 18
            Alignment = taCenter
            AutoSize = False
            Caption = '3'
            Color = clGray
            ParentColor = False
            Transparent = False
            OnClick = Label37Click
          end
          object Label41: TLabel
            Left = 112
            Top = 20
            Width = 14
            Height = 18
            Alignment = taCenter
            AutoSize = False
            Caption = '4'
            Color = clGray
            ParentColor = False
            Transparent = False
            OnClick = Label37Click
          end
          object Label42: TLabel
            Left = 128
            Top = 20
            Width = 14
            Height = 18
            Alignment = taCenter
            AutoSize = False
            Caption = '5'
            Color = clGray
            ParentColor = False
            Transparent = False
            OnClick = Label37Click
          end
          object Label43: TLabel
            Left = 144
            Top = 20
            Width = 14
            Height = 18
            Alignment = taCenter
            AutoSize = False
            Caption = '6'
            Color = clGray
            ParentColor = False
            Transparent = False
            OnClick = Label37Click
          end
          object Label44: TLabel
            Left = 160
            Top = 20
            Width = 14
            Height = 18
            Alignment = taCenter
            AutoSize = False
            Caption = '7'
            Color = clGray
            ParentColor = False
            Transparent = False
            OnClick = Label37Click
          end
          object Label45: TLabel
            Left = 176
            Top = 20
            Width = 14
            Height = 18
            Alignment = taCenter
            AutoSize = False
            Caption = '8'
            Color = clGray
            ParentColor = False
            Transparent = False
            OnClick = Label37Click
          end
          object HideSlotEditLabel: TLabel
            Left = 192
            Top = 10
            Width = 9
            Height = 18
            Alignment = taCenter
            AutoSize = False
            Caption = '<'
            Color = clGray
            ParentColor = False
            Transparent = False
            OnClick = HideSlotEditLabelClick
          end
        end
      end
    end
    object FiltersPanel: TPanel
      Left = 0
      Top = 308
      Width = 1083
      Height = 33
      Align = alTop
      BevelEdges = []
      BevelOuter = bvNone
      Color = clSilver
      Font.Charset = DEFAULT_CHARSET
      Font.Color = clWindowText
      Font.Height = -13
      Font.Name = 'Bahnschrift SemiCondensed'
      Font.Style = []
      ParentBackground = False
      ParentFont = False
      TabOrder = 2
      object Label9: TLabel
        Left = 8
        Top = 8
        Width = 27
        Height = 16
        Caption = 'Filter'
      end
      object Label25: TLabel
        Left = 907
        Top = 2
        Width = 287
        Height = 28
        AutoSize = False
        Caption = 
          'Hint: You can use col. headers in filters, eg. "atmo+rings", use' +
          ' '#39'~'#39' sign to exclude text, '#39'+'#39' to join filters'
        Font.Charset = DEFAULT_CHARSET
        Font.Color = clWindowText
        Font.Height = -12
        Font.Name = 'Bahnschrift Light SemiCondensed'
        Font.Style = [fsItalic]
        ParentFont = False
        WordWrap = True
      end
      object PlannedCheck: TCheckBox
        Left = 527
        Top = 8
        Width = 72
        Height = 17
        Caption = 'planned'
        Checked = True
        State = cbChecked
        TabOrder = 0
        OnClick = BodiesCheckClick
      end
      object FilterEdit: TComboBox
        Left = 40
        Top = 5
        Width = 146
        Height = 24
        DropDownCount = 20
        Sorted = True
        TabOrder = 1
        OnChange = FilterEditChange
      end
      object ClearFilterButton: TButton
        Left = 189
        Top = 5
        Width = 20
        Height = 24
        Caption = 'X'
        TabOrder = 2
        OnClick = ClearFilterButtonClick
      end
      object BodiesCheck: TCheckBox
        Left = 217
        Top = 8
        Width = 81
        Height = 17
        Caption = 'Bodies'
        Checked = True
        Font.Charset = DEFAULT_CHARSET
        Font.Color = clWindowText
        Font.Height = -13
        Font.Name = 'Bahnschrift SemiCondensed'
        Font.Style = []
        ParentFont = False
        State = cbChecked
        TabOrder = 3
        OnClick = BodiesCheckClick
      end
      object StationsCheck: TCheckBox
        Left = 280
        Top = 8
        Width = 90
        Height = 17
        Caption = 'Stations:'
        Checked = True
        Font.Charset = DEFAULT_CHARSET
        Font.Color = clWindowText
        Font.Height = -13
        Font.Name = 'Bahnschrift SemiCondensed'
        Font.Style = []
        ParentFont = False
        State = cbChecked
        TabOrder = 4
        OnClick = BodiesCheckClick
      end
      object InProgressCheck: TCheckBox
        Left = 431
        Top = 8
        Width = 89
        Height = 17
        Caption = '- in progress'
        Checked = True
        Font.Charset = DEFAULT_CHARSET
        Font.Color = clWindowText
        Font.Height = -13
        Font.Name = 'Bahnschrift SemiCondensed'
        Font.Style = []
        ParentFont = False
        State = cbChecked
        TabOrder = 5
        OnClick = BodiesCheckClick
      end
      object FinishedCheck: TCheckBox
        Left = 354
        Top = 8
        Width = 75
        Height = 17
        Caption = '- finished'
        Checked = True
        Font.Charset = DEFAULT_CHARSET
        Font.Color = clWindowText
        Font.Height = -13
        Font.Name = 'Bahnschrift SemiCondensed'
        Font.Style = []
        ParentFont = False
        State = cbChecked
        TabOrder = 6
        OnClick = BodiesCheckClick
      end
      object EconomiesCheck: TCheckBox
        Left = 681
        Top = 8
        Width = 74
        Height = 17
        Caption = 'Economies'
        TabOrder = 7
        OnClick = EconomiesCheckClick
      end
      object FreeSlotsCheck: TCheckBox
        Left = 597
        Top = 8
        Width = 76
        Height = 17
        Caption = 'Free Slots'
        Font.Charset = DEFAULT_CHARSET
        Font.Color = clWindowText
        Font.Height = -13
        Font.Name = 'Bahnschrift SemiCondensed'
        Font.Style = []
        ParentFont = False
        TabOrder = 8
        OnClick = BodiesCheckClick
      end
      object ShowUpLinksCheck: TCheckBox
        Left = 770
        Top = 8
        Width = 74
        Height = 17
        Caption = '- up links'
        Checked = True
        State = cbChecked
        TabOrder = 9
        OnClick = ShowUpLinksCheckClick
      end
      object StatsCheck: TCheckBox
        Left = 846
        Top = 8
        Width = 53
        Height = 17
        Caption = 'Stats'
        TabOrder = 10
        OnClick = StatsCheckClick
      end
    end
    object MapScrollBox: TScrollBox
      Left = 0
      Top = 216
      Width = 1083
      Height = 87
      HorzScrollBar.Tracking = True
      VertScrollBar.Tracking = True
      Align = alTop
      BevelInner = bvNone
      BevelOuter = bvNone
      Ctl3D = False
      ParentCtl3D = False
      TabOrder = 3
      UseWheelForScrolling = True
      ExplicitLeft = 6
      ExplicitTop = 217
      object MapPanel: TPanel
        Left = 0
        Top = -2
        Width = 185
        Height = 41
        BevelOuter = bvNone
        ParentBackground = False
        ParentColor = True
        TabOrder = 0
      end
    end
  end
  object LeftBox: TScrollBox
    Left = 0
    Top = 0
    Width = 300
    Height = 861
    HorzScrollBar.Visible = False
    Align = alLeft
    BevelEdges = []
    BevelInner = bvNone
    BevelOuter = bvNone
    Ctl3D = False
    ParentCtl3D = False
    TabOrder = 1
    object Panel1: TPanel
      Left = 3
      Top = 1
      Width = 300
      Height = 432
      BevelOuter = bvNone
      Color = clGray
      Font.Charset = DEFAULT_CHARSET
      Font.Color = clWindowText
      Font.Height = -15
      Font.Name = 'Bahnschrift SemiCondensed'
      Font.Style = []
      ParentBackground = False
      ParentFont = False
      TabOrder = 0
      object SystemNameLabel: TLabel
        Left = -1
        Top = 1
        Width = 298
        Height = 27
        Alignment = taCenter
        AutoSize = False
        Caption = '--------------------'
        Font.Charset = DEFAULT_CHARSET
        Font.Color = clSilver
        Font.Height = -20
        Font.Name = 'Bahnschrift SemiCondensed'
        Font.Style = []
        ParentFont = False
        OnClick = SystemNameLabelClick
      end
      object FactionsLabel: TLabel
        Left = 20
        Top = 322
        Width = 257
        Height = 41
        AutoSize = False
        Caption = '----------------------'
        WordWrap = True
        OnDblClick = FactionsLabelDblClick
      end
      object LastUpdateLabel: TLabel
        Left = 19
        Top = 249
        Width = 176
        Height = 20
        AutoSize = False
        Caption = '-----------------------'
      end
      object SystemAddrLabel: TLabel
        Left = 66
        Top = 416
        Width = 153
        Height = 16
        Alignment = taCenter
        AutoSize = False
        Caption = '-------------------'
        Font.Charset = DEFAULT_CHARSET
        Font.Color = clWindowText
        Font.Height = -12
        Font.Name = 'Bahnschrift SemiCondensed'
        Font.Style = [fsItalic]
        ParentFont = False
        WordWrap = True
        OnDblClick = SystemAddrLabelDblClick
      end
      object ArchitectLabel: TLabel
        Left = 19
        Top = 86
        Width = 121
        Height = 20
        AutoSize = False
        Caption = '--------------------'
        OnClick = ArchitectLabelClick
      end
      object PopulationLabel: TLabel
        Left = 19
        Top = 286
        Width = 106
        Height = 20
        AutoSize = False
        Caption = '--------------------'
      end
      object SecurityLabel: TLabel
        Left = 177
        Top = 286
        Width = 106
        Height = 20
        AutoSize = False
        Caption = '------------------------'
      end
      object Label3: TLabel
        Left = 8
        Top = 108
        Width = 52
        Height = 16
        Caption = 'Comment:'
        Color = clGray
        Font.Charset = DEFAULT_CHARSET
        Font.Color = clWhite
        Font.Height = -13
        Font.Name = 'Bahnschrift SemiCondensed'
        Font.Style = []
        ParentColor = False
        ParentFont = False
      end
      object Label5: TLabel
        Left = 8
        Top = 143
        Width = 73
        Height = 16
        Caption = 'Current Goals:'
        Color = clGray
        Font.Charset = DEFAULT_CHARSET
        Font.Color = clWhite
        Font.Height = -13
        Font.Name = 'Bahnschrift SemiCondensed'
        Font.Style = []
        ParentColor = False
        ParentFont = False
      end
      object Label7: TLabel
        Left = 8
        Top = 178
        Width = 56
        Height = 16
        Caption = 'Objectives:'
        Color = clGray
        Font.Charset = DEFAULT_CHARSET
        Font.Color = clWhite
        Font.Height = -13
        Font.Name = 'Bahnschrift SemiCondensed'
        Font.Style = []
        ParentColor = False
        ParentFont = False
      end
      object Label15: TLabel
        Left = 147
        Top = 71
        Width = 82
        Height = 21
        AutoSize = False
        Caption = 'Task Group:'
        Color = clGray
        Font.Charset = DEFAULT_CHARSET
        Font.Color = clWhite
        Font.Height = -13
        Font.Name = 'Bahnschrift SemiCondensed'
        Font.Style = []
        ParentColor = False
        ParentFont = False
        OnDblClick = SystemAddrLabelDblClick
      end
      object EDSMScanLabel: TLabel
        Left = 84
        Top = 398
        Width = 129
        Height = 20
        Alignment = taCenter
        AutoSize = False
        Caption = '[ Clear EDSM Scan ]'
        OnClick = EDSMScanLabelClick
        OnDblClick = SystemAddrLabelDblClick
      end
      object IgnoredLabel: TLabel
        Left = 223
        Top = 31
        Width = 50
        Height = 20
        AutoSize = False
        Caption = 'Ignored'
        Font.Charset = DEFAULT_CHARSET
        Font.Color = clWhite
        Font.Height = -13
        Font.Name = 'Bahnschrift SemiCondensed'
        Font.Style = []
        ParentFont = False
        OnClick = IgnoredLabelClick
      end
      object Label26: TLabel
        Left = 7
        Top = 71
        Width = 80
        Height = 20
        AutoSize = False
        Caption = 'Architect:'
        Color = clGray
        Font.Charset = DEFAULT_CHARSET
        Font.Color = clWhite
        Font.Height = -13
        Font.Name = 'Bahnschrift SemiCondensed'
        Font.Style = []
        ParentColor = False
        ParentFont = False
        OnClick = ArchitectLabelClick
      end
      object Label27: TLabel
        Left = 8
        Top = 231
        Width = 80
        Height = 20
        AutoSize = False
        Caption = 'Last Update:'
        Color = clGray
        Font.Charset = DEFAULT_CHARSET
        Font.Color = clWhite
        Font.Height = -13
        Font.Name = 'Bahnschrift SemiCondensed'
        Font.Style = []
        ParentColor = False
        ParentFont = False
      end
      object Label28: TLabel
        Left = 8
        Top = 269
        Width = 80
        Height = 20
        AutoSize = False
        Caption = 'Population:'
        Color = clGray
        Font.Charset = DEFAULT_CHARSET
        Font.Color = clWhite
        Font.Height = -13
        Font.Name = 'Bahnschrift SemiCondensed'
        Font.Style = []
        ParentColor = False
        ParentFont = False
      end
      object Label29: TLabel
        Left = 168
        Top = 269
        Width = 80
        Height = 20
        AutoSize = False
        Caption = 'Security:'
        Color = clGray
        Font.Charset = DEFAULT_CHARSET
        Font.Color = clWhite
        Font.Height = -13
        Font.Name = 'Bahnschrift SemiCondensed'
        Font.Style = []
        ParentColor = False
        ParentFont = False
      end
      object Label17: TLabel
        Left = 8
        Top = 30
        Width = 96
        Height = 21
        AutoSize = False
        Caption = 'Alt.Name:'
        Color = clGray
        Font.Charset = DEFAULT_CHARSET
        Font.Color = clWhite
        Font.Height = -13
        Font.Name = 'Bahnschrift SemiCondensed'
        Font.Style = []
        ParentColor = False
        ParentFont = False
        OnDblClick = SystemAddrLabelDblClick
      end
      object Label12: TLabel
        Left = 7
        Top = 306
        Width = 80
        Height = 20
        AutoSize = False
        Caption = 'Factions:'
        Color = clGray
        Font.Charset = DEFAULT_CHARSET
        Font.Color = clWhite
        Font.Height = -13
        Font.Name = 'Bahnschrift SemiCondensed'
        Font.Style = []
        ParentColor = False
        ParentFont = False
      end
      object EDSMScanButton: TButton
        Left = 106
        Top = 370
        Width = 75
        Height = 22
        Caption = 'EDSM Scan'
        TabOrder = 0
        OnClick = EDSMScanButtonClick
      end
      object CommentEdit: TEdit
        Left = 19
        Top = 123
        Width = 256
        Height = 19
        BevelEdges = [beBottom]
        BevelInner = bvNone
        BevelOuter = bvNone
        BorderStyle = bsNone
        Ctl3D = True
        ParentColor = True
        ParentCtl3D = False
        TabOrder = 1
        Text = 'Aa'
        OnChange = CommentEditChange
      end
      object SaveDataButton: TButton
        Left = 10
        Top = 370
        Width = 75
        Height = 21
        Caption = 'Save'
        TabOrder = 2
        OnClick = SaveDataButtonClick
      end
      object GoalsEdit: TEdit
        Left = 19
        Top = 159
        Width = 249
        Height = 22
        BorderStyle = bsNone
        ParentColor = True
        TabOrder = 3
        Text = 'Aa'
        OnChange = CommentEditChange
      end
      object ObjectivesEdit: TEdit
        Left = 19
        Top = 195
        Width = 252
        Height = 18
        BorderStyle = bsNone
        ParentColor = True
        TabOrder = 4
        Text = 'Aa'
        OnChange = CommentEditChange
      end
      object TaskGroupEdit: TEdit
        Left = 149
        Top = 86
        Width = 124
        Height = 22
        BorderStyle = bsNone
        ParentColor = True
        TabOrder = 5
        Text = 'Aa'
        OnChange = CommentEditChange
      end
      object IgnoredCheck: TCheckBox
        Left = 201
        Top = 32
        Width = 19
        Height = 17
        TabOrder = 6
        OnClick = IgnoredCheckClick
      end
      object AlterNameEdit: TEdit
        Left = 19
        Top = 48
        Width = 252
        Height = 20
        BorderStyle = bsNone
        ParentColor = True
        TabOrder = 7
        Text = 'Aa'
        OnChange = CommentEditChange
      end
      object ToggleViewButton: TButton
        Left = 202
        Top = 369
        Width = 75
        Height = 23
        Caption = 'Picture >'
        TabOrder = 8
        OnClick = ToggleViewButtonClick
      end
    end
    object InfoPanel2: TPanel
      Left = -8
      Top = 439
      Width = 303
      Height = 441
      BevelOuter = bvNone
      Color = clBlack
      ParentBackground = False
      TabOrder = 1
      object Label1: TLabel
        Left = 154
        Top = 123
        Width = 38
        Height = 19
        Caption = 'Secur.'
        Font.Charset = DEFAULT_CHARSET
        Font.Color = clSilver
        Font.Height = -16
        Font.Name = 'Bahnschrift SemiCondensed'
        Font.Style = []
        ParentFont = False
      end
      object SecLabel: TLabel
        Tag = 1
        Left = 201
        Top = 123
        Width = 72
        Height = 19
        Hint = 'Current (Current +in progress / +planned)'
        Caption = '00  (00/00)'
        Color = clBlack
        Font.Charset = DEFAULT_CHARSET
        Font.Color = clCrimson
        Font.Height = -16
        Font.Name = 'Bahnschrift SemiCondensed'
        Font.Style = []
        ParentColor = False
        ParentFont = False
        ParentShowHint = False
        ShowHint = True
        Transparent = True
        OnDblClick = WealthLabelDblClick
      end
      object Label2: TLabel
        Left = 26
        Top = 148
        Width = 37
        Height = 19
        Caption = 'Devel.'
        Font.Charset = DEFAULT_CHARSET
        Font.Color = clSilver
        Font.Height = -16
        Font.Name = 'Bahnschrift SemiCondensed'
        Font.Style = []
        ParentFont = False
      end
      object DevLabel: TLabel
        Left = 73
        Top = 148
        Width = 72
        Height = 19
        Hint = 'Current (Current +in progress / +planned)'
        Caption = '00  (00/00)'
        Font.Charset = DEFAULT_CHARSET
        Font.Color = clBlueviolet
        Font.Height = -16
        Font.Name = 'Bahnschrift SemiCondensed'
        Font.Style = []
        ParentFont = False
        ParentShowHint = False
        ShowHint = True
        OnDblClick = WealthLabelDblClick
      end
      object Label4: TLabel
        Left = 155
        Top = 148
        Width = 31
        Height = 19
        Caption = 'Tech.'
        Font.Charset = DEFAULT_CHARSET
        Font.Color = clSilver
        Font.Height = -16
        Font.Name = 'Bahnschrift SemiCondensed'
        Font.Style = []
        ParentFont = False
      end
      object TechLabel: TLabel
        Tag = 3
        Left = 201
        Top = 148
        Width = 72
        Height = 19
        Hint = 'Current (Current +in progress / +planned)'
        Caption = '00  (00/00)'
        Font.Charset = DEFAULT_CHARSET
        Font.Color = clRoyalblue
        Font.Height = -16
        Font.Name = 'Bahnschrift SemiCondensed'
        Font.Style = []
        ParentFont = False
        ParentShowHint = False
        ShowHint = True
        OnDblClick = WealthLabelDblClick
      end
      object Label6: TLabel
        Left = 26
        Top = 173
        Width = 42
        Height = 19
        Caption = 'Wealth'
        Font.Charset = DEFAULT_CHARSET
        Font.Color = clSilver
        Font.Height = -16
        Font.Name = 'Bahnschrift SemiCondensed'
        Font.Style = []
        ParentFont = False
      end
      object WealthLabel: TLabel
        Tag = 4
        Left = 73
        Top = 173
        Width = 72
        Height = 19
        Hint = 'Current (Current +in progress / +planned)'
        Caption = '00  (00/00)'
        Font.Charset = DEFAULT_CHARSET
        Font.Color = clDarkgoldenrod
        Font.Height = -16
        Font.Name = 'Bahnschrift SemiCondensed'
        Font.Style = []
        ParentFont = False
        ParentShowHint = False
        ShowHint = True
        OnDblClick = WealthLabelDblClick
      end
      object Label8: TLabel
        Left = 152
        Top = 173
        Width = 42
        Height = 19
        Caption = 'StdLiv.'
        Font.Charset = DEFAULT_CHARSET
        Font.Color = clSilver
        Font.Height = -16
        Font.Name = 'Bahnschrift SemiCondensed'
        Font.Style = []
        ParentFont = False
      end
      object LivLabel: TLabel
        Tag = 2
        Left = 201
        Top = 172
        Width = 72
        Height = 19
        Hint = 'Current (Current +in progress / +planned)'
        Caption = '00  (00/00)'
        Color = clNone
        Font.Charset = DEFAULT_CHARSET
        Font.Color = clGreen
        Font.Height = -16
        Font.Name = 'Bahnschrift SemiCondensed'
        Font.Style = []
        ParentColor = False
        ParentFont = False
        ParentShowHint = False
        ShowHint = True
        OnDblClick = WealthLabelDblClick
      end
      object PrimaryLabel: TLabel
        Left = 31
        Top = 74
        Width = 242
        Height = 23
        Alignment = taCenter
        AutoSize = False
        Caption = 'T2/T3 Primary'
        Font.Charset = DEFAULT_CHARSET
        Font.Color = clGray
        Font.Height = -12
        Font.Name = 'Bahnschrift SemiCondensed'
        Font.Style = [fsItalic]
        ParentFont = False
        ParentShowHint = False
        ShowHint = True
      end
      object Label11: TLabel
        Left = 27
        Top = 53
        Width = 44
        Height = 19
        Alignment = taRightJustify
        Caption = ' CP:  T2'
        Font.Charset = DEFAULT_CHARSET
        Font.Color = clSilver
        Font.Height = -16
        Font.Name = 'Bahnschrift SemiCondensed'
        Font.Style = []
        ParentFont = False
      end
      object CP2Label: TLabel
        Left = 77
        Top = 53
        Width = 72
        Height = 19
        Hint = 'Current (Current +in progress / +planned)'
        Caption = '00  (00/00)'
        Color = clNone
        Font.Charset = DEFAULT_CHARSET
        Font.Color = clLime
        Font.Height = -16
        Font.Name = 'Bahnschrift SemiCondensed'
        Font.Style = []
        ParentColor = False
        ParentFont = False
        ParentShowHint = False
        ShowHint = True
      end
      object T2Label: TLabel
        Left = 181
        Top = 54
        Width = 14
        Height = 19
        Caption = 'T3'
        Font.Charset = DEFAULT_CHARSET
        Font.Color = clSilver
        Font.Height = -16
        Font.Name = 'Bahnschrift SemiCondensed'
        Font.Style = []
        ParentFont = False
      end
      object CP3Label: TLabel
        Left = 201
        Top = 53
        Width = 72
        Height = 19
        Hint = 'Current (Current +in progress / +planned)'
        Caption = '00  (00/00)'
        Color = clNone
        Font.Charset = DEFAULT_CHARSET
        Font.Color = clDeepskyblue
        Font.Height = -16
        Font.Name = 'Bahnschrift SemiCondensed'
        Font.Style = []
        ParentColor = False
        ParentFont = False
        ParentShowHint = False
        ShowHint = True
      end
      object Label10: TLabel
        Left = 15
        Top = 233
        Width = 99
        Height = 16
        Caption = 'System weak links:'
        Font.Charset = DEFAULT_CHARSET
        Font.Color = clWhite
        Font.Height = -13
        Font.Name = 'Bahnschrift SemiCondensed'
        Font.Style = []
        ParentFont = False
      end
      object InduLinksLabel1: TLabel
        Left = 98
        Top = 253
        Width = 90
        Height = 19
        Hint = 'Current / incl. In Progress / incl. Planned'
        Alignment = taCenter
        AutoSize = False
        Caption = 'Indu: 0 (0/0)'
        Color = clBlack
        Font.Charset = DEFAULT_CHARSET
        Font.Color = clSilver
        Font.Height = -13
        Font.Name = 'Bahnschrift SemiCondensed'
        Font.Style = []
        ParentColor = False
        ParentFont = False
        ParentShowHint = False
        ShowHint = True
        Transparent = False
        OnDblClick = MiliLinksLabel1DblClick
      end
      object HighLinksLabel1: TLabel
        Left = 200
        Top = 253
        Width = 90
        Height = 19
        Hint = 'Current / incl. In Progress / incl. Planned'
        Alignment = taCenter
        AutoSize = False
        Caption = 'High: 0 (0/0)'
        Color = clBlack
        Font.Charset = DEFAULT_CHARSET
        Font.Color = clSilver
        Font.Height = -13
        Font.Name = 'Bahnschrift SemiCondensed'
        Font.Style = []
        ParentColor = False
        ParentFont = False
        ParentShowHint = False
        ShowHint = True
        Transparent = False
        OnDblClick = MiliLinksLabel1DblClick
      end
      object RefiLinksLabel1: TLabel
        Left = 5
        Top = 273
        Width = 90
        Height = 19
        Hint = 'Current / incl. In Progress / incl. Planned'
        Alignment = taCenter
        AutoSize = False
        Caption = 'Refi: 0 (0/0)'
        Color = clBlack
        Font.Charset = DEFAULT_CHARSET
        Font.Color = clSilver
        Font.Height = -13
        Font.Name = 'Bahnschrift SemiCondensed'
        Font.Style = []
        ParentColor = False
        ParentFont = False
        ParentShowHint = False
        ShowHint = True
        Transparent = False
        OnDblClick = MiliLinksLabel1DblClick
      end
      object AgriLinksLabel1: TLabel
        Left = 200
        Top = 273
        Width = 90
        Height = 19
        Hint = 'Current / incl. In Progress / incl. Planned'
        Alignment = taCenter
        AutoSize = False
        Caption = 'Agri: 0 (0/0)'
        Color = clBlack
        Font.Charset = DEFAULT_CHARSET
        Font.Color = clSilver
        Font.Height = -13
        Font.Name = 'Bahnschrift SemiCondensed'
        Font.Style = []
        ParentColor = False
        ParentFont = False
        ParentShowHint = False
        ShowHint = True
        Transparent = False
        OnDblClick = MiliLinksLabel1DblClick
      end
      object ExtrLinksLabel1: TLabel
        Left = 98
        Top = 273
        Width = 90
        Height = 19
        Hint = 'Current / incl. In Progress / incl. Planned'
        Alignment = taCenter
        AutoSize = False
        Caption = 'Extr: 0 (0/0)'
        Color = clBlack
        Font.Charset = DEFAULT_CHARSET
        Font.Color = clSilver
        Font.Height = -13
        Font.Name = 'Bahnschrift SemiCondensed'
        Font.Style = []
        ParentColor = False
        ParentFont = False
        ParentShowHint = False
        ShowHint = True
        Transparent = False
        OnDblClick = MiliLinksLabel1DblClick
      end
      object TourLinksLabel1: TLabel
        Left = 5
        Top = 293
        Width = 90
        Height = 19
        Hint = 'Current / incl. In Progress / incl. Planned'
        Alignment = taCenter
        AutoSize = False
        Caption = 'Tour: 0 (0/0)'
        Color = clBlack
        Font.Charset = DEFAULT_CHARSET
        Font.Color = clSilver
        Font.Height = -13
        Font.Name = 'Bahnschrift SemiCondensed'
        Font.Style = []
        ParentColor = False
        ParentFont = False
        ParentShowHint = False
        ShowHint = True
        Transparent = False
        OnDblClick = MiliLinksLabel1DblClick
      end
      object MiliLinksLabel1: TLabel
        Left = 5
        Top = 253
        Width = 90
        Height = 19
        Hint = 'Current / incl. In Progress / incl. Planned'
        Alignment = taCenter
        AutoSize = False
        Caption = 'Mili: 0 (0/0)'
        Color = clBlack
        Font.Charset = DEFAULT_CHARSET
        Font.Color = clSilver
        Font.Height = -13
        Font.Name = 'Bahnschrift SemiCondensed'
        Font.Style = []
        ParentColor = False
        ParentFont = False
        ParentShowHint = False
        ShowHint = True
        Transparent = False
        OnDblClick = MiliLinksLabel1DblClick
      end
      object SlotsLabel: TLabel
        Left = 31
        Top = 28
        Width = 109
        Height = 19
        Hint = 'Free construction slots, click to change'
        Caption = 'Slots '#8226#9898'-- '#55356#57325'--'
        Font.Charset = DEFAULT_CHARSET
        Font.Color = clSilver
        Font.Height = -16
        Font.Name = 'Bahnschrift SemiCondensed'
        Font.Style = []
        ParentFont = False
        ParentShowHint = False
        ShowHint = True
        OnClick = SlotsLabelClick
      end
      object Label0: TLabel
        Left = 26
        Top = 123
        Width = 35
        Height = 19
        Hint = 'Free construction slots, click to change'
        Caption = 'Score'
        Font.Charset = DEFAULT_CHARSET
        Font.Color = clSilver
        Font.Height = -16
        Font.Name = 'Bahnschrift SemiCondensed'
        Font.Style = []
        ParentFont = False
        ParentShowHint = False
        ShowHint = True
        OnClick = SlotsLabelClick
      end
      object ScoreLabel: TLabel
        Left = 73
        Top = 123
        Width = 72
        Height = 19
        Hint = 'Current (Current +in progress / +planned)'
        Caption = '00  (00/00)'
        Color = clGold
        Font.Charset = DEFAULT_CHARSET
        Font.Color = clGold
        Font.Height = -16
        Font.Name = 'Bahnschrift SemiCondensed'
        Font.Style = []
        ParentColor = False
        ParentFont = False
        ParentShowHint = False
        ShowHint = True
      end
      object Label22: TLabel
        Left = 128
        Top = 198
        Width = 67
        Height = 16
        Caption = 'Altered Stats'
        Font.Charset = DEFAULT_CHARSET
        Font.Color = clSilver
        Font.Height = -13
        Font.Name = 'Bahnschrift SemiCondensed'
        Font.Style = []
        ParentFont = False
        OnClick = Label22Click
      end
      object ServLinksLabel1: TLabel
        Left = 98
        Top = 293
        Width = 90
        Height = 19
        Hint = 'Current / incl. In Progress / incl. Planned'
        Alignment = taCenter
        AutoSize = False
        Caption = 'Serv: 0 (0/0)'
        Color = clBlack
        Font.Charset = DEFAULT_CHARSET
        Font.Color = clSilver
        Font.Height = -13
        Font.Name = 'Bahnschrift SemiCondensed'
        Font.Style = []
        ParentColor = False
        ParentFont = False
        ParentShowHint = False
        ShowHint = True
        Transparent = False
        OnDblClick = MiliLinksLabel1DblClick
      end
      object TerrLinksLabel1: TLabel
        Left = 200
        Top = 293
        Width = 90
        Height = 19
        Hint = 'Current / incl. In Progress / incl. Planned'
        Alignment = taCenter
        AutoSize = False
        Caption = 'Terr: 0 (0/0)'
        Color = clBlack
        Font.Charset = DEFAULT_CHARSET
        Font.Color = clSilver
        Font.Height = -13
        Font.Name = 'Bahnschrift SemiCondensed'
        Font.Style = []
        ParentColor = False
        ParentFont = False
        ParentShowHint = False
        ShowHint = True
        Transparent = False
        OnDblClick = MiliLinksLabel1DblClick
      end
      object Label13: TLabel
        Left = 15
        Top = 100
        Width = 209
        Height = 20
        AutoSize = False
        Caption = 'Stats - Current (In Progress / Planned):'
        Color = clGray
        Font.Charset = DEFAULT_CHARSET
        Font.Color = clWhite
        Font.Height = -13
        Font.Name = 'Bahnschrift SemiCondensed'
        Font.Style = []
        ParentColor = False
        ParentFont = False
      end
      object Shape1: TShape
        Left = 0
        Top = 0
        Width = 303
        Height = 1
        Align = alTop
        Brush.Color = clBlack
        Pen.Color = clSilver
      end
      object Label14: TLabel
        Left = 15
        Top = 7
        Width = 209
        Height = 20
        AutoSize = False
        Caption = 'Construction Pool:'
        Color = clGray
        Font.Charset = DEFAULT_CHARSET
        Font.Color = clWhite
        Font.Height = -13
        Font.Name = 'Bahnschrift SemiCondensed'
        Font.Style = []
        ParentColor = False
        ParentFont = False
      end
      object Label20: TLabel
        Left = 26
        Top = 338
        Width = 242
        Height = 23
        Alignment = taCenter
        AutoSize = False
        Caption = 'Double-click figures to apply list filter'
        Font.Charset = DEFAULT_CHARSET
        Font.Color = clGray
        Font.Height = -12
        Font.Name = 'Bahnschrift SemiCondensed'
        Font.Style = [fsItalic]
        ParentFont = False
        ParentShowHint = False
        ShowHint = False
      end
      object AlteredStatsCheck: TCheckBox
        Left = 107
        Top = 199
        Width = 19
        Height = 17
        TabOrder = 0
        OnClick = BodiesCheckClick
      end
      object PlannerButton: TButton
        Left = 213
        Top = 28
        Width = 75
        Height = 23
        Caption = 'Planner ...'
        TabOrder = 1
        OnClick = SolverMenuItemClick
      end
    end
  end
  object PopupMenu: TPopupMenu
    OnPopup = PopupMenuPopup
    Left = 712
    Top = 136
    object FullPictureMenuItem: TMenuItem
      Caption = 'Full Window'
      OnClick = SysImageDblClick
    end
    object N2: TMenuItem
      Caption = '-'
    end
    object PastePictureMenuItem: TMenuItem
      Caption = 'Paste Picture'
      OnClick = PastePictureMenuItemClick
    end
    object SavePictureMenuItem: TMenuItem
      Caption = 'Save Picture'
      OnClick = SavePictureMenuItemClick
    end
    object EditPictureMenuItem: TMenuItem
      Caption = 'Edit Picture'
      OnClick = EditPictureMenuItemClick
    end
    object ReloadPictureMenuItem: TMenuItem
      Caption = 'Refresh'
      OnClick = ReloadPictureMenuItemClick
    end
    object LabelsSubMenu: TMenuItem
      Caption = 'Body Labels'
      object AddLabelsMenuItem: TMenuItem
        Caption = 'Edit Mode'
        OnClick = AddLabelsMenuItemClick
      end
      object UndoBodyLabelMenuItem: TMenuItem
        Caption = 'Undo (Shift+Click)'
        OnClick = UndoBodyLabelMenuItemClick
      end
      object N8: TMenuItem
        Caption = '-'
      end
      object ClearAllLabelsMenuItem: TMenuItem
        Caption = 'Clear All'
        OnClick = ClearAllLabelsMenuItemClick
      end
    end
    object N1: TMenuItem
      Caption = '-'
    end
    object ClearPictureMenuItem: TMenuItem
      Caption = 'Clear Picture'
      OnClick = ClearPictureMenuItemClick
    end
  end
  object PopupMenu3: TPopupMenu
    OnPopup = PopupMenu3Popup
    Left = 472
    Top = 64
  end
end
