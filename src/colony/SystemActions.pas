unit SystemActions;

interface

uses
  Winapi.Windows, Winapi.Messages, System.SysUtils, System.Variants, System.Classes,
  Vcl.Graphics, Vcl.Controls, Vcl.Forms, Vcl.Dialogs, Vcl.Menus, DataTypes, DataSource;

type
  TSysActions = class(TFrame)
    PopupMenu2: TPopupMenu;
    AddConstructionMenuItem: TMenuItem;
    QuickAddOrbitalSubMenu: TMenuItem;
    QuickAddSurfaceSubMenu: TMenuItem;
    QuickAddAsSubMenu: TMenuItem;
    QuickAddAsPlannedMenuItem: TMenuItem;
    QuickAddAsInProgressMenuItem: TMenuItem;
    QuickAddAsFinishedMenuItem: TMenuItem;
    SetTypeSubMenu: TMenuItem;
    DeleteConstructionMenuItem: TMenuItem;
    N9: TMenuItem;
    ConstructionTypesMenuItem: TMenuItem;
    SolverMenuItem: TMenuItem;
    N4: TMenuItem;
    AddSignalsSubMenu: TMenuItem;
    AddBioSignalsMenuItem: TMenuItem;
    AddGeoSignalsMenuItem: TMenuItem;
    N5: TMenuItem;
    Reset1: TMenuItem;
    ResourceReserveSubMenu: TMenuItem;
    PristineReserveMenuItem: TMenuItem;
    Major1: TMenuItem;
    Normal1: TMenuItem;
    Low1: TMenuItem;
    Depleted1: TMenuItem;
    N6: TMenuItem;
    Reset2: TMenuItem;
    BodyCommentMenuItem: TMenuItem;
    SetPrimaryLocationMenuItem: TMenuItem;
    N3: TMenuItem;
    SetAsActiveMenuItem: TMenuItem;
    GroupAddRemoveMenuItem: TMenuItem;
    MarketInfoMenuItem: TMenuItem;
    MarketHistoryMenuItem: TMenuItem;
    N7: TMenuItem;
    CopyAllMenuItem: TMenuItem;
    procedure AddConstructionMenuItemClick(Sender: TObject);
    procedure MarketInfoMenuItemClick(Sender: TObject);
    procedure DeleteConstructionMenuItemClick(Sender: TObject);
    procedure QuickAddStationMenuItemClick(Sender: TObject);
//    procedure CopyAllMenuItemClick(Sender: TObject);
    procedure SetStationTypeMenuItemClick(Sender: TObject);
    procedure AddBioSignalsMenuItemClick(Sender: TObject);
    procedure SetAsActiveMenuItemClick(Sender: TObject);
    procedure PristineReserveMenuItemClick(Sender: TObject);
    procedure MarketHistoryMenuItemClick(Sender: TObject);
    procedure GroupAddRemoveMenuItemClick(Sender: TObject);
    procedure BodyCommentMenuItemClick(Sender: TObject);
    procedure SetPrimaryLocationMenuItemClick(Sender: TObject);
    procedure PopupMenu2Popup(Sender: TObject);
    procedure ConstructionTypesMenuItemClick(Sender: TObject);
    procedure SolverMenuItemClick(Sender: TObject);
  private
    { Private declarations }
    FSelectedObj: TObject;
    FCurrentSystem: TStarSystem;
    FOnSystemModified: TNotifyEvent;
    procedure Notify;
    function SelectedMarket: TMarket;
    function TryOpenMarket: Boolean;
  public
    property OnSystemModified: TNotifyEvent read FOnSystemModified write FOnSystemModified;
    property SelectedObj: TObject read FSelectedObj write FSelectedObj;
    procedure SetSystem(ASys: TStarSystem);
   { Public declarations }
  end;

implementation

uses Main, StationInfo, SystemInfo, Solver, Splash, Markets, MarketInfo,
  ConstrTypes, BodyInfo;

{$R *.dfm}

procedure TSysActions.SetSystem(ASys: TStarSystem);
begin
  FCurrentSystem := ASys;
  FSelectedObj := nil;
end;

procedure TSysActions.Notify;
begin
  if Assigned(FOnSystemModified) then
    FOnSystemModified(self);
end;

procedure TSysActions.BodyCommentMenuItemClick(Sender: TObject);
var s: string;
begin
  if FSelectedObj = nil then Exit;
  if FSelectedObj is TSystemBody then
  begin
    BodyInfoForm.SetBody(TSystemBody(FSelectedObj));
    BodyInfoForm.RestoreAndShow;
  end;
{
    with TSystemBody(FSelectedObj) do
    begin
      s := Vcl.Dialogs.InputBox('Body', 'Comment', Comment);
      if s <> Comment then
      begin
        FeaturesModified := True;
        Comment := s;
        FCurrentSystem.Save;
        Notify;
      end;
    end;
}
end;

