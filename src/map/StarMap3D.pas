unit StarMap3D;

interface

uses
  Winapi.Windows, Winapi.Messages, System.SysUtils, System.Variants, System.Classes, Vcl.Graphics,
  Vcl.Controls, Vcl.Forms, Vcl.Dialogs, System.Types, System.Math, System.UITypes,
  System.Generics.Collections, System.Generics.Defaults, System.Diagnostics,
  System.Skia, Vcl.Skia, DataTypes, DataSource, Vcl.StdCtrls, Vcl.ExtCtrls, Vcl.ComCtrls,
  Vcl.CheckLst, System.StrUtils, Vcl.Menus;


{
  I'm a 3D-blind person, so this layout tries to "fix" what in-game galaxy map makes hard for me,
     and is more or less like this:
  - no grid and XZ drop lines
  - instead, a XYZ sphere or XZ disc, and Y-cue lines are present
  - field of view depends on the sphere size, not fixed 300-ish Ly bubble as for in-game map
  - the map supposed to be used in "sway" mode to make perspective more obvious
  - various bubbles help with both system identification and quick comparison
  - route presentation (and soon planning too) as in my 2D map
  - selectable system clusters (task groups/territories) as in my 2D map, but with different approach

  2D map stays my main workplace (though GDI is much slower than Skia-driven code)

  Most Skia calls prepared by AI, saving me dozens of hours for research...
}


const
  FOCAL_LENGTH = 650.0; // fixed field of view, ~65 degrees
  BASE_INTERVAL = 16; //ms for animation, ~60 FPS is max for Win timers anyway

type
  TSpriteType = (stHollowCircle,stCircle,stGlowCircle,stHollowStar,stStar,stGlowStar);

  TProjectedSys = record
    SysIndex: Integer;
    SX, SY: Single;
    Z: Single;          // camera Z depth (for sorting and clicking)
    Radius: Single;
    InRange: Integer;   // is system within sphere radius? double radius?
    class function Create(ASysIndex: Integer; ASX, ASY, AZ, ARadius: Single; AInRange: Integer): TProjectedSys; static; inline;
  end;

  TSysViewData = record
    Visible: Boolean;
    Highlighted: Boolean;
    NormPopulation: Integer;
    Score: Integer;
    NormScore: Integer;
    NormPopInc: Integer;
    MiningValue: Integer;
    Bodies: Integer;
    Biologicals: Integer;
  end;

  //todo: move this to DataSource
  TGroupBounds = class
    MinX, MaxX: Single;
    MinY, MaxY: Single;
    MinZ, MaxZ: Single;
    Count: Integer;
    CenterX: Single;
    CenterY: Single;
    CenterZ: Single;
    MaxSpan: Single;
    procedure UpdateBounds;
  end;

  // screen-space box of a territory sign, filled by DrawTerritories each frame
  // used for clicking too
  TTerritoryBox = record
    Name: string;
    X, Y: Single;          // sign center
    HalfW, HalfH: Single;  // half size of the text box
    Alpha: Byte;           // sign alpha, reused for the link line
  end;

  TStarMap3DForm = class(TForm)
    CtrlPanel: TPanel;
    Label1: TLabel;
    Label2: TLabel;
    Label3: TLabel;
    DimLabel: TLabel;
    SkPaintBox: TSkPaintBox;
    FilterEdit: TEdit;
    DimCheck: TCheckBox;
    AnimateTimer: TTimer;
    AnimateSpeedBar: TTrackBar;
    Label5: TLabel;
    HidePanelLabel: TLabel;
    Panel1: TPanel;
    ShowPanelLabel: TLabel;
    AnimateLabel: TLabel;
    AnimateCheck: TCheckBox;
    YCuesLabel: TLabel;
    YCuesCheck: TCheckBox;
    BkgLabel: TLabel;
    BkgCheck: TCheckBox;
    AllLabelsCheck: TCheckBox;
    AllLabelsLabel: TLabel;
    Button1: TButton;
    RemoveFilterLabel: TLabel;
    SwayCheck: TCheckBox;
    SwayLabel: TLabel;
    EditTimer: TTimer;
    SearchEdit: TEdit;
    SuggestList: TListBox;
    SphereCheck: TCheckBox;
    SphereLabel: TLabel;
    ViewportLabel: TLabel;
    RenderInfoCheck: TCheckBox;
    ColoniesCheck: TCheckBox;
    Label6: TLabel;
    Label7: TLabel;
    OtherInhabCheck: TCheckBox;
    UnclaimedCheck: TCheckBox;
    Label8: TLabel;
    CurSysCheck: TCheckBox;
    Label4: TLabel;
    RouteCheck: TCheckBox;
    Label9: TLabel;
    Label10: TLabel;
    TerritoriesCheck: TCheckBox;
    TaskGroupCombo: TComboBox;
    Label11: TLabel;
    Label12: TLabel;
    PopBubblesCheck: TCheckBox;
    ScoreBubblesCheck: TCheckBox;
    Label13: TLabel;
    Label14: TLabel;
    MineBubblesCheck: TCheckBox;
    Label15: TLabel;
    BodiesBubblesCheck: TCheckBox;
    Label16: TLabel;
    BioBubblesCheck: TCheckBox;
    Label17: TLabel;
    FullInfoCheck: TCheckBox;
    PlaneDiscCheck: TCheckBox;
    Label18: TLabel;
    procedure SkPaintBoxDraw(ASender: TObject; const ACanvas: ISkCanvas;
      const ADest: TRectF; const AOpacity: Single);
    procedure FormCreate(Sender: TObject);
    procedure SkPaintBoxMouseMove(Sender: TObject; Shift: TShiftState; X,
      Y: Integer);
    procedure SkPaintBoxMouseDown(Sender: TObject; Button: TMouseButton;
      Shift: TShiftState; X, Y: Integer);
    procedure FormMouseWheel(Sender: TObject; Shift: TShiftState;
      WheelDelta: Integer; MousePos: TPoint; var Handled: Boolean);
    procedure SkPaintBoxDblClick(Sender: TObject);
    procedure FormKeyPress(Sender: TObject; var Key: Char);
    procedure FormShow(Sender: TObject);
    procedure SearchEditKeyUp(Sender: TObject; var Key: Word;
      Shift: TShiftState);
    procedure FormKeyDown(Sender: TObject; var Key: Word; Shift: TShiftState);
    procedure FilterEditKeyUp(Sender: TObject; var Key: Word;
      Shift: TShiftState);
    procedure AnimateTimerTimer(Sender: TObject);
    procedure SkPaintBoxMouseUp(Sender: TObject; Button: TMouseButton;
      Shift: TShiftState; X, Y: Integer);
    procedure HidePanelLabelClick(Sender: TObject);
    procedure ShowPanelLabelClick(Sender: TObject);
    procedure DimLabelClick(Sender: TObject);
    procedure AnimateCheckClick(Sender: TObject);
    procedure Button1Click(Sender: TObject);
    procedure RemoveFilterLabelClick(Sender: TObject);
    procedure SwayCheckClick(Sender: TObject);
    procedure EditTimerTimer(Sender: TObject);
    procedure SearchEditChange(Sender: TObject);
    procedure SuggestListClick(Sender: TObject);
    procedure SearchEditExit(Sender: TObject);
    procedure SuggestListExit(Sender: TObject);
    procedure CtrlPanelMouseLeave(Sender: TObject);
    procedure TaskGroupComboChange(Sender: TObject);
    procedure CtrlPanelDblClick(Sender: TObject);
    procedure AnimateSpeedBarChange(Sender: TObject);
    procedure FormClose(Sender: TObject; var Action: TCloseAction);
  private
    FSystems: TSystemList;
    FSysFlags: TArray<TSysViewData>;
    FHideUnmatched: Boolean;
    FProjected: TArray<TProjectedSys>;
    FProjectedCount: Integer;
    FDepthComparer: IComparer<TProjectedSys>;
    FCenterX, FCenterY, FCenterZ: Single;
    FAngleX, FAngleY, FStartAngleY: Single;
    FRotateVector: Single;
    FCameraDist: Single;
    FLastMouse: TPoint;
    FHoveredSys: Integer;
    FHoveredGroup: string;
    FActiveGroup: string;
    FSelectedSys: Integer;
    FLockedSys: Integer;
    SPHERE_RADIUS: Single;
    FLockForwardY: Boolean;
    FStarSprite: ISkImage;
    FHollowStarSprite: ISkImage;
    FSpritePaint: ISkPaint;
    FFilterActive: Boolean;
    FAnimate: Boolean;
    FDragging: Integer;
    FYCues: Boolean;
    FUseBkg: Boolean;
    FDimNoHide: Boolean;
    FFullInfoSearch: Boolean;
    FAllLabels: Boolean;
    FSway: Boolean;
    FRenderInfo: Boolean;
    FShowSphere: Boolean;
    FShowPlaneDisc: Boolean;
    FShowColonies: Boolean;
    FOtherInhab: Boolean;
    FUnclaimed: Boolean;
    FCurSysMarker: Boolean;
    FShowRoute: Boolean;
    FShowTerritories: Boolean;
    FPopBubbles: Boolean;
    FScoreBubbles: Boolean;
    FMineBubbles: Boolean;
    FBodiesBubbles: Boolean;
    FBioBubbles: Boolean;

    FWatchA: array[0..9] of Double;
    FWatchAIdx: Integer;
    FWatchACnt: Integer;

    LPaint, LBasePaint, LHollowPaint, LGlowPaint, LTextPaint, LSubTextPaint: ISkPaint;
    LSpherePaint, LHoverRingPaint, LGoldUnderlinePaint, LAxisPaint: ISkPaint;
    LFont, LAxisFont, LEmojiFont: ISkFont;
    LLineUpPaint, LLineDownPaint: ISkPaint;
    LCurSysPaint,LRoutePaint,LEmojiPaint: ISkPaint;
    LTerritoryFont: ISkFont;
    LTerritoryPaint, LTerritoryLinkPaint: ISkPaint;
    LBubblePaint, LDiscPaint: ISkPaint;
    LRichParaStyle: ISkParagraphStyle;
    LRichTextStyle: ISkTextStyle;


    FBgImage, FBgScaled: ISkImage;
    FBgW,FBgH: Integer;
    FTerritories: TObjectDictionary<string, TGroupBounds>;
    FTerrBoxes: array of TTerritoryBox;
    FTerrBoxCount: Integer;

    procedure ApplyFilter(const Redraw: Boolean = true);
    procedure CreatePaintTools;
    procedure MakeStarSprite;
    procedure CalculateTaskGroupBounds;
    function SystemMatchesFilter(fsarr: TStringDynArray; const sys: TStarSystem): Boolean;
    procedure ExportToSVG(const AFileName: string);
    procedure RenderScene(const ACanvas: ISkCanvas; const ADest: TRectF);
    procedure UpdateSystemNames;
    procedure RenderFlagClick(Sender: TObject);
    procedure FilterFlagClick(Sender: TObject);
    procedure BindFlag(var AFlag: Boolean; ACheckBox: TCheckBox; ADefault: Boolean;
      AOptName: string; const ARenderOnly: Boolean = True);
    procedure ToggleCheckBox(ACheckBox: TCheckBox);
    procedure ApplySystemSearch;
  public
    { Public declarations }
    procedure SelectSystem(ASys: TStarSystem);
    procedure SetCenter(X,Y,Z: Single);
    procedure FitSphereToView(const NewRadius: Single = 0.0);
    procedure SelectHoveredSys;
    procedure RestoreAndShow;
  end;

var
  StarMap3DForm: TStarMap3DForm;

implementation

{$R *.dfm}

uses Settings, SystemInfo, Main, StarMap, SystemMap;

const
  EMOJI_TROPHY     = #$D83C#$DFC6;      // U+1F3C6 trophy
  EMOJI_ROCKET     = #$D83D#$DE80;      // U+1F680 rocket
  EMOJI_CONSTRUCT  = #$D83C#$DFD7#$FE0F; // U+1F3D7 building construction
  EMOJI_FLAG_WHITE = #$D83C#$DFF3#$FE0F; // U+1F3F3 white flag
  EMOJI_FLAG_CHEQ  = #$D83C#$DFC1;      // U+1F3C1 chequered flag
  EMOJI_ROADWORK   = #$D83D#$DEA7;      // U+1F6A7 construction sign
  EMOJI_PENCIL     = #$270F#$FE0F;      // U+270F pencil
  EMOJI_BUSTS      = #$D83D#$DC65;      // U+1F465 busts in silhouette
  EMOJI_HOURGLASS  = #$23F3;            // U+23F3 hourglass with flowing sand
  EMOJI_WHITE_DOT  = #$26AA;            // U+26AA white circle
  EMOJI_POTATO     = #$D83E#$DD54;      // U+1F954 potato
  EMOJI_FACTORY    = #$D83C#$DFED;      // U+1F3ED factory
  EMOJI_SCALES     = #$2696#$FE0F;      // U+2696 balance scale
  EMOJI_GLOBE      = #$D83C#$DF10;      // U+1F310 globe with meridians
  EMOJI_EARTH      = #$D83C#$DF0D;      // U+1F30D earth globe Europe-Africa
  EMOJI_RINGED     = #$D83E#$DE90;      // U+1FA90 ringed planet
  EMOJI_DROPLET    = #$D83D#$DCA7;      // U+1F4A7 droplet


