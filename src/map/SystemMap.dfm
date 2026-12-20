object SystemMapForm: TSystemMapForm
  Left = 0
  Top = 0
  Width = 823
  Height = 598
  HorzScrollBar.Tracking = True
  VertScrollBar.Tracking = True
  AutoScroll = True
  Caption = 'System View'
  Color = clBlack
  DoubleBuffered = True
  Font.Charset = DEFAULT_CHARSET
  Font.Color = clWindowText
  Font.Height = -12
  Font.Name = 'Segoe UI'
  Font.Style = []
  OnClose = FormClose
  OnCreate = FormCreate
  OnShow = FormShow
  TextHeight = 15
  object PaintBox: TSkPaintBox
    Left = 0
    Top = 0
    Width = 769
    Height = 489
    OnClick = PaintBoxClick
    OnMouseDown = PaintBoxMouseDown
    OnMouseLeave = PaintBoxMouseLeave
    OnMouseMove = PaintBoxMouseMove
    OnMouseUp = PaintBoxMouseUp
    OnDraw = PaintBoxDraw
  end
  object MenuPanel: TPanel
    Left = 0
    Top = 0
    Width = 648
    Height = 81
    BevelOuter = bvNone
    Caption = 'MenuPanel'
    Color = clBlack
    ParentBackground = False
    TabOrder = 0
    object MenuLabel: TLabel
      Left = 3
      Top = 0
      Width = 18
      Height = 28
      Caption = #9776
      Font.Charset = DEFAULT_CHARSET
      Font.Color = clWhite
      Font.Height = -20
      Font.Name = 'Segoe UI'
      Font.Style = []
      ParentFont = False
      OnClick = MenuLabelClick
    end
    object ShowConstructionsLabel: TLabel
      Left = 43
      Top = 7
      Width = 79
      Height = 17
      Caption = 'Constructions'
      Font.Charset = DEFAULT_CHARSET
      Font.Color = clWhite
      Font.Height = -13
      Font.Name = 'Segoe UI'
      Font.Style = []
      ParentFont = False
    end
    object CompactNamesLabel: TLabel
      Left = 155
      Top = 7
      Width = 76
      Height = 17
      Caption = 'Short Names'
      Font.Charset = DEFAULT_CHARSET
      Font.Color = clWhite
      Font.Height = -13
      Font.Name = 'Segoe UI'
      Font.Style = []
      ParentFont = False
    end
    object ShowIconsLabel: TLabel
      Left = 257
      Top = 7
      Width = 30
      Height = 17
      Caption = 'Icons'
      Font.Charset = DEFAULT_CHARSET
      Font.Color = clWhite
      Font.Height = -13
      Font.Name = 'Segoe UI'
      Font.Style = []
      ParentFont = False
    end
    object HideMenuLabel: TLabel
      Left = 627
      Top = 6
      Width = 14
      Height = 21
      Caption = #9664#65039
      Font.Charset = DEFAULT_CHARSET
      Font.Color = clWhite
      Font.Height = -16
      Font.Name = 'Segoe UI'
      Font.Style = []
      ParentFont = False
      OnClick = MenuLabelClick
    end
    object Shape1: TShape
      Left = 0
      Top = 80
      Width = 648
      Height = 1
      Align = alBottom
      Brush.Color = clBlack
      Pen.Color = clSilver
      Visible = False
      ExplicitLeft = 128
      ExplicitTop = 24
      ExplicitWidth = 65
    end
    object RangeLinesLabel: TLabel
      Left = 345
      Top = 7
      Width = 77
      Height = 17
      Caption = 'Dist. Markers'
      Font.Charset = DEFAULT_CHARSET
      Font.Color = clWhite
      Font.Height = -13
      Font.Name = 'Segoe UI'
      Font.Style = []
      ParentFont = False
    end
    object Label1: TLabel
      Left = 454
      Top = 8
      Width = 34
      Height = 17
      Caption = 'Zoom'
      Font.Charset = DEFAULT_CHARSET
      Font.Color = clWhite
      Font.Height = -13
      Font.Name = 'Segoe UI'
      Font.Style = []
      ParentFont = False
    end
    object SingleLineLabel: TLabel
      Left = 155
      Top = 54
      Width = 62
      Height = 17
      Caption = 'Single Line'
      Font.Charset = DEFAULT_CHARSET
      Font.Color = clWhite
      Font.Height = -13
      Font.Name = 'Segoe UI'
      Font.Style = []
      ParentFont = False
    end
    object CompactTypesLabel: TLabel
      Left = 155
      Top = 30
      Width = 68
      Height = 17
      Caption = 'Short Types'
      Font.Charset = DEFAULT_CHARSET
      Font.Color = clWhite
      Font.Height = -13
      Font.Name = 'Segoe UI'
      Font.Style = []
      ParentFont = False
    end
    object LandPadsLabel: TLabel
      Left = 257
      Top = 30
      Width = 63
      Height = 17
      Caption = 'Land. Pads'
      Font.Charset = DEFAULT_CHARSET
      Font.Color = clWhite
      Font.Height = -13
      Font.Name = 'Segoe UI'
      Font.Style = []
      ParentFont = False
    end
    object NonDockableLabel: TLabel
      Left = 43
      Top = 30
      Width = 83
      Height = 17
      Caption = 'Non-dockable'
      Font.Charset = DEFAULT_CHARSET
      Font.Color = clWhite
      Font.Height = -13
      Font.Name = 'Segoe UI'
      Font.Style = []
      ParentFont = False
    end
    object FreeSlotsLabel: TLabel
      Left = 43
      Top = 53
      Width = 57
      Height = 17
      Caption = 'Free Slots'
      Font.Charset = DEFAULT_CHARSET
      Font.Color = clWhite
      Font.Height = -13
      Font.Name = 'Segoe UI'
      Font.Style = []
      ParentFont = False
    end
    object ZoomTrackbar: TTrackBar
      Left = 488
      Top = 7
      Width = 121
      Height = 26
      Ctl3D = False
      Max = 8
      Min = 1
      ParentCtl3D = False
      Position = 4
      ShowSelRange = False
      TabOrder = 0
      OnChange = ZoomTrackbarChange
    end
    object Button1: TButton
      Left = 505
      Top = 43
      Width = 89
      Height = 21
      Caption = 'Copy Picture'
      TabOrder = 1
      OnClick = Button1Click
    end
  end
end