procedure TSysActions.ConstructionTypesMenuItemClick(Sender: TObject);
begin
  ConstrTypesForm.Show;
end;

procedure TSysActions.DeleteConstructionMenuItemClick(Sender: TObject);
var cd: TConstructionDepot;
begin
  if FSelectedObj = nil then Exit;
  if FSelectedObj is TConstructionDepot then
  begin
    cd := TConstructionDepot(FSelectedObj);
    if cd.Simulated then Exit;  //should not happen - these are not listed
    if cd.LastUpdate <> '' then Exit; //journal-based construction

    if Vcl.Dialogs.MessageDlg('Delete this construction?',
       mtConfirmation, [mbYes, mbNo], 0, mbNo) = mrNo then Exit;
    if StationInfoForm.CurrentStation = cd then StationInfoForm.Close;
    if FCurrentSystem.PrimaryPortId = cd.MarketID then FCurrentSystem.PrimaryPortId := '';
    DataSrc.RemoveConstruction(cd);
    FCurrentSystem.Save;
    Notify;
    if SolverForm.Visible then
      if SolverForm.CurrentSystem = FCurrentSystem then
        SolverForm.SetSystem(FCurrentSystem);
  end;
end;

procedure TSysActions.QuickAddStationMenuItemClick(Sender: TObject);
var cd: TConstructionDepot;
    b: TSystemBody;
    UUID: TGUID;
begin
  if FSelectedObj = nil then Exit;
  if FSelectedObj is TSystemBody then
  begin
    cd := TConstructionDepot.Create;
    cd.StarSystem := FCurrentSystem.StarSystem;
    cd.Body := TSystemBody(FSelectedObj).BodyName;
    cd.ConstructionType := DataSrc.ConstructionTypes[TMenuItem(Sender).Tag];

    if QuickAddAsFinishedMenuItem.Checked then cd.ConstrStatus := csFinished;
    if QuickAddAsPlannedMenuItem.Checked then cd.ConstrStatus := csPlanned;

    cd.Modified := True;

    CreateGUID(UUID);
    cd.MarketId := GUIDToString(UUID);
    DataSrc.Constructions.AddObject(cd.MarketID,cd);
    if FCurrentSystem.PrimaryPortId = '' then
      if cd.GetConstrType.IsPort then
        FCurrentSystem.PrimaryPortId := cd.MarketId;
    FCurrentSystem.Save;
    Notify;
  end;
end;

procedure TSysActions.SetAsActiveMenuItemClick(Sender: TObject);
var m: TMarket;
begin
  if FSelectedObj = nil then Exit;

  if  FSelectedObj is TConstructionDepot then
    with TConstructionDepot(FSelectedObj) do
      if not Finished then
      begin
        SplashForm.ShowInfo('Switching construction depot...',1000);
        EDCDForm.SetDepot(MarketId,false);
      end;

  m := nil;
  if FSelectedObj is TMarket then
    m := TMarket(FSelectedObj);
  if FSelectedObj is TConstructionDepot then
  begin
    m := DataSrc.MarketFromID(TConstructionDepot(FSelectedObj).LinkedMarketID);
  end;
  if m <> nil then
    begin
      SplashForm.ShowInfo('Switching market...',1000);
      EDCDForm.SetSecondaryMarket(m.MarketId);
    end;

end;

procedure TSysActions.SetPrimaryLocationMenuItemClick(Sender: TObject);
var i: Integer;
    b,b2: TSystemBody;
begin
  if FSelectedObj = nil then Exit;
  if FSelectedObj is TSystemBody then
  begin
    b := TSystemBody(FSelectedObj);
    b.FeaturesModified := True;
    b.PrimaryLoc := not b.PrimaryLoc;
    if b.PrimaryLoc then
    for i := 0 to FCurrentSystem.Bodies.Count - 1 do
    begin
      b2 := TSystemBody(FCurrentSystem.Bodies.Objects[i]);
      if (b <> b2) and b2.PrimaryLoc then
        b2.PrimaryLoc := False;
    end;
    FCurrentSystem.Save;
    Notify;
  end;
end;

procedure TSysActions.SetStationTypeMenuItemClick(Sender: TObject);
var cd: TConstructionDepot;
begin
  if FSelectedObj = nil then Exit;
  if FSelectedObj is TConstructionDepot then
  begin
    cd := TConstructionDepot(FSelectedObj);
    cd.ConstructionType := DataSrc.ConstructionTypes[TMenuItem(Sender).Tag];
    cd.Modified := True;
    cd.AutoMatch := False;
    FCurrentSystem.Save;
    Notify;
  end;