class function TProjectedSys.Create(ASysIndex: Integer; ASX, ASY, AZ, ARadius: Single; AInRange: Integer): TProjectedSys;
begin
  Result.SysIndex := ASysIndex;
  Result.SX := ASX;
  Result.SY := ASY;
  Result.Z := AZ;
  Result.Radius := ARadius;
  Result.InRange := AInRange;
end;

procedure TGroupBounds.UpdateBounds;
begin
  CenterX := (MinX + MaxX) * 0.5;
  CenterY := (MinY + MaxY) * 0.5;
  CenterZ := (MinZ + MaxZ) * 0.5;
  MaxSpan := Max(MaxX - MinX, Max(MaxY - MinY, MaxZ - MinZ));
end;

procedure TStarMap3DForm.CalculateTaskGroupBounds;
var
  Sys: TStarSystem;
  Bounds: TGroupBounds;
  GroupName: string;
  Pair: TPair<string, TGroupBounds>;
  i: Integer;
begin
  if (FSystems = nil) or (FSystems.Count = 0) then Exit;

  FTerritories.Clear;
  try
    for i := 0 to FSystems.Count - 1 do
    begin
      Sys := FSystems[i];
      GroupName := Sys.TaskGroup;
      if GroupName = '' then Continue;

      if not FTerritories.TryGetValue(GroupName, Bounds) then
      begin
        Bounds := TGroupBounds.Create;
        Bounds.MinX := Sys.StarPosX;
        Bounds.MaxX := Sys.StarPosX;
        Bounds.MinY := Sys.StarPosY;
        Bounds.MaxY := Sys.StarPosY;
        Bounds.MinZ := Sys.StarPosZ;
        Bounds.MaxZ := Sys.StarPosZ;
        Bounds.Count := 1;
        FTerritories.AddOrSetValue(GroupName, Bounds);
      end
      else
      begin
        if Sys.StarPosX < Bounds.MinX then Bounds.MinX := Sys.StarPosX;
        if Sys.StarPosX > Bounds.MaxX then Bounds.MaxX := Sys.StarPosX;
        if Sys.StarPosY < Bounds.MinY then Bounds.MinY := Sys.StarPosY;
        if Sys.StarPosY > Bounds.MaxY then Bounds.MaxY := Sys.StarPosY;
        if Sys.StarPosZ < Bounds.MinZ then Bounds.MinZ := Sys.StarPosZ;
        if Sys.StarPosZ > Bounds.MaxZ then Bounds.MaxZ := Sys.StarPosZ;
        Inc(Bounds.Count);
      end;

    end;

    for Pair in FTerritories do
    begin
      Bounds := Pair.Value;
      Bounds.UpdateBounds;
    end;
  finally
  end;
end;

procedure TStarMap3DForm.MakeStarSprite;
var
  LSurface: ISkSurface;
  LCanvas: ISkCanvas;
  LBuilder: ISkPathBuilder;
  LPaint, LHollowPaint: ISkPaint;
  Center, OuterR, InnerR: Single;
  LStarPath: ISkPath;
begin
  LSurface := TSkSurface.MakeRaster(64, 64);
  LCanvas := LSurface.Canvas;

  Center := 32.0;
  OuterR := 30.0; //arms span
  InnerR := 6.0;   //inner thickness (lower for thinner arms)

  LBuilder := TSkPathBuilder.Create;
  LBuilder.MoveTo(Center, Center - OuterR);
  LBuilder.LineTo(Center + InnerR, Center - InnerR);
  LBuilder.LineTo(Center + OuterR, Center);
  LBuilder.LineTo(Center + InnerR, Center + InnerR);
  LBuilder.LineTo(Center, Center + OuterR);
  LBuilder.LineTo(Center - InnerR, Center + InnerR);
  LBuilder.LineTo(Center - OuterR, Center);
  LBuilder.LineTo(Center - InnerR, Center - InnerR);
  LBuilder.Close;

  LStarPath := LBuilder.Detach;

  LPaint := TSkPaint.Create;
  LPaint.AntiAlias := True;
  LPaint.Color := TAlphaColors.White;
  LPaint.MaskFilter := TSkMaskFilter.MakeBlur(TSkBlurStyle.Normal, 1.5); // soft edges

  LCanvas.Clear(TAlphaColors.Null); // transparent bkg
  LCanvas.DrawPath(LStarPath, LPaint);

  LPaint.MaskFilter := nil;
  LCanvas.DrawCircle(Center, Center, InnerR * 1.5, LPaint);
  FStarSprite := LSurface.MakeImageSnapshot;

  LCanvas.Clear(TAlphaColors.Null);
  LHollowPaint := TSkPaint.Create;
  LHollowPaint.AntiAlias := True;
  LHollowPaint.Color := TAlphaColors.White;
  LHollowPaint.Style := TSkPaintStyle.Stroke;
  LHollowPaint.StrokeWidth := 3;
  //LHollowPaint.MaskFilter := TSkMaskFilter.MakeBlur(TSkBlurStyle.Normal, 0.5);
  LCanvas.DrawPath(LStarPath, LHollowPaint);
  FHollowStarSprite := LSurface.MakeImageSnapshot;

  FSpritePaint := TSkPaint.Create;
  FSpritePaint.AntiAlias := True;
end;

procedure TStarMap3DForm.FitSphereToView(const NewRadius: Single = 0.0);
var
  MinDim: Single;
begin
  MinDim := Min(SkPaintBox.Width, SkPaintBox.Height);
  if MinDim <= 1.0 then Exit;

  if NewRadius >= 15.0 then
    SPHERE_RADIUS := NewRadius;

  FCameraDist := (4.0 * SPHERE_RADIUS * FOCAL_LENGTH) / MinDim;
  SkPaintBox.Redraw;
end;


procedure TStarMap3DForm.AnimateCheckClick(Sender: TObject);
begin
  FAnimate := AnimateCheck.Checked;
  AnimateTimer.Enabled := FAnimate;
  if FSway then
    if FAnimate then
      FStartAngleY := FAngleY
    else
    begin
      FAngleY := FStartAngleY;
      FRotateVector := 1.0;
      SkPaintBox.Redraw;
    end;
end;

procedure TStarMap3DForm.AnimateSpeedBarChange(Sender: TObject);
begin
  Opts.Int['SystemMap3D.RotateSpeed'] := AnimateSpeedBar.Position;
  Opts.Save;
end;

procedure TStarMap3DForm.AnimateTimerTimer(Sender: TObject);
var
  Diff: Single;
begin
  if FHoveredSys > -1 then Exit;
  if not Visible then Exit;
  if FSway then
  begin
    Diff := EnsureRange((FAngleY - FStartAngleY) / 0.12, -1.0, 1.0);
    if (Diff >= 0.99) and (FRotateVector > 0) then FRotateVector := -FRotateVector;
    if (Diff <= -0.99) and (FRotateVector < 0) then FRotateVector := -FRotateVector;
    FRotateVector := Sign(FRotateVector) * (1.0 - 0.5 * Power(Diff, 4)); //inversed flat parabol
  end
  else
    FRotateVector := Sign(FRotateVector);

  FAngleY := FAngleY + FRotateVector * (AnimateSpeedBar.Position-1) / 2000;
  SkPaintBox.Redraw;
end;

procedure TStarMap3DForm.Button1Click(Sender: TObject);
begin
  ExportToSVG('map3D.svg');
end;

procedure TStarMap3DForm.UpdateSystemNames;
var
  i: Integer;
  q: string;
  P: TPoint;
begin
  q := Trim(LowerCase(SearchEdit.Text));
  if (q.Length < 2) or (FSystems = nil) then
  begin
    SuggestList.Visible := False;
    Exit;
  end;

  SuggestList.Items.BeginUpdate;
  try
    SuggestList.Items.Clear;
    for i := 0 to FSystems.Count - 1 do
    begin
      if (Pos(q, LowerCase(FSystems[i].StarSystem)) > 0) or
         (Pos(q, LowerCase(FSystems[i].AlterName)) > 0) then
        SuggestList.Items.Add(FSystems[i].StarSystem);
      if SuggestList.Items.Count >= 15 then Break;
    end;
  finally
    SuggestList.Items.EndUpdate;
  end;

  if SuggestList.Items.Count > 0 then
  begin
    P := ScreenToClient(SearchEdit.ClientToScreen(Point(0, SearchEdit.Height)));
    SuggestList.SetBounds(P.X, P.Y, SearchEdit.Width, Min(SuggestList.Items.Count, 8) * SuggestList.ItemHeight + 4);
    SuggestList.BringToFront;
    SuggestList.Visible := True;
  end else
    SuggestList.Visible := False;
end;

procedure TStarMap3DForm.EditTimerTimer(Sender: TObject);
begin
  try
    UpdateSystemNames;
  finally
    EditTimer.Enabled := False;
  end;
end;

procedure TStarMap3DForm.ExportToSVG(const AFileName: string);
var
  LStream: TFileStream;
  LSVGCanvas: ISkCanvas;
  LBounds: TRectF;
begin
  LBounds := TRectF.Create(0, 0, SkPaintBox.Width, SkPaintBox.Height);
  LStream := TFileStream.Create(AFileName, fmCreate);
  try
    LSVGCanvas := TSkSVGCanvas.Make(LBounds, LStream);
    RenderScene(LSVGCanvas, LBounds);
    LSVGCanvas := nil;
  finally
    LStream.Free;
  end;
end;

function TStarMap3DForm.SystemMatchesFilter(fsarr: TStringDynArray; const sys: TStarSystem): Boolean;
var s: string;
    fsi,i: Integer;
    mcnt: Integer;
    negf,matchf: Boolean;
    cd: TConstructionDepot;
    m: TMarket;

    function FindIn(instr: string): Boolean;
    begin
      Result := Pos(s,LowerCase(instr)) > 0;
    end;
begin
  Result := True;

  if not FShowColonies then
    if sys.IsOwnColony then Result := False;
  if not FOtherInhab then
    if (sys.Population > 0) and (not sys.IsOwnColony) then Result := False;
  if not FUnclaimed then
    if (sys.Population = 0) and (not sys.IsOwnColony) then Result := False;


  if not Result then Exit;
  if Length(fsarr) = 0 then Exit;
  
  Result := False;
  for fsi := 0 to High(fsarr) do
    if fsarr[fsi] <> '' then
    begin
      s := fsarr[fsi];
      negf := false;
      if Copy(s,1,1) = '~' then
      begin
        negf := True;
        s := Copy(s,2,100);
      end;

      matchf := False;

      if FFullInfoSearch then
        if not matchf then
          matchf := FindIn(sys.Status);

      if not matchf then
        matchf := FindIn(sys.StarSystem);
      if not matchf then
        matchf := FindIn(sys.AlterName);
      if not matchf then
        matchf := FindIn(sys.SystemScan_EDSM);
      if not matchf then
        matchf := FindIn(sys.PowerPlayStatus);
      if not matchf then
        matchf := FindIn(sys.ArchitectName);
      if not matchf then
        matchf := FindIn(sys.Comment);
      if not matchf then
        matchf := FindIn(sys.CurrentGoals);
      if not matchf then
        matchf := FindIn(sys.Objectives);
      if not matchf then
        if sys.Bodies <> nil then
          for i := 0 to sys.Bodies.Count - 1 do
          begin
            matchf := FindIn(sys.Bodies.BodyByIdx[i].Scan);
            if matchf then break;
          end;
      if not matchf then
        if sys.Constructions <> nil then
          for i := 0 to sys.Constructions.Count - 1 do
          begin
            cd := TConstructionDepot(sys.Constructions[i]);
            if not matchf then
              matchf := FindIn(cd.StationName);
            if not matchf then
              if cd.GetConstrType <> nil then
                matchf := FindIn(cd.GetTypeName_full);
            if not matchf then
              if cd.LinkedMarketId <> '' then
              begin
                m := cd.GetLinkedMarket;
                if m <> nil then
                begin
                  if not matchf then
                    matchf := FindIn(m.StationName);
                  if not matchf then
                    matchf := FindIn(m.Stock.Text);
                end;
              end;

            if matchf then break;
          end;

      if negf then matchf := not matchf;
      Result := matchf;
      if not Result then break;
    end;

end;

