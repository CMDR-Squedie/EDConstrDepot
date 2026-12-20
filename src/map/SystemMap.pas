unit SystemMap;

interface

uses
  System.SysUtils, System.Types, System.UITypes, System.Classes, System.Math,
  System.Generics.Collections, System.Generics.Defaults, System.StrUtils,
  Vcl.Controls, Vcl.Forms, System.Skia, Vcl.Skia, DataTypes, DataSource,
  Vcl.ExtCtrls, Vcl.StdCtrls, Vcl.Graphics, Vcl.ComCtrls, SystemActions;


{
  Layout tries to mimic in-game system map, and is more or less like this:
  - Top-level stars and top-level barycenters form separate rows.
  - Rows are ordered by leading star letter so barycenters follow their starting star (e.g. BCD right after B).
  - Planets (and dwarfs orbiting another star or barycenter) run left to right in BodyID order, one column each.
  - Moons are stacked below their parent body
    (moon's own moons do not form separate hierarchy as of now)
  - Planetary rings are drawn as thick dashed arcs to the right of their parent body and can be selected

  most Skia calls prepared by AI, most colors from Tailwind
  large portions of the layout routine coded with AI support (spec-driven)
  (verified, modified and removed some overly defensive code)
}

type
  TConstrSlot = class
  public
    Body: TSystemBody;
    IsOrbital: Boolean;
  end;

  TProjConstrItem = record
    Depot: TConstructionDepot;               // nil for free-slots
    DisplayText: string;
    SubText: string;
    IsPlanned: Boolean;
    IsOrbital: Boolean;
    IsHighlighted: Boolean;
    Bounds: TRectF;                          // hit-test box populated during recording
  end;

  TProjRingItem = record
    RingBody: TSystemBody;                   // source ring/belt TSystemBody
    Bounds: TRectF;                          // hit-test box populated during recording
  end;

  // Pure logical node (tree/grid structure without pixel coordinates)
  TProjBodyNode = class
  public
    Body: TSystemBody;                       // source TSystemBody (nil for barycenter)
    ID: string;
    ParentID: string;
    BodyType: string;
    IsStar: Boolean;
    IsTopStar: Boolean;
    IsBarycenter: Boolean;
    IsGiant: Boolean;
    IsMoon: Boolean;
    Landable: Boolean;
    Atmo: Boolean;
    Color: TAlphaColor;
    Rings: TArray<TProjRingItem>;
    Constructions: TArray<TProjConstrItem>;
    Moons: TObjectList<TProjBodyNode>;       // child bodies stacked vertically below

    // populated during RecordScene (click detection)
    Radius: Single;
    X, Y: Single;                            // bubble centre in scene units
    constructor Create;
    destructor Destroy; override;
  end;

  TSystemRow = class
  public
    RowKey: string;
    Columns: TObjectList<TProjBodyNode>;     // left-to-right columns (star/barycenter + planets)
    constructor Create;
    destructor Destroy; override;
  end;

  TSystemMapForm = class(TForm)
    PaintBox: TSkPaintBox;
    MenuPanel: TPanel;
    MenuLabel: TLabel;
    ShowConstructionsLabel: TLabel;
    CompactNamesLabel: TLabel;
    ShowIconsLabel: TLabel;
    HideMenuLabel: TLabel;
    Shape1: TShape;
    RangeLinesLabel: TLabel;
    ZoomTrackbar: TTrackBar;
    Label1: TLabel;
    Button1: TButton;
    SingleLineLabel: TLabel;
    CompactTypesLabel: TLabel;
    LandPadsLabel: TLabel;
    NonDockableLabel: TLabel;
    FreeSlotsLabel: TLabel;
    procedure FormCreate(Sender: TObject);
    procedure FormDestroy(Sender: TObject);
    procedure PaintBoxDraw(ASender: TObject; const ACanvas: ISkCanvas;
      const ADest: TRectF; const AOpacity: Single);
    procedure PaintBoxMouseMove(Sender: TObject; Shift: TShiftState; X, Y: Integer);
    procedure PaintBoxMouseLeave(Sender: TObject);
    procedure FormShow(Sender: TObject);
    procedure PaintBoxClick(Sender: TObject);
    procedure MenuLabelClick(Sender: TObject);
    procedure ZoomTrackbarChange(Sender: TObject);
    procedure Button1Click(Sender: TObject);
    procedure FormClose(Sender: TObject; var Action: TCloseAction);
    procedure PaintBoxMouseDown(Sender: TObject; Button: TMouseButton;
      Shift: TShiftState; X, Y: Integer);
    procedure PaintBoxMouseUp(Sender: TObject; Button: TMouseButton;
      Shift: TShiftState; X, Y: Integer);
  private
    FCurrentSys: TStarSystem;
    FFreeSlotProxy: TConstrSlot;
    FRows: TObjectList<TSystemRow>;
    FAllNodes: TList<TProjBodyNode>;         // flat list for hit-testing
    FScenePicture: ISkPicture;
    FLayoutW, FLayoutH: Single;
    FLastScale, FLastOffX: Single;
    FHoveredNode: TProjBodyNode;
    FHoveredConstrIdx: Integer;
    FHoveredRingIdx: Integer;
    FBubblePaint, FRingPaint, FAtmoPaint, FPlanetaryRingPaint, FHoverPlanetaryRingPaint, FBaryPaint: ISkPaint;
    FLinePaint, FBodyNamePaint, FStationIconPaint, FPlannedStationIconPaint: ISkPaint;
    FTextPaint, FWarnTextPaint, FSubTextPaint, FLPadTextPaint, FPlannedTextPaint: ISkPaint;
    FHoverRingPaint, FHoverConstrPaint, FBgClearPaint: ISkPaint;
    FFont, FHighlightFont, FItalicFont, FNameFont: ISkFont;
    FZoom: Single;
    FMinWidth: Integer;
    FMinHeight: Integer;
    FAutoScale: Boolean;
    FAutoCenter: Boolean;
    FShowIDs: Boolean;
    FShowConstructions: Boolean;
    FNonDockable: Boolean;
    FFreeSlots: Boolean;
    FShowIcons: Boolean;
    FCompactNames: Boolean;
    FCompactTypes: Boolean;
    FShowPads: Boolean;
    FSingleLine: Boolean;
    FRangeLines: Boolean;
    FSelectedObj: TObject;
    FOnLayoutChanged: TNotifyEvent;
    FSysActions: TSysActions;
    FStartPos,FScrollPos: TPoint;
    FMouseScroll: Boolean;
    FHorzScrollBar,FVertScrollBar: TControlScrollBar;
    procedure BuildLogicalTree(ASys: TStarSystem);
    procedure RecordScene;
    procedure CreatePaintTools;
    procedure DrawBubble(const ACanvas: ISkCanvas; AX, AY, ARadius: Single;
      AAlpha: Byte; ABaseColor: TAlphaColor; AFlat: Boolean);
    procedure DrawStationIcon(const ACanvas: ISkCanvas; AX, AY, ARadius: Single;
      const APaint: ISkPaint; cd: TConstructionDepot);
    procedure DrawHoverOverlay(const ACanvas: ISkCanvas);
    procedure DrawTooltip(const ACanvas: ISkCanvas; const ADest: TRectF);
    procedure UpdateLabelColor(ALabel: TLabel);
    procedure ToggleLabelOpt(ALabel: TLabel);
    procedure RenderFlagClick(Sender: TObject);
    procedure FilterFlagClick(Sender: TObject);
    procedure BindFlag(var AFlag: Boolean; ALabel: TLabel; ADefault: Boolean; AOptName: string;
      const ARenderOnly: Boolean = True);
    procedure SetZoom(AZoom: Single);
    procedure CopyToClipboard;
    procedure SystemModified(Sender: TObject);
  public
    property OnLayoutChanged: TNotifyEvent read FOnLayoutChanged write FOnLayoutChanged;
    property SelectedObj: TObject read FSelectedObj;
    property Zoom: Single read FZoom write SetZoom;
    procedure UpdateMap;
    procedure SetSystem(ASys: TStarSystem);
    procedure ShowSystem(ASys: TStarSystem);
    procedure MoveControls(NewParent: TWinControl);
 end;

var
  SystemMapForm: TSystemMapForm;

implementation

uses Settings, SystemInfo, Clipbrd;

{$R *.dfm}

const
  R_MAIN           = 46.0;   // body radius in scene units
  R_BARY           = 14.0;
  R_HUGE           = 36.0;
  R_LARGE          = 28.0;
  R_NORMAL         = 20.0;
  R_SMALL          = 12.0;
  COL_GAP          = 12.0;   // horizontal gap between columns
  MOON_GAP         = 12.0;   // vertical gap between a body and the moon below it
  ROW_GAP          = 24.0;   // vertical gap between top-level rows
  CANVAS_MARGIN    = 24.0;   // margin around the whole drawing
  CONSTR_LINE_H    = 14.0;   // line height for construction labels
  CONSTR_INDENT    = 10.0;   // right indent for construction type sub-label
  STATION_ICON_R   = 11.0;   // station icon radius
  STATION_ICON_PAD = 28.0;   // horizontal space reserved for icon + gap
  COMPACT_SUB_GAP  = 6.0;    // horizontal gap between station name and type in compact mode
  BUBBLE_ALPHA     = 255;
  RING_GAP         = 4.0;
  RING_WIDTH       = 1.5;
  ATMO_RING_WIDTH  = 4.0;
  CONSTR_TOP_GAP   = 20.0;
  NAME_TOP_SPACE   = 18.0;   // space reserved above top-level bodies for BodyName label
  MOON_CONSTR_OFF  = 8.0;    // horizontal offset to the right of vertical line for moon constructions

constructor TProjBodyNode.Create;
begin
  inherited Create;
  Moons := TObjectList<TProjBodyNode>.Create(True);
end;

destructor TProjBodyNode.Destroy;
begin
  Moons.Free;
  inherited;
end;

constructor TSystemRow.Create;
begin
  inherited Create;
  Columns := TObjectList<TProjBodyNode>.Create(True);
end;

destructor TSystemRow.Destroy;
begin
  Columns.Free;
  inherited;
end;

function ExtractBarycenterName(const B: TSystemBody): string;
var
  s, FirstToken: string;
  SpacePos: Integer;
begin
  Result := '';
  s := B.BodyName;
  SpacePos := Pos(' ', s);
  if SpacePos > 1 then
  begin
    FirstToken := Copy(s, 1, SpacePos - 1);
    if Length(FirstToken) > 1 then
      Result := FirstToken;
  end;
end;

function BodyRadius(Node: TProjBodyNode): Single;
begin
  if Node.IsStar then
  begin
    if Node.IsTopStar then
      Result := R_MAIN
    else
      Result := R_HUGE;
  end
  else
  if Node.Body.Radius > 50000 then
    Result := R_HUGE
  else
  if (Node.Body.SurfaceGravity > 2.0) or Node.IsGiant then
    Result := R_LARGE
  else
  if Node.Body.SurfaceGravity > 1.0 then
    Result := R_NORMAL
  else
    Result := R_SMALL;
end;

function BodyColor(Node: TProjBodyNode): TAlphaColor;
var
  s: string;
  sc: string;
begin
  if Node.IsStar then
  begin
    Result := $FFB0B0B0; //gray for unknown
    sc := Copy(Node.Body.BodyType,1,1);
    if 'BO'.Contains(sc) then
      Result := $FFA0B0FF else
    if 'AF'.Contains(sc) then
      Result := $FFFFFFFF else
    if 'K' = sc then
      Result := $FFFFD54F else
    if 'G' = sc then
      Result := $FFFFF0A0 else
    if 'M' = sc then
      Result := $FFFFA726 else
    if 'LY'.Contains(sc) then
      Result := $FFA44272 else
    begin
      if sc = 'T' then
        if Node.Body.BodyType.Contains('Tauri') or Node.Body.BodyType.Contains('TTS') then
          Result := $FFFFB36B
        else
          Result := $FF8E44AD;
    end;

    Exit;
  end;
  s := LowerCase(Node.Body.BodyType);

  if (Pos('earthlike', s) > 0) or (Pos('earth-like', s) > 0) then
    Result := $FF2ECC71
  else if Pos('water world', s) > 0 then
    Result := $FF38BDF8
  else if Pos('ammonia world', s) > 0 then
    Result := $FF849B4E
  else if Pos('gas giant', s) > 0 then
    Result := $FF64748B
  else if (Pos('high metal', s) > 0) or (Pos('metal rich', s) > 0) or (Pos('metal-rich', s) > 0) then
    Result := $FFD97706
  else if Pos('rocky ice', s) > 0 then
    Result := $FFE4D7C3
  else if Pos('icy', s) > 0 then
    Result := $FFF1F5F9
  else if Pos('rocky', s) > 0 then
    Result := $FFD6B88D
  else
    Result := $FFBDC3C7;
end;

function FormatCompactStationName(const AName: string): string;
begin
  Result := AName;
  if Length(Result) > 15 then
    Result := Copy(Result, 1, 15) + '...';
end;

procedure TSystemMapForm.BuildLogicalTree(ASys: TStarSystem);
var
  i, k, UsedOrb, UsedSurf, FreeOrb, FreeSurf, InitialNodeCount: Integer;
  B: TSystemBody;
  Node, ParentNode, BaryNode: TProjBodyNode;
  NodeByID: TDictionary<string, TProjBodyNode>;
  RowByKey: TDictionary<string, TSystemRow>;
  Row: TSystemRow;
  SortedRows: TArray<TSystemRow>;
  BaryName, StarName, Key, s, DispName, DispType: string;
  FirstChar: Char;
  cd: TConstructionDepot;
  ct: TConstructionType;

  procedure AddConstrItem(ANode: TProjBodyNode; ADepot: TConstructionDepot;
    const ADispText, ASubText: string; APlanned, AOrbital, AHighlight: Boolean);
  var
    cnt: Integer;
  begin
    cnt := Length(ANode.Constructions);
    SetLength(ANode.Constructions, cnt + 1);
    ANode.Constructions[cnt].Depot := ADepot;
    ANode.Constructions[cnt].DisplayText := ADispText;
    ANode.Constructions[cnt].SubText := ASubText;
    ANode.Constructions[cnt].IsPlanned := APlanned;
    ANode.Constructions[cnt].IsOrbital := AOrbital;
    ANode.Constructions[cnt].IsHighlighted := AHighlight;
  end;

  function GetOrCreateRow(const ARowKey: string): TSystemRow;
  begin
    if not RowByKey.TryGetValue(ARowKey, Result) then
    begin
      Result := TSystemRow.Create;
      Result.RowKey := ARowKey;
      RowByKey.Add(ARowKey, Result);
    end;
  end;

  procedure AttachSubMoonsFlat(AParent, ATargetRoot: TProjBodyNode);
  var
    mIdx, InsertIdx: Integer;
    SubMoon: TProjBodyNode;
  begin
    // Flatten deeper sub-moons into the parent column's vertical stack
    for mIdx := AParent.Moons.Count - 1 downto 0 do
    begin
      SubMoon := AParent.Moons.Extract(AParent.Moons[mIdx]);
      SubMoon.IsMoon := True;
      InsertIdx := ATargetRoot.Moons.IndexOf(AParent) + 1;
      if InsertIdx <= 0 then
        ATargetRoot.Moons.Add(SubMoon)
      else
        ATargetRoot.Moons.Insert(InsertIdx, SubMoon);
      AttachSubMoonsFlat(SubMoon, ATargetRoot);
    end;
  end;

begin
  FRows.Clear;
  FAllNodes.Clear;
  FHoveredNode := nil;
  FHoveredConstrIdx := -1;
  FHoveredRingIdx := -1;

  if (ASys = nil) or (ASys.Bodies = nil) or (ASys.Bodies.Count = 0) then Exit;

  NodeByID := TDictionary<string, TProjBodyNode>.Create;
  RowByKey := TDictionary<string, TSystemRow>.Create;
  try
    // create logical nodes for all non-ring bodies
    for i := 0 to ASys.Bodies.Count - 1 do
    begin
      B := ASys.Bodies.BodyByIdx[i];
      if (B = nil) or B.IsRing then Continue;

      Node := TProjBodyNode.Create;
      Node.Body := B;
      Node.ID := B.BodyID;
      Node.ParentID := B.Parent;
      if Node.ParentID = '' then
        Node.ParentID := ExtractBarycenterName(B);

      Node.BodyType := LowerCase(b.BodyType);
      Node.IsStar := (Pos('star', Node.BodyType) > 0) or (Pos('black hole', Node.BodyType) > 0);
      Node.IsTopStar := Node.IsStar and (Node.ParentID = '');
      Node.IsGiant := Pos('gas giant', Node.BodyType) > 0;
      Node.IsBarycenter := False;
      Node.Landable := B.Landable;
      Node.Atmo := B.Atmosphere <> '';
      Node.Radius := BodyRadius(Node);
      Node.Color := BodyColor(Node);

      if FFreeSlots or FShowConstructions then
      begin
        UsedOrb := 0;
        UsedSurf := 0;
        if B.Constructions <> nil then
          for k := 0 to B.Constructions.Count - 1 do
            if B.Constructions[k] <> nil then
            begin
              cd := TConstructionDepot(B.Constructions[k]);
              ct := cd.GetConstrType;

              if cd.IsOrbital then Inc(UsedOrb) else Inc(UsedSurf);

              if not FNonDockable then
                if (cd.LPads + cd.MPads <= 0) and
                   ((ct = nil) or (ct.Category = 'Installation') or (ct.Category = 'Hub')) then
                  Continue;

              if not FShowConstructions then Continue;
              

              if FCompactTypes then
                DispType := cd.GetTypeName_abbrev
              else
                DispType := cd.GetTypeName_full(false);

              if cd.Planned or cd.Tentative then
              begin
                if FCompactNames then
                  DispName := '(planned)'
                else
                  DispName := '(planned constr.)';
                AddConstrItem(Node, cd, DispName, DispType, True, cd.IsOrbital, False);
              end
              else
              begin
                if FShowPads then
                begin
                  if cd.LPads > 0 then s := '[L] ' + DispType
                  else if cd.MPads > 0 then s := '[M]'
                  else s := ''; //s := '[-]';
                  s := s + ' ' + DispType;
                end else
                  s := DispType;

                if FCompactNames then
                  DispName := FormatCompactStationName(cd.CurStationName)
                else
                  DispName := cd.CurStationName;
                AddConstrItem(Node, cd, DispName, s, cd.InProgress, cd.IsOrbital, cd.IsStarPort);
              end;
            end;
      end;

      if FFreeSlots then
      if (B.OrbSlots + B.SurfSlots  > 0) then
      begin
        FreeOrb := B.OrbSlots - UsedOrb;
        FreeSurf := B.SurfSlots - UsedSurf;
        if FSingleLine then
        begin
          s := '';
          if FreeOrb > 0 then
          s := s + Format('+ %d orb.', [FreeOrb]) + '  ';
          if FreeSurf > 0 then
            s := s + Format('+ %d surf.', [FreeSurf]) + '  ';
          if s <> '' then
            AddConstrItem(Node, nil, s, '', True, False, False);
        end else begin
          if FreeOrb > 0 then
            AddConstrItem(Node, nil, Format('+ %d orb.', [FreeOrb]), '', True, True, False);
          if FreeSurf > 0 then
            AddConstrItem(Node, nil, Format('+ %d surf.', [FreeSurf]), '', True, False, False);
        end;

        if FreeOrb < 0 then
          AddConstrItem(Node, nil, 'orb. slots exceeded', '!', True, True, False);
        if FreeSurf < 0 then
          AddConstrItem(Node, nil, 'surf. slots exceeded', '!', True, False, False);
      end;

      FAllNodes.Add(Node);
      if Node.ID <> '' then
        NodeByID.AddOrSetValue(Node.ID, Node);
    end;

    // attach planetary rings to parent nodes
    for i := 0 to ASys.Bodies.Count - 1 do
    begin
      B := ASys.Bodies.BodyByIdx[i];
      if (B <> nil) and B.IsRing then
        if NodeByID.TryGetValue(B.Parent, ParentNode) then
        begin
          SetLength(ParentNode.Rings, Length(ParentNode.Rings) + 1);
          ParentNode.Rings[High(ParentNode.Rings)].RingBody := B;
        end;
    end;

    // group nodes into rows (stars & barycenters) and columns / moon stacks
    InitialNodeCount := FAllNodes.Count;
    for i := 0 to InitialNodeCount - 1 do
    begin
      Node := FAllNodes[i];
      ParentNode := nil;
      if Node.ParentID <> '' then
        NodeByID.TryGetValue(Node.ParentID, ParentNode);

      if Node.IsTopStar or (ParentNode = nil) or (ParentNode = Node) or ParentNode.IsTopStar then
      begin
        Node.IsMoon := False;
        if Node.IsTopStar then
        begin
          StarName := Node.Body.BodyName;
          if Length(StarName) = 1 then
            FirstChar := UpCase(StarName[1])
          else
            FirstChar := 'A';
          Key := FirstChar + '_0_' + Node.ID;
          Row := GetOrCreateRow(Key);
          Row.Columns.Insert(0, Node); // Star always occupies column 0
        end
        else if (ParentNode <> nil) and ParentNode.IsTopStar then
        begin
          StarName := ParentNode.Body.BodyName;
          if Length(StarName) = 1 then
            FirstChar := UpCase(StarName[1])
          else
            FirstChar := 'A';
          Key := FirstChar + '_0_' + ParentNode.ID;
          Row := GetOrCreateRow(Key);
          Row.Columns.Add(Node);
        end
        else
        begin
          BaryName := Node.ParentID;
          if BaryName <> '' then
            FirstChar := UpCase(BaryName[1])
          else
            FirstChar := 'Z';
          Key := FirstChar + '_1_' + BaryName;
          Row := GetOrCreateRow(Key);

          // Ensure barycenter node is at column 0
          if (Row.Columns.Count = 0) or not Row.Columns[0].IsBarycenter then
          begin
            BaryNode := TProjBodyNode.Create;
            BaryNode.ID := BaryName;
            BaryNode.Radius := R_BARY;
            BaryNode.IsBarycenter := True;
            BaryNode.Color := $FFBDC3C7;
            Row.Columns.Insert(0, BaryNode);
            FAllNodes.Add(BaryNode);
          end;
          Row.Columns.Add(Node);
        end;
      end
      else
      begin
        // Moon orbiting a non-star body (only if ParentNode is also a top-level column body,
        // or attach safely to ParentNode to be flattened later)
        Node.IsMoon := True;
        ParentNode.Moons.Add(Node);
      end;
    end;

    // sort rows by RowKey and flatten sub-moons into parent column stack
    SortedRows := RowByKey.Values.ToArray;
    TArray.Sort<TSystemRow>(SortedRows,
      TComparer<TSystemRow>.Construct(
        function(const L, R: TSystemRow): Integer
        begin
          Result := CompareStr(L.RowKey, R.RowKey);
        end));

    for Row in SortedRows do
    begin
      FRows.Add(Row);
      for Node in Row.Columns do
        for i := Node.Moons.Count - 1 downto 0 do
          AttachSubMoonsFlat(Node.Moons[i], Node);
    end;
  finally
    RowByKey.Free;
    NodeByID.Free;
  end;
end;

procedure TSystemMapForm.Button1Click(Sender: TObject);
begin
  CopyToClipboard;
end;

procedure TSystemMapForm.RecordScene;
const
  RangeThresholds: array[0..3] of Single = (100.0, 500.0, 1000.0, 5000.0);
  THRESHOLD_STEP_X = 24.0;
var
  Recorder: ISkPictureRecorder;
  Canvas: ISkCanvas;
  Row: TSystemRow;
  ColNode, MoonNode: TProjBodyNode;
  r, mIdx: Integer;
  RowTopY, RowCenterY, RowMaxR, RowBottomY: Single;
  ColStartX, ColCenterX, ColMaxX, MoonY, MaxLayoutX: Single;
  CurDist, PrevDist, NextDist, MiddleX, LineTopY: Single;
  i, tIdx, CrossedCount: Integer;
  LabelTxt: string;
  RangeDrawn: array[0..3] of Boolean;

  function GetItemFont(const AItem: TProjConstrItem): ISkFont;
  begin
    if AItem.IsPlanned then Result := FItalicFont
    else if AItem.IsHighlighted then Result := FHighlightFont
    else Result := FFont;
  end;

  //get left indent of a node for other texts and icons drawn below
  //include half of a body radius (w/ extra features) and the body label
  function CalcNodeIndent(ANode: TProjBodyNode): Single;
  var
    TextW, OuterR: Single;
  begin
    Result := ANode.Radius;
    if ANode.Body <> nil then
    begin
      TextW := FNameFont.MeasureText(ANode.Body.BodyName);
      if ANode.IsMoon then
      begin
        OuterR := ANode.Radius;
        if ANode.Landable then
        begin
          if ANode.Atmo then
            OuterR := OuterR + ATMO_RING_WIDTH
          else
            OuterR := OuterR + RING_GAP;
        end;
        Result := Max(Result, OuterR + 6.0 + TextW);
      end
      else
        Result := Max(Result, TextW * 0.5);
    end;
  end;

  function CalcColumnIndent(AColNode: TProjBodyNode): Single;
  var
    M: TProjBodyNode;
  begin
    Result := CalcNodeIndent(AColNode);
    for M in AColNode.Moons do
      Result := Max(Result, CalcNodeIndent(M));
  end;


  // paint a single body + rings + label + constructions and update ColMaxX & BottomY
  procedure PaintBodyAndAttachments(ANode: TProjBodyNode; ACenterX, ACenterY: Single;
    var AColMaxX, ABottomY: Single);
  var
    ri, c, idsh: Integer;
    RingR, HalfArcH, OuterR, TextX, TextY, DrawTextX, NameW, SubW, IconCenterY, ItemTopY, ItemBottomY, ItemRightX: Single;
    ArcRect: TRectF;
    Txt, BodyNameStr: string;
    UseFont: ISkFont;
    UsePaint: ISkPaint;
    dist: Single;
  begin
    ANode.X := ACenterX;
    ANode.Y := ACenterY;

    // repeat bkg under bubble to cover dashed lines
    Canvas.DrawCircle(ACenterX, ACenterY, ANode.Radius, FBgClearPaint);

    if ANode.IsBarycenter then
      Canvas.DrawCircle(ACenterX, ACenterY, ANode.Radius, FBaryPaint)
    else
      DrawBubble(Canvas, ACenterX, ACenterY, ANode.Radius,
        BUBBLE_ALPHA, ANode.Color, ANode.IsStar);

    OuterR := ANode.Radius;
    if ANode.Landable then
    begin
      if ANode.Atmo then
      begin
        Canvas.DrawCircle(ACenterX, ACenterY, ANode.Radius + ATMO_RING_WIDTH * 0.5, FAtmoPaint);
        OuterR := ANode.Radius + ATMO_RING_WIDTH;
      end
      else
      begin
        Canvas.DrawCircle(ACenterX, ACenterY, ANode.Radius + RING_GAP, FRingPaint);
        OuterR := ANode.Radius + RING_GAP;
      end;
    end;

    AColMaxX := Max(AColMaxX, ACenterX + OuterR);

    // Planetary rings
    for ri := 0 to High(ANode.Rings) do
    begin
      RingR := ANode.Radius + 4.0 + (ri + 1) * 6.5;
      HalfArcH := RingR * 0.72;
      ArcRect := TRectF.Create(ACenterX - RingR, ACenterY - RingR, ACenterX + RingR, ACenterY + RingR);
      Canvas.DrawArc(ArcRect, -45.0, 90.0, False, FPlanetaryRingPaint);

      ANode.Rings[ri].Bounds := TRectF.Create(
        ACenterX + RingR - 4.0,
        ACenterY - HalfArcH,
        ACenterX + RingR + 4.0,
        ACenterY + HalfArcH
      );
      AColMaxX := Max(AColMaxX, ACenterX + RingR + 4.0);
    end;

    idsh := 0;
    // Body ID inside bubble, not used anymore really
    if FShowIDs and not ANode.IsBarycenter and (ANode.Radius >= 9.0) then
    begin
      Txt := ANode.ID;
      Canvas.DrawSimpleText(Txt, ACenterX - FFont.MeasureText(Txt) * 0.5,
        ACenterY + 4.0, FFont, FTextPaint);
      idsh := Trunc(FFont.Size) + 1;
    end;

    if ANode.IsTopStar or ANode.IsBarycenter then
    begin
      dist := 0.0;
      if ANode.Body <> nil then
        dist := ANode.Body.DistanceFromArrivalLS
      else
      begin
        if ANode.Moons.Count > 0 then
          if ANode.Moons[0].Body <> nil then
            dist := ANode.Moons[0].Body.DistanceFromArrivalLS;
      end;
      if dist > 10000 then
      begin
        Txt := (Trunc(dist) div 1000).ToString + 'k Ls away';
        Canvas.DrawSimpleText(Txt, ACenterX - FFont.MeasureText(Txt) * 0.5,
          ACenterY + 4.0 + idsh, FFont, FWarnTextPaint);
      end;
    end;

    // Body name label
    if (ANode.Body <> nil) and (ANode.Body.BodyName <> '') then
    begin
      BodyNameStr := ANode.Body.BodyName;
      NameW := FNameFont.MeasureText(BodyNameStr);
      if ANode.IsMoon then
      begin
        TextX := ACenterX - OuterR - 6.0 - NameW;
        TextY := ACenterY + 3.5;
      end
      else
      begin
        TextX := ACenterX - NameW * 0.5;
        TextY := ACenterY - OuterR - 6.0;
        AColMaxX := Max(AColMaxX, TextX + NameW);
      end;
      Canvas.DrawSimpleText(BodyNameStr, TextX, TextY, FNameFont, FBodyNamePaint);
    end;

    ABottomY := ACenterY + ANode.Radius;

    // Constructions & free slots
    if Length(ANode.Constructions) > 0 then
    begin
      if ANode.IsMoon then
        TextX := ACenterX + MOON_CONSTR_OFF
      else
        TextX := ACenterX - ANode.Radius - COL_GAP * 0.5;

      TextY := ACenterY + ANode.Radius + CONSTR_TOP_GAP;

      for c := 0 to High(ANode.Constructions) do
      begin
        ItemTopY := TextY - 10.0;
        ItemBottomY := TextY + 4.0;

        if FShowIcons and (ANode.Constructions[c].Depot <> nil) then
        begin
          if FSingleLine then
            IconCenterY := TextY - 3.5
          else
            IconCenterY := TextY + (CONSTR_LINE_H * 0.5) - 3.5;

          if ANode.Constructions[c].IsPlanned then
            UsePaint := FPlannedStationIconPaint
          else
            UsePaint := FStationIconPaint;

          DrawStationIcon(Canvas, TextX + STATION_ICON_R + 1.0, IconCenterY,
            STATION_ICON_R, UsePaint, ANode.Constructions[c].Depot);
          DrawTextX := TextX + STATION_ICON_PAD;

          ItemTopY := Min(ItemTopY, IconCenterY - STATION_ICON_R - 1.0);
          ItemBottomY := Max(ItemBottomY, IconCenterY + STATION_ICON_R + 1.0);
        end
        else
          DrawTextX := TextX;

        UseFont := GetItemFont(ANode.Constructions[c]);
        if ANode.Constructions[c].SubText = '!' then
          UsePaint := FWarnTextPaint
        else
        if ANode.Constructions[c].IsPlanned then
          UsePaint := FPlannedTextPaint
        else if ANode.Constructions[c].IsHighlighted then
          UsePaint := FLPadTextPaint
        else
          UsePaint := FTextPaint;

        NameW := UseFont.MeasureText(ANode.Constructions[c].DisplayText);
        Canvas.DrawSimpleText(ANode.Constructions[c].DisplayText, DrawTextX, TextY, UseFont, UsePaint);

        if ANode.Constructions[c].IsHighlighted then
          Canvas.DrawLine(DrawTextX, TextY + 2.0, DrawTextX + NameW, TextY + 2.0, UsePaint);

        ItemRightX := DrawTextX + NameW;

        if Length(ANode.Constructions[c].SubText) > 1 then
        begin
          if FSingleLine then
          begin
            SubW := FFont.MeasureText(ANode.Constructions[c].SubText);
            Canvas.DrawSimpleText(
              ANode.Constructions[c].SubText,
              DrawTextX + NameW + COMPACT_SUB_GAP,
              TextY,
              FFont,
              FSubTextPaint
            );
            ItemRightX := DrawTextX + NameW + COMPACT_SUB_GAP + SubW;
          end
          else
          begin
            TextY := TextY + CONSTR_LINE_H;
            SubW := FFont.MeasureText(ANode.Constructions[c].SubText);
            Canvas.DrawSimpleText(
              ANode.Constructions[c].SubText,
              DrawTextX + CONSTR_INDENT,
              TextY,
              FFont,
              FSubTextPaint
            );
            ItemRightX := Max(ItemRightX, DrawTextX + CONSTR_INDENT + SubW);
            ItemBottomY := Max(ItemBottomY, TextY + 4.0);
          end;
        end;

        ANode.Constructions[c].Bounds := TRectF.Create(
          TextX - 3.0,
          ItemTopY,
          ItemRightX + 4.0,
          ItemBottomY + 1.0
        );

        AColMaxX := Max(AColMaxX, ItemRightX + 4.0);
        ABottomY := Max(ABottomY, ItemBottomY + 1.0);

        TextY := Max(TextY + CONSTR_LINE_H + 3.0, ItemBottomY + 14.0);
      end;
    end;
  end;

  function GetNodeDistanceLS(ANode: TProjBodyNode): Single;
  begin
    Result := 0.0;
    if ANode = nil then Exit;
    if ANode.Body <> nil then
      Result := ANode.Body.DistanceFromArrivalLS
    else if (ANode.Moons.Count > 0) and (ANode.Moons[0].Body <> nil) then
      Result := ANode.Moons[0].Body.DistanceFromArrivalLS;
  end;

  function FormatRange(ARange: Single): string;
  begin
    if ARange >= 1000.0 then
      Result := Format('%.0fk Ls', [ARange / 1000.0])
    else
      Result := Format('%.0f Ls', [ARange]);
  end;

begin
  FScenePicture := nil;
  FLayoutW := 0;
  FLayoutH := 0;
  if FRows.Count = 0 then Exit;

  //reset for each row if you ever calc actual Ls distance from mother stars/barycentres
  for i  := 0 to High(RangeDrawn) do
    RangeDrawn[i] := False;

  if FFont = nil then
    CreatePaintTools;

  //record into an "unbounded" virtual canvas
  Recorder := TSkPictureRecorder.Create;
  Canvas := Recorder.BeginRecording(TRectF.Create(0, 0, 100000, 100000));
  try
    RowTopY := 0;
    MaxLayoutX := 0;

    for r := 0 to FRows.Count - 1 do
    begin
      Row := FRows[r];
      if Row.Columns.Count = 0 then Continue;

      if r > 0 then
        RowTopY := RowTopY + ROW_GAP;

      RowMaxR := 0;
      for ColNode in Row.Columns do
        RowMaxR := Max(RowMaxR, ColNode.Radius);

      RowCenterY := RowTopY + NAME_TOP_SPACE + RowMaxR;
      RowBottomY := RowCenterY;
      ColStartX := 0;

      // Paint columns left-to-right; cursor advances dynamically based on painted width
      for ColNode in Row.Columns do
      begin
        if ColNode.IsTopStar or ColNode.IsBarycenter then
          ColCenterX := Max(COL_GAP * 0.5 + R_MAIN, ColStartX + CalcColumnIndent(ColNode))
        else
          ColCenterX := ColStartX + CalcColumnIndent(ColNode);

        ColMaxX := ColCenterX + ColNode.Radius;

        MoonY := RowCenterY + ColNode.Radius;
        PaintBodyAndAttachments(ColNode, ColCenterX, RowCenterY, ColMaxX, MoonY);

        for mIdx := 0 to ColNode.Moons.Count - 1 do
        begin
          MoonNode := ColNode.Moons[mIdx];
          MoonY := MoonY + MOON_GAP + MoonNode.Radius;

          // Draw vertical dashed connector segment between bodies
          if mIdx = 0 then
            Canvas.DrawLine(ColCenterX, RowCenterY + ColNode.Radius, ColCenterX, MoonY - MoonNode.Radius, FLinePaint)
          else
            Canvas.DrawLine(ColCenterX, ColNode.Moons[mIdx - 1].Y + ColNode.Moons[mIdx - 1].Radius,
              ColCenterX, MoonY - MoonNode.Radius, FLinePaint);

          PaintBodyAndAttachments(MoonNode, ColCenterX, MoonY, ColMaxX, MoonY);
        end;

        RowBottomY := Max(RowBottomY, MoonY);
        ColStartX := ColMaxX + COL_GAP;
      end;

      for mIdx := 0 to Row.Columns.Count - 2 do
      begin
        Canvas.DrawLine(
          Row.Columns[mIdx].X + Row.Columns[mIdx].Radius,
          RowCenterY,
          Row.Columns[mIdx+1].X - Row.Columns[mIdx+1].Radius,
          RowCenterY,
          FLinePaint
        );

        if FRangeLines then
        begin
          NextDist := GetNodeDistanceLS(Row.Columns[mIdx+1]);
          for tIdx := High(RangeDrawn) downto 0  do
            if NextDist > RangeThresholds[tIdx] then
            begin
              if not RangeDrawn[tIdx] then
              begin

                //skip range drawing for stars B,C... if the star itself crossed the range
                //it works ok without it too...
                if mIdx = 0  then
                begin
                  CurDist := GetNodeDistanceLS(Row.Columns[mIdx]);
                  if CurDist > RangeThresholds[tIdx] then
                  begin
                    RangeDrawn[tIdx] := True;
                    break;
                  end;
                end;

                MiddleX := (Row.Columns[mIdx].X + Row.Columns[mIdx].Radius +
                            Row.Columns[mIdx+1].X - Row.Columns[mIdx+1].Radius) * 0.5;
                LineTopY := RowTopY + 10;
                LabelTxt := FormatRange(RangeThresholds[tIdx]);
                Canvas.DrawLine(MiddleX, RowCenterY, MiddleX, LineTopY, FLinePaint);
                Canvas.DrawSimpleText(LabelTxt, MiddleX - FNameFont.MeasureText(LabelTxt) * 0.5,
                  LineTopY - 3.0, FNameFont, FSubTextPaint);

                RangeDrawn[tIdx] := True;

                LabelTxt := '';
                for i := 0 to tIdx - 1  do
                  if not RangeDrawn[i] then
                  if NextDist > RangeThresholds[i] then
                  begin
                    RangeDrawn[i] := True;

                    //draw first crossed threshold as well
                    if mIdx > 0  then
                      if LabelTxt = '' then
                        LabelTxt := FormatRange(RangeThresholds[i]);
                  end;
                if LabelTxt <> '' then
                  Canvas.DrawSimpleText(LabelTxt, MiddleX - FNameFont.MeasureText(LabelTxt) * 0.5,
                    LineTopY - 13.0, FNameFont, FSubTextPaint);
              end;
              Break;
            end;
        end;

        //this code is fine too, but it was easier to add edge cases above
        {
        if FRangeLines then
        begin
          PrevDist := GetNodeDistanceLS(Row.Columns[mIdx]);
          NextDist := GetNodeDistanceLS(Row.Columns[mIdx + 1]);
          MiddleX := (Row.Columns[mIdx].X + Row.Columns[mIdx].Radius +
                      Row.Columns[mIdx + 1].X - Row.Columns[mIdx + 1].Radius) * 0.5;
          LineTopY := RowTopY + 4.0;

          for tIdx := High(RangeThresholds) downto 0 do
            if (PrevDist <= RangeThresholds[tIdx]) and (NextDist > RangeThresholds[tIdx]) then
            begin
              LabelTxt := FormatRange(RangeThresholds[tIdx]);
              Canvas.DrawLine(MiddleX, RowCenterY, MiddleX, LineTopY, FLinePaint);
              Canvas.DrawSimpleText(LabelTxt, MiddleX - FNameFont.MeasureText(LabelTxt) * 0.5,
                LineTopY - 3.0, FNameFont, FSubTextPaint);

              Break;
            end;
        end;
        }
      end;

      MaxLayoutX := Max(MaxLayoutX, ColStartX - COL_GAP);
      RowTopY := RowBottomY;
    end;

    FLayoutW := MaxLayoutX;
    FLayoutH := RowTopY;
  finally
    FScenePicture := Recorder.FinishRecording;
  end;
end;

procedure TSystemMapForm.CreatePaintTools;
begin
  Color := $00000000;

  FBgClearPaint := TSkPaint.Create;
  FBgClearPaint.AntiAlias := True;
  FBgClearPaint.Style := TSkPaintStyle.Fill;
  FBgClearPaint.Color := $FF000000;

  FBubblePaint := TSkPaint.Create;
  FBubblePaint.AntiAlias := True;
  FBubblePaint.Style := TSkPaintStyle.Fill;

  FRingPaint := TSkPaint.Create;
  FRingPaint.AntiAlias := True;
  FRingPaint.Style := TSkPaintStyle.Stroke;
  FRingPaint.StrokeWidth := RING_WIDTH;
  FRingPaint.Color := $5AA8D8FF;

  FAtmoPaint := TSkPaint.Create;
  FAtmoPaint.AntiAlias := True;
  FAtmoPaint.Style := TSkPaintStyle.Stroke;
  FAtmoPaint.StrokeWidth := ATMO_RING_WIDTH;
  FAtmoPaint.Color := $6EA8D8FF;

  FPlanetaryRingPaint := TSkPaint.Create;
  FPlanetaryRingPaint.AntiAlias := True;
  FPlanetaryRingPaint.Style := TSkPaintStyle.Stroke;
  FPlanetaryRingPaint.StrokeWidth := 4.5;
  FPlanetaryRingPaint.StrokeCap := TSkStrokeCap.Round;
  FPlanetaryRingPaint.Color := $88CBD5E1;
  FPlanetaryRingPaint.PathEffect := TSkPathEffect.MakeDash([5.0, 9.0], 0);

  FHoverPlanetaryRingPaint := TSkPaint.Create;
  FHoverPlanetaryRingPaint.AntiAlias := True;
  FHoverPlanetaryRingPaint.Style := TSkPaintStyle.Stroke;
  FHoverPlanetaryRingPaint.StrokeWidth := 5.0;
  FHoverPlanetaryRingPaint.StrokeCap := TSkStrokeCap.Round;
  FHoverPlanetaryRingPaint.Color := $D0FFE066;
  FHoverPlanetaryRingPaint.PathEffect := TSkPathEffect.MakeDash([5.0, 9.0], 0);

  FBaryPaint := TSkPaint.Create;
  FBaryPaint.AntiAlias := True;
  FBaryPaint.Style := TSkPaintStyle.Stroke;
  FBaryPaint.StrokeWidth := 1.8;
  FBaryPaint.Color := $66BDC3C7;

  FStationIconPaint := TSkPaint.Create;
  FStationIconPaint.AntiAlias := True;
  FStationIconPaint.Style := TSkPaintStyle.Stroke;
  FStationIconPaint.StrokeWidth := 1.3;
  FStationIconPaint.Color := $B0CBD5E1;

  FPlannedStationIconPaint := TSkPaint.Create;
  FPlannedStationIconPaint.AntiAlias := True;
  FPlannedStationIconPaint.Style := TSkPaintStyle.Stroke;
  FPlannedStationIconPaint.StrokeWidth := 1.3;
  FPlannedStationIconPaint.Color := $E064748B; //$8064748B ?

  FLinePaint := TSkPaint.Create;
  FLinePaint.AntiAlias := True;
  FLinePaint.Style := TSkPaintStyle.Stroke;
  FLinePaint.StrokeWidth := 1.4;
  FLinePaint.Color := $5598A7BB;
  FLinePaint.PathEffect := TSkPathEffect.MakeDash([4.0, 4.0], 0);

  FBodyNamePaint := TSkPaint.Create;
  FBodyNamePaint.AntiAlias := True;
  FBodyNamePaint.Color := $FFCBD5E1;

  FTextPaint := TSkPaint.Create;
  FTextPaint.AntiAlias := True;
  FTextPaint.Color := $FFE6E6E6;


  FWarnTextPaint := TSkPaint.Create;
  FWarnTextPaint.AntiAlias := True;
  FWarnTextPaint.Color := $FFA00000;

  FLPadTextPaint := TSkPaint.Create;
  FLPadTextPaint.AntiAlias := True;
  FLPadTextPaint.Color := $FFE6E6E6;

  FPlannedTextPaint := TSkPaint.Create;
  FPlannedTextPaint.AntiAlias := True;
  FPlannedTextPaint.Color := $FF86EFAC;

  FSubTextPaint := TSkPaint.Create;
  FSubTextPaint.AntiAlias := True;
  FSubTextPaint.Color := $FF94A3B8;

  FHoverRingPaint := TSkPaint.Create;
  FHoverRingPaint.AntiAlias := True;
  FHoverRingPaint.Style := TSkPaintStyle.Stroke;
  FHoverRingPaint.Color := $D0FFE066;
  FHoverRingPaint.StrokeWidth := 2.0;

  FHoverConstrPaint := TSkPaint.Create;
  FHoverConstrPaint.AntiAlias := True;
  FHoverConstrPaint.Style := TSkPaintStyle.Stroke;
  FHoverConstrPaint.Color := $88FFE066;
  FHoverConstrPaint.StrokeWidth := 1.2;

  FFont := TSkFont.Create(TSkTypeface.MakeFromName('Segoe UI', TSkFontStyle.Normal), 11);
  FHighlightFont := TSkFont.Create(TSkTypeface.MakeFromName('Segoe UI', TSkFontStyle.Normal), 11);
  FItalicFont := TSkFont.Create(TSkTypeface.MakeFromName('Segoe UI', TSkFontStyle.Italic), 11);
  FNameFont := TSkFont.Create(TSkTypeface.MakeFromName('Segoe UI', TSkFontStyle.Normal), 10);
end;

procedure TSystemMapForm.DrawStationIcon(const ACanvas: ISkCanvas; AX, AY, ARadius: Single; const APaint: ISkPaint; cd: TConstructionDepot);
var
  LPathBuilder: ISkPathBuilder;
  LSlotW, LSlotH, LBaseY, R: Single;
  i: Integer;
  LAngle, LInnerRadius, LHalfSide: Single;
  ct: TConstructionType;

  procedure AddPolygon(ASides: Integer; APolyR, AStartAngleDeg: Single;
    ASpokeLen: Single = 0.0);
  var
    k: Integer;
    Ang, CosA, SinA: Single;
  begin
    for k := 0 to ASides do
    begin
      Ang := DegToRad(AStartAngleDeg + k * (360.0 / ASides));
      CosA := Cos(Ang);
      SinA := Sin(Ang);
      if k = 0 then
        LPathBuilder.MoveTo(AX + APolyR * CosA, AY + APolyR * SinA)
      else
        LPathBuilder.LineTo(AX + APolyR * CosA, AY + APolyR * SinA);

      if (ASpokeLen <> 0.0) and (k < ASides) then
      begin
        LPathBuilder.LineTo(AX + (APolyR + ASpokeLen) * CosA, AY + (APolyR + ASpokeLen) * SinA);
        LPathBuilder.MoveTo(AX + APolyR * CosA, AY + APolyR * SinA);
      end;
    end;
  end;


begin
  if cd = nil then Exit;

  ct := cd.GetConstrType;
  if ct = nil then Exit;

  R := ARadius;

  LPathBuilder := TSkPathBuilder.Create;
  if ct.Category = 'Starport' then
  begin

    if ct.StationType = 'Dodec' then
    begin
      AddPolygon(10, R, -90.0, 0);
      AddPolygon(5, R * 0.7, 90.0, 3);
    end
    else if ct.StationType = 'Orbis' then
    begin
      LPathBuilder.AddCircle(AX, AY, R);
      LPathBuilder.AddCircle(AX, AY, R * 0.75);
    end
    else if ct.StationType = 'Ocellus' then
    begin
      LPathBuilder.AddCircle(AX, AY, R);
      LPathBuilder.AddCircle(AX, AY, R * 0.45);
    end
    else if ct.StationType = 'Coriolis' then
    begin
      LHalfSide := R * 0.85;
      LPathBuilder.AddRect(TRectF.Create(
        AX - LHalfSide, AY - LHalfSide,
        AX + LHalfSide, AY + LHalfSide
      ));

      LInnerRadius := R * 0.75;
      for i := 0 to 3 do
      begin
        LAngle := (i * 90.0) * Pi / 180.0;
        if i = 0 then
          LPathBuilder.MoveTo(AX + LInnerRadius * Cos(LAngle), AY + LInnerRadius * Sin(LAngle))
        else
          LPathBuilder.LineTo(AX + LInnerRadius * Cos(LAngle), AY + LInnerRadius * Sin(LAngle));
      end;
    end
    else if ct.StationType = 'Asteroid Base' then
    begin
     LPathBuilder.AddCircle(AX, AY, R * 0.55);
     ACanvas.Save;
      ACanvas.Rotate(30.0, AX, AY);
      ACanvas.DrawOval(TRectF.Create(
        AX - R * 1.15, AY - R * 0.75,
        AX + R * 1.15, AY + R * 0.75
      ), APaint);
      ACanvas.Restore;
    end;

    LPathBuilder.Close;

    ACanvas.DrawPath(LPathBuilder.Detach, APaint);

    // the "mail" slot is common for all orbitals
    LSlotW := R * 0.75;
    LSlotH := R * 0.24;
    ACanvas.DrawRect(
      TRectF.Create(
        AX - LSlotW * 0.5, AY - LSlotH * 0.5,
        AX + LSlotW * 0.5, AY + LSlotH * 0.5
      ),
      APaint
    );
  end;

  if ct.Category = 'Outpost' then
  begin
    R := ARadius * 0.8;


    for i := 0 to 2 do
    begin
      LPathBuilder.AddRect(TRectF.Create(
        AX - R * (0.95 - i * 0.34), AY - R * 0.25,
        AX - R * (0.74 - i * 0.34), AY + R * 0.25
      ));
    end;

    LPathBuilder.MoveTo(AX + R * 0.15, AY - R * 0.25);
    LPathBuilder.LineTo(AX + R * 0.65, AY - R * 0.25);
    LPathBuilder.LineTo(AX + R * 0.65, AY + R * 0.85);
    LPathBuilder.LineTo(AX + R * 0.45, AY + R * 0.85);
    LPathBuilder.LineTo(AX + R * 0.15, AY + R * 0.50);
    LPathBuilder.Close;

    LPathBuilder.MoveTo(AX + R * 0.45, AY - R * 0.25);
    LPathBuilder.LineTo(AX + R * 0.45, AY - R * 0.85);
    LPathBuilder.MoveTo(AX + R * 0.30, AY - R * 0.85);
    LPathBuilder.LineTo(AX + R * 0.60, AY - R * 0.85);

    ACanvas.DrawPath(LPathBuilder.Detach, APaint);
  end;

  if ct.Category = 'Planetary Port' then
  begin
    LBaseY := AY + R * 0.55;
    // the "base"
    LPathBuilder.AddOval(TRectF.Create(
      AX - R * 1.1, LBaseY - R * 0.22,
      AX + R * 1.1, LBaseY + R * 0.22
    ));

    //the "towers"
    LPathBuilder.AddRect(TRectF.Create(
      AX - R * 0.65, LBaseY - R * 0.85,
      AX - R * 0.30, LBaseY
    ));
    LPathBuilder.AddRect(TRectF.Create(
      AX - R * 0.20, LBaseY - R * 1.30,
      AX + R * 0.20, LBaseY
    ));
    LPathBuilder.AddRect(TRectF.Create(
      AX + R * 0.30, LBaseY - R * 0.55,
      AX + R * 0.65, LBaseY
    ));

    ACanvas.DrawPath(LPathBuilder.Detach, APaint);
  end;

  if ct.Category = 'Settlement' then
  begin
    LBaseY := AY + R * 0.65;

    for i := 0 to 5 do
      LPathBuilder.AddRect(TRectF.Create(
        AX - R * (0.95 - i * 0.34), LBaseY - 0.5,
        AX - R * (0.83 - i * 0.34), LBaseY + 0.5
      ));

    LPathBuilder.AddRect(TRectF.Create(
      AX - R * 0.65, LBaseY - R * 0.68,
      AX - R * 0.05, LBaseY - 1
    ));
    LPathBuilder.AddRect(TRectF.Create(
      AX - R * 0.05, LBaseY - R * 0.38,
      AX + R * 0.55, LBaseY - 1
    ));

    //the "dish"
    LPathBuilder.AddArc(
      TRectF.Create(
        AX - R * 0.66, LBaseY - R * 1.48 - 3.0,
        AX - R * 0.04, LBaseY - R * 0.82 - 3.0
      ),
      55.0, 150.0
    );
    LPathBuilder.MoveTo(AX - R * 0.48, LBaseY - R * 0.68);
    LPathBuilder.LineTo(AX - R * 0.48, LBaseY - R * 0.90 - 3.0);

    ACanvas.DrawPath(LPathBuilder.Detach, APaint);
  end;


end;


procedure TSystemMapForm.DrawBubble(const ACanvas: ISkCanvas; AX, AY, ARadius: Single;
  AAlpha: Byte; ABaseColor: TAlphaColor; AFlat: Boolean);
var
  LightCenter: TPointF;
  Colors: TArray<TAlphaColor>;
  Positions: TArray<Single>;
  C1, C2, C3: TAlphaColor;
  RGB: Cardinal;
begin
  if (AAlpha < 5) or (ARadius <= 0.0) then Exit;

  RGB := ABaseColor and $00FFFFFF;

  if AFlat then
  begin
    FBubblePaint.Shader := nil;
    FBubblePaint.Color := (Byte(Round(AAlpha * 0.85)) shl 24) or RGB;
    ACanvas.DrawCircle(AX, AY, ARadius, FBubblePaint);
    Exit;
  end;

  LightCenter := TPointF.Create(AX - ARadius * 0.3, AY - ARadius * 0.3);

  C1 := (Byte(Round(AAlpha * 0.45)) shl 24) or RGB;
  C2 := (Byte(Round(AAlpha * 0.15)) shl 24) or RGB;
  C3 := (Byte(Round(AAlpha * 0.65)) shl 24) or RGB;

  Colors := [C1, C2, C3];
  Positions := [0.0, 0.72, 1.0];

  FBubblePaint.Color := $FF000000;
  FBubblePaint.Shader := TSkShader.MakeGradientRadial(
    LightCenter,
    ARadius * 1.15,
    Colors,
    Positions,
    TSkTileMode.Clamp
  );

  ACanvas.DrawCircle(AX, AY, ARadius, FBubblePaint);
end;

procedure TSystemMapForm.UpdateLabelColor(ALabel: TLabel);
begin
  if PBoolean(ALabel.Tag)^ then
    ALabel.Font.Color := clWhite
  else
    ALabel.Font.Color := clGray;
end;

procedure TSystemMapForm.ToggleLabelOpt(ALabel: TLabel);
begin
  PBoolean(ALabel.Tag)^ := not PBoolean(ALabel.Tag)^;
  UpdateLabelColor(ALabel);
  if ALabel.Hint <> '' then
  begin
    Opts.Flags[ALabel.Hint] := PBoolean(ALabel.Tag)^;
    Opts.Save;
  end;
end;

procedure TSystemMapForm.RenderFlagClick(Sender: TObject);
begin
  ToggleLabelOpt(TLabel(Sender));
  UpdateMap;
end;

procedure TSystemMapForm.FilterFlagClick(Sender: TObject);
begin
  ToggleLabelOpt(TLabel(Sender));
  UpdateMap;
end;

procedure TSystemMapForm.BindFlag(var AFlag: Boolean; ALabel: TLabel; ADefault: Boolean;
  AOptName: string; const ARenderOnly: Boolean = True);
var v,opt: string;
begin
  ALabel.OnClick := nil;
  AFlag := ADefault;
  opt := '';
  if AOptName <> '' then
  begin
    opt := 'SystemMap.' + AOptName;
    if Owner = Application then //standalone map has separate opts
      opt := opt + '2';
    v := Opts.Val[opt];
    if v <> '' then
      AFlag := (v = '1');
  end;
  ALabel.Tag := NativeInt(@AFlag);
  ALabel.Hint := opt;

  UpdateLabelColor(ALabel);
  if ARenderOnly then
    ALabel.OnClick := RenderFlagClick
  else
    ALabel.OnClick := FilterFlagClick;
end;

procedure TSystemMapForm.SystemModified(Sender: TObject);
begin
  if Owner is TSystemInfoForm then
    TSystemInfoForm(Owner).UpdateView  //UpdateMap done inside
  else
    UpdateMap;
end;

procedure TSystemMapForm.FormClose(Sender: TObject; var Action: TCloseAction);
begin
  SaveWindowOpts(self,'SystemMap');
end;

procedure TSystemMapForm.FormCreate(Sender: TObject);
begin
  FSysActions := TSysActions.Create(self);
  FSysActions.OnSystemModified := SystemModified;
  PaintBox.PopupMenu := FSysActions.PopupMenu2;
  FHorzScrollBar := HorzScrollBar;
  FVertScrollBar := VertScrollBar;

  FFreeSlotProxy := TConstrSlot.Create;
  FRows := TObjectList<TSystemRow>.Create(True);
  FAllNodes := TList<TProjBodyNode>.Create;
  FHoveredNode := nil;
  FHoveredConstrIdx := -1;
  FHoveredRingIdx := -1;
  FZoom := 1.0;
  FLastScale := 1.0;
  FLastOffX := 0.0;
  FAutoScale := False;
  FAutoCenter := False;
  FShowIDs := False;
  FMinWidth := MenuPanel.Width;
  FMinHeight := 250; //for large tooltips

  BindFlag(FShowConstructions, ShowConstructionsLabel, True, 'Constructions');
  BindFlag(FNonDockable, NonDockableLabel, True, 'NonDockable');
  BindFlag(FFreeSlots, FreeSlotsLabel, True, 'FreeSlots');

  BindFlag(FShowIcons, ShowIconsLabel, True, 'ShowIcons');
  BindFlag(FCompactNames, CompactNamesLabel, True,'CompactNames');
  BindFlag(FCompactTypes, CompactTypesLabel, True,'CompactTypes');
  BindFlag(FShowPads, LandPadsLabel, False,'ShowPads');
  BindFlag(FSingleLine, SingleLineLabel, False, 'SingleLine');
  BindFlag(FRangeLines, RangeLinesLabel, True, 'RangeLines');


  MenuPanel.Width := MenuLabel.Left + MenuLabel.Width + 4;

  CreatePaintTools;

  ShowInTaskBar := Opts.Flags['ShowInTaskbar'];
  ApplyWindowOpts(self, 'SystemMap', false);
end;

procedure TSystemMapForm.FormDestroy(Sender: TObject);
begin
  FAllNodes.Free;
  FRows.Free;
end;

procedure TSystemMapForm.FormShow(Sender: TObject);
begin
  ReApplyWindowStyles(self);
  ApplyWindowOpts(self, 'SystemMap', true);
end;

procedure TSystemMapForm.PaintBoxClick(Sender: TObject);
begin
  ;
end;

procedure TSystemMapForm.PaintBoxMouseDown(Sender: TObject;
  Button: TMouseButton; Shift: TShiftState; X, Y: Integer);
begin
  FStartPos := Mouse.CursorPos;
  FScrollPos := TPoint.Create(FHorzScrollBar.Position,FVertScrollBar.Position);
  FMouseScroll := False;
end;

procedure TSystemMapForm.PaintBoxMouseLeave(Sender: TObject);
begin
{
  if (FHoveredNode <> nil) or (FHoveredConstrIdx <> -1) or (FHoveredRingIdx <> -1) then
  begin
    FHoveredNode := nil;
    FHoveredConstrIdx := -1;
    FHoveredRingIdx := -1;
    PaintBox.Cursor := crDefault;
    PaintBox.Redraw;
  end;
}
end;

procedure TSystemMapForm.PaintBoxMouseMove(Sender: TObject;
  Shift: TShiftState; X, Y: Integer);
var
  LX, LY, HitR: Single;
  Node, NewNode: TProjBodyNode;
  c, r, NewConstrIdx, NewRingIdx: Integer;
  pt: TPoint;
begin
  if (ssLeft in Shift) and (FStartPos.X <> -1) then
  begin
    pt := Mouse.CursorPos;
    if (Abs(pt.X-FStartPos.X) > 5) or (Abs(pt.Y-FStartPos.Y) > 5) then
    begin
      FHorzScrollBar.Position := FScrollPos.X - (pt.X - FStartPos.X);
      FVertScrollBar.Position := FScrollPos.Y - (pt.Y - FStartPos.Y);
      FMouseScroll := True;
      Exit;
    end;
  end;


  if (FAllNodes.Count = 0) or (FLastScale <= 0.0) then Exit;

  LX := (X - FLastOffX) / FLastScale;
  LY := (Y - CANVAS_MARGIN) / FLastScale;

  NewNode := nil;
  NewConstrIdx := -1;
  NewRingIdx := -1;
  FSelectedObj := nil;

  // check construction hit boxes
  for Node in FAllNodes do
  begin
    for c := 0 to High(Node.Constructions) do
      if Node.Constructions[c].SubText <> '!' then
      if Node.Constructions[c].Bounds.Contains(TPointF.Create(LX, LY)) then
      begin
        NewNode := Node;
        NewConstrIdx := c;
        if Node.Constructions[c].Depot <> nil then
          FSelectedObj := Node.Constructions[c].Depot
        else
        begin
          FFreeSlotProxy.Body := Node.Body;
          FFreeSlotProxy.IsOrbital := Node.Constructions[c].IsOrbital;
          FSelectedObj := FFreeSlotProxy;
        end;
        Break;
      end;
    if NewConstrIdx <> -1 then Break;
  end;

  // check planetary rings
  if NewNode = nil then
    for Node in FAllNodes do
    begin
      for r := 0 to High(Node.Rings) do
        if Node.Rings[r].Bounds.Contains(TPointF.Create(LX, LY)) then
        begin
          NewNode := Node;
          NewRingIdx := r;
          FSelectedObj := Node.Body;
          Break;
        end;
      if NewRingIdx <> -1 then Break;
    end;

  // check bodies
  if NewNode = nil then
    for Node in FAllNodes do
    begin
      if Node.IsBarycenter or (Node.Body = nil) then Continue;
      HitR := Max(10.0, Node.Radius + 4.0);
      if Sqr(LX - Node.X) + Sqr(LY - Node.Y) <= Sqr(HitR) then
      begin
        NewNode := Node;
        FSelectedObj := Node.Body;
        Break;
      end;
    end;

  if (NewNode <> FHoveredNode) or (NewConstrIdx <> FHoveredConstrIdx) or (NewRingIdx <> FHoveredRingIdx) then
  begin
    FHoveredNode := NewNode;
    FHoveredConstrIdx := NewConstrIdx;
    FHoveredRingIdx := NewRingIdx;
    if FHoveredNode <> nil then
      PaintBox.Cursor := crHandPoint
    else
      PaintBox.Cursor := crDefault;
    PaintBox.Redraw;
  end;

  FSysActions.SelectedObj := FSelectedObj;
end;

procedure TSystemMapForm.PaintBoxMouseUp(Sender: TObject; Button: TMouseButton;
  Shift: TShiftState; X, Y: Integer);
begin
  FStartPos.X := -1;
//  if not FMouseScroll then
//    ;
  FMouseScroll := False;
end;

procedure TSystemMapForm.MenuLabelClick(Sender: TObject);
begin
  MenuLabel.Tag := 1 - MenuLabel.Tag;
  if MenuLabel.Tag = 1 then
    MenuPanel.Width := HideMenuLabel.Left + HideMenuLabel.Width + 4
  else
    MenuPanel.Width := MenuLabel.Left + MenuLabel.Width + 4;
end;

procedure TSystemMapForm.MoveControls(NewParent: TWinControl);
var parentsb: TWinControl;
begin
  //todo: switch to TFrame so none of this is needed
  PaintBox.Parent := NewParent;
  MenuPanel.Parent := NewParent;
  parentsb := NewParent;
  if (parentsb <> nil) and not (parentsb is TScrollBox) then
    parentsb := NewParent.Parent;
  if (parentsb <> nil) and (parentsb is TScrollBox) then
  begin
    FHorzScrollBar := TScrollBox(parentsb).HorzScrollBar;
    FVertScrollBar := TScrollBox(parentsb).VertScrollBar;
  end;
end;

procedure TSystemMapForm.UpdateMap;
begin
  FCurrentSys.UpdateConstructions;
  FCurrentSys.ResolveConstructions;

  BuildLogicalTree(FCurrentSys);
  RecordScene;

  if not FAutoScale then
  begin
    PaintBox.Width := Max(FMinWidth,Trunc((FLayoutW + 2 * CANVAS_MARGIN) * FZoom));
    PaintBox.Height := Max(FMinHeight,Trunc((FLayoutH + 2 * CANVAS_MARGIN) * FZoom));
  end;

  if Assigned(FOnLayoutChanged) then
    FOnLayoutChanged(Self);
  PaintBox.Redraw;
end;

procedure TSystemMapForm.ZoomTrackbarChange(Sender: TObject);
begin
  Zoom := 0.25 * ZoomTrackBar.Position;
end;

procedure TSystemMapForm.SetSystem(ASys: TStarSystem);
begin
  FCurrentSys := ASys;
  FSysActions.SetSystem(ASys);
  Caption := ASys.StarSystem;
  UpdateMap;
end;

procedure TSystemMapForm.ShowSystem(ASys: TStarSystem);
begin
  SetSystem(ASys);
  if WindowState = wsMinimized then
    WindowState := wsNormal;
  Show;
  BringToFront;
end;

procedure TSystemMapForm.DrawHoverOverlay(const ACanvas: ISkCanvas);
var
  RingR: Single;
  ArcRect: TRectF;
begin
  if FHoveredNode = nil then Exit;

  if FHoveredConstrIdx <> -1 then
    ACanvas.DrawRoundRect(FHoveredNode.Constructions[FHoveredConstrIdx].Bounds, 3.0, 3.0, FHoverConstrPaint)
  else if FHoveredRingIdx <> -1 then
  begin
    RingR := FHoveredNode.Radius + 4.0 + (FHoveredRingIdx + 1) * 6.5;
    ArcRect := TRectF.Create(
      FHoveredNode.X - RingR,
      FHoveredNode.Y - RingR,
      FHoveredNode.X + RingR,
      FHoveredNode.Y + RingR
    );
    ACanvas.DrawArc(ArcRect, -45.0, 90.0, False, FHoverPlanetaryRingPaint);
  end
  else
    ACanvas.DrawCircle(FHoveredNode.X, FHoveredNode.Y, FHoveredNode.Radius + 4.5, FHoverRingPaint);
end;

procedure TSystemMapForm.DrawTooltip(const ACanvas: ISkCanvas; const ADest: TRectF);
const
  PAD_X = 10.0;
  PAD_Y = 8.0;
  LINE_HEIGHT = 17.0;
var
  InfoLines: TArray<string>;
  LineIdx: Integer;
  MaxW, LineW, BoxW, BoxH, BoxX, BoxY, TextY, AnchorX, AnchorY: Single;
  BoxRect: TRectF;
  HudFont: ISkFont;
  TextPaint, BgPaint, BorderPaint: ISkPaint;
  b: TSystemBody;
  cd: TConstructionDepot;
  m: TMarket;
  lineTxt, s, fac: string;

  procedure AddLine(const AText: string);
  begin
    if AText = '' then Exit;
    InfoLines := InfoLines + [AText];
  end;

  procedure CommitLine;
  begin
    AddLine(lineTxt);
    lineTxt := '';
  end;

  procedure AddData(title, txt: string; const commitf: Boolean = False);
  var s: string;
  begin
    if txt = '' then Exit;
    s := '';
    if txt = 'x' then
      s := title
    else
    begin
      s := title;
      if (title <> '') and (title <> '!') then s := s + ': ';
      s := s + txt;
    end;
    lineTxt := lineTxt + s + '  ';
    if commitf then
      CommitLine;
  end;

  function FormatFloat(v: Extended): string;
  begin
    Result := Format('%.2n', [v]);
  end;

begin
  if FHoveredNode = nil then Exit;

  InfoLines := nil;

  if FHoveredConstrIdx <> -1 then
  begin
    cd := FHoveredNode.Constructions[FHoveredConstrIdx].Depot;
    if cd = nil then Exit;

    lineTxt := '';
    if cd.Planned then
      AddLine('!(planned constr.)')
    else
      AddLine(cd.CurStationName);
    AddLine(cd.GetTypeName_full);

    fac := cd.Faction;
    m := cd.GetLinkedMarket;
    if m <> nil then
    begin
      AddLine(m.MarketEconomies);
      fac := m.Faction;
    end;
    AddLine(fac);
    if cd.GetConstrType <> nil then
      AddLine(cd.GetConstrType.RawStats_nice);
    AddData('Facilities',cd.Services_short2,True);

    AnchorX := FLastOffX + FHoveredNode.Constructions[FHoveredConstrIdx].Bounds.Right * FLastScale;
    AnchorY := CANVAS_MARGIN + FHoveredNode.Constructions[FHoveredConstrIdx].Bounds.Top * FLastScale;
  end
  else if FHoveredRingIdx <> -1 then
  begin
    b := FHoveredNode.Rings[FHoveredRingIdx].RingBody;
    if b = nil then Exit;

    AddLine(b.BodyName);
    AddLine(b.BodyType);

    AnchorX := FLastOffX + FHoveredNode.Rings[FHoveredRingIdx].Bounds.Right * FLastScale;
    AnchorY := CANVAS_MARGIN + ((FHoveredNode.Rings[FHoveredRingIdx].Bounds.Top +
                          FHoveredNode.Rings[FHoveredRingIdx].Bounds.Bottom) * 0.5) * FLastScale;
  end
  else
  begin
    b := FHoveredNode.Body;
    if b = nil then Exit;

    lineTxt := '';
    AddLine(b.BodyName);
    AddData('',b.BodyType);
    AddData('',IfThen(b.Landable,'Landable','Non-landable'));
    CommitLine;

    AddLine('Dist. from arrival (Ls): ' + Format('%.0n', [b.DistanceFromArrivalLS * 1.0]));
    if b.SurfaceGravity > 0 then
      AddData('Gravity', FormatFloat(b.SurfaceGravity));
    if b.Radius > 0 then
      AddData('Radius', FormatFloat(b.Radius));
    CommitLine;
    if b.Atmosphere <> '' then
      AddLine('Atmosphere: ' + b.Atmosphere);

    AddData('Econ.',b.Economies_nice,True);
    s := '';
    if b.BiologicalSignals > 0 then s := s + 'Bio: ' + IntToStr(b.BiologicalSignals) + '; ';
    if b.GeologicalSignals > 0 then s := s + 'Geo: ' + IntToStr(b.GeologicalSignals) + '; ';
    if b.HumanSignals > 0 then s := s + 'Hum: ' + IntToStr(b.HumanSignals) + '; ';
    if b.OtherSignals > 0 then s := s + 'Oth: ' + IntToStr(b.OtherSignals) + '; ';
    AddData('Signals',s,True);

    if b.IsMoon and (Abs(b.OrbitalInclination) > 0.1) then
      AddData('Orb. Incl.',FormatFloat(b.OrbitalInclination),True);

    if b.Volcanism <> '' then
      AddData('Volcanism',b.Volcanism);
    AddData('Terraform.',IfThen(b.Terraformable,'x',''));
    CommitLine;

    AddData('Tidal Lock',IfThen(b.TidalLock,'x',''));
    if b.TidalLock then
      AddData('Axial Tilt',FormatFloat(b.AxialTilt * 180/System.Pi),True);
    CommitLine;


    AddData('!',b.Comment,True);

    AnchorX := FLastOffX + (FHoveredNode.X + FHoveredNode.Radius) * FLastScale;
    AnchorY := CANVAS_MARGIN + FHoveredNode.Y * FLastScale;
  end;

  if Length(InfoLines) = 0 then Exit;

  HudFont := TSkFont.Create(TSkTypeface.MakeFromName('Segoe UI', TSkFontStyle.Normal), 12);

  MaxW := 0.0;
  for LineIdx := 0 to High(InfoLines) do
  begin
    s := InfoLines[LineIdx];
    if s.StartsWith('!') then
    begin
      s := Copy(s, 2);
      HudFont.SkewX := -0.20;
    end
    else
      HudFont.SkewX := 0.0;

    LineW := HudFont.MeasureText(s);
    if LineW > MaxW then
      MaxW := LineW;
  end;
  HudFont.SkewX := 0.0;

  BoxW := MaxW + (PAD_X * 2.0);
  BoxH := (Length(InfoLines) * LINE_HEIGHT) + (PAD_Y * 2.0) - 3.0;

  BoxX := AnchorX + 11.0;
  BoxY := AnchorY + 12.0;

  if BoxX + BoxW > ADest.Width - 10.0 then
    BoxX := Max(2, ADest.Width - BoxW - 10.0);
  if BoxY + BoxH > ADest.Height - 10.0 then
    BoxY := Max(ADest.Height - BoxH - 2, AnchorY - BoxH - 12.0);

  BoxRect := TRectF.Create(BoxX, BoxY, BoxX + BoxW, BoxY + BoxH);

  BgPaint := TSkPaint.Create;
  BgPaint.AntiAlias := True;
  BgPaint.Style := TSkPaintStyle.Fill;
  BgPaint.Color := $FF0C1326;

  BorderPaint := TSkPaint.Create;
  BorderPaint.AntiAlias := True;
  BorderPaint.Style := TSkPaintStyle.Stroke;
  BorderPaint.StrokeWidth := 1.0;
  BorderPaint.Color := $8850B8FF;

  ACanvas.DrawRoundRect(BoxRect, 3.0, 3.0, BgPaint);
  ACanvas.DrawRoundRect(BoxRect, 3.0, 3.0, BorderPaint);

  TextPaint := TSkPaint.Create;
  TextPaint.AntiAlias := True;

  for LineIdx := 0 to High(InfoLines) do
  begin
    s := InfoLines[LineIdx];
    if s.StartsWith('!') then
    begin
      s := Copy(s, 2);
      TextPaint.Color := $FF86EFAC;
      HudFont.SkewX := -0.20;
    end
    else if LineIdx = 0 then
    begin
      TextPaint.Color := $D0FFE066;
      HudFont.SkewX := 0.0;
    end
    else
    begin
      TextPaint.Color := $E0C8E0F8;
      HudFont.SkewX := 0.0;
    end;
    TextY := BoxY + PAD_Y + 11.0 + (LineIdx * LINE_HEIGHT);
    ACanvas.DrawSimpleText(s, BoxX + PAD_X, TextY, HudFont, TextPaint);
  end;
end;

procedure TSystemMapForm.CopyToClipboard;
var
  W, H: Integer;
  Surface: ISkSurface;
  Bmp: TBitmap;
begin
  if (FScenePicture = nil) or (FLayoutW <= 0) or (FLayoutH <= 0) then Exit;

  W := Trunc((FLayoutW + 2 * CANVAS_MARGIN) * FZoom);
  H := Trunc((FLayoutH + 2 * CANVAS_MARGIN) * FZoom);

  Surface := TSkSurface.MakeRaster(W, H);
  Surface.Canvas.Clear($FF000000);
  Surface.Canvas.Translate(CANVAS_MARGIN * FZoom, CANVAS_MARGIN * FZoom);
  Surface.Canvas.Scale(FZoom, FZoom);
  Surface.Canvas.DrawPicture(FScenePicture);

  Bmp := SkImageToBitmap(Surface.MakeImageSnapshot);
  try
    Clipboard.Assign(Bmp);
  finally
    Bmp.Free;
  end;
end;

procedure TSystemMapForm.SetZoom(AZoom: Single);
begin
  //FAutoScale := False;
  FZoom := AZoom;
  FZoom := Max(FZoom,0.10);
  FZoom := Min(FZoom,4.00);
  UpdateMap;
end;

procedure TSystemMapForm.PaintBoxDraw(ASender: TObject;
  const ACanvas: ISkCanvas; const ADest: TRectF; const AOpacity: Single);
var
  S, OffX: Single;
  LExtRect: TRectF;
begin
{
  LExtRect := RectF(
    ADest.Left,
    ADest.Top,
    ADest.Right + EXTRA_CANVAS_PAD,
    ADest.Bottom + EXTRA_CANVAS_PAD
  );
}

  ACanvas.Clear($FF000000);
  if (FScenePicture = nil) or (FLayoutW <= 0) or (FLayoutH <= 0) then Exit;

  S := 1.0;
  OffX := CANVAS_MARGIN;

  if FAutoScale then
    S := Min(1.0, Min((ADest.Width - 2 * CANVAS_MARGIN) / FLayoutW,
                    (ADest.Height - 2 * CANVAS_MARGIN) / FLayoutH))
  else
    S := FZoom;

  if FAutoCenter then
    OffX := (ADest.Width - FLayoutW * S) * 0.5;

  S := Max(S, 0.05);

  FLastScale := S;
  FLastOffX := OffX;

  ACanvas.Save;
  ACanvas.Translate(OffX, CANVAS_MARGIN);
  if S <> 1.0 then
    ACanvas.Scale(S, S);

  // Playback pre-recorded vector scene and add hover overlay
  ACanvas.DrawPicture(FScenePicture);
  DrawHoverOverlay(ACanvas);

  ACanvas.Restore;

  DrawTooltip(ACanvas, ADest);
end;

end.