end;

procedure TSysActions.SolverMenuItemClick(Sender: TObject);
var sf: TSolverForm;
begin
  if GetKeyState(VK_SHIFT) < 0 then
  begin
    sf := TSolverForm.Create(Application);
    sf.SetSystem(FCurrentSystem,true);
    sf.Show;
    Exit;
  end;

  if not SolverForm.Visible or (SolverForm.CurrentSystem <> FCurrentSystem) then
    SolverForm.SetSystem(FCurrentSystem,true);
  SolverForm.Show;
end;

function TSysActions.SelectedMarket: TMarket;
begin
  Result := nil;
  if FSelectedObj = nil then Exit;
  if FSelectedObj is TMarket then
    Result := TMarket(FSelectedObj);
  if FSelectedObj is TConstructionDepot then
  if TConstructionDepot(FSelectedObj).LinkedMarketID <> '' then
    Result := DataSrc.MarketFromID(TConstructionDepot(FSelectedObj).LinkedMarketID);
end;

procedure TSysActions.PopupMenu2Popup(Sender: TObject);
var mf,cdf,bf,orphanf: Boolean;
    sl: TStringList;
    i,d,matchHaul: Integer;
    mitem: TMenuItem;
    ct: TConstructionType;
    matchOrbital: Boolean;
    torb,tsur,s: string;
    obj: TObject;

  procedure buildSubMenu(loc: string; subMenu: TMenuItem);
  var t: string;
      i: Integer;
      mitem: TMenuItem;
  begin
    t := '';
    mitem := TMenuItem.Create(subMenu);
    mitem.Caption := '                     TIER 1';
    mitem.Enabled := False;
    subMenu.Add(mitem);
    for i := 0 to sl.Count - 1 do
    begin
      if TConstructionType(sl.Objects[i]).Location = loc then
      begin
        if (t <> '') and (t <> TConstructionType(sl.Objects[i]).Tier) then
        begin
          mitem := TMenuItem.Create(subMenu);
          mitem.Caption := '-';
          subMenu.Add(mitem);
          mitem := TMenuItem.Create(subMenu);
          mitem.Caption := '                     TIER ' + TConstructionType(sl.Objects[i]).Tier;
          mitem.Enabled := False;
          subMenu.Add(mitem);
        end;
        mitem := TMenuItem.Create(subMenu);
        mitem.Caption := sl[i];
        mitem.Tag := DataSrc.ConstructionTypes.IndexOfObject(sl.Objects[i]);
        mitem.OnClick := QuickAddStationMenuItemClick;
        subMenu.Add(mitem);
        t := TConstructionType(sl.Objects[i]).Tier;
      end;
    end;
  end;
begin
  mf := False;
  cdf := False;
  bf := False;

  obj := nil;
  if FSelectedObj <> nil then
    obj := FSelectedObj;

  if obj <> nil then
  begin
    orphanf := obj is TMarket;
    cdf := obj is TConstructionDepot;
    bf := obj is TSystemBody;
  end;

  mf := SelectedMarket <> nil;

  AddConstructionMenuItem.Enabled := bf or orphanf;
  AddSignalsSubMenu.Enabled := bf;
  ResourceReserveSubMenu.Enabled := bf;
  QuickAddOrbitalSubMenu.Enabled := bf;
  QuickAddSurfaceSubMenu.Enabled := bf;
  SetTypeSubMenu.Enabled := cdf;
  DeleteConstructionMenuItem.Enabled := cdf;
  SetAsActiveMenuItem.Enabled := mf or cdf;
  GroupAddRemoveMenuItem.Enabled := cdf;
  MarketInfoMenuItem.Enabled := mf;
  MarketHistoryMenuItem.Enabled := mf;
  //SolverMenuItem.Visible := Opts.Flags['DevMode'];

  BodyCommentMenuItem.Visible := bf;
  SetPrimaryLocationMenuItem.Visible := bf;

  sl := TStringList.Create;
  DataSrc.ConstructionTypes.PopulateList(sl);
  for i := 0 to sl.Count - 1 do
    sl[i] := TConstructionType(sl.Objects[i]).Tier.PadLeft(3,' ') +
      //IntToStr(TConstructionType(sl.Objects[i]).EstCargo).PadLeft(9,'0') +
      sl[i];
  sl.Sort;
  for i := 0 to sl.Count - 1 do
    sl[i] := Copy(sl[i],4,200);

  if QuickAddOrbitalSubMenu.Count = 0 then
  begin
    buildSubMenu('Orbital',QuickAddOrbitalSubMenu);
    buildSubMenu('Surface',QuickAddSurfaceSubMenu);
  end;

  SetTypeSubMenu.Clear;
  if cdf then
  with TConstructionDepot(FSelectedObj) do
  begin
    matchHaul := ActualHaul;
    if matchHaul = 0 then
    begin
      ct := GetConstrType;
      if ct <> nil then matchHaul := ct.EstCargo;
    end;
    if matchHaul > 0 then
    begin
      for i := 0 to sl.Count - 1 do
      begin
        ct := TConstructionType(sl.Objects[i]);
        if (IsOrbital = ct.IsOrbital) and (ct.EstCargo > 0) then
        begin
          d := Abs(100 * (matchHaul - ct.EstCargo) div ct.EstCargo);
          if (d <= 5) or (IsPrimary and (d <= 35)) then  //max. 5% dev., or 35% for primaryport
          begin
            mitem := TMenuItem.Create(SetTypeSubMenu);
            mitem.Caption := ct.StationType_full;
            mitem.Tag := DataSrc.ConstructionTypes.IndexOfObject(sl.Objects[i]);
            mitem.OnClick := SetStationTypeMenuItemClick;
            mitem.Enabled := ct.Id <> ConstructionType;
            mitem.Checked := ct.Id = ConstructionType;
            SetTypeSubMenu.Add(mitem);
          end;
        end;
      end;
    end;

    mitem := TMenuItem.Create(SetTypeSubMenu);
    mitem.Caption := 'Other...';
    //mitem.OnClick := ListViewDblClick;
    SetTypeSubMenu.Add(mitem);
  end;