procedure TStarMap3DForm.TaskGroupComboChange(Sender: TObject);
var Bounds: TGroupBounds;
    GroupName: string;
begin
  GroupName := TaskGroupCombo.Text;
  if GroupName = '' then
  begin
    FActiveGroup := GroupName;
    SkPaintBox.Redraw;
    Exit;
  end;
  if FTerritories.TryGetValue(GroupName, Bounds) then
  begin
    FActiveGroup := GroupName;
    SetCenter(Bounds.CenterX, Bounds.CenterY, Bounds.CenterZ);
     //FitSphereToView(Bounds.MaxSpan * 0.6);
  end;
end;

procedure TStarMap3DForm.ApplyFilter(const Redraw: Boolean = true);
var
  i: Integer;
  fs: string;
  fsarr: TStringDynArray;
  sys: TStarSystem;

  procedure UpdateBodiesValue(var sysFlags: TSysViewData);
  var i,mVal: Integer;
      b: TSystemBody;
      btype: string;
  begin
    sysFlags.MiningValue := 0;
    sysFlags.Biologicals := 0;
    sysFlags.Bodies := 0;
    if sys.Bodies <> nil then
    begin
      sysFlags.Bodies := sys.Bodies.Count;
      for i := 0 to sys.Bodies.Count - 1 do
      begin
        b := sys.Bodies.BodyByIdx[i];
        sysFlags.Biologicals := sysFlags.Biologicals + b.BiologicalSignals;
        if b.Landable then
        begin
          btype := LowerCase(b.BodyType);
          mVal := 0;
          if Pos('rocky body', btype) > 0 then
          begin
            mVal := 8;
            if b.Volcanism <> '' then
              mVal := mVal + 8;
          end
          else
          if Pos('metal rich', btype) > 0 then
            mVal := 6
          else
          if Pos('high metal', btype) > 0 then
            mVal := 4
          else
            mVal := 1;

          sysFlags.MiningValue := sysFlags.MiningValue + mVal;
        end;
      end;
    end;
  end;
begin
  if FSystems = nil then Exit;

  if Length(FSysFlags) <> FSystems.Count then
    SetLength(FSysFlags, FSystems.Count);

  fs := Trim(LowerCase(FilterEdit.Text));
  FFilterActive := (fs <> '') or not FShowColonies or not FOtherInhab or not FUnclaimed;

  fsarr := SplitString(fs, '+');

  for i := 0 to FSystems.Count - 1 do
  begin
    sys := FSystems[i];
    if FFilterActive then
      FSysFlags[i].Visible := SystemMatchesFilter(fsarr, sys)
    else
      FSysFlags[i].Visible := True;
    FSysFlags[i].Highlighted := sys.MapKey > 0;
    FSysFlags[i].NormPopulation := Trunc(Power(sys.Population / 100000.0, 1.0 / 3.0) * 0.4);
    FSysFlags[i].Score := 0;
    FSysFlags[i].NormScore := 0;
//    if FSystems[i].IsOwnColony then
    if FSystems[i].ArchitectName <> '' then
    begin
      FSysFlags[i].Score := sys.GetCurScore;
      FSysFlags[i].NormScore := Trunc(
          Min( FSysFlags[i].Score/8, Sqrt(FSysFlags[i].Score) )
        );
//      FSysFlags[i].NormScore := Trunc(Sqrt(Max(FSysFlags[i].Score-3,0)));
      //FSysFlags[i].NormScore := Trunc(EnsureRange(FSysFlags[i].Score/10 , 0, 20));
    end;
    UpdateBodiesValue(FSysFlags[i]);
    FSysFlags[i].MiningValue := Trunc(
          Min( FSysFlags[i].MiningValue/8, Sqrt(FSysFlags[i].MiningValue) )
        );

  end;

  if Redraw then
    SkPaintBox.Redraw;
end;

procedure TStarMap3DForm.FilterEditKeyUp(Sender: TObject; var Key: Word;
  Shift: TShiftState);
begin
  if Key <> VK_RETURN then Exit;

  ApplyFilter;
end;

procedure TStarMap3DForm.ToggleCheckBox(ACheckBox: TCheckBox);
begin
  PBoolean(ACheckBox.Tag)^ := ACheckBox.Checked;
  if ACheckBox.Hint <> '' then
  begin
    Opts.Flags[ACheckBox.Hint] := PBoolean(ACheckBox.Tag)^;
    Opts.Save;
  end;
end;

procedure TStarMap3DForm.RenderFlagClick(Sender: TObject);
begin
  ToggleCheckBox(TCheckBox(Sender));
  SkPaintBox.Redraw;
end;

procedure TStarMap3DForm.FilterFlagClick(Sender: TObject);
begin
  ToggleCheckBox(TCheckBox(Sender));
  ApplyFilter;
end;

procedure TStarMap3DForm.BindFlag(var AFlag: Boolean; ACheckBox: TCheckBox; ADefault: Boolean;
  AOptName: string; const ARenderOnly: Boolean = True);
var v,opt: string;
begin
  ACheckBox.OnClick := nil;
  AFlag := ADefault;
  opt := '';
  if AOptName <> '' then
  begin
    opt := 'StarMap3D.' + AOptName;
    v := Opts.Val[opt];
    if v <> '' then
      AFlag := (v = '1');
  end;
  ACheckBox.Checked := AFlag;
  ACheckBox.Hint := opt;
  ACheckBox.Tag := NativeInt(@AFlag);
  if ARenderOnly then
    ACheckBox.OnClick := RenderFlagClick
  else
    ACheckBox.OnClick := FilterFlagClick;
end;

procedure TStarMap3DForm.FormClose(Sender: TObject; var Action: TCloseAction);
begin
  SaveWindowOpts(self,'Map3D');
end;

procedure TStarMap3DForm.FormCreate(Sender: TObject);
var
  RawImg: ISkImage;
  Surface: ISkSurface;
  Paint: ISkPaint;
begin
  FAngleX := 0.3;
  FAngleY := 0.5;
  FCenterX := 0; // Sol
  FCenterY := 0;
  FCenterZ := 0;
  FCameraDist := 100.0;
  FHoveredSys := -1;
  FHoveredGroup := '';
  FActiveGroup := '';
  FSelectedSys := -1;
  FLockedSys := -1;
  SPHERE_RADIUS := 50.0;
  FLockForwardY := True;
  FRotateVector := 1.0;
  FFilterActive := False;
  AnimateTimer.Interval := BASE_INTERVAL;

  try
    AnimateSpeedBar.Position := Opts.Int['SystemMap3D.RotateSpeed'];
  except
  end;

  BindFlag(FShowSphere, SphereCheck, True, 'Sphere');
  BindFlag(FShowPlaneDisc, PlaneDiscCheck, False, 'PlaneDisc');
  BindFlag(FRenderInfo, RenderInfoCheck, False, '');
  BindFlag(FYCues, YCuesCheck, False, 'YCues');
  BindFlag(FUseBkg, BkgCheck, True, 'UseBkg');

  BindFlag(FAllLabels, AllLabelsCheck, False, '');

  BindFlag(FCurSysMarker, CurSysCheck, True, 'SysMarker');
  BindFlag(FShowRoute, RouteCheck, True, 'Route');
  BindFlag(FShowTerritories, TerritoriesCheck, True, 'Territories');
  BindFlag(FPopBubbles, PopBubblesCheck, False, 'PopB');
  BindFlag(FScoreBubbles, ScoreBubblesCheck, False, 'ScoreB');
  BindFlag(FMineBubbles, MineBubblesCheck, False, 'MineB');
  BindFlag(FBodiesBubbles, BodiesBubblesCheck, False, 'BodiesB');
  BindFlag(FBioBubbles, BioBubblesCheck, False, 'BioB');

  BindFlag(FShowColonies, ColoniesCheck, True, 'Colonies', False);
  BindFlag(FOtherInhab, OtherInhabCheck, True, 'OtherInhab', False);
  BindFlag(FUnclaimed, UnclaimedCheck, True, 'Unclaimed', False);
  BindFlag(FDimNoHide, DimCheck, False, 'DimNoHide');
  BindFlag(FFullInfoSearch, FullInfoCheck, False, '');

  FLastMouse := TPoint.Zero;

  FSystems := DataSrc.StarSystems;
  FTerritories := TObjectDictionary<string, TGroupBounds>.Create([doOwnsValues]);

  FDepthComparer := TComparer<TProjectedSys>.Construct(
    function(const Left, Right: TProjectedSys): Integer
    begin
      if Left.Z > Right.Z then
        Result := -1
      else if Left.Z < Right.Z then
        Result := 1
      else
        Result := 0;
    end
  );

  if FileExists('bkg3D.png') then
  begin
    RawImg := TSkImage.MakeFromEncodedFile('bkg3D.png');
    if RawImg <> nil then
    begin
      Surface := TSkSurface.MakeRaster(RawImg.Width, RawImg.Height);
      Surface.Canvas.Clear($FF030609);
      Paint := TSkPaint.Create;
      Paint.Alpha := 90;
      Surface.Canvas.DrawImage(RawImg, 0, 0, Paint);
      FBgImage := Surface.MakeImageSnapshot;
    end;
  end;


  CreatePaintTools;
  MakeStarSprite;

  ShowInTaskBar := Opts.Flags['ShowInTaskbar'];
  ApplyWindowOpts(self, 'Map3D', false);
end;

procedure TStarMap3DForm.FormKeyDown(Sender: TObject; var Key: Word;
  Shift: TShiftState);
var
  SinX, CosX, SinY, CosY: Single;
  MoveSpeed: Single;
  ForwardX, ForwardY, ForwardZ: Single;
begin
  // if ActiveControl = SearchEdit then Exit;

  if Key = VK_ESCAPE then
  begin
    if FLockedSys <> -1 then
      FLockedSys := -1
    else
      FSelectedSys := -1;
    SkPaintBox.Redraw;
    Key := 0;
    Exit;
  end;

  if FLockedSys <> -1 then Exit;

  MoveSpeed := FCameraDist * 0.02;
  if ssShift in Shift then
    MoveSpeed := MoveSpeed * 5.0;

  SinCos(FAngleX, SinX, CosX);
  SinCos(FAngleY, SinY, CosY);

  if FLockForwardY then
  begin
    // XZ only vector, no Y component
    ForwardX := SinY;
    ForwardZ := CosY;
    ForwardY := 0;
  end
  else
  begin
    // along the view line perpendicular to the screen
    ForwardX := SinY * CosX;
    ForwardY := -SinX;
    ForwardZ := CosY * CosX;
  end;

  case Key of
    VK_UP:
      begin
        FCenterX := FCenterX + ForwardX * MoveSpeed;
        FCenterY := FCenterY + ForwardY * MoveSpeed;
        FCenterZ := FCenterZ + ForwardZ * MoveSpeed;
        SkPaintBox.Redraw;
        Key := 0;
      end;

    VK_DOWN:
      begin
        FCenterX := FCenterX - ForwardX * MoveSpeed;
        FCenterY := FCenterY - ForwardY * MoveSpeed;
        FCenterZ := FCenterZ - ForwardZ * MoveSpeed;
        SkPaintBox.Redraw;
        Key := 0;
      end;
  end;
end;

procedure TStarMap3DForm.FormKeyPress(Sender: TObject; var Key: Char);
begin
  if ActiveControl <> nil then
    if ActiveControl is TEdit then Exit;

  case Key of
    '+', '=':
      begin
        SPHERE_RADIUS := Min(SPHERE_RADIUS + 5.0, 500);
        SkPaintBox.Redraw;
        Key := #0;
      end;
    '-', '_':
      begin
        SPHERE_RADIUS := Max(15.0, SPHERE_RADIUS - 5.0);
        SkPaintBox.Redraw;
        Key := #0;
      end;
  end;
end;

procedure TStarMap3DForm.SearchEditChange(Sender: TObject);
begin
  EditTimer.Enabled := False;
  EditTimer.Enabled := True;
end;

procedure TStarMap3DForm.SearchEditExit(Sender: TObject);
begin
  if ActiveControl <> SuggestList then
    SuggestList.Visible := False;
end;

procedure TStarMap3DForm.ApplySystemSearch;
var
  s: string;
  i: Integer;
begin
  FHoveredSys := -1;

  s := LowerCase(SearchEdit.Text);
  if s = '' then Exit;
  for i := 0 to FSystems.Count - 1 do
  begin
    if Pos(s, LowerCase(FSystems[i].StarSystem)) > 0 then
    begin
      FHoveredSys := i;
      if s = LowerCase(FSystems[i].StarSystem) then
        break;
    end;
    if Pos(s, LowerCase(FSystems[i].AlterName)) > 0 then
    begin
      FHoveredSys := i;
      if s = LowerCase(FSystems[i].AlterName) then
        break;
    end;
  end;
  SelectHoveredSys;
