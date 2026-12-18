object StarMap3DForm: TStarMap3DForm
  Left = 0
  Top = 0
  Caption = 'StarMap (3D)'
  ClientHeight = 861
  ClientWidth = 1284
  Color = clBtnFace
  DoubleBuffered = True
  Font.Charset = DEFAULT_CHARSET
  Font.Color = clWindowText
  Font.Height = -12
  Font.Name = 'Segoe UI'
  Font.Style = []
  KeyPreview = True
  Position = poDesigned
  OnClose = FormClose
  OnCreate = FormCreate
  OnKeyDown = FormKeyDown
  OnKeyPress = FormKeyPress
  OnMouseWheel = FormMouseWheel
  OnShow = FormShow
  TextHeight = 15
  object SkPaintBox: TSkPaintBox
    Left = 169
    Top = 0
    Width = 1115
    Height = 861
    Align = alClient
    OnDblClick = SkPaintBoxDblClick
    OnMouseDown = SkPaintBoxMouseDown
    OnMouseMove = SkPaintBoxMouseMove
    OnMouseUp = SkPaintBoxMouseUp
    OnDraw = SkPaintBoxDraw
    ExplicitLeft = 171
    ExplicitWidth = 839
    ExplicitHeight = 681
  end
  object Panel1: TPanel
    Left = 0
    Top = 0
    Width = 18
    Height = 21
    BevelOuter = bvNone
    Color = 5259312
    ParentBackground = False
    TabOrder = 1
    object ShowPanelLabel: TLabel
      Left = 4
      Top = 2
      Width = 10
      Height = 15
      Caption = #9654#65039
      Font.Charset = DEFAULT_CHARSET
      Font.Color = clWhite
      Font.Height = -12
      Font.Name = 'Segoe UI'
      Font.Style = []
      ParentFont = False
      OnClick = ShowPanelLabelClick
    end
  end
  object CtrlPanel: TPanel
    Left = 0
    Top = 0
    Width = 169
    Height = 861
    Align = alLeft
    BevelOuter = bvNone
    Color = 5259312
    Font.Charset = DEFAULT_CHARSET
    Font.Color = clWhite
    Font.Height = -12
    Font.Name = 'Bahnschrift SemiCondensed'
    Font.Style = []
    ParentBackground = False
    ParentFont = False
    TabOrder = 0
    OnDblClick = CtrlPanelDblClick
    OnMouseLeave = CtrlPanelMouseLeave
    ExplicitLeft = -6
    object Label1: TLabel
      Left = 0
      Top = 805
      Width = 169
      Height = 56
      Align = alBottom
      Caption = 
        'Hold LMB to Rotate, RMB to pan, RMB+LMB - depth, Mouse wheel - z' +
        'oom,+ / - for sphere radius, Ctrl+DblClick to center and lock'
      Font.Charset = DEFAULT_CHARSET
      Font.Color = clSilver
      Font.Height = -12
      Font.Name = 'Bahnschrift SemiCondensed'
      Font.Style = [fsItalic]
      ParentFont = False
      WordWrap = True
      ExplicitTop = 791
      ExplicitWidth = 164
    end
    object Label2: TLabel
      Left = 8
      Top = 7
      Width = 68
      Height = 14
      Caption = 'System Name:'
      Font.Charset = DEFAULT_CHARSET
      Font.Color = clWhite
      Font.Height = -12
      Font.Name = 'Bahnschrift SemiCondensed'
      Font.Style = []
      ParentFont = False
    end
    object Label3: TLabel
      Left = 8
      Top = 55
      Width = 77
      Height = 14
      Caption = 'Filter (Full Text):'
      Font.Charset = DEFAULT_CHARSET
      Font.Color = clWhite
      Font.Height = -12
      Font.Name = 'Bahnschrift SemiCondensed'
      Font.Style = []
      ParentFont = False
    end
    object DimLabel: TLabel
      Left = 38
      Top = 156
      Width = 89
      Height = 14
      Caption = ' - dim unmatching'
      FocusControl = DimCheck
      Font.Charset = DEFAULT_CHARSET
      Font.Color = clWhite
      Font.Height = -12
      Font.Name = 'Bahnschrift SemiCondensed'
      Font.Style = []
      ParentFont = False
      OnClick = DimLabelClick
    end
    object Label5: TLabel
      Left = 35
      Top = 389
      Width = 73
      Height = 14
      Caption = ' - rotate speed'
      Font.Charset = DEFAULT_CHARSET
      Font.Color = clWhite
      Font.Height = -12
      Font.Name = 'Bahnschrift SemiCondensed'
      Font.Style = []
      ParentFont = False
    end
    object HidePanelLabel: TLabel
      Left = 152
      Top = 3
      Width = 9
      Height = 14
      Caption = #9664#65039
      OnClick = HidePanelLabelClick
    end
    object AnimateLabel: TLabel
      Left = 33
      Top = 370
      Width = 41
      Height = 14
      Caption = 'Animate'
      FocusControl = AnimateCheck
      Font.Charset = DEFAULT_CHARSET
      Font.Color = clWhite
      Font.Height = -12
      Font.Name = 'Bahnschrift SemiCondensed'
      Font.Style = []
      ParentFont = False
      OnClick = DimLabelClick
    end
    object YCuesLabel: TLabel
      Left = 22
      Top = 235
      Width = 33
      Height = 14
      Caption = 'Y-Cues'
      FocusControl = YCuesCheck
      Font.Charset = DEFAULT_CHARSET
      Font.Color = clWhite
      Font.Height = -12
      Font.Name = 'Bahnschrift SemiCondensed'
      Font.Style = []
      ParentFont = False
      OnClick = DimLabelClick
    end
    object BkgLabel: TLabel
      Left = 22
      Top = 253
      Width = 57
      Height = 14
      Caption = 'Background'
      FocusControl = BkgCheck
      Font.Charset = DEFAULT_CHARSET
      Font.Color = clWhite
      Font.Height = -12
      Font.Name = 'Bahnschrift SemiCondensed'
      Font.Style = []
      ParentFont = False
      OnClick = DimLabelClick
    end
    object AllLabelsLabel: TLabel
      Left = 34
      Top = 345
      Width = 114
      Height = 14
      Caption = 'All Labels (Sphere only)'
      FocusControl = AllLabelsCheck
      Font.Charset = DEFAULT_CHARSET
      Font.Color = clWhite
      Font.Height = -12
      Font.Name = 'Bahnschrift SemiCondensed'
      Font.Style = []
      ParentFont = False
      OnClick = DimLabelClick
    end
    object RemoveFilterLabel: TLabel
      Left = 149
      Top = 70
      Width = 10
      Height = 21
      Caption = 'X'
      Font.Charset = DEFAULT_CHARSET
      Font.Color = clWhite
      Font.Height = -16
      Font.Name = 'Segoe UI'
      Font.Style = [fsBold]
      ParentFont = False
      OnClick = RemoveFilterLabelClick
    end
    object SwayLabel: TLabel
      Left = 51
      Top = 436
      Width = 58
      Height = 14
      Caption = ' - sway only'
      FocusControl = SwayCheck
      Font.Charset = DEFAULT_CHARSET
      Font.Color = clWhite
      Font.Height = -12
      Font.Name = 'Bahnschrift SemiCondensed'
      Font.Style = []
      ParentFont = False
      OnClick = DimLabelClick
    end
    object SphereLabel: TLabel
      Left = 22
      Top = 199
      Width = 34
      Height = 14
      Caption = 'Sphere'
      FocusControl = SphereCheck
      Font.Charset = DEFAULT_CHARSET
      Font.Color = clWhite
      Font.Height = -12
      Font.Name = 'Bahnschrift SemiCondensed'
      Font.Style = []
      ParentFont = False
      OnClick = DimLabelClick
    end
    object ViewportLabel: TLabel
      Left = 22
      Top = 307
      Width = 56
      Height = 14
      Caption = 'Render Info'
      FocusControl = RenderInfoCheck
      Font.Charset = DEFAULT_CHARSET
      Font.Color = clWhite
      Font.Height = -12
      Font.Name = 'Bahnschrift SemiCondensed'
      Font.Style = []
      ParentFont = False
      OnClick = DimLabelClick
    end
    object Label6: TLabel
      Left = 41
      Top = 99
      Width = 101
      Height = 14
      Caption = 'Your Colonies ( '#10022'  '#10023' )'
      FocusControl = ColoniesCheck
      Font.Charset = DEFAULT_CHARSET
      Font.Color = clWhite
      Font.Height = -12
      Font.Name = 'Bahnschrift SemiCondensed'
      Font.Style = []
      ParentFont = False
      OnClick = DimLabelClick
    end
    object Label7: TLabel
      Left = 41
      Top = 117
      Width = 116
      Height = 14
      Caption = 'Other Inhabitated (  '#9679'  )'
      FocusControl = OtherInhabCheck
      Font.Charset = DEFAULT_CHARSET
      Font.Color = clWhite
      Font.Height = -12
      Font.Name = 'Bahnschrift SemiCondensed'
      Font.Style = []
      ParentFont = False
      OnClick = DimLabelClick
    end
    object Label8: TLabel
      Left = 41
      Top = 135
      Width = 80
      Height = 14
      Caption = 'Unclaimed (  '#9675'  )'
      FocusControl = UnclaimedCheck
      Font.Charset = DEFAULT_CHARSET
      Font.Color = clWhite
      Font.Height = -12
      Font.Name = 'Bahnschrift SemiCondensed'
      Font.Style = []
      ParentFont = False
      OnClick = DimLabelClick
    end
    object Label4: TLabel
      Left = 22
      Top = 271
      Width = 42
      Height = 14
      Caption = 'Location'
      FocusControl = CurSysCheck
      Font.Charset = DEFAULT_CHARSET
      Font.Color = clWhite
      Font.Height = -12
      Font.Name = 'Bahnschrift SemiCondensed'
      Font.Style = []
      ParentFont = False
      OnClick = DimLabelClick
    end
    object Label9: TLabel
      Left = 22
      Top = 289
      Width = 29
      Height = 14
      Caption = 'Route'
      FocusControl = RouteCheck
      Font.Charset = DEFAULT_CHARSET
      Font.Color = clWhite
      Font.Height = -12
      Font.Name = 'Bahnschrift SemiCondensed'
      Font.Style = []
      ParentFont = False
      OnClick = DimLabelClick
    end
    object Label10: TLabel
      Left = 107
      Top = 199
      Width = 59
      Height = 14
      Caption = 'Task Groups'
      FocusControl = TerritoriesCheck
      Font.Charset = DEFAULT_CHARSET
      Font.Color = clWhite
      Font.Height = -12
      Font.Name = 'Bahnschrift SemiCondensed'
      Font.Style = []
      ParentFont = False
      OnClick = DimLabelClick
    end
    object Label11: TLabel
      Left = 8
      Top = 469
      Width = 54
      Height = 14
      Caption = 'Task Group'
      Font.Charset = DEFAULT_CHARSET
      Font.Color = clWhite
      Font.Height = -12
      Font.Name = 'Bahnschrift SemiCondensed'
      Font.Style = []
      ParentFont = False
    end
    object Label12: TLabel
      Left = 107
      Top = 217
      Width = 51
      Height = 14
      Caption = 'Population'
      FocusControl = PopBubblesCheck
      Font.Charset = DEFAULT_CHARSET
      Font.Color = clWhite
      Font.Height = -12
      Font.Name = 'Bahnschrift SemiCondensed'
      Font.Style = []
      ParentFont = False
      OnClick = DimLabelClick
    end
    object Label13: TLabel
      Left = 107
      Top = 235
      Width = 27
      Height = 14
      Caption = 'Score'
      FocusControl = ScoreBubblesCheck
      Font.Charset = DEFAULT_CHARSET
      Font.Color = clWhite
      Font.Height = -12
      Font.Name = 'Bahnschrift SemiCondensed'
      Font.Style = []
      ParentFont = False
      OnClick = DimLabelClick
    end
    object Label14: TLabel
      Left = 107
      Top = 253
      Width = 41
      Height = 14
      Caption = 'Minerals'
      FocusControl = MineBubblesCheck
      Font.Charset = DEFAULT_CHARSET
      Font.Color = clWhite
      Font.Height = -12
      Font.Name = 'Bahnschrift SemiCondensed'
      Font.Style = []
      ParentFont = False
      OnClick = DimLabelClick
    end
    object Label15: TLabel
      Left = 107
      Top = 271
      Width = 32
      Height = 14
      Caption = 'Bodies'
      FocusControl = BodiesBubblesCheck
      Font.Charset = DEFAULT_CHARSET
      Font.Color = clWhite
      Font.Height = -12
      Font.Name = 'Bahnschrift SemiCondensed'
      Font.Style = []
      ParentFont = False
      OnClick = DimLabelClick
    end
    object Label16: TLabel
      Left = 107
      Top = 289
      Width = 52
      Height = 14
      Caption = 'Biologicals'
      FocusControl = BioBubblesCheck
      Font.Charset = DEFAULT_CHARSET
      Font.Color = clWhite
      Font.Height = -12
      Font.Name = 'Bahnschrift SemiCondensed'
      Font.Style = []
      ParentFont = False
      OnClick = DimLabelClick
    end
    object Label17: TLabel
      Left = 38
      Top = 173
      Width = 113
      Height = 14
      Caption = ' - search in journal info'
      FocusControl = FullInfoCheck
      Font.Charset = DEFAULT_CHARSET
      Font.Color = clWhite
      Font.Height = -12
      Font.Name = 'Bahnschrift SemiCondensed'
      Font.Style = []
      ParentFont = False
      OnClick = DimLabelClick
    end
    object Label18: TLabel
      Left = 22
      Top = 217
      Width = 34
      Height = 14
      Caption = 'XZ Disc'
      FocusControl = PlaneDiscCheck
      Font.Charset = DEFAULT_CHARSET
      Font.Color = clWhite
      Font.Height = -12
      Font.Name = 'Bahnschrift SemiCondensed'
      Font.Style = []
      ParentFont = False
      OnClick = DimLabelClick
    end
    object FilterEdit: TEdit
      Left = 8
      Top = 70
      Width = 137
      Height = 22
      ParentColor = True
      TabOrder = 1
      OnKeyUp = FilterEditKeyUp
    end
    object DimCheck: TCheckBox
      Left = 23
      Top = 154
      Width = 13
      Height = 21
      TabOrder = 2
    end
    object AnimateSpeedBar: TTrackBar
      Left = 26
      Top = 404
      Width = 137
      Height = 26
      Min = 1
      PageSize = 1
      Position = 1
      TabOrder = 3
      OnChange = AnimateSpeedBarChange
    end
    object AnimateCheck: TCheckBox
      Left = 15
      Top = 369
      Width = 13
      Height = 17
      TabOrder = 4
      OnClick = AnimateCheckClick
    end
    object YCuesCheck: TCheckBox
      Left = 4
      Top = 234
      Width = 13
      Height = 17
      TabOrder = 5
    end
    object BkgCheck: TCheckBox
      Left = 4
      Top = 252
      Width = 13
      Height = 17
      TabOrder = 6
    end
    object AllLabelsCheck: TCheckBox
      Left = 15
      Top = 344
      Width = 13
      Height = 17
      TabOrder = 7
    end
    object Button1: TButton
      Left = 51
      Top = 524
      Width = 63
      Height = 19
      Caption = 'Save SVG'
      TabOrder = 8
      OnClick = Button1Click
    end
    object SwayCheck: TCheckBox
      Left = 36
      Top = 434
      Width = 13
      Height = 17
      TabOrder = 9
      OnClick = SwayCheckClick
    end
    object SearchEdit: TEdit
      Left = 8
      Top = 23
      Width = 155
      Height = 22
      ParentColor = True
      TabOrder = 0
      OnChange = SearchEditChange
      OnExit = SearchEditExit
      OnKeyUp = SearchEditKeyUp
    end
    object SuggestList: TListBox
      Left = 8
      Top = 549
      Width = 155
      Height = 33
      ItemHeight = 14
      ParentColor = True
      TabOrder = 10
      Visible = False
      OnClick = SuggestListClick
      OnExit = SuggestListExit
    end
    object SphereCheck: TCheckBox
      Left = 4
      Top = 198
      Width = 13
      Height = 17
      TabOrder = 11
    end
    object RenderInfoCheck: TCheckBox
      Left = 4
      Top = 305
      Width = 13
      Height = 17
      TabOrder = 12
    end
    object ColoniesCheck: TCheckBox
      Left = 23
      Top = 98
      Width = 13
      Height = 17
      TabOrder = 13
    end
    object OtherInhabCheck: TCheckBox
      Left = 23
      Top = 116
      Width = 13
      Height = 17
      TabOrder = 14
    end
    object UnclaimedCheck: TCheckBox
      Left = 23
      Top = 134
      Width = 13
      Height = 17
      TabOrder = 15
    end
    object CurSysCheck: TCheckBox
      Left = 4
      Top = 269
      Width = 13
      Height = 17
      TabOrder = 16
    end
    object RouteCheck: TCheckBox
      Left = 4
      Top = 287
      Width = 13
      Height = 17
      TabOrder = 17
    end
    object TerritoriesCheck: TCheckBox
      Left = 88
      Top = 198
      Width = 13
      Height = 17
      TabOrder = 18
    end
    object TaskGroupCombo: TComboBox
      Left = 8
      Top = 484
      Width = 155
      Height = 22
      BevelInner = bvNone
      ParentColor = True
      Sorted = True
      TabOrder = 19
      OnChange = TaskGroupComboChange
    end
    object PopBubblesCheck: TCheckBox
      Left = 88
      Top = 216
      Width = 13
      Height = 17
      TabOrder = 20
    end
    object ScoreBubblesCheck: TCheckBox
      Left = 88
      Top = 234
      Width = 13
      Height = 17
      TabOrder = 21
    end
    object MineBubblesCheck: TCheckBox
      Left = 88
      Top = 252
      Width = 13
      Height = 17
      TabOrder = 22
    end
    object BodiesBubblesCheck: TCheckBox
      Left = 88
      Top = 270
      Width = 13
      Height = 17
      TabOrder = 23
    end
    object BioBubblesCheck: TCheckBox
      Left = 88
      Top = 288
      Width = 13
      Height = 17
      TabOrder = 24
    end
    object FullInfoCheck: TCheckBox
      Left = 23
      Top = 171
      Width = 13
      Height = 21
      TabOrder = 25
    end
    object PlaneDiscCheck: TCheckBox
      Left = 4
      Top = 216
      Width = 13
      Height = 17
      TabOrder = 26
    end
  end
  object AnimateTimer: TTimer
    Enabled = False
    Interval = 16
    OnTimer = AnimateTimerTimer
    Left = 360
    Top = 128
  end
  object EditTimer: TTimer
    Enabled = False
    Interval = 500
    OnTimer = EditTimerTimer
    Left = 368
    Top = 192
  end
end