//  MarketInfoMenuItem.Enabled := mf;
  sl.Free;
end;

procedure TSysActions.PristineReserveMenuItemClick(Sender: TObject);
begin
  if FSelectedObj = nil then Exit;
  if FSelectedObj is TSystemBody then
    with TSystemBody(FSelectedObj) do
    begin
      FeaturesModified := True;
      case TMenuItem(Sender).Tag of
        0: ReserveLevel := 'Pristine';
        1: ReserveLevel := 'Major';
        2: ReserveLevel := 'Low';
        3: ReserveLevel := 'Depleted';
        4: ReserveLevel := 'Common';
        -1:
          begin
            ReserveLevel := ''; //default
          end;
      end;
      FCurrentSystem.ResetEconomies;
      FCurrentSystem.Save;
    end;
  Notify;
end;

procedure TSysActions.GroupAddRemoveMenuItemClick(Sender: TObject);
begin
  if FSelectedObj = nil then Exit;
  if FSelectedObj is TConstructionDepot then
    EDCDForm.AddDepotToGroup(TConstructionDepot(FSelectedObj));
end;

procedure TSysActions.AddBioSignalsMenuItemClick(Sender: TObject);
begin
  if FSelectedObj = nil then Exit;
  if FSelectedObj is TSystemBody then
    with TSystemBody(FSelectedObj) do
    begin
      FeaturesModified := True;
      case TMenuItem(Sender).Tag of
        0: BiologicalSignals := BiologicalSignals + 1;
        1: GeologicalSignals := GeologicalSignals + 1;
        -1:
          begin
            BiologicalSignals := 0;
            GeologicalSignals := 0;
          end;
      end;
      FCurrentSystem.ResetEconomies;
      FCurrentSystem.Save;
      Notify;
    end;
end;

procedure TSysActions.AddConstructionMenuItemClick(Sender: TObject);
begin
  if FSelectedObj = nil then Exit;
  if FSelectedObj is TSystemBody then
  begin
    StationInfoForm.NewConstruction(FCurrentSystem,TSystemBody(FSelectedObj).BodyName);
    StationInfoForm.Show;
  end;
  if FSelectedObj is TMarket then
  begin
    if Vcl.Dialogs.MessageDlg('This market may be linked to existing construction.' + Chr(13) +
       'Are you sure you want to create a new construction?',
       mtConfirmation, [mbYes, mbNo], 0, mbNo) = mrNo then Exit;
    StationInfoForm.AddLinkedConstruction(TMarket(FSelectedObj));
    StationInfoForm.Show;
  end;
end;

procedure TSysActions.MarketHistoryMenuItemClick(Sender: TObject);
var m: TMarket;
begin
  m := SelectedMarket;
  if m <> nil then
    MarketsForm.ShowMarketHistory(m);
end;

procedure TSysActions.MarketInfoMenuItemClick(Sender: TObject);
var m: TMarket;
begin
  TryOpenMarket;
end;

function TSysActions.TryOpenMarket: Boolean;
var m: TMarket;
begin
  Result := False;
  m := SelectedMarket;
  if m <> nil then
  begin
    MarketInfoForm.SetMarket(m,false);
    MarketInfoForm.Show;
    Result := True;
  end;
end;

end.