end;
procedure TStarMap3DForm.SearchEditKeyUp(Sender: TObject; var Key: Word;
  Shift: TShiftState);
var
  s: string;
  i: Integer;
begin
  if Key <> VK_RETURN then Exit;
   ApplySystemSearch;
end;

procedure TStarMap3DForm.SetCenter(X,Y,Z: Single);
begin
  FLockedSys := -1;
  FCenterX := X;
  FCenterY := Y;
  FCenterZ := Z;
  SkPaintBox.Redraw;
end;

procedure TStarMap3DForm.SelectSystem(ASys: TStarSystem);
begin
  FSelectedSys := FSystems.IndexOfObject(ASys);
  FLockedSys := -1;
  FCenterX := ASys.StarPosX;
  FCenterY := ASys.StarPosY;
  FCenterZ := ASys.StarPosZ;
  SkPaintBox.Redraw;
end;

procedure TStarMap3DForm.SelectHoveredSys;
begin
  FLockedSys := -1;
  FSelectedSys := -1;

  if (FHoveredSys >= 0) and (FHoveredSys < FSystems.Count) then
  begin
    FCenterX := FSystems[FHoveredSys].StarPosX;
    FCenterY := FSystems[FHoveredSys].StarPosY;
    FCenterZ := FSystems[FHoveredSys].StarPosZ;
    FSelectedSys := FHoveredSys;
    //FLockedSys := FHoveredSys;
  end;
  SkPaintBox.Redraw;
end;

procedure TStarMap3DForm.SkPaintBoxDblClick(Sender: TObject);
var
  SysIdx: Integer;
  CtrlDown: Boolean;
begin
  if GetAsyncKeyState(VK_SHIFT) < 0 then
  begin
    if FHoveredSys > -1 then
      SystemMapForm.ShowSystem(FSystems[FHoveredSys]);
    Exit;
  end;

  CtrlDown := GetAsyncKeyState(VK_CONTROL) < 0;

  SysIdx := FHoveredSys;

  if not CtrlDown then
  if SysIdx > -1 then
  if SysIdx = FSelectedSys then
  begin
    SystemInfoForm.ShowSystem(FSystems[FHoveredSys]);
    Exit;
  end;


  if SysIdx > -1 then
  begin
    FSelectedSys := SysIdx;
    FCenterX := FSystems[SysIdx].StarPosX;
    FCenterY := FSystems[SysIdx].StarPosY;
    FCenterZ := FSystems[SysIdx].StarPosZ;
    if CtrlDown then
      FLockedSys := SysIdx
    else
      FLockedSys := -1;
    SkPaintBox.Redraw;
    Exit;
  end;

  if FHoveredGroup <> '' then
  begin
    TaskGroupCombo.Text := FHoveredGroup;
    TaskGroupComboChange(nil);
    Exit;
  end;

  FLockedSys := -1;
  SkPaintBox.Redraw;
end;

procedure TStarMap3DForm.CreatePaintTools;

  function PickTypeface(const AFamilies: array of string;
    const AWeight: TSkFontWidth = TSkFontWidth.SemiCondensed;
    const ASlant: TSkFontSlant = TSkFontSlant.Upright): ISkTypeface;
  var
    LDefault: ISkTypeface;
    LFamily: string;
    LCandidate: ISkTypeface;
    LStyle: TSkFontStyle;
  begin
    LDefault := TSkTypeface.MakeDefault;

    LStyle := TSkFontStyle.Create(
      TSkFontWeight.Light,
      AWeight,
      ASlant
    );

    for LFamily in AFamilies do
    begin
      LCandidate := TSkTypeface.MakeFromName(LFamily, LStyle);
      if Assigned(LCandidate) and not SameText(LCandidate.FamilyName, LDefault.FamilyName) then
        Exit(LCandidate);
    end;

    Result := LDefault;
  end;

begin
  LSpherePaint := TSkPaint.Create;
  LSpherePaint.AntiAlias := True;
  //LSpherePaint.StrokeCap := TSkStrokeCap.Round;    //this causes lines to overlap slightly
  LSpherePaint.Color := $4850B8FF;
  LSpherePaint.StrokeWidth := 1.1;

  LAxisPaint := TSkPaint.Create;
  LAxisPaint.AntiAlias := True;
  LAxisPaint.StrokeWidth := 1.3;
  LAxisFont := TSkFont.Create(TSkTypeface.MakeDefault, 11);

  LBasePaint := TSkPaint.Create;
  LBasePaint.AntiAlias := True;

  LHollowPaint := TSkPaint.Create;
  LHollowPaint.AntiAlias := True;
  LHollowPaint.Style := TSkPaintStyle.Stroke;
  LHollowPaint.StrokeWidth := 1.4;

  LGlowPaint := TSkPaint.Create;
  LGlowPaint.AntiAlias := True;
  LGlowPaint.Color := $3866CCFF;

  LHoverRingPaint := TSkPaint.Create;
  LHoverRingPaint.AntiAlias := True;
  LHoverRingPaint.Style := TSkPaintStyle.Stroke;
  LHoverRingPaint.Color := $D0FFE066; //$CCFFE040;
  LHoverRingPaint.StrokeWidth := 2.0;

  LGoldUnderlinePaint := TSkPaint.Create;
  LGoldUnderlinePaint.AntiAlias := True;
  LGoldUnderlinePaint.Style := TSkPaintStyle.Stroke;
  LGoldUnderlinePaint.Color := $D0FFE066;
  LGoldUnderlinePaint.StrokeWidth := 1.3;

  LFont := TSkFont.Create(PickTypeface(['Bahnschrift','Segoe UI','Arial']), 12);

  // colour emoji, the paint only sets alpha
  LEmojiFont := TSkFont.Create(TSkTypeface.MakeFromName('Segoe UI Emoji', TSkFontStyle.Normal), 12);
  LEmojiPaint := TSkPaint.Create;
  LEmojiPaint.AntiAlias := True;

  LTextPaint := TSkPaint.Create;
  LTextPaint.AntiAlias := True;
  LTextPaint.Color := $D0FFE066; //TAlphaColors.Yellow;

  LSubTextPaint := TSkPaint.Create;
  LSubTextPaint.AntiAlias := True;
  LSubTextPaint.Color := $75D0E8FF;

  LLineUpPaint := TSkPaint.Create;
  LLineUpPaint.AntiAlias := True;
  LLineUpPaint.Style := TSkPaintStyle.Stroke;
  LLineUpPaint.StrokeWidth := 1.4;
  LLineUpPaint.Color := $4566FF88;

  LLineDownPaint := TSkPaint.Create;
  LLineDownPaint.AntiAlias := True;
  LLineDownPaint.Style := TSkPaintStyle.Stroke;
  LLineDownPaint.StrokeWidth := 1.4;
  LLineDownPaint.Color := $45FF6666;

  LRoutePaint := TSkPaint.Create;
  LRoutePaint.AntiAlias := True;
  LRoutePaint.Style := TSkPaintStyle.Stroke;
  LRoutePaint.StrokeCap := TSkStrokeCap.Round;
  LRoutePaint.StrokeWidth := 3.2;
  LRoutePaint.Color := $C8FF8C00; //orange

  LCurSysPaint := TSkPaint.Create;
  LCurSysPaint.AntiAlias := True;
  LCurSysPaint.Style := TSkPaintStyle.Fill;
  LCurSysPaint.Color := $E8FF8C00;

  LTerritoryFont := TSkFont.Create(
    PickTypeface(['Bahnschrift', 'Segoe UI', 'Arial'], TSkFontWidth.Normal), 24); //Italic maybe?
  LTerritoryFont.Subpixel := True;
  //LTerritoryFont.SkewX := -0.20;

  LTerritoryPaint := TSkPaint.Create;
  LTerritoryPaint.AntiAlias := True;
  LTerritoryPaint.Style := TSkPaintStyle.Stroke;
  LTerritoryPaint.StrokeWidth := 1.1;
  LTerritoryPaint.StrokeJoin := TSkStrokeJoin.Round;
  LTerritoryPaint.Color := $32C8D2DC;

  // dashed link from own colonies to territory signs
  LTerritoryLinkPaint := TSkPaint.Create;
  LTerritoryLinkPaint.AntiAlias := True;
  LTerritoryLinkPaint.Style := TSkPaintStyle.Stroke;
  LTerritoryLinkPaint.StrokeWidth := 1.6;
  LTerritoryLinkPaint.PathEffect := TSkPathEffect.MakeDash([5.0, 5.0], 0);

  LBubblePaint := TSkPaint.Create;
  LBubblePaint.AntiAlias := True;
  LBubblePaint.Style := TSkPaintStyle.Fill;

  LDiscPaint := TSkPaint.Create;
  LDiscPaint.AntiAlias := True;
  LDiscPaint.Style := TSkPaintStyle.Fill;

  LRichParaStyle := TSkParagraphStyle.Create;
  LRichTextStyle := TSkTextStyle.Create;
  LRichTextStyle.FontFamilies := [LFont.Typeface.FamilyName, 'Segoe UI Emoji'];

end;

procedure TStarMap3DForm.CtrlPanelDblClick(Sender: TObject);
begin
//test
  if AlphaBlend then
  begin
    AlphaBlend := False;
    FormStyle := fsNormal;
    BorderStyle := bsSizeable;
  end
  else
  begin
    AlphaBlendValue := 192;
    AlphaBlend := True;
    FormStyle := fsStayOnTop;
    BorderStyle := bsNone;
  end;
end;

procedure TStarMap3DForm.CtrlPanelMouseLeave(Sender: TObject);
begin
//  SuggestList.Visible := False;
end;

procedure TStarMap3DForm.DimLabelClick(Sender: TObject);
begin
  with TCheckBox(TLabel(Sender).FocusControl) do
    Checked := not Checked;
end;

procedure TStarMap3DForm.SkPaintBoxDraw(ASender: TObject; const ACanvas: ISkCanvas;
  const ADest: TRectF; const AOpacity: Single);
begin
  try
    RenderScene(ACanvas,ADest);
  except
    FAnimate := False;
    raise;
  end;
end;

procedure TStarMap3DForm.RemoveFilterLabelClick(Sender: TObject);
begin
  FilterEdit.Text := '';
  ApplyFilter;
end;

procedure TStarMap3DForm.RenderScene(const ACanvas: ISkCanvas; const ADest: TRectF);
var
  SinX, CosX, SinY, CosY: Single;
  ScreenCenterX, ScreenCenterY: Single;
  ScrX, ScrY, Z2, Scale, Radius, TxtSh: Single;
  DistFromCenterSq, MaxScanDistSq, DoubleScanDistSq: Single;
  InRange: Integer;
  Alpha: Byte;
  Sys, SysSelected, SysLocked: TStarSystem;
  Proj: TProjectedSys;
  i, SysIdx, HoverProjIdx: Integer;
  Stopwatch: TStopwatch;
  LSpriteType: TSpriteType;
  LAvgFrameTime: Integer;
  LineLen, SpriteHalf, CullMargin: Single;
  LDimmed, LPrintSysLabel, LKeepOwn: Boolean;
  BubbleScale: Single;
  BubbleAlpha: Byte;
  s: string;
  TextW, LineY: Single;
  Metrics: TSkFontMetrics;

  function Project3D(WX, WY, WZ: Single; out SX, SY, OutZ: Single): Boolean;
  var
    RelX, RelY, RelZ, X1, Z1, Y2, Scale: Single;
  begin
    RelX := WX - FCenterX;
    RelY := -(WY - FCenterY); // screen Y is reversed
    RelZ := WZ - FCenterZ;

    X1 := RelX * CosY - RelZ * SinY;
    Z1 := RelZ * CosY + RelX * SinY;

    Y2 := RelY * CosX - Z1 * SinX;
    OutZ := Z1 * CosX + RelY * SinX + FCameraDist;

    if OutZ <= 1.0 then
      Exit(False);

    Scale := FOCAL_LENGTH / OutZ;
    SX := ScreenCenterX + (X1 * Scale);
    SY := ScreenCenterY + (Y2 * Scale);
    Result := True;
  end;

  procedure DrawBackground_old;
  var
    BgRect: TRectF;
    Margin, OffsetX, OffsetY: Single;
  begin
    if FUseBkg and (FBgImage <> nil) then
    begin
      Margin := 150.0;

      OffsetX := -Sin(FAngleY) * Margin;
      OffsetY := -Sin(FAngleX) * Margin;

      BgRect := TRectF.Create(
        -Margin + OffsetX,
        -Margin + OffsetY,
        ADest.Width + Margin + OffsetX,
        ADest.Height + Margin + OffsetY
      );

      ACanvas.DrawImageRect(FBgImage, BgRect, TSkSamplingOptions.Low);
    end else
      ACanvas.Clear($FF030609);
  end;

  procedure DrawBackground;
  var
    Margin, W, H: Integer;
    Surf: ISkSurface;
  begin
    if FUseBkg and (FBgImage <> nil) then
    begin
      Margin := 150;
      W := Round(ADest.Width);
      H := Round(ADest.Height);

      // resample once per size change, not once per frame
      if (FBgScaled = nil) or (FBgW <> W) or (FBgH <> H) then
      begin
        Surf := TSkSurface.MakeRaster(W + 2 * Margin, H + 2 * Margin);
        Surf.Canvas.DrawImageRect(FBgImage,
          TRectF.Create(0, 0, W + 2 * Margin, H + 2 * Margin),
          TSkSamplingOptions.Medium);
        FBgScaled := Surf.MakeImageSnapshot;
        FBgW := W;
        FBgH := H;
      end;

      // per frame: plain 1:1 blit, whole pixels
      ACanvas.DrawImage(FBgScaled,
        -Margin + Round(-Sin(FAngleY) * Margin),
        -Margin + Round(-Sin(FAngleX) * Margin));
    end
    else
      ACanvas.Clear($FF030609);
  end;

  procedure DrawStar(AX, AY, ARadius: Single; const APaint: ISkPaint; ASprite: ISkImage);
  var
    DestRect: TRectF;
    StarSize: Single;
  begin
    // actual star size needs to be ~2-3 times bigger to make it
    // appear more significant than full circle of same radius
    StarSize := ARadius * 2.4;

    DestRect := TRectF.Create(
      AX - StarSize,
      AY - StarSize,
      AX + StarSize,
      AY + StarSize
    );

    FSpritePaint.ColorFilter := TSkColorFilter.MakeBlend(APaint.Color, TSkBlendMode.Modulate);

    ACanvas.DrawImageRect(ASprite, DestRect, TSkSamplingOptions.Medium, FSpritePaint);
  end;

  // emoji centred horizontally on AX, top edge just below ABottom.
  // supports colour glyphs, which ignore the paint colour, but not its alpha
  procedure DrawEmoji(AX, ABottom, ASize: Single; AAlpha: Byte; const AEmoji: string);
  var
    M: TSkFontMetrics;
    Bounds: TRectF;
  begin
    if AEmoji = '' then Exit;
    LEmojiFont.Size := ASize;
    LEmojiFont.GetMetrics(M);
    LEmojiFont.MeasureText(AEmoji, Bounds);
    LEmojiPaint.Color := (AAlpha shl 24) or $00FFFFFF;
    ACanvas.DrawSimpleText(AEmoji,
      AX - (Bounds.Left + Bounds.Width / 2),
      ABottom + 1.0 - M.Ascent,
      LEmojiFont, LEmojiPaint);
  end;

  procedure DrawRichText(const AText: string;
    AX, AY: Single; const AFont: ISkFont; const APaint: ISkPaint; var ATextW: Single);
  var
    LBuilder: ISkParagraphBuilder;
    LPara: ISkParagraph;
  begin
    LRichTextStyle.FontSize := AFont.Size;
    LRichTextStyle.Color := APaint.Color;

    LBuilder := TSkParagraphBuilder.Create(LRichParaStyle);
    LBuilder.PushStyle(LRichTextStyle);
    LBuilder.AddText(AText);
    LPara := LBuilder.Build;
    LPara.Layout(10000);
    LPara.Paint(ACanvas, AX, AY - AFont.Size);
    TextW := LPara.MaxIntrinsicWidth;
  end;

  procedure DrawXZPlaneDisc;
  const
    BASE_RGB = $00B8C4D4;
  var
    Denom, Rx, Ry, CenterOffsetY: Single;
    OvalRect: TRectF;
    DiscPaint: ISkPaint;
    Colors: TArray<TAlphaColor>;
    Positions: TArray<Single>;
    PStart, PEnd: TPointF;
  begin
    Denom := Sqr(FCameraDist) - Sqr(SPHERE_RADIUS * CosX);
    if Denom <= 1.0 then Exit;

    Rx := (FOCAL_LENGTH * SPHERE_RADIUS) / Sqrt(Denom);
    Ry := (FOCAL_LENGTH * FCameraDist * SPHERE_RADIUS * Abs(SinX)) / Denom;

    if Ry < 0.5 then Exit;

    CenterOffsetY := (FOCAL_LENGTH * Sqr(SPHERE_RADIUS) * SinX * CosX) / Denom;

    OvalRect := TRectF.Create(
      ScreenCenterX - Rx,
      ScreenCenterY + CenterOffsetY - Ry,
      ScreenCenterX + Rx,
      ScreenCenterY + CenterOffsetY + Ry
    );

    if SinX >= 0 then
    begin
      PStart := TPointF.Create(ScreenCenterX, OvalRect.Bottom);
      PEnd   := TPointF.Create(ScreenCenterX, OvalRect.Top);
    end
    else
    begin
      PStart := TPointF.Create(ScreenCenterX, OvalRect.Top);
      PEnd   := TPointF.Create(ScreenCenterX, OvalRect.Bottom);
    end;

    Colors := [
      ($20 shl 24) or BASE_RGB,
      ($10 shl 24) or BASE_RGB,
      ($00 shl 24) or BASE_RGB
    ];
    Positions := [0.0, 0.6, 1.0];

    LDiscPaint.Shader := TSkShader.MakeGradientLinear(
      PStart,
      PEnd,
      Colors,
      Positions,
      TSkTileMode.Clamp
    );

    ACanvas.DrawOval(OvalRect, LDiscPaint);
  end;



  procedure DrawSphereRing(PlaneIndex: Integer);
  const
    SPHERE_SEGMENTS = 128; //sphere smoothness
  var
    S: Integer;
    A1, A2, P1X, P1Y, P1Z, P2X, P2Y, P2Z: Single;
    SX1, SY1, SZ1, SX2, SY2, SZ2: Single;
    AvgZ, DepthT: Single;
    Alpha: Byte;
  begin
    for S := 0 to SPHERE_SEGMENTS - 1 do
    begin
      A1 := (S / SPHERE_SEGMENTS) * (2 * Pi);
      A2 := ((S + 1) / SPHERE_SEGMENTS) * (2 * Pi);

      case PlaneIndex of
        0: begin // XY
             P1X := FCenterX + Cos(A1) * SPHERE_RADIUS; P1Y := FCenterY + Sin(A1) * SPHERE_RADIUS; P1Z := FCenterZ;
             P2X := FCenterX + Cos(A2) * SPHERE_RADIUS; P2Y := FCenterY + Sin(A2) * SPHERE_RADIUS; P2Z := FCenterZ;
           end;
        1: begin // XZ
             P1X := FCenterX + Cos(A1) * SPHERE_RADIUS; P1Y := FCenterY; P1Z := FCenterZ + Sin(A1) * SPHERE_RADIUS;
             P2X := FCenterX + Cos(A2) * SPHERE_RADIUS; P2Y := FCenterY; P2Z := FCenterZ + Sin(A2) * SPHERE_RADIUS;
           end;
      else // YZ
           P1X := FCenterX; P1Y := FCenterY + Cos(A1) * SPHERE_RADIUS; P1Z := FCenterZ + Sin(A1) * SPHERE_RADIUS;
           P2X := FCenterX; P2Y := FCenterY + Cos(A2) * SPHERE_RADIUS; P2Z := FCenterZ + Sin(A2) * SPHERE_RADIUS;
      end;

      if Project3D(P1X, P1Y, P1Z, SX1, SY1, SZ1) and
         Project3D(P2X, P2Y, P2Z, SX2, SY2, SZ2) then
      begin
        // avg. Z distance of the segment from the camera
        AvgZ := (SZ1 + SZ2) * 0.5;

        // normalize from 1.0 (close sphere edge) to 0.0 (far edge)
        DepthT := EnsureRange(0.5 + ((FCameraDist - AvgZ) / (2.0 * SPHERE_RADIUS)), 0.0, 1.0);

        // line thinning and dimming
        LSpherePaint.StrokeWidth := 0.45 + (DepthT * 1.35);
        Alpha := Round(24 + (DepthT * 86));
        LSpherePaint.Color := (Alpha shl 24) or $0050B8FF;

        ACanvas.DrawLine(SX1, SY1, SX2, SY2, LSpherePaint);
      end;
    end;
  end;

  procedure DrawAxisPin(DirX, DirY, DirZ: Single; const ALabel: string; AColor: TAlphaColor);
  var
    SX1, SY1, SZ1, SX2, SY2, SZ2: Single;
    InnerR, OuterR: Single;
  begin
    InnerR := SPHERE_RADIUS - 4.0;
    OuterR := SPHERE_RADIUS + 5.0;

    if Project3D(FCenterX + DirX * InnerR, FCenterY + DirY * InnerR, FCenterZ + DirZ * InnerR, SX1, SY1, SZ1) and
       Project3D(FCenterX + DirX * OuterR, FCenterY + DirY * OuterR, FCenterZ + DirZ * OuterR, SX2, SY2, SZ2) then
    begin
      LAxisPaint.Color := AColor;
      ACanvas.DrawLine(SX1, SY1, SX2, SY2, LAxisPaint);
      ACanvas.DrawCircle(SX2, SY2, 1.8, LAxisPaint);
      ACanvas.DrawSimpleText(ALabel, SX2 + 5.0, SY2 + 4.0, LAxisFont, LAxisPaint);
    end;
  end;

  procedure DrawCurSysMarker;
  const
    TRI_HALF_W = 5.0;
    TRI_H = 12.0;
  var
    CurSys: TStarSystem;
    SX, SY, SZ: Single;
    Path: ISkPath;
    Builder: ISkPathBuilder;
    OFFSET_Y: Single;
  begin
    CurSys := DataSrc.CurrentSystem;
    if CurSys = nil then Exit;

    if not Project3D(CurSys.StarPosX, CurSys.StarPosY, CurSys.StarPosZ, SX, SY, SZ) then
      Exit;

    if (SX < -20.0) or (SX > ADest.Width + 20.0) or
       (SY < -20.0) or (SY > ADest.Height + 20.0) then
      Exit;

    OFFSET_Y := EnsureRange(0.70 * Scale, 1.5, 8.0) + 2.0;

    Builder := TSkPathBuilder.Create;
    Builder.MoveTo(SX, SY - OFFSET_Y);
    Builder.LineTo(SX - TRI_HALF_W, SY - OFFSET_Y - TRI_H);
    Builder.LineTo(SX + TRI_HALF_W, SY - OFFSET_Y - TRI_H);
    Builder.Close;
    Path := Builder.Detach;

    ACanvas.DrawPath(Path, LCurSysPaint);
  end;

  procedure DrawRoute_old;
  var
    r: Integer;
    Sys1, Sys2: TStarSystem;
    SX1, SY1, SZ1, SX2, SY2, SZ2: Single;
    AvgZ, DepthT: Single;
    Alpha: Byte;
    ARoute: TSystemList;
  begin
    ARoute := StarMapForm.Route;
    if (ARoute = nil) or (ARoute.Count < 2) then Exit;

    for r := 0 to ARoute.Count - 2 do
    begin
      Sys1 := TStarSystem(ARoute.Objects[r]);
      Sys2 := TStarSystem(ARoute.Objects[r + 1]);
      if (Sys1 = nil) or (Sys2 = nil) then Continue;

      if Project3D(Sys1.StarPosX, Sys1.StarPosY, Sys1.StarPosZ, SX1, SY1, SZ1) and
         Project3D(Sys2.StarPosX, Sys2.StarPosY, Sys2.StarPosZ, SX2, SY2, SZ2) then
      begin
        AvgZ := (SZ1 + SZ2) * 0.5;
        DepthT := EnsureRange(0.5 + ((FCameraDist - AvgZ) / (2.0 * SPHERE_RADIUS)), 0.0, 1.0);

        LRoutePaint.StrokeWidth := 1.1 + (DepthT * 1.4);
        Alpha := Round(45 + (DepthT * 165));
        LRoutePaint.Color := (Alpha shl 24) or $00FF8C00;

        ACanvas.DrawLine(SX1, SY1, SX2, SY2, LRoutePaint);
      end;
    end;
  end;

  procedure DrawRoute;
  const
    WAVE_LEN   = 90.0;   // px, trough to crest (full cycle = 2x this)
    WAVE_SPEED = 70.0;   // px/s along the route direction (negate to reverse)
    WAVE_LO    = 0.35;   // trough alpha as a fraction of the depth alpha
  var
    r: Integer;
    Sys1, Sys2: TStarSystem;
    SX1, SY1, SZ1, SX2, SY2, SZ2: Single;
    AvgZ, DepthT: Single;
    Alpha: Byte;
    ARoute: TSystemList;
    SegLen, UX, UY, Cum, Ph, Off: Single;
    P0, P1: TPointF;
  begin
    ARoute := StarMapForm.Route;
    if (ARoute = nil) or (ARoute.Count < 2) then Exit;

    Cum := 0.0;                                            // screen length of the segments drawn so far
    Ph := (GetTickCount mod 100000) * 0.001 * WAVE_SPEED;  // how far the wave has travelled

    for r := 0 to ARoute.Count - 2 do
    begin
      Sys1 := TStarSystem(ARoute.Objects[r]);
      Sys2 := TStarSystem(ARoute.Objects[r + 1]);
      if (Sys1 = nil) or (Sys2 = nil) then Continue;

      if Project3D(Sys1.StarPosX, Sys1.StarPosY, Sys1.StarPosZ, SX1, SY1, SZ1) and
         Project3D(Sys2.StarPosX, Sys2.StarPosY, Sys2.StarPosZ, SX2, SY2, SZ2) then
      begin
        AvgZ := (SZ1 + SZ2) * 0.5;
        DepthT := EnsureRange(0.5 + ((FCameraDist - AvgZ) / (2.0 * SPHERE_RADIUS)), 0.0, 1.0);

        LRoutePaint.StrokeWidth := 1.1 + (DepthT * 1.4);
        Alpha := Round(45 + (DepthT * 165));

        SegLen := Sqrt(Sqr(SX2 - SX1) + Sqr(SY2 - SY1));

        if SegLen < 1.0 then
        begin
          // rotating (or degenerate segment): the plain line as before
          LRoutePaint.Shader := nil;
          LRoutePaint.Color := (Alpha shl 24) or $00FF8C00;
        end
        else
        begin
          UX := (SX2 - SX1) / SegLen;
          UY := (SY2 - SY1) / SegLen;

          // position of the wave start relative to this segment; wrapped to keep numbers small
          Off := Ph - Cum;
          Off := Off - Floor(Off / (2.0 * WAVE_LEN)) * (2.0 * WAVE_LEN);

          P0 := TPointF.Create(SX1 + UX * Off, SY1 + UY * Off);
          P1 := TPointF.Create(P0.X + UX * WAVE_LEN, P0.Y + UY * WAVE_LEN);

          LRoutePaint.Shader := TSkShader.MakeGradientLinear(P0, P1,
            (Byte(Round(Alpha * WAVE_LO)) shl 24) or $00FF8C00,
            (Alpha shl 24) or $00FF8C00,
            TSkTileMode.Mirror);
          LRoutePaint.Color := $FF000000; // paint alpha multiplies the shader's, keep it opaque
        end;

        if r = 0 then
          DrawEmoji(SX1, SY1 + 6, 20, Alpha, EMOJI_FLAG_WHITE);
        if r = ARoute.Count - 2 then
          DrawEmoji(SX2, SY2 + 6, 20, Alpha, EMOJI_FLAG_CHEQ);

        ACanvas.DrawLine(SX1, SY1, SX2, SY2, LRoutePaint);
        Cum := Cum + SegLen;
      end;
    end;
  end;

  procedure DrawTerritories;
  var
    Pair: TPair<string, TGroupBounds>;
    Bounds: TGroupBounds;
    SX, SY, SZ: Single;
    TextW: Single;
    Alpha: Byte;
    Scale: Single;
  begin
    if (FTerritories = nil) or (FTerritories.Count = 0) then Exit;

    SetLength(FTerrBoxes, FTerritories.Count);
    FTerrBoxCount := 0;

    for Pair in FTerritories do
    begin
      Bounds := Pair.Value;

      if not Project3D(Bounds.CenterX, Bounds.CenterY, Bounds.CenterZ, SX, SY, SZ) then
        Continue;

      if (SX < -100.0) or (SX > ADest.Width + 100.0) or
         (SY < -50.0) or (SY > ADest.Height + 50.0) then
        Continue;

      Scale := FOCAL_LENGTH / SZ;
      LTerritoryFont.Size := EnsureRange(Scale * 10.0, 16.0, 32.0);

      Alpha := Round(EnsureRange(Scale * 15.0, 24.0, 62.0));
      if Pair.Key = FHoveredGroup then
        Alpha := 127;

      LTerritoryPaint.Color := (Alpha shl 24) or $00C8D2DC;

      TextW := LTerritoryFont.MeasureText(Pair.Key);
      ACanvas.DrawSimpleText(
        Pair.Key,
        SX - (TextW * 0.5),
        SY + (LTerritoryFont.Size * 0.35),
        LTerritoryFont,
        LTerritoryPaint
      );

      //if Pair.Key = ActiveGroup then
      begin
        FTerrBoxes[FTerrBoxCount].Name := Pair.Key;
        FTerrBoxes[FTerrBoxCount].X := SX;
        FTerrBoxes[FTerrBoxCount].Y := SY;
        FTerrBoxes[FTerrBoxCount].HalfW := TextW * 0.5 + 8.0;
        FTerrBoxes[FTerrBoxCount].HalfH := LTerritoryFont.Size * 0.6;
        FTerrBoxes[FTerrBoxCount].Alpha := Alpha;
        Inc(FTerrBoxCount);
      end;
    end;
  end;

  // dashed line from an own colony toward the sign of the active task group
  procedure DrawTerritoryLink(const ASys: TStarSystem; AX, AY: Single);
  var
    j: Integer;
    GroupName: string;
    DX, DY, T: Single;
    Alpha: Byte;
    Phase: Integer;

   //gradient version
    const
      WAVE_LEN   = 90.0;   // px from trough to crest (full cycle = 2x this)
      WAVE_SPEED = 70.0;   // px/s, positive = travels colony -> sign
      WAVE_LO    = 32;     // trough alpha
      WAVE_HI    = 127;    // crest alpha
    var
      EX, EY, Len, UX, UY, Ph: Single;
      P0, P1: TPointF;
  begin
    GroupName := ASys.TaskGroup;
    if GroupName = '' then Exit;

    //hmmm...
    if (GroupName <> FActiveGroup) and (GroupName <> FHoveredGroup) then Exit;

    for j := 0 to FTerrBoxCount - 1 do
      if FTerrBoxes[j].Name = GroupName then
      begin
        DX := AX - FTerrBoxes[j].X;
        DY := AY - FTerrBoxes[j].Y;
        if (Abs(DX) < 0.01) and (Abs(DY) < 0.01) then Exit;

        // where the ray sign -> colony leaves the sign's text box
        if FTerrBoxes[j].HalfW * Abs(DY) < FTerrBoxes[j].HalfH * Abs(DX) then
          T := FTerrBoxes[j].HalfW / Abs(DX)
        else
          T := FTerrBoxes[j].HalfH / Abs(DY);
        if T >= 1.0 then Exit; // colony sits inside the text box

        //test, diferrent effects on selected and hovered group
        if GroupName = FActiveGroup then
        begin
          EX := FTerrBoxes[j].X + DX * T;      // line end, on the sign's text box
          EY := FTerrBoxes[j].Y + DY * T;

          Len := Sqrt(Sqr(EX - AX) + Sqr(EY - AY));
          if Len < 1.0 then Exit;
          UX := (EX - AX) / Len;              // unit vector colony -> sign
          UY := (EY - AY) / Len;

          // how far the pattern has travelled; mod keeps the Single precise
          Ph := (GetTickCount mod 100000) * 0.001 * WAVE_SPEED;

          // gradient axis starts Ph px along the line, one half-period long
          P0 := TPointF.Create(AX + UX * Ph, AY + UY * Ph);
          P1 := TPointF.Create(P0.X + UX * WAVE_LEN, P0.Y + UY * WAVE_LEN);

          // Mirror tiling repeats it as trough-crest-trough-crest along the whole line
          LTerritoryLinkPaint.Shader := TSkShader.MakeGradientLinear(
            P0, P1,
            (WAVE_LO shl 24) or $00C8D2DC,
            (WAVE_HI shl 24) or $00C8D2DC,
            TSkTileMode.Mirror);
          LTerritoryLinkPaint.Color := $FF000000;   // paint alpha multiplies the shader's; keep it opaque

          ACanvas.DrawLine(AX, AY, EX, EY, LTerritoryLinkPaint);
        end else begin

          //line is dashed, alpha 50% brighter
          if not FAnimate then
            Alpha := Byte(Min(255, FTerrBoxes[j].Alpha * 3 div 2))
          else
          begin
            Phase := 2000 - Abs(Integer(GetTickCount mod 4000) - 2000);
            Alpha := 32 + (Phase * 95) div 2000;
          end;
          LTerritoryLinkPaint.Shader := nil;
          LTerritoryLinkPaint.Color := (Alpha shl 24) or $00C8D2DC;
          ACanvas.DrawLine(AX, AY, FTerrBoxes[j].X + DX * T, FTerrBoxes[j].Y + DY * T, LTerritoryLinkPaint);
        end;

        Exit;
      end;
  end;

  procedure DrawBubble(AX, AY, RadiusLY: Single; AAlpha: Byte; ABaseColor: TAlphaColor);
  var
    BubbleRadius: Single;
    LightCenter: TPointF;
    Colors: TArray<TAlphaColor>;
    Positions: TArray<Single>;
    C1, C2, C3: TAlphaColor;
    RGB: Cardinal;
  begin
    if AAlpha < 5 then Exit;
    BubbleRadius := EnsureRange(RadiusLY * BubbleScale, 0.0, 180.0);
    if BubbleRadius < 4.0 then Exit;

    RGB := ABaseColor and $00FFFFFF;

    LightCenter := TPointF.Create(AX - BubbleRadius * 0.3, AY - BubbleRadius * 0.3);

    C1 := (Byte(Round(AAlpha * 0.45)) shl 24) or RGB;
    C2 := (Byte(Round(AAlpha * 0.15)) shl 24) or RGB;
    C3 := (Byte(Round(AAlpha * 0.65)) shl 24) or RGB;

    Colors := [C1, C2, C3];
    Positions := [0.0, 0.72, 1.0];

    LBubblePaint.Shader := TSkShader.MakeGradientRadial(
      LightCenter,
      BubbleRadius * 1.15,
      Colors,
      Positions,
      TSkTileMode.Clamp
    );

    ACanvas.DrawCircle(AX, AY, BubbleRadius, LBubblePaint);
  end;

  procedure DrawViewportInfo;
  var
    HudLines: TArray<string>;
    LineIdx, FPS: Integer;
    LineW, PosX, PosY: Single;
    HudFont: ISkFont;
    HudPaint: ISkPaint;

    procedure AddLine(const AText: string);
    begin
      HudLines := HudLines + [AText];
    end;

  begin
    HudLines := nil;

    if FShowSphere then
      AddLine(Format('Sphere Radius: %.0f LY', [SPHERE_RADIUS]));

    if FRenderInfo then
    begin
      AddLine(Format('Center: %.1f  %.1f  %.1f LY', [FCenterX, FCenterY, FCenterZ]));
      AddLine(Format('Camera Dist: %.1f LY', [FCameraDist]));

      if FLockForwardY then
        AddLine('Nav Mode: XZ Plane')
      else
        AddLine('Nav Mode: Free 3D');

      if FAnimate then
        if Stopwatch.ElapsedMilliseconds > 0 then
        begin
          FPS := Min(1000 div LAvgFrameTime, 1000 div AnimateTimer.Interval);
          AddLine(Format('FPS: %d (%d ms), Timer: %d ms', [FPS, LAvgFrameTime, AnimateTimer.Interval]));
        end;
    end;

    if Length(HudLines) = 0 then Exit;

    HudFont := TSkFont.Create(TSkTypeface.MakeDefault, 12);
    HudPaint := TSkPaint.Create;
    HudPaint.AntiAlias := True;
    HudPaint.Color := $B0A8C8E8;

    for LineIdx := 0 to High(HudLines) do
    begin
      LineW := HudFont.MeasureText(HudLines[LineIdx]);
      PosX := ADest.Width - LineW - 14.0;
      PosY := ADest.Height - 14.0 - ((High(HudLines) - LineIdx) * 18.0);
      ACanvas.DrawSimpleText(HudLines[LineIdx], PosX, PosY, HudFont, HudPaint);
    end;
  end;

  procedure DrawSystemTooltip(const AProj: TProjectedSys);
  const
    PAD_X = 10.0;
    PAD_Y = 8.0;
    LINE_HEIGHT = 17.0;
  var
    InfoLines: TArray<string>;
    LineIdx: Integer;
    MaxW, LineW, BoxW, BoxH, BoxX, BoxY, TextY: Single;
    BoxRect: TRectF;
    HudFont: ISkFont;
    TextPaint, BgPaint, BorderPaint: ISkPaint;
    Sys: TStarSystem;
    s: string;

    procedure AddLine(const AText: string);
    begin
      if AText = '' then Exit;
      InfoLines := InfoLines + [AText];
    end;

  begin
    Sys := FSystems[AProj.SysIndex];

    InfoLines := nil;

    if Sys.ArchitectName <> '' then
      AddLine('Architect: ' + Sys.ArchitectName);

    if Sys.Bodies <> nil then
    begin
      AddLine(Format('%s, known bodies: %d',
        [Sys.Bodies.BodyByIdx[0].BodyType,Sys.Bodies.Count]));
    end;

    if Sys.Population > 0 then
    begin
      AddLine(Format('Population: %.0n', [Sys.Population * 1.0]));
      AddLine(Format('Security: %s', [Sys.SystemSecurity]));
    end;

    AddLine(Sys.PowerPlayStatus);

    if Sys.Factions <> '' then
      AddLine('Factions: ' + Sys.GetFactions_maxcnt(4));

    AddLine('Last Update: ' + Sys.GetLastUpdate_nice);

    if Sys.Comment <> '' then
      AddLine('!' + Sys.Comment);

    if Length(InfoLines) = 0 then Exit;

    HudFont := TSkFont.Create(TSkTypeface.MakeDefault, 12);

    MaxW := 0.0;
    for LineIdx := 0 to High(InfoLines) do
    begin
      LineW := HudFont.MeasureText(InfoLines[LineIdx]);
      if LineW > MaxW then
        MaxW := LineW;
    end;

    BoxW := MaxW + (PAD_X * 2.0);
    BoxH := (Length(InfoLines) * LINE_HEIGHT) + (PAD_Y * 2.0) - 3.0;

    BoxX := AProj.SX + 11.0;
    if (SysSelected <> nil) and (SysSelected <> Sys) then
      BoxY := AProj.SY + 26.0
    else
      BoxY := AProj.SY + 12.0;

    if BoxX + BoxW > ADest.Width - 10.0 then
      BoxX := ADest.Width - BoxW - 10.0;
    if BoxY + BoxH > ADest.Height - 10.0 then
      BoxY := AProj.SY - BoxH - 12.0;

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
        s := Copy(s,2);
        TextPaint.Color := $F0FFFFFF;
        HudFont.SkewX := -0.20;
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


  procedure DrawLockedInfo;
  var
    HudFont: ISkFont;
    HudPaint: ISkPaint;
    Sys: TStarSystem;
  begin
    if SysLocked = nil then Exit;

    Sys := SysLocked;

    HudFont := TSkFont.Create(TSkTypeface.MakeDefault, 12);
    HudPaint := TSkPaint.Create;
    HudPaint.AntiAlias := True;
    HudPaint.Color := $D0FFE066;

    ACanvas.DrawSimpleText('Locked system: ' + Sys.StarSystem + ', Esc to unlock', 14.0, 24.0, HudFont, HudPaint);
    ACanvas.DrawSimpleText(
      Format('Coords: %.1f  %.1f  %.1f LY', [Sys.StarPosX, Sys.StarPosY, Sys.StarPosZ]),
      14.0, 42.0, HudFont, HudPaint
    );
  end;

begin

//temp - move to OnDataSrcUpdate method
//this only works as long as ApplyFilter is using Redraw only
  if FSystems <> nil then
    if Length(FSysFlags) <> FSystems.Count then
      ApplyFilter(false);

  Stopwatch := TStopwatch.StartNew;

  BubbleScale := FOCAL_LENGTH / FCameraDist;

  ScreenCenterX := ADest.Width * 0.5;
  ScreenCenterY := ADest.Height * 0.5;

  SinCos(FAngleX, SinX, CosX);
  SinCos(FAngleY, SinY, CosY);

  DrawBackground;

  FTerrBoxCount := 0;
  if FShowTerritories then
    DrawTerritories;

  if FShowPlaneDisc then
  begin
    DrawXZPlaneDisc;
    if not FShowSphere then
      DrawSphereRing(1);
  end;

  if FShowSphere then
  begin
    DrawSphereRing(0);
    DrawSphereRing(1);
    DrawSphereRing(2);

    DrawAxisPin( 1,  0,  0, '+X', $99FF6666);
    DrawAxisPin(-1,  0,  0, '-X', $55FF6666);
    DrawAxisPin( 0,  1,  0, '+Y', $9966FF88);
    DrawAxisPin( 0, -1,  0, '-Y', $5566FF88);
    DrawAxisPin( 0,  0,  1, '+Z', $9966AAFF);
    DrawAxisPin( 0,  0, -1, '-Z', $5566AAFF);
  end;

  if (FSystems = nil) or (FSystems.Count = 0) then Exit;

  SysSelected := nil;
  if (FSelectedSys > -1) and (FSelectedSys < FSystems.Count) then
    SysSelected := FSystems[FSelectedSys];

  SysLocked := nil;
  if (FLockedSys > -1) and (FLockedSys < FSystems.Count) then
    SysLocked := FSystems[FLockedSys];

  if Length(FProjected) <> FSystems.Count then
    SetLength(FProjected, FSystems.Count);

  FProjectedCount := 0;

  MaxScanDistSq := Sqr(SPHERE_RADIUS);
  DoubleScanDistSq := Sqr(SPHERE_RADIUS * 2);

  for i := 0 to FSystems.Count - 1 do
  begin
    if FFilterActive then
      if not FSysFlags[i].Visible then
        if not FDimNoHide then
          Continue;

    Sys := FSystems[i];

    DistFromCenterSq := Sqr(Sys.StarPosX - FCenterX) +
                        Sqr(Sys.StarPosY - FCenterY) +
                        Sqr(Sys.StarPosZ - FCenterZ);

    InRange := 0;
    if DistFromCenterSq <= MaxScanDistSq then
      InRange := 1
    else
    if DistFromCenterSq <= DoubleScanDistSq then
      InRange := 2;

    // own colonies of the active group excluded from culling (for territory links)
    LKeepOwn := (FTerrBoxCount > 0) and Sys.IsOwnColony and
      ((Sys.TaskGroup = FActiveGroup) or (Sys.TaskGroup = FHoveredGroup));

    if InRange = 0 then
      if not LKeepOwn then
      if Sys.Comment = '' then
      if DistFromCenterSq > 4 * DoubleScanDistSq then
        Continue;

    if not Project3D(Sys.StarPosX, Sys.StarPosY, Sys.StarPosZ, ScrX, ScrY, Z2) then
      Continue;

    CullMargin := 30;
    if (FPopBubbles or FScoreBubbles)  and (InRange > 0) and (Sys.Population > 1000000) then
      CullMargin := 180.0;

    if not LKeepOwn then
      if (ScrX < -CullMargin) or (ScrX > ADest.Width + CullMargin) or
         (ScrY < -CullMargin) or (ScrY > ADest.Height + CullMargin) then
        Continue;

    Scale := FOCAL_LENGTH / Z2;

    if Sys.Population > 100000000 then // 100 mil.
      Radius := EnsureRange(0.70 * Scale, 1.5, 8.0)
    else
      Radius := EnsureRange(0.50 * Scale, 1.0, 6.0);

    FProjected[FProjectedCount] := TProjectedSys.Create(i, ScrX, ScrY, Z2, Radius, InRange);
    Inc(FProjectedCount);
  end;

  //sort projected
  if FProjectedCount > 1 then
    TArray.Sort<TProjectedSys>(FProjected, FDepthComparer, 0, FProjectedCount);

  //now paint the systems
  HoverProjIdx := -1;

  for i := 0 to FProjectedCount - 1 do
  begin
    Proj := FProjected[i];

    SysIdx := Proj.SysIndex;
    Sys := FSystems[SysIdx];

    LDimmed := False;
    if FFilterActive then
      if not FSysFlags[SysIdx].Visible then
        if FDimNoHide then
          LDimmed := True;

    ScrX := Proj.SX;
    ScrY := Proj.SY;
    Scale := FOCAL_LENGTH / Proj.Z;
    Radius := Proj.Radius;

    if Sys.Population > 0 then
      LPaint := LBasePaint
    else
    begin
      LPaint := LHollowPaint;
      Radius := Max(0.5, Radius - LHollowPaint.StrokeWidth / 2);
    end;

    LFont.Size := 6 + Round(EnsureRange(Radius, 2, 8));

    LSpriteType := stHollowCircle;
    if Radius < 1.8 then
      LSpriteType := stCircle
    else
      if (Sys.ArchitectName <> '') then
      begin
        LSpriteType := stHollowStar;
        if Sys.Population > 1000000000 then //1 bil.
          LSpriteType := stGlowStar
        else
        if Sys.Population > 10000000 then //10 mil.
          LSpriteType := stStar;
      end
      else
      begin
        if Sys.Population > 1000000000 then //1 bil.
          LSpriteType := stGlowCircle
        else
        if Sys.Population > 0 then
          LSpriteType := stCircle;
      end;

    if (Proj.InRange = 1) or (SysIdx = FHoveredSys) or (SysIdx = FSelectedSys) then
    begin
      Alpha := Round(EnsureRange(Scale * 65.0, 150.0, 255.0));
      if (Proj.Z > FCameraDist) and (SysIdx <> FHoveredSys) and (SysIdx <> FSelectedSys) then
        Alpha := Round(Alpha * 0.80); // 20% dimming
      LPaint.Color := (Alpha shl 24) or $00FFFFFF;
    end else begin
      Alpha := Round(EnsureRange(Scale * 22.0, 35.0, 85.0));
      if Proj.InRange = 2 then
        LPaint.Color := (Alpha shl 24) or $00D8D8D8
      else
        LPaint.Color := (Alpha shl 24) or $00889BB8;
    end;

    if LDimmed then LPaint.Color := ($32 shl 24) or (LPaint.Color and $00FFFFFF);

    if Proj.InRange > 0 then
    begin
      BubbleAlpha := Round(Alpha * 0.65);
      if LDimmed then BubbleAlpha := BubbleAlpha div 4;

      if FPopBubbles then
      if Sys.Population > 1000000 then
        if Sys.IsOwnColony then
          DrawBubble(ScrX, ScrY, FSysFlags[SysIdx].NormPopulation, BubbleAlpha, $0040E0D0)
        else
          DrawBubble(ScrX, ScrY, FSysFlags[SysIdx].NormPopulation, BubbleAlpha, $0050B8FF);

      if FScoreBubbles then
        DrawBubble(ScrX, ScrY, FSysFlags[SysIdx].NormScore, BubbleAlpha, $D0FFE066);

      if FMineBubbles then
        DrawBubble(ScrX, ScrY, FSysFlags[SysIdx].MiningValue, BubbleAlpha, $D0F8CDDA);

      if FBodiesBubbles then
        DrawBubble(ScrX, ScrY, FSysFlags[SysIdx].Bodies / 4, BubbleAlpha, $D0BDC3C7);

      if FBioBubbles then
        DrawBubble(ScrX, ScrY, FSysFlags[SysIdx].Biologicals / 2, BubbleAlpha, $D050C878);
    end;

    if FYCues then
      if ((Proj.InRange = 1) or (SysIdx = FHoveredSys)) and (Abs(Sys.StarPosY - FCenterY) > 0.1) then
      begin
        LineLen := 60 * Abs(Sys.StarPosY - FCenterY) / SPHERE_RADIUS;

        if Sys.StarPosY > FCenterY then
          ACanvas.DrawLine(ScrX, ScrY, ScrX, ScrY + LineLen, LLineUpPaint)
        else
          ACanvas.DrawLine(ScrX, ScrY, ScrX, ScrY - LineLen, LLineDownPaint);
      end;

    // faint link from own colony toward its territory sign, under the sprite
    if (FTerrBoxCount > 0) and Sys.IsOwnColony and not LDimmed then
      DrawTerritoryLink(Sys, ScrX, ScrY);

    case LSpriteType of
      stHollowCircle:
        ACanvas.DrawCircle(ScrX, ScrY, Radius, LPaint);
      stCircle:
        ACanvas.DrawCircle(ScrX, ScrY, Radius, LPaint);
      stGlowCircle:
        begin
          ACanvas.DrawCircle(ScrX, ScrY, Radius * 2.0, LGlowPaint);
          ACanvas.DrawCircle(ScrX, ScrY, Radius, LPaint);
        end;
      stHollowStar:
        DrawStar(ScrX, ScrY, Radius * 0.8, LPaint, FHollowStarSprite);
      stStar:
        DrawStar(ScrX, ScrY, Radius, LPaint, FStarSprite);
      stGlowStar:
        begin
          ACanvas.DrawCircle(ScrX, ScrY, Radius * 1.8, LGlowPaint);
          DrawStar(ScrX, ScrY, Radius, LPaint, FStarSprite);
        end;
    end;

    LPrintSysLabel := False;
    if SysIdx <> FHoveredSys then
    begin
      if Sys = DataSrc.CurrentSystem then
        LPrintSysLabel := True;
      if SysIdx = FSelectedSys then
        LPrintSysLabel := True;
      if FSysFlags[SysIdx].Highlighted then
        LPrintSysLabel := True;
      if Scale > 3.8 then
      begin
        if Sys.Population > 1000000000 then
          LPrintSysLabel := True;
        if FAllLabels and (Proj.InRange = 1) then
          LPrintSysLabel := True;
        if FShowRoute then
          if StarMapForm.Route <> nil then
            if StarMapForm.Route.IndexOfObject(Sys) > -1 then
              LPrintSysLabel := True;
      end;
    end;
    if LPrintSysLabel then
    begin
      LFont.GetMetrics(Metrics);
      TxtSh := 9.0 + (Radius / 2) * Ord(LSpriteType in [stHollowStar,stStar,stGlowStar]);
      LineY := ScrY + TxtSh + Metrics.Descent + 1.5;

      if (Sys.Altername <> '') and Opts.Flags['ShowAlterNames'] then
      begin
        DrawRichText(Sys.Altername, ScrX + TxtSh, ScrY + TxtSh, LFont, LSubTextPaint, TextW);
      end else begin
        s := Sys.StarSystem;
        if FAllLabels and (Proj.InRange = 1) and (SysIdx <> FSelectedSys) then
          s := GetStarSystemAbbrev(s);
        ACanvas.DrawSimpleText(s, ScrX + TxtSh, ScrY + TxtSh, LFont, LSubTextPaint);
        TextW := LFont.MeasureText(s);
      end;

      if SysIdx = FSelectedSys then
        ACanvas.DrawLine(ScrX + TxtSh, LineY, ScrX + TxtSh + TextW, LineY, LGoldUnderlinePaint);
    end;

    if SysIdx = FHoveredSys then
      HoverProjIdx := i;
  end;

  if FShowRoute then DrawRoute;
  if FCurSysMarker then DrawCurSysMarker;

  DrawLockedInfo;

  if HoverProjIdx <> -1 then
  begin
    Proj := FProjected[HoverProjIdx];
    Sys := FSystems[Proj.SysIndex];

    LFont.Size := 14;

    ACanvas.DrawCircle(Proj.SX, Proj.SY, Proj.Radius + 4.5, LHoverRingPaint);
    ACanvas.DrawSimpleText(Sys.StarSystem, Proj.SX + Proj.Radius + 8.0, Proj.SY + 4.0, LFont, LTextPaint);

    if Proj.SysIndex = FSelectedSys then
    begin
      LFont.GetMetrics(Metrics);
      TextW := LFont.MeasureText(Sys.StarSystem);
      LineY := Proj.SY + 4.0 + Metrics.Descent + 1.5;
      ACanvas.DrawLine(Proj.SX + Proj.Radius + 8.0, LineY, Proj.SX + Proj.Radius + 8.0 + TextW, LineY, LGoldUnderlinePaint);
    end;

    if (SysSelected <> nil) and (SysSelected <> Sys) then
      ACanvas.DrawSimpleText(Format('%.2f Ly', [SysSelected.DistanceTo(Sys)]),
        Proj.SX + 20.0, Proj.SY + 18.0, LFont, LSubTextPaint);

    DrawSystemTooltip(Proj);
  end;

  Stopwatch.Stop;

  FWatchA[FWatchAIdx] := Stopwatch.ElapsedMilliseconds;
  FWatchAIdx := (FWatchAIdx + 1) mod 10;
  if FWatchACnt < 10 then Inc(FWatchACnt);
  LAvgFrameTime := Ceil(Sum(Slice(FWatchA, FWatchACnt)) / FWatchACnt);

  DrawViewportInfo;

  if FAnimate then
  begin
    if (LAvgFrameTime >= AnimateTimer.Interval) and (AnimateTimer.Interval < 100) then
      AnimateTimer.Interval := AnimateTimer.Interval + 3
    else if (LAvgFrameTime < AnimateTimer.Interval * 0.65) and (AnimateTimer.Interval > BASE_INTERVAL) then
      AnimateTimer.Interval := AnimateTimer.Interval - 1;
  end;

end;

procedure TStarMap3DForm.SkPaintBoxMouseDown(Sender: TObject;
  Button: TMouseButton; Shift: TShiftState; X, Y: Integer);
begin
  ActiveControl := nil;
  FLastMouse.X := X;
  FLastMouse.Y := Y;
  FDragging := 1;
end;

procedure TStarMap3DForm.SkPaintBoxMouseMove(Sender: TObject;
  Shift: TShiftState; X, Y: Integer);
var
  DistSq, HitRadiusSq, DX, DY, PanScale: Single;
  SinX, CosX, SinY, CosY: Single;
  ForwardX, ForwardY, ForwardZ: Single;
  i, NewHover: Integer;
  NewHoverGrp: string;
begin
  if FDragging = 1 then
    if (Abs(FLastMouse.X - X) > 2) or (Abs(FLastMouse.Y - Y) > 2) then
      FDragging := 2;

  if not self.Active then
  begin
    FDragging := 0;
    Exit;
    //no hovering when inactive either
  end;

  if FDragging = 2 then
  begin

    if (ssLeft in Shift) and (ssRight in Shift) then
    begin
      if FLockedSys = -1 then
      begin
        PanScale := FCameraDist / FOCAL_LENGTH;
        DX := -(X - FLastMouse.X) * PanScale;
        DY := -(Y - FLastMouse.Y) * PanScale;

        if ssShift in Shift then
          DY := DY * 5.0;

        SinCos(FAngleX, SinX, CosX);
        SinCos(FAngleY, SinY, CosY);

        if FLockForwardY then
        begin
          // XZ only vector, no Y component
          ForwardX := SinY;
          ForwardZ := CosY;
          ForwardY := 0;
        end
        else
        begin
          // along the view line perpendicular to the screen
          ForwardX := SinY * CosX;
          ForwardY := -SinX;
          ForwardZ := CosY * CosX;
        end;

        FCenterX := FCenterX + (DX * CosY) + ForwardX * DY;
        FCenterY := FCenterY + ForwardY * DY;
        FCenterZ := FCenterZ - (DX * SinY) + ForwardZ * DY;
        SkPaintBox.Redraw;
      end;
      FLastMouse := Point(X, Y);
      Exit;
    end;

    if ssLeft in Shift then
    begin
      FAngleY := FAngleY + (X - FLastMouse.X) * 0.004;
      FStartAngleY := FAngleY;
      FRotateVector := 1.0;
      FAngleX := FAngleX + (Y - FLastMouse.Y) * 0.004;
      FLastMouse := Point(X, Y);
      SkPaintBox.Redraw;
      Exit;
    end;

    if FLockedSys = -1 then
    if ssRight in Shift then
    begin
      PanScale := FCameraDist / FOCAL_LENGTH;
      DX := -(X - FLastMouse.X) * PanScale;
      DY := -(Y - FLastMouse.Y) * PanScale;

      SinCos(FAngleX, SinX, CosX);
      SinCos(FAngleY, SinY, CosY);

      FCenterX := FCenterX + (DX * CosY) - (DY * SinX * SinY);
      FCenterY := FCenterY - (DY * CosX);
      FCenterZ := FCenterZ - (DX * SinY) - (DY * SinX * CosY);

      FLastMouse := Point(X, Y);
      SkPaintBox.Redraw;
      Exit;
    end;
    Exit;
  end;

  NewHover := -1;
  for i := FProjectedCount - 1 downto 0 do
  begin
    HitRadiusSq := Sqr(Max(10.0, FProjected[i].Radius + 4.0));
    DistSq := Sqr(X - FProjected[i].SX) + Sqr(Y - FProjected[i].SY);
    if DistSq < HitRadiusSq then
    begin
      NewHover := FProjected[i].SysIndex;
      Break;
    end;
  end;

  if NewHover <> FHoveredSys then
  begin
    FHoveredSys := NewHover;
    if FHoveredSys <> -1 then
      SkPaintBox.Cursor := crHandPoint
    else
      SkPaintBox.Cursor := crDefault;
    SkPaintBox.Redraw;
    if (FHoveredSys <> -1) and SystemMapForm.Visible then
      SystemMapForm.SetSystem(FSystems[FHoveredSys]);
  end;

  if FHoveredSys = -1 then
  begin
    NewHoverGrp := '';
    for i := 0 to FTerrBoxCount - 1 do
      if Abs(X - FTerrBoxes[i].X) < FTerrBoxes[i].HalfW then
      if Abs(Y - FTerrBoxes[i].Y) < FTerrBoxes[i].HalfH then
      begin
        NewHoverGrp := FTerrBoxes[i].Name;
        break;
      end;

    if NewHoverGrp <> FHoveredGroup then
    begin
      FHoveredGroup := NewHoverGrp;
      SkPaintBox.Redraw;
    end;
  end;

end;

procedure TStarMap3DForm.SkPaintBoxMouseUp(Sender: TObject;
  Button: TMouseButton; Shift: TShiftState; X, Y: Integer);
var
  pt: TPoint;
  Sys: TStarSystem;
begin
  if (Button = mbLeft) and (FDragging < 2) then
  begin
    if ssShift in Shift then
    begin
      if (FHoveredSys > -1) and (StarMapForm.Route <> nil) then
      begin
        if (StarMapForm.Route.Count = 0) and (FSelectedSys > -1) and (FSelectedSys <> FHoveredSys) then
        begin
          Sys := FSystems[FSelectedSys];
          StarMapForm.Route.AddObject(Sys.StarSystem, Sys);
        end;

        Sys := FSystems[FHoveredSys];
        if StarMapForm.Route.IndexOf(Sys.StarSystem) > -1 then
        begin
          StarMapForm.Route.RemoveFromName(Sys.StarSystem, False);
          if StarMapForm.Route.Count = 1 then
            StarMapForm.Route.Clear;
        end
        else
          StarMapForm.Route.AddObject(Sys.StarSystem, Sys);

        if not FShowRoute then
        begin
          FShowRoute := True;
          RouteCheck.Checked := True;
        end;

        SkPaintBox.Redraw;
        if StarMapForm.Visible then
          StarMapForm.PaintBoxPaint(nil);
      end;
    end
    else
    begin
      if FHoveredSys <> FSelectedSys then
      begin
        FSelectedSys := FHoveredSys;
        SkPaintBox.Redraw;
      end;
    end;
  end;

  if (Button = mbRight) and (FDragging < 2) then
  begin
    pt := Mouse.CursorPos;
    if FHoveredSys > -1 then
      StarMapForm.SelectSystem(FSystems[FHoveredSys],false)
    else
      StarMapForm.SelectSystem(nil,false);
    StarMapForm.PopupMenu.Popup(pt.X,pt.Y);
  end;

  if not ((ssLeft in Shift) or (ssRight in Shift)) then
    FDragging := 0;
end;


procedure TStarMap3DForm.SuggestListClick(Sender: TObject);
begin
  if SuggestList.ItemIndex < 0 then Exit;
  SearchEdit.OnChange := nil;
  SearchEdit.Text := SuggestList.Items[SuggestList.ItemIndex];
  SearchEdit.OnChange := SearchEditChange;
  SuggestList.Visible := False;
  ApplySystemSearch;
  //ApplyFilter;
end;

procedure TStarMap3DForm.SuggestListExit(Sender: TObject);
begin
  SuggestList.Visible := False;
end;

procedure TStarMap3DForm.SwayCheckClick(Sender: TObject);
begin
  FSway := SwayCheck.Checked;
  FRotateVector := 1.0;
  if FSway then
    FStartAngleY := FAngleY;
  SkPaintBox.Redraw;
end;

procedure TStarMap3DForm.FormMouseWheel(Sender: TObject; Shift: TShiftState;
  WheelDelta: Integer; MousePos: TPoint; var Handled: Boolean);
begin

  if WheelDelta > 0 then
    FCameraDist := Max(5.0, FCameraDist * 0.85)
  else
    FCameraDist := FCameraDist * 1.18;

  SkPaintBox.Redraw;
  Handled := True;
end;

procedure TStarMap3DForm.FormShow(Sender: TObject);
var  Key: string;
begin
  ReApplyWindowStyles(self);
  ApplyWindowOpts(self, 'Map3D', true);

  CalculateTaskGroupBounds;

  TaskGroupCombo.Items.BeginUpdate;
  try
    TaskGroupCombo.Items.Clear;
    TaskGroupCombo.Items.Add('');
    for Key in FTerritories.Keys do
      TaskGroupCombo.Items.Add(Key);
  finally
    TaskGroupCombo.Items.EndUpdate;
  end;

end;

procedure TStarMap3DForm.HidePanelLabelClick(Sender: TObject);
begin
  CtrlPanel.Visible := False;
end;

procedure TStarMap3DForm.ShowPanelLabelClick(Sender: TObject);
begin
   CtrlPanel.Visible := True;
end;


procedure TStarMap3DForm.RestoreAndShow;
begin
  if WindowState = wsMinimized then WindowState := wsNormal;
  Show;
end;

end.

