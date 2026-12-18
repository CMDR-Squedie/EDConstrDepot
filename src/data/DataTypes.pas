unit DataTypes;

interface

uses Winapi.Windows, Winapi.Messages, Winapi.PsAPI, System.Classes, System.SysUtils,
  System.JSON, System.IOUtils, System.IniFiles, System.DateUtils, System.StrUtils,
  System.Types, Settings, Vcl.ExtCtrls,Vcl.Dialogs, System.Net.HttpClient,
  System.Net.HttpClientComponent,  System.Generics.Collections, System.Math;

type TMarketLevel = (
  miNormal = 0,
  miIgnore = 1,
  miForget = 2, //not used; 'forget market' removes all market data
  miFavorite = 3,
  miPriority = 4, //favorite Tier 2
  miLast
);

type TConstructionStatus = (
  csInProgress = 0,
  csFinished = 1,
  csCancelled = 2,
  csTentative = 3,
  csPlanned = 4
//  csSimulated = 9,
);

type TStock = class(THashedStringList)
    procedure SetQty(const Name: string; v: Integer);
    function GetQty(const Name: string): Integer;
  public
    ShipTotal: Integer; //this is only updated from cargo.json!
    property Qty[const Name: string]: Integer read GetQty write SetQty; default;
end;

type TFlightData = record
  Time: Extended;
  Destination: string;
end;

type TDockToDockTimes = class
  Last: Extended;
  AddIdx: Integer;
  fdata: array [0..5] of TFlightData;
  procedure Clear;
  procedure ClearLast;
  procedure Add(t: Extended; dest: string);
  function GetAvg: Extended;
end;

type TEconomy = (
//do not change order!
  ecoAgri,
  ecoExtr,
  ecoHigh,
  ecoIndu,
  ecoMili,
  ecoRefi,
  ecoServ,
  ecoTour,
  ecoTerr,
  ecoColo,
  ecoInhe );

type TSystemStat = (
  sDev, sSec, sStdLiv, sTech, sWealth );
const cStatNames: array [Low(TSystemStat)..High(TSystemStat)] of string = (
  'Dev','Sec','StdLiv','Tech','Wealth');
const cPrimStatModifiers: array [sDev..sWealth] of Double = (
  1.4, 1.4, 1.4, 1.2, 1.4 );
const cStatModifiers: array [sDev..sWealth] of Double = (
  0.9, 0.9, 0.8, 0.75, 0.75 );

type TEconomyArray = array [Low(TEconomy)..High(TEconomy)] of Extended;
type TRawStatsArray = array [Low(TSystemStat)..High(TSystemStat)] of Integer;

procedure ClearEconomies(var a: TEconomyArray);
procedure AddEconomies(var a: TEconomyArray; b: TEconomyArray);
procedure SubEconomies(var a: TEconomyArray; b: TEconomyArray);
function FormatEconomies(Economies: TEconomyArray): string;
function EconomiesMatch(e1,e2: string): Boolean;
function GetStationTypeAbbrev(name: string): string;
function GetFactionAbbrev(name: string): string;
function GetStarSystemAbbrev(name: string; const addEllipsis: Boolean = true): string;
function FormatRawStats(Stats: TRawStatsArray): string;

const cEconomyNames: array [Low(TEconomy)..High(TEconomy)] of string = (
  'Agricultural',
  'Extraction',
  'Hightech',
  'Industrial',
  'Military',
  'Refinery',
  'Service',
  'Tourism',
  'Terraforming',
  'Colony',
  'Inherent');



type TEconomySet = class
  SetType: string;
  Condition: string;
  Exclude: string;
  Economies: TEconomyArray;
end;

type TConstructionType = class
private
  FFirstDepend: TConstructionType;
public
  Id: string;
  Tier: string;
  Location: string;
  Category: string;
  StationType: string;
  Size: string;
  Layouts: string;
  Economy: string;
  Influence: string;
  Dependencies: string; //list of stations that unlock this facility
  Requirements: string; //same as Dependencies, but generalized in text
  Score: Integer;
  CP2: Integer;
  CP3: Integer;
  MaxPad: string;
  InitPop: Integer;
  MaxPop: Integer;
  SecLev: Integer;
  TechLev: Integer;
  WealthLev: Integer;
  StdLivLev: Integer;
  DevLev: Integer;
  RawStats: TRawStatsArray;
  InitPopInc: Integer;
  EstCargo: Integer;
  ResourcesRequired: TStock;
  MinResources: TStock;
  MaxResources: TStock;
  function StationType_full(const addTierf: Boolean = True): string;
  function StationType_abbrev: string;
  function IsOrbital: Boolean;
  function IsPort: Boolean; //a 'port' in economy meaning, ie. accepts weak links and uplinks
  function IsT23Port: Boolean; //a 'port' for CP penalty calculation
  function CheckDependencies(const constrList: TList = nil): Boolean;
  function GetFirstDependency: string;
  function GetFirstDependType: TConstructionType;
  function RawStats_nice: string;
  constructor Create;
end;

TStarSystem = class;
TConstructionDepot = class;
TMarket = class;

TConstructionTypes = class (THashedStringList)
  function GetTypeById(const Id: string): TConstructionType;
  function GetTypeByIdx(const Idx: Integer): TConstructionType;
public
  function FindBestMatch(cd: TConstructionDepot; var FoundMore: Boolean): TConstructionType;
  property TypeById[const Id: string]: TConstructionType read GetTypeById;
  property TypeByIdx[const Idx: Integer]: TConstructionType read GetTypeByIdx;
  procedure PopulateList(sl: TStrings);
  procedure Load;
end;

TSystemBody = class
private
  FBaseEconomies: TEconomyArray;
  FEconomyBonuses: TEconomyArray;
  FEconomiesUpdated: Boolean;
  FParentBody: TSystemBody;
public
  SysData: TStarSystem;
  BodyName: string;
  BodyID: string;
  BodyType: string; //StarType or PlanetClass
  DistanceFromArrivalLS: Extended;
  TidalLock: Boolean;
  Terraformable: Boolean;
  Landable: Boolean;
  IsRing: Boolean;
  HasRings: Boolean;
  HasMoons: Boolean;  //updated only with TStarSystem.UpdateMoons;
  IsMoon: Boolean;
  Atmosphere: string;
  AtmosphereType: string;
  Volcanism: string;
  SurfaceGravity: Extended;
//  Composition: string;
  SemiMajorAxis: Extended;
  OrbitalInclination: Extended;
  OrbitalPeriod: Extended;
  RotationPeriod: Extended;
  Radius: Extended;
  AxialTilt: Extended;
  GeologicalSignals: Integer;
  BiologicalSignals: Integer;
  HumanSignals: Integer;
  OtherSignals: Integer;
  ReserveLevel: string;
  Scan: string;
  FeaturesModified: Boolean;
  Parent: string;
  Rings: TList;
  Constructions: TList; //this is only populated on demand, eg. in System View;
  SurfLinkHub: TConstructionDepot;
  OrbLinkHub: TConstructionDepot;
  Comment: string;
  PrimaryLoc: Boolean;
  LabelPos: TPoint;
  OrbSlots: Integer;
  SurfSlots: Integer;
  procedure UpdateEconomies;
  function Economies: TEconomyArray;
  function BaseEconomies: TEconomyArray;
  function EconomyBonuses: TEconomyArray;
  function Economies_nice: string;
  function ParentBody: TSystemBody;
  constructor Create;
end;

TColonyPlanner = record
  Modified: Boolean;
  AsterSlots: Integer;
  GoalT3Surf: Integer;
  GoalT1Surf: Integer;
  GoalT3Orb: Integer;
  GoalT2Orb: Integer;
  GoalT1Orb: Integer;
  GoalIndex: Integer;
  BalStats: Boolean;
  ReqDev: Integer;
  ReqTech: Integer;
  ReqSec: Integer;
  ReqWealth: Integer;
  ReqStdLiv: Integer;
  AllowOutposts: Boolean;
  AllowHubs: Boolean;
  AllowPorts: Boolean;
  DependIndex: Integer;
  SlotsIndex: Integer;
  EcoInfl: Boolean;
  EcoInflList: string;
  LimInflList: string;
  LimInflCnt: Integer;
end;


TBodyList = class (TStringList)
private
   function GetBodyByIdx(Idx: Integer): TSystemBody;
public
  property BodyByIdx[Idx: Integer]:TSystemBody read GetBodyByIdx;
end;

TStarSystem = class
private
  FBodiesUpdated: Integer;
  FFactions: string;
  FPPUpdated: Boolean;
  FPPInControl: string;
  FPPState: string;
  FPPProgress: Double;
  FArchitect: string;
  FArchitectName: string;
  FAlterName: string;
  FBodies: TBodyList;
  FResourceReserve: string;
  FShared: Boolean;
  FOrbitalSlots: Integer;
  FSurfaceSlots: Integer;

  FScore: array [0..2] of Integer;
  FSecLev: array [0..2] of Double;
  FDevLev: array [0..2] of Double;
  FTechLev: array [0..2] of Double;
  FWealthLev: array [0..2] of Double;
  FLivLev: array [0..2] of Double;
  FCP2: array [0..2] of Integer;
  FCP3: array [0..2] of Integer;
  FOrbSlotsTaken: array [0..2] of Integer;
  FSurfSlotsTaken: array [0..2] of Integer;
  FWeakLinks: array [0..3] of TEconomyArray;
  FTotWeakLinks: TEconomyArray;
  FT23PortOrderHint: string;
  FNextT2Cost: Integer;
  FNextT3Cost: Integer;

  function GetScore(Index: Integer): Integer;
  function GetSecLev(Index: Integer): Double;
  function GetDevLev(Index: Integer): Double;
  function GetTechLev(Index: Integer): Double;
  function GetWealthLev(Index: Integer): Double;
  function GetLivLev(Index: Integer): Double;
  function GetCP2(Index: Integer): Integer;
  function GetCP3(Index: Integer): Integer;
  function GetOrbSlotsTaken(Index: Integer): Integer;
  function GetSurfSlotsTaken(Index: Integer): Integer;
  function GetWeakLinks(Index: Integer): TEconomyArray;

  function GetFactions_short: string;
  function GetFactions_full: string;
  function GetArchitectName: string;
  procedure SetArchitectByName(s: string);
  procedure SetArchitect(s: string);
  procedure SetAlterName(s: string);
  procedure Delete;
  function GetOrbitalSlots: Integer;
  function GetSurfaceSlots: Integer;
  function GetPowerPlayStatus: string;
  procedure UpdatePPStatus(const ForceUpd: Boolean = false);
public
  StarSystem: string;
  SystemAddress: string;
  StarPosX: Double;
  StarPosY: Double;
  StarPosZ: Double;
  SystemSecurity: string;
  Population: Int64;
  PopHistory: TStringList;
  LastUpdate: string;
  Status: string;
  SystemScan_EDSM: string;
  ClaimDate: string;
  PrimaryDone: Boolean;
  PrimaryPortId: string;
  LastCmdr: string;
  Comment: string;
  CurrentGoals: string;
  Objectives: string;
  Ignored: Boolean;
  NavBeaconScan: Boolean;
  TaskGroup: string;
  MapKey: Integer;
  Constructions: TList; //on demand, eg. in Map View;
  Stations: TList; //on demand, eg. in Map View;
  NearestColony: TStarSystem; //on demand, Map View only
  ColonyPlanner: TColonyPlanner;
  property Score[Index: Integer]: Integer read GetScore;
  property SecLev[Index: Integer]: Double read GetSecLev;
  property DevLev[Index: Integer]: Double read GetDevLev;
  property TechLev[Index: Integer]: Double read GetTechLev;
  property WealthLev[Index: Integer]: Double read GetWealthLev;
  property LivLev[Index: Integer]: Double read GetLivLev;
  property CP2[Index: Integer]: Integer read GetCP2;
  property CP3[Index: Integer]: Integer read GetCP3;
  property OrbSlotsTaken[Index: Integer]: Integer read GetOrbSlotsTaken;
  property SurfSlotsTaken[Index: Integer]: Integer read GetSurfSlotsTaken;
  property WeakLinks[Index: Integer]: TEconomyArray read GetWeakLinks;
  property TotWeakLinks: TEconomyArray read FTotWeakLinks;
  property T23PortOrderHint: string read FT23PortOrderHint;
  property NextT2Cost: Integer read FNextT2Cost;
  property NextT3Cost: Integer read FNextT3Cost;
  procedure UpdateConstructions;
  procedure CalculateStats(const altStats: Boolean);
  procedure ResolveBodyLinks(b: TSystemBody; var surfLinks, orbLinks, bwLinks: TEconomyArray);
  function IsOwnColony: Boolean;
  function IsColTarget: Boolean;
  function ResourceReserve: string;
  function DistanceTo(s: TStarSystem): Double;
  function PopForTimeStamp(tms: string): Int64;
  procedure AddPopToHistory(tms: string; pop: Int64);
  function TryAddBodyFromId(orgBodyId: string): TSystemBody;
  procedure AddScan(js: string; j: TJSONObject);
  procedure AddSignals(js: string; j: TJSONObject);
  function BodyByName(name: string): TSystemBody;
  function BodyById(id: string): TSystemBody;
  function GetFactions(abbrevf: Boolean; majorOnlyf: Boolean; const addPrcf: Boolean = true): string;
  function GetFactionList(const sep: string = ','): string;
  function GetFactions_maxcnt(maxCnt: Integer = 3; addEllipsisf: Boolean = True): string;
  function GetLastUpdate_nice: string;
  function GetControllingFaction: string;
  function PopDailyChange: Int64;
  function PopMonthlyChange: Int64;
  function PopChangeEstimate(maxDays: Integer): Int64;
  function GetCurScore: Integer;
  procedure GetCP(var cp2,cp3: Integer); //wip
  function GetRawStat(styp: TSystemStat): Integer; //unaltered
  procedure UpdateBodies_EDSM;
  procedure UpdateFromScan_EDSM;
  procedure ResetEconomies;
  procedure UpdateMoons;
  procedure ResolveConstructions;  //updates links
  procedure UpdateSystemLinks;
  procedure CalculateEconomies;
  function ImagePath: string;
  procedure UpdateSave;
  procedure Save(const sharedf: Boolean = false);
  procedure SaveToShared;
  constructor Create;
  destructor Destroy;
published
  property Factions: string read GetFactions_short;
  property PowerPlayStatus: string read GetPowerPlayStatus;
  property Bodies: TBodyList read FBodies;
  property Factions_full: string read GetFactions_full;
  property ArchitectName: string read GetArchitectName write SetArchitectByName;
  property Architect: string read FArchitect write SetArchitect;
  property AlterName: string read FAlterName write SetAlterName;
  property OrbitalSlots: Integer read GetOrbitalSlots write FOrbitalSlots;
  property SurfaceSlots: Integer read GetSurfaceSlots write FSurfaceSlots;
end;

TBaseMarket = class
private
  FSysData: TStarSystem;
  FConstrType: TConstructionType;
  FLinkedMarket: TMarket;
public
  // for datasource only, needs refactor
  FOrbital_JRNL: Integer;
  FLinkChecked: Boolean;  //session only for auto link detection
  FMPads: Integer;
  FLPads: Integer;

  MarketID: string;
  StationName: string;
  StationName2: string; //eg. full name for carriers
  StationType: string;
  StarSystem: string;
  Body: string;
  Faction: string;
  Services: string;
  FirstUpdate: string;
  LastUpdate: string;
  LastDock: string;
  Status: string;
  Stock: TStock;
  DistFromStar: Integer;
  DockToDockTimes: TDockToDockTimes;
  TransactionHistory: TStringList;
  MarketLevel: TMarketLevel;
  Comment: string;
  ConstructionType: string;
  Modified: Boolean;
  LinkedMarketId: string;
  BuildOrder: Integer;
  Layout: string;
  NameModified: Boolean;
  IsOrphan: Boolean;  //body not found in system
  Economies_calc: TEconomyArray;       // total
  CalculatedEconomies: string;
  StationEconomies: TEconomyArray;
  BodyEconomies: TEconomyArray;
  SurfLinksEconomies: TEconomyArray;
  OrbLinksEconomies: TEconomyArray;
  WeakLinksEconomies: TEconomyArray;
  function GetSys: TStarSystem;
  function Faction_short: string;
  function Services_short: string;
  function Services_short2: string;
  function FullName: string;
  function CurStationName: string;
  function StationName_full: string;
  function StationName_abbrev(const addLink: Boolean = false): string;
  function StarSystem_nice: string;
  function DistanceTo(m: TBaseMarket): Extended;
  function DistanceTo_string(m: TBaseMarket): string;
  function GetComment: string;
  function GetConstrType: TConstructionType;
  function GetTypeName: string;
  function GetTypeName_full(const addTierf: Boolean = True): string;
  function GetTypeName_abbrev: string;
  function IsPrimary: Boolean;
  function IsOrbital: Boolean;
  function IsStarPort: Boolean; //a big 'port' in common sense; can have shipyard
  function GetLinkedMarket: TMarket;
  function GetMarketLevel: TMarketLevel;
  function LPads: Integer;
  function MPads: Integer;

  procedure Clear;
  constructor Create;
  destructor Destroy;
end;

TMarket = class (TBaseMarket)
  Economies: string; //updated on dock
  MarketEconomies: string; //updated on market visit
  HoldSnapshots: Boolean;
  Snapshot: Boolean;
  PurchaseQty: Integer;
end;

TConstructionDepot = class (TBaseMarket)
  ConstrStatus: TConstructionStatus;
  //Cancelled: Boolean;
  //Valid/Actual/Verified?

//  Finished: Boolean;
//  Planned: Boolean;

  Simulated: Boolean;

  DepotComplete: Boolean; //player actually docked and finished the construction?
  ActualHaul: Integer;
  Contribution: Integer;
  LinkHub: Boolean; //true if a port is collecting links; irrelevant for facilities
  CustomRequest: string;
  ReplacedWith: string; //session only, when player's construction is replaced with actual one by name
  AutoMatch: Boolean;
  ResRequired: TStock;
  procedure UpdateHaul;
  procedure UpdateContribution(j: TJSONObject; cmdr,tms: string);
  procedure PasteRequest;
  function CheckDependencies(const constrList: TList = nil): Boolean;
  function InProgress: Boolean;
  function Finished: Boolean;
  function Planned: Boolean;
  function Cancelled: Boolean;
  function Tentative: Boolean;
  function GetProgress: Extended;
  constructor Create;
  destructor Destroy;
end;

type TEconomySets = class
  Bodies: TStringList;
  Stations: TStringList;
  Bonuses: TStringList;
  Links: TStringList;
  WeakLinks: TStringList;
  UpLinks: TStringList;
//  function GetEcoSet(sl: TStringList; idx: Integer): TEconomySet;
  function GetStationEconomies(cd: TConstructionDepot; b: TSystemBody): TEconomyArray;
  function GetStationEconomies_nice(cd: TConstructionDepot; b: TSystemBody): string;
  function GetLinkEconomies(cd: TConstructionDepot; b: TSystemBody): TEconomyArray;
  function GetWeakLinkEconomies(cd: TConstructionDepot; b: TSystemBody): TEconomyArray;
  function GetUpLinkEconomies(cd: TConstructionDepot; b: TSystemBody): TEconomyArray;
  function GetLinkEconomies_nice(cd: TConstructionDepot; b: TSystemBody): string;
  procedure Load;
  constructor Create;
end;

type TSystemList = class (THashedStringList)
//  FFirstColony: TStarSystem;
//  FLastColony: TStarSystem;
  FAlterNames: THashedStringList;
  FAddresses: THashedStringList;
  function GetSystemByAlterName(const Name: string): TStarSystem;
  function GetSystemByName(const Name: string): TStarSystem;
  function GetSystemByAddr(const Addr: string): TStarSystem;
  function GetSystemByIdx(const idx: Integer): TStarSystem;
public
 // for datasource only, needs refactor
  procedure AddFromJSON(js: string);
  procedure UpdateArchitect(cmdr: string; j: TJSONObject);
  procedure UpdateBodyScan(js: string; j: TJSONObject);
  procedure UpdateBodySignals(js: string; j: TJSONObject);


  property SystemByName[const Name: string]: TStarSystem read GetSystemByName;
  property SystemByIdx[const idx: Integer]: TStarSystem read GetSystemByIdx; default;
  property SystemByAlterName[const Name: string]: TStarSystem read GetSystemByAlterName;
  property SystemByAddr[const Addr: string]: TStarSystem read GetSystemByAddr;
  procedure UpdateFromFSDJump(js: string; j: TJSONObject);
  function AddFromName(name: string): Boolean;
  function AddSystem_EDSM(sysname: string): Boolean;
  function UpdateSystem_EDSM(sysname: string): Boolean;
  function AddNeighbours_EDSM(origin: string; const rad: Integer = 15): Integer;
  function AddNeighbours2_EDSM(originSys: TStarSystem): Integer; //two-hop max
  function OptimizedRoute(startSys: TStarSystem): TSystemList;
  procedure RemoveFromName(name: string; const delf: Boolean = true);
  function GetSystemByName_IgnoreCase(const Name: string): TStarSystem;
  procedure GetCenter(out AX, AY, AZ: Single);
  constructor Create;
end;

type TStarRoute = class (TStringList)
public
  Active: Boolean;
  procedure StartRoute(sl: TStringList);
  procedure StopRoute;
end;

type TConstructionList = class (THashedStringList)
  function GetConstrByName(const Sys,Name: string): TConstructionDepot;
  function GetConstrByIdx(const idx: Integer): TConstructionDepot;
public
  function FindConstrForMarket(m: TMarket): TConstructionDepot;
  function FindMatchConstr(Sys,Name,Body: string; ActHaul: Integer; isOrbital: Boolean): TConstructionDepot;
  property ConstrByName[const Sys,Name: string]: TConstructionDepot read GetConstrByName;
  property ConstrByIdx[const idx: Integer]: TConstructionDepot read GetConstrByIdx; default;
//  constructor Create;
end;
implementation

uses DataSource, Main,Clipbrd, Splash;



function GetFactionAbbrev(name: string): string;
var i: Integer;
    sarr: TStringDynArray;
begin
  Result := '';
  if name = '' then Exit;
  sarr := SplitString(name,' ');
  for i := 0 to High(sarr) - 1 do
    Result := Result + Copy(sarr[i],1,1);
  Result := Result + Copy(sarr[High(sarr)],1,3);
end;

function StripTrailVowel(s: string): string;
begin
  Result := s;
  if Result = '' then Exit;
  if s[Length(s)] in ['a','e','i','o','u','y'] then
    Result := Copy(s,1,Length(s)-1);
end;

function GetStationTypeAbbrev(name: string): string;
var i: Integer;
    sarr: TStringDynArray;
begin
  Result := '';
  if name = '' then Exit;
  sarr := SplitString(Trim(name),' ');
  for i := 0 to Min(High(sarr),1) do
  begin
    if Length(sarr[i]) <= 4 then
      Result := Result + sarr[i]
    else
      Result := Result + StripTrailVowel(Copy(sarr[i],1,4-i));
  end;
end;

function GetStarSystemAbbrev(name: string; const addEllipsis: Boolean = true): string;
var i: Integer;
    sarr: TStringDynArray;
begin
  Result := name;
  if Length(Result) <= 10 then Exit;
  Result := '';
  if Pos('-',name) > 0 then
    Result := IfThen(addEllipsis,'…','') + Trim(RightStr(name,10))
  else
  begin
    sarr := SplitString(name,' ');
    for i := 0 to High(sarr) do
      if Length(sarr[i]) <= 4 then
        Result := Result + sarr[i]
      else
        Result := Result + Copy(sarr[i],1,3);
  end;
end;

procedure ClearEconomies(var a: TEconomyArray);
var ei: TEconomy;
begin
  for ei := Low(TEconomy) to High(TEconomy) do
    a[ei] := 0;
end;

procedure AddEconomies(var a: TEconomyArray; b: TEconomyArray);
var ei: TEconomy;
begin
  for ei := Low(TEconomy) to High(TEconomy) do
    a[ei] := a[ei] + b[ei];
end;

procedure SubEconomies(var a: TEconomyArray; b: TEconomyArray);
var ei: TEconomy;
begin
  for ei := Low(TEconomy) to High(TEconomy) do
  begin
    a[ei] := a[ei] - b[ei];
    if a[ei] < 0 then a[ei] := 0;
  end;
end;

function TConstructionType.StationType_full(const addTierf: Boolean = True): string;
var s: string;

  function _short(s: string): string;
  begin
    Result := s;
    if Result = 'Orbital' then Result := 'Orb.';
    if Result = 'Surface' then Result := 'Surf.';
    if Result = 'Planetary Port' then Result := 'Planet. Port';
    if Result = 'Installation' then Result := 'Inst.';
    if Result = 'Settlement' then Result := 'Settl.';
  end;

begin
  s := Size;
  if s <> '' then s := ', ' + s;
  Result := StationType;
  if Pos(Category,Result) <= 0 then
    Result := Result + ' ' + _short(Category);
  if addTierf then
    Result := Result + ' (T' + Tier + ' ' + _short(Location) + s + ')';
end;

constructor TConstructionType.Create;
begin
  ResourcesRequired := TStock.Create;
  MinResources := TStock.Create;
  MaxResources := TStock.Create;
end;

function TConstructionType.RawStats_nice: string;
begin
  Result := FormatRawStats(RawStats);
end;

function TConstructionType.StationType_abbrev: string;
begin
  Result := GetStationTypeAbbrev(StationType + ' ' + Category);
end;

function TConstructionType.IsOrbital: Boolean;
begin
  Result := Location = 'Orbital';
end;

function TConstructionType.IsPort: Boolean;
begin
  Result := (Category = 'Planetary Port') or
           (Category = 'Outpost') or
           (Category = 'Starport');
end;

function TConstructionType.IsT23Port: Boolean;
begin
  Result :=  (Tier >= '2') and
             ((Category = 'Starport') or (Category = 'Planetary Port'));
end;

function TConstructionType.CheckDependencies(const constrList: TList = nil): Boolean;
var i: Integer;
    ct: TConstructionType;
    dep: string;
    cl: TList;
begin
  Result := True;
  if Dependencies = '' then Exit;

  Result := False;
  if constrList = nil then Exit;
  for i := 0 to constrList.Count - 1 do
  begin
    ct := nil;
    if TObject(constrList[i]) is TConstructionDepot then
      ct := TConstructionDepot(constrList[i]).GetConstrType
    else
      if TObject(constrList[i]) is TConstructionType then
        ct := TConstructionType(constrList[i]);
    if ct <> nil then
      if Pos(ct.Id,Dependencies) > 0 then //todo: check actual list
      begin
        Result := True;
        Exit;
      end;
  end;
end;

function TConstructionType.GetFirstDependency: string;
var sarr: TStringDynArray;
begin
  Result := '';
  if Dependencies = '' then Exit;
  sarr := SplitString(Dependencies,',');
  Result := sarr[0];
end;

function TConstructionType.GetFirstDependType: TConstructionType;
begin
  Result := nil;
  if Dependencies = '' then Exit;
  if FFirstDepend = nil then
    FFirstDepend := DataSrc.ConstructionTypes.GetTypeById(GetFirstDependency);
  Result := FFirstDepend;
end;

function TConstructionTypes.GetTypeById(const Id: string): TConstructionType;
var idx: Integer;
begin
  Result := nil;
  idx := IndexOf(Id);
  if idx > -1 then
    Result := TConstructionType(Objects[idx]);
end;

function TConstructionTypes.GetTypeByIdx(const Idx: Integer): TConstructionType;
begin
  Result := TConstructionType(Objects[Idx]);
end;

procedure TConstructionTypes.PopulateList(sl: TStrings);
var i: Integer;
begin
  sl.Clear;
  for i := 0 to Count - 1 do
    with TConstructionType(Objects[i]) do
    begin
      sl.AddObject(StationType_full,self.Objects[i]);
    end;
end;


function TConstructionTypes.FindBestMatch(cd: TConstructionDepot; var FoundMore: Boolean): TConstructionType;
var d: Double;
    rlist: TStringList;
    s,s2: string;
    i,j: Integer;
    ct: TConstructionType;
begin
  FoundMore := False;

  Result := nil;
  rlist := TStringList.Create;
  try
    rlist.Assign(cd.ResRequired);

    //remove aluminium added to primary outpost before comparison
    if cd.IsPrimary then
      if cd.ActualHaul < 25000 then
        if rlist.Names[0] = 'Aluminium' then
          rlist.Delete(0);

    for j := 0 to rlist.Count - 1 do
      rlist[j] := rlist.Names[j];
    rlist.Sort;
    s := LowerCase(rlist.Text);

    for i := 0 to Count - 1 do
    begin
      ct := self.TypeByIdx[i];
      if cd.IsOrbital = ct.IsOrbital then
      begin
        rlist.Assign(ct.ResourcesRequired);
        for j := 0 to rlist.Count - 1 do
          rlist[j] := rlist.Names[j];
        rlist.Sort;
        s2 := LowerCase(rlist.Text);
        if s = s2 then  //that's really bad, but the lists are so short...
        begin
          d := Abs(100 * (cd.ActualHaul - ct.EstCargo) div ct.EstCargo); //deviation in %
          if (d <= 6) or (cd.IsPrimary and (cd.ActualHaul > ct.EstCargo) and (d <= 33)) then
            if Result <> nil then
            begin
              //some heuristic ;)  people prefer orbis, military outpost, coriolis
              if ct.StationType = 'Coriolis' then Result := ct;
              if ct.StationType = 'Orbis' then Result := ct;
              if ct.StationType = 'Military Outpost' then Result := ct;
              FoundMore := true;
            end
            else
              Result := ct;
        end;
      end;
    end;
  finally
    rlist.Free;
  end;
end;

procedure TConstructionTypes.Load;
var ct: TConstructionType;
    jarr,jarr2: TJSONArray;
    i,i2,q: Integer;
    sl: TStringList;
    s: string;
begin
  sl := TStringList.Create;
  try
    try
      sl.LoadFromFile(DataSrc.WorkingDir + 'construction_types.json');
    except
      ShowMessage('Unable to load: construction_types.json');
      Exit;
    end;
    jarr := TJSONObject.ParseJSONValue(sl.Text) as TJSONArray;
    if jarr = nil then
    begin
      ShowMessage('Error in file: construction_types.json');
      Exit;
    end;
    try
      for i := 0 to jarr.Count - 1 do
      begin
        ct := TConstructionType.Create;
        jarr[i].TryGetValue<string>('Id',ct.Id);
        jarr[i].TryGetValue<string>('Tier',ct.Tier);
        jarr[i].TryGetValue<string>('Location',ct.Location);
        jarr[i].TryGetValue<string>('Category',ct.Category);
        jarr[i].TryGetValue<string>('Type',ct.StationType);
        jarr[i].TryGetValue<string>('Size',ct.Size);
        jarr[i].TryGetValue<string>('Layouts',ct.Layouts);
        jarr[i].TryGetValue<string>('Economy',ct.Economy);
        jarr[i].TryGetValue<string>('Influence',ct.Influence);
        jarr[i].TryGetValue<string>('Dependencies',ct.Dependencies);
        jarr[i].TryGetValue<string>('Requirements',ct.Requirements);
        jarr[i].TryGetValue<string>('MaxPad',ct.MaxPad);
        jarr[i].TryGetValue<string>('Influence',ct.Influence);
        jarr[i].TryGetValue<Integer>('Score',ct.Score);
        jarr[i].TryGetValue<Integer>('CP2',ct.CP2);
        jarr[i].TryGetValue<Integer>('CP3',ct.CP3);
        jarr[i].TryGetValue<Integer>('InitPop',ct.InitPop);
        jarr[i].TryGetValue<Integer>('MaxPop',ct.MaxPop);
//        jarr[i].TryGetValue<Integer>('InitPopInc',ct.InitPopInc);
        jarr[i].TryGetValue<Integer>('SecLev',ct.SecLev);
        jarr[i].TryGetValue<Integer>('TechLev',ct.TechLev);
        jarr[i].TryGetValue<Integer>('WealthLev',ct.WealthLev);
        jarr[i].TryGetValue<Integer>('StdLivLev',ct.StdLivLev);
        jarr[i].TryGetValue<Integer>('DevLev',ct.DevLev);
        jarr[i].TryGetValue<Integer>('EstCargo',ct.EstCargo);

        //todo: remove single attribs and read from RawStats
        ct.RawStats[sSec] := ct.SecLev;
        ct.RawStats[sTech] := ct.TechLev;
        ct.RawStats[sWealth] := ct.WealthLev;
        ct.RawStats[sStdLiv] := ct.StdLivLev;
        ct.RawStats[sDev] := ct.DevLev;

        jarr2 := nil;
        jarr[i].TryGetValue<TJSONArray>('ResourcesRequired',jarr2);
        if jarr2 <> nil then
          for i2 := 0 to jarr2.Count - 1 do
          begin
            jarr2[i2].TryGetValue<string>('Name',s);
            jarr2[i2].TryGetValue<Integer>('Quantity',q);
            ct.ResourcesRequired.Qty[s] := q;
          end;

        AddObject(ct.Id,ct);
      end;

    finally
      jarr.Free;
    end;
  finally
    sl.Free;
  end;
end;

constructor TSystemBody.Create;
begin
  Rings := TList.Create;
end;

function TSystemBody.ParentBody: TSystemBody;
begin
  Result := FParentBody;
  if Result <> nil then Exit;
  if Parent = '' then Exit;
  if SysData = nil then Exit;
  FParentBody := SysData.BodyById(Parent);
  Result := FParentBody;
end;

procedure TSystemBody.UpdateEconomies;
var features: TStringList;
    ei: TEconomy;
    i,j,idx: Integer;
    es: TEconomySet;
    s,s2: string;
    foundf,tlockf: Boolean;
    parentBody,b: TSystemBody;
begin
  parentBody := self.ParentBody;

  if self.IsRing and (parentBody <> nil) then
  begin
    FBaseEconomies := parentBody.BaseEconomies;
    FEconomyBonuses := parentBody.EconomyBonuses;
    Exit;
  end;

  for ei := Low(TEconomy) to High(TEconomy) do
  begin
    FBaseEconomies[ei] := 0;
    FEconomyBonuses[ei] := 0;
  end;

  features := TStringList.Create;

  s := LowerCase(BodyType);
  if Pos('star',s) > 0 then
  begin
    if LeftStr(s,1) = 'D' then s := s + 'white dwarf';

    for i := 0 to DataSrc.EconomySets.Bodies.Count - 1 do
    begin
      foundf := false;
      es := TEconomySet(DataSrc.EconomySets.Bodies.Objects[i]);
      if es.SetType = 'Star' then
        if Pos(es.Condition,s) > 0 then
        begin
          foundf := true;
          break;
        end;
      if not foundf then s := 'other star';
    end;
  end;
  features.Add(s);

  if TidalLock then
  begin
    tlockf := true;
    if parentBody <> nil then
    begin
      s := LowerCase(parentBody.BodyType);
      if Pos('star',s) <= 0 then
        if (parentBody.Parent <> '') and not parentBody.TidalLock then
          tlockf := false;
    end;
    if tlockf then
      features.Add('tidally locked');
  end;
  if Terraformable then features.Add('terraformable');
  if GeologicalSignals > 0  then features.Add('geologicals');
  if BiologicalSignals > 0  then features.Add('biologicals');
  if HasRings  then features.Add('rings');
  if Volcanism <> ''  then features.Add('volcanism');
  s := self.SysData.ResourceReserve;
  if ReserveLevel <> ''  then
    s := ReserveLevel
  else
  begin
    b := parentBody;
    while b <> nil do
    begin
      if b.ReserveLevel <> '' then
      begin
        s := b.ReserveLevel;
        break;
      end
      else
        b := b.ParentBody;
    end;
  end;
  if s <> '' then
    features.Add(LowerCase(s) + ' resource');

  for i := 0 to DataSrc.EconomySets.Bodies.Count - 1 do
  begin
    es := TEconomySet(DataSrc.EconomySets.Bodies.Objects[i]);
    for j := 0 to features.Count - 1 do
      if Pos(es.Condition,features[j]) > 0 then
        for ei := Low(TEconomy) to High(TEconomy) do
          //body economies should NOT stack! but sometimes they do...
          if FBaseEconomies[ei] = 0 then   
            FBaseEconomies[ei] := FBaseEconomies[ei] +  es.Economies[ei];
  end;

  for i := 0 to DataSrc.EconomySets.Bonuses.Count - 1 do
  begin
    es := TEconomySet(DataSrc.EconomySets.Bonuses.Objects[i]);
    for j := 0 to features.Count - 1 do
      if Pos(es.Condition,features[j]) > 0 then
      begin
        for ei := Low(ei) to High(ei) do
          FEconomyBonuses[ei] := FEconomyBonuses[ei] + es.Economies[ei];
        if es.Exclude <> '' then
        begin
          idx := features.IndexOf(es.Exclude);
          if idx <> -1 then
             features[idx] := '$excluded';
        end;
      end;
  end;
  features.Free;
  FEconomiesUpdated := True;
end;

function TSystemBody.BaseEconomies: TEconomyArray;
begin
  if not FEconomiesUpdated then UpdateEconomies;
  Result := FBaseEconomies;
end;

function TSystemBody.EconomyBonuses: TEconomyArray;
begin
  if not FEconomiesUpdated then UpdateEconomies;
  Result := FEconomyBonuses;
end;

function TSystemBody.Economies: TEconomyArray;
var ei: TEconomy;
begin
  if not FEconomiesUpdated then UpdateEconomies;
  Result := FBaseEconomies;
  for ei := Low(TEconomy) to High(TEconomy) do
    if Result[ei] <> 0 then
      Result[ei] := Result[ei] + FEconomyBonuses[ei];
end;

function FormatEconomies(Economies: TEconomyArray): string;
var ei: TEconomy;
    maxv: Extended;
    s: string;
    l: TList<Integer>;
    i: Integer;
begin
  Result := '';
  l := TList<Integer>.Create;
  for ei := Low(TEconomy) to High(TEconomy) do
    if Economies[ei] <> 0 then
      l.Add(1000*Trunc(100*Economies[ei]) + Integer(ei)); //
  l.Sort;
  for i := 0 to l.Count - 1 do
  begin
    ei := TEconomy(l[i] mod 100);
    s := Copy(cEconomyNames[ei],1,4) + ' ' + FloatToStrF(Economies[ei],ffFixed,7,2,JSONFrmt) + '; ';
    Result := s + Result;
  end;
  l.Free;
end;

function EconomiesMatch(e1,e2: string): Boolean;
var sl: TStringList;
    i: Integer;
    e1s,e2s: string;
begin
  Result := (e1 = e2);
  if not Result then
  begin
    sl := TStringList.Create;
    sl.Text := e1.Replace('; ',Chr(13));
    sl.Sort;
    e1s := sl.Text;
    sl.Text := e2.Replace('; ',Chr(13));
    sl.Sort;
    e2s := sl.Text;
    Result := (e1s = e2s);
    sl.Free;
  end;
end;

function TSystemBody.Economies_nice: string;
begin
  Result := FormatEconomies(Economies);
end;


function FormatRawStats(Stats: TRawStatsArray): string;
var si: TSystemStat;
begin
  Result := '';
  for si := Low(TSystemStat) to High(TSystemStat) do
    if Stats[si] <> 0 then
      Result := Result + cStatNames[si] + ' ' + IfThen(Stats[si]>0,'+','') + Stats[si].ToString + '; ';
end;


constructor TEconomySets.Create;
begin
  Bodies := TStringList.Create;
  Stations := TStringList.Create;
  Bonuses := TStringList.Create;
  Links := TStringList.Create;
  WeakLinks := TStringList.Create;
  UpLinks := TStringList.Create;
end;

function TEconomySets.GetStationEconomies(cd: TConstructionDepot; b: TSystemBody): TEconomyArray;
var ei: TEconomy;
    ct: TConstructionType;
    ecos: string;
    es: TEconomySet;
    ts: string;
    i: Integer;
begin
  for ei := Low(TEconomy) to High(TEconomy) do Result[ei] := 0;
  ct := cd.GetConstrType;
  if ct = nil then Exit;
  ecos := ct.Economy;
  if ecos = '' then Exit;
  if ecos = 'Colony' then Exit;
  ei := DataSrc.EcoFromName(ecos);

  ts := LowerCase('T' + ct.Tier + ' ' + ct.Category);
  for i := 0 to DataSrc.EconomySets.Stations.Count - 1 do
  begin
    es := TEconomySet(DataSrc.EconomySets.Stations.Objects[i]);
    if Pos(es.Condition,ts) > 0 then
      Result[ei] := Result[ei] + es.Economies[ecoInhe];
  end;
  if b <> nil then
  for ei := Low(TEconomy) to High(TEconomy) do
    if Result[ei] <> 0 then
      Result[ei] := Result[ei] + b.EconomyBonuses[ei];
end;

function TEconomySets.GetLinkEconomies(cd: TConstructionDepot; b: TSystemBody): TEconomyArray;
var ei: TEconomy;
    ct: TConstructionType;
    ecos: string;
    es: TEconomySet;
    ts: string;
    i: Integer;
begin
  for ei := Low(TEconomy) to High(TEconomy) do Result[ei] := 0;
  ct := cd.GetConstrType;
  if ct = nil then Exit;
  ecos := ct.Influence;
  if ecos = '' then ecos := ct.Economy;
  if ecos = '' then Exit;
  if ecos = 'Colony' then Exit;
  ei := DataSrc.EcoFromName(ecos);

  ts := LowerCase('T' + ct.Tier + ' ' + ct.Category);
  for i := 0 to DataSrc.EconomySets.Links.Count - 1 do
  begin
    es := TEconomySet(DataSrc.EconomySets.Links.Objects[i]);
    if Pos(es.Condition,ts) > 0 then
      Result[ei] := Result[ei] + es.Economies[ecoInhe];
  end;
  if b <> nil then
  for ei := Low(TEconomy) to High(TEconomy) do
    if Result[ei] <> 0 then
    begin
      Result[ei] := Result[ei] + b.EconomyBonuses[ei];
      //verified - eg. space farm on tidal lock planets still gives 0.10 strong link
      if Result[ei] < 0.10 then Result[ei] := 0.10;
    end;
end;

function TEconomySets.GetUpLinkEconomies(cd: TConstructionDepot; b: TSystemBody): TEconomyArray;
var ei: TEconomy;
    ct: TConstructionType;
    ecos: string;
    es: TEconomySet;
    ts: string;
    i: Integer;
begin
  ClearEconomies(Result);
  ct := cd.GetConstrType;
  if ct = nil then Exit;
  if ct.Economy <> 'Colony' then Exit;
  ts := LowerCase('T' + ct.Tier + ' ' + ct.Category);
  for i := 0 to DataSrc.EconomySets.UpLinks.Count - 1 do
  begin
    es := TEconomySet(DataSrc.EconomySets.UpLinks.Objects[i]);
    if Pos(es.Condition,ts) > 0 then
      for ei := Low(TEconomy) to High(TEconomy) do
        if b.BaseEconomies[ei] > 0 then
          Result[ei] := Result[ei] + es.Economies[ecoInhe];
  end;
  if b <> nil then
  for ei := Low(TEconomy) to High(TEconomy) do
    if Result[ei] <> 0 then
      Result[ei] := Result[ei] + b.EconomyBonuses[ei];
end;

function TEconomySets.GetWeakLinkEconomies(cd: TConstructionDepot; b: TSystemBody): TEconomyArray;
var ei: TEconomy;
    ct: TConstructionType;
    ecos: string;
    es: TEconomySet;
    ts: string;
    i: Integer;
label LBodyEcoOnly;
begin
  for ei := Low(TEconomy) to High(TEconomy) do Result[ei] := 0;
  ct := cd.GetConstrType;
  if ct = nil then Exit;

  ts := LowerCase('T' + ct.Tier + ' ' + ct.Category);

  ecos := ct.Influence;
  if ecos = '' then
    if ct.IsPort then
      if not cd.LinkHub then
      begin
        //ports that are up-linking to other ports work like facilities
        ecos := ct.Economy;
        if (ecos = '') or (ecos = 'Colony') then
        begin
          //this is so sick... as of Trailblazers Upd.3, ports that turned to facilities
          //generate weak links from planetary influence!!!
          if b <> nil then
          for ei := Low(TEconomy) to High(TEconomy) do
            if b.BaseEconomies[ei] > 0 then
              for i := 0 to DataSrc.EconomySets.WeakLinks.Count - 1 do
              begin
                es := TEconomySet(DataSrc.EconomySets.WeakLinks.Objects[i]);
                if (es.Condition = '') or (Pos(es.Condition,ts) > 0) then
                  Result[ei] := Result[ei] + es.Economies[ecoInhe];
              end;
          Exit;
        end;
      end;
  if ecos = '' then Exit;
  if ecos = 'Colony' then Exit;
  ei := DataSrc.EcoFromName(ecos);

  for i := 0 to DataSrc.EconomySets.WeakLinks.Count - 1 do
  begin
    es := TEconomySet(DataSrc.EconomySets.WeakLinks.Objects[i]);
    if (es.Condition = '') or (Pos(es.Condition,ts) > 0) then
      Result[ei] := Result[ei] + es.Economies[ecoInhe];
  end;


end;

function TEconomySets.GetStationEconomies_nice(cd: TConstructionDepot; b: TSystemBody): string;
var earr: TEconomyArray;
begin
  earr := GetStationEconomies(cd,b);
  Result := FormatEconomies(earr);
end;

function TEconomySets.GetLinkEconomies_nice(cd: TConstructionDepot; b: TSystemBody): string;
var earr: TEconomyArray;
begin
  earr := GetLinkEconomies(cd,b);
  Result := FormatEconomies(earr);
end;

{
function TEconomySets.GetEcoSet(sl: TStringList;idx: Integer): TEconomySet;
begin
  Result := TEconomySet(sl.Objects[idx]);
end;
}

procedure TEconomySets.Load;
var bs,bs2: TEconomySet;
    jarr: TJSONArray;
    i,i2: Integer;
    sl: TStringList;
    sarr: TStringDynArray;
    ei: TEconomy;
    dlist: TStringList;
begin
  sl := TStringList.Create;
  try
    try
      sl.LoadFromFile(DataSrc.WorkingDir + 'economy_sets.json');
    except
      ShowMessage('Unable to load: economy_sets.json');
      Exit;
    end;
    jarr := TJSONObject.ParseJSONValue(sl.Text) as TJSONArray;
    if jarr = nil then
    begin
      ShowMessage('Error in file: economy_sets.json');
      Exit;
    end;
    try
      for i := 0 to jarr.Count - 1 do
      begin
        bs := TEconomySet.Create;
        jarr[i].TryGetValue<string>('Type',bs.SetType);
        jarr[i].TryGetValue<string>('Condition',bs.Condition);
        jarr[i].TryGetValue<string>('Exclude',bs.Exclude);
        bs.Condition := LowerCase(bs.Condition);
        bs.Exclude := LowerCase(bs.Exclude);
        for ei := Low(TEconomy) to High(TEconomy) do
          jarr[i].TryGetValue<Extended>(cEconomyNames[ei],bs.Economies[ei]);
        dlist := nil;
        if (bs.SetType = 'Star') or (bs.SetType = 'Body') then dlist := Bodies;
        if bs.SetType = 'Station' then dlist := Stations;
        if bs.SetType = 'Bonus' then dlist := Bonuses;
        if bs.SetType = 'Link' then dlist := Links;
        if bs.SetType = 'WeakLink' then dlist := WeakLinks;
        if bs.SetType = 'BodyUpLink' then dlist := UpLinks;
        if dlist = nil then continue;

        sarr := SplitString(bs.Condition,'/');
        if bs.Condition <> '' then bs.Condition := sarr[0];
        dlist.AddObject(bs.SetType + bs.Condition,bs);
        for i2 := 1 to High(sarr) do
        begin
          bs2 := TEconomySet.Create;
          bs2.SetType := bs.SetType;
          bs2.Economies := bs.Economies;
          bs2.Condition := sarr[i2];
          dlist.AddObject(bs2.SetType + sarr[i2],bs2);
        end;
      end;
    finally
      jarr.Free;
    end;
  finally
    sl.Free;
  end;
end;

procedure TDockToDockTimes.Clear;
var i: Integer;
begin
  AddIdx := 0;
  Last := 0;
  for i := 0 to High(fdata) do fdata[i].Time := 0;
end;

procedure TDockToDockTimes.ClearLast;
begin
  AddIdx := AddIdx - 1;
  if AddIdx < 0 then AddIdx := High(fdata);
  fdata[AddIdx].Time := 0;
  Last := 0;
end;

procedure TDockToDockTimes.Add(t: Extended; dest: string);
var i: Integer;
begin
  if t < cMinDockToDockTime then Exit;
  if t > cMaxDockToDockTime then Exit;
  fdata[AddIdx].Time := t;
  fdata[AddIdx].Destination := dest;
  Last := t;
  AddIdx := AddIdx + 1;
  if AddIdx > High(fdata) then AddIdx := 0;
end;

{
//this one ignore min and max values
function TDockToDockTimes.GetAvg: Extended;
var MinVal,MaxVal,Sum: Extended;
    i,Count: Integer;
begin
  Result := 0;
  MinVal := 0;
  MaxVal := 0;
  Sum := 0;
  Count := 0;
  for i := 0 to High(varr) do
  begin
    if varr[i] = 0 then break;
    Sum := Sum + varr[i];
    Count := Count + 1;
    if (MinVal = 0) or (varr[i] < MinVal) then MinVal := varr[i];
    if (MaxVal = 0) or (varr[i] > MaxVal) then MaxVal := varr[i];
  end;

  if Count = 0 then Exit;
  if Count < 3 then
  begin
    Result := Sum/Count;
    Exit;
  end;

  Sum := 0;
  Count := 0;
  for i := 0 to High(varr) do
  begin
    if varr[i] = 0 then break;
    if (varr[i] > MinVal) and (varr[i] > MaxVal) then
    begin
      Sum := Sum + varr[i];
      Count := Count + 1;
    end;
    if varr[i] = MinVal then MinVal := 0;
    if varr[i] = MaxVal then MaxVal := 0;
  end;
  Result := Sum/Count;
end;
}

//this one accepts or values not greater than 2 x MinVal
function TDockToDockTimes.GetAvg: Extended;
var MinVal,Sum: Extended;
    i,Count: Integer;
begin
  Result := 0;
  MinVal := 0;
  Sum := 0;
  Count := 0;
  for i := 0 to High(fdata) do
  begin
    if fdata[i].Time = 0 then break;
    Sum := Sum + fdata[i].Time;
    Count := Count + 1;
    if (MinVal = 0) or (fdata[i].Time < MinVal) then MinVal := fdata[i].Time;
  end;

  if Count = 0 then Exit;

  Sum := 0;
  Count := 0;
  for i := 0 to High(fdata) do
  begin
    if fdata[i].Time = 0 then break;
    if fdata[i].Time < 2 * MinVal then
    begin
      Sum := Sum + fdata[i].Time;
      Count := Count + 1;
    end;
  end;
  Result := Sum/Count;
end;

function TStock.GetQty(const Name: string): Integer;
begin
  Result := StrToIntDef(Values[Name],0);
end;

procedure TStock.SetQty(const Name: string; v: Integer);
begin
  Values[Name] := IntToStr(v);
end;

function TBaseMarket.GetConstrType: TConstructionType;
begin
  if (FConstrType = nil) or (ConstructionType <> FConstrType.Id) then
    FConstrType := DataSrc.ConstructionTypes.TypeById[ConstructionType];
  Result := FConstrType;
end;

function TBaseMarket.GetTypeName: string;
begin
  Result := '';
  if GetConstrType <> nil then
    Result := GetConstrType.StationType;
end;

function TBaseMarket.GetTypeName_abbrev: string;
begin
  Result := '';
  if GetConstrType <> nil then
    Result := GetConstrType.StationType_abbrev;
end;

function TBaseMarket.GetTypeName_full(const addTierf: Boolean = True): string;
begin
  Result := '';
  if GetConstrType <> nil then
    Result := GetConstrType.StationType_full(addTierf);
end;

function TBaseMarket.GetLinkedMarket: TMarket;
begin
  if (FLinkedMarket = nil) or (LinkedMarketId <> FLinkedMarket.MarketId) then
    if LinkedMarketId = '' then
      FLinkedMarket := nil
    else
      FLinkedMarket := DataSrc.MarketFromId(LinkedMarketId);
  Result := FLinkedMarket;
end;

function TBaseMarket.LPads: Integer;
begin
  Result := FLPads;
  if GetLinkedMarket <> nil then
    Result := GetLinkedMarket.FLPads;
end;

function TBaseMarket.MPads: Integer;
begin
  Result := FMPads;
  if GetLinkedMarket <> nil then
    Result := GetLinkedMarket.FMPads;
end;

function TBaseMarket.IsPrimary: Boolean;
begin
  Result := False;
  if GetSys <> nil then
    Result := (FSysData.PrimaryPortId = MarketId);
end;

function TBaseMarket.IsOrbital: Boolean;
begin
  Result := (FOrbital_JRNL = 1);
  if GetConstrType <> nil then
    Result := FConstrType.IsOrbital;
end;

function TBaseMarket.IsStarPort: Boolean;
begin
  Result := False;
  if not Result then
    if GetConstrType <> nil then
      Result := Pos('port',LowerCase(FConstrType.Category)) > 0;
  if not Result then
    if GetLinkedMarket <> nil then
      Result := Pos('shipyard',Services) > 0;
end;

procedure TBaseMarket.Clear;
begin
  MarketID := '';
  StationName := '';
  StationName2 := '';
  StationType := '';
  StarSystem := '';
  FSysData := nil;
  Status := '';
  LastUpdate := '';
  LastDock := '';
  DistFromStar := 0;
  Stock.Clear;
  DockToDockTimes.Clear;
  TransactionHistory.Clear;
end;

function TBaseMarket.FullName: string;
begin
  Result := StationName_full + '/' + StarSystem_nice;
end;

function TBaseMarket.GetComment: string;
begin
  Result := Comment;
  if Comment = '' then
    Result := DataSrc.MarketComments.Values[MarketId];
end;

function TBaseMarket.GetMarketLevel: TMarketLevel;
begin
//  Result := FMarketLevel;
//  if FMarketLevel = -1 then
  Result := DataSrc.GetMarketLevel(MarketId);
end;

function TBaseMarket.StarSystem_nice: string;
var p: Integer;
begin
  Result := StarSystem;
//looks nice... but not just yet
//  p := Pos('Col 285 Sector ',Result); //custom list here?
//  if p > 0 then Result := Copy(Result,p+15,200);
end;

function TBaseMarket.CurStationName: string;
var m: TMarket;
begin
  Result := StationName;
  if not NameModified and (LinkedMarketId <> '') then
  begin
    GetLinkedMarket;
    if FLinkedMarket <> nil then
      Result := FLinkedMarket.StationName;
  end;
end;

function TBaseMarket.StationName_full: string;
begin
  Result := StationName;
  if StationName2 <> '' then Result := StationName2;
  if Result = '' then
    if ConstructionType <> '' then
      try Result := '(' + self.GetConstrType.StationType + ')'; except end;
end;

function TBaseMarket.StationName_abbrev(const addLink: Boolean = false): string;
var link: string;
    maxlen: Integer;
begin
  Result := StationName;
  if GetLinkedMarket <> nil then
    Result := GetLinkedMarket.StationName;
  if StationName2 <> '' then Result := StationName2;
  link := Result + '/' + StarSystem;

  maxlen := Length(Opts['BaseWidthText']) * 3;
  if Length(Result) > maxlen then
    Result := Trim(Copy(Result,1,maxlen-2)) + '…';

  Result := Result + '/' + GetStarSystemAbbrev(StarSystem,false);
  if addLink then
    Result := Result + link.PadLeft(100);

end;

function TBaseMarket.GetSys: TStarSystem;
begin
//why was the 2nd test commented out?
//if you do this again, leave some info or write getter/setter for FStarSystem
//  if (FSysData = nil) {or (FSysData.StarSystem <> self.StarSystem)} then
  if (FSysData = nil) or (FSysData.StarSystem <> self.StarSystem) then
    FSysData := DataSrc.StarSystems.SystemByName[self.StarSystem];
  Result := FSysData;
end;

function TBaseMarket.Faction_short: string;
begin
  Result := GetFactionAbbrev(Faction);
end;

function TBaseMarket.Services_short: string;
begin
  Result := '';
  if Pos('shipyard',Services) > 0  then Result := Result + '🚀SY ';
  if Pos('outfitting',Services) > 0  then Result := Result + '⚒OF ';
  if Pos('exploration',Services) > 0  then Result := Result + '🌐UC ';
  if Pos('UnderworldContact',Services) > 0  then Result := Result + '⚖RC ';
end;

function TBaseMarket.Services_short2: string;
begin
  Result := '';
  if Pos('shipyard',Services) > 0  then Result := Result + '[SY] ';
  if Pos('outfitting',Services) > 0  then Result := Result + '[OF] ';
  if Pos('exploration',Services) > 0  then Result := Result + '[UC] ';
  if Pos('UnderworldContact',Services) > 0  then Result := Result + '[RC] ';
end;

function TBaseMarket.DistanceTo_string(m: TBaseMarket): string;
begin
  Result := '';
  if self.GetSys <> nil then
    if m.GetSys <> nil then
      Result := FloatToStrF(GetSys.DistanceTo(m.GetSys),ffFixed,7,2);
end;

function TBaseMarket.DistanceTo(m: TBaseMarket): Extended;
begin
  Result := 0;
  if self.GetSys <> nil then
    if m.GetSys <> nil then
      Result := GetSys.DistanceTo(m.GetSys);
end;

constructor TBaseMarket.Create;
begin
  Stock := TStock.Create;
  DockToDockTimes := TDockToDockTimes.Create;
  TransactionHistory := TStringList.Create;
  DistFromStar := -1;
  FLPads := -1;
  FMPads := -1;
  Body := '-';
end;

destructor TBaseMarket.Destroy;
begin
  Stock.Free;
  DockToDockTimes.Free;
  TransactionHistory.Free;
end;

constructor TConstructionDepot.Create;
begin
  inherited;
  ResRequired := TStock.Create;
end;

destructor TConstructionDepot.Destroy;
begin
  inherited;
  ResRequired.Free;
end;

function TConstructionDepot.GetProgress: Extended;
var j: TJSONObject;
begin
  Result := 0.0;
  try
    try
      j := TJSONObject.ParseJSONValue(Status) as TJSONObject;
      Result := j.GetValue<Extended>('ConstructionProgress');
    except
    end;
  finally
    j.Free;
  end;
end;



procedure TConstructionDepot.PasteRequest;
var sl,sl2: TStringList;
    s: string;
    i: Integer;
    sarr: TStringDynArray;
begin
  if Status <> '' then Exit;
  if not Clipboard.HasFormat(CF_TEXT) then Exit;
  sl := TStringList.Create;
  sl2 := TStringList.Create;
  sl2.Text := CustomRequest;
  sl.Text := Clipboard.AsText;
  try
    if sl.Count > 60 then Exit;
    for i := 0 to sl.Count - 1 do
    begin
      s := Trim(sl[i]);
      sarr := SplitString(s,Chr(9));
      if High(sarr) < 1 then continue;
      sarr[1] := sarr[1].Replace('.','');
      sarr[1] := sarr[1].Replace(',','');
      sarr[1] := sarr[1].Replace(' ','');
      sl2.Values[sarr[0]] := sarr[1];
    end;
    if sl2.Count > 60 then Exit;
    CustomRequest := sl2.Text;
  finally
    sl.Free;
    sl2.Free;
  end;
end;

procedure TConstructionDepot.UpdateHaul;
var j: TJSONObject;
    resReq: TJSONArray;
    i,q,cq: Integer;
    ct: TConstructionType;
    nm,s: string;
    updresf: Boolean;
begin
  ActualHaul := 0;
  updresf := ResRequired.Count = 0;
  try
    j := TJSONObject.ParseJSONValue(Status) as TJSONObject;
    try
      resReq := j.GetValue<TJSONArray>('ResourcesRequired');
      for i := 0 to resReq.Count - 1 do
      begin
        resReq.Items[i].TryGetValue<string>('Name_Localised',nm);
        resReq.Items[i].TryGetValue<Integer>('RequiredAmount',q);
        ActualHaul := ActualHaul + q;
        if updresf then
          ResRequired[nm] := q;
        ct := GetConstrType;
        if ct <> nil then
        begin
          cq := ct.MinResources.Qty[nm];
          if (cq = 0) or (q < cq) then ct.MinResources.Qty[nm] := q;
          cq := ct.MaxResources.Qty[nm];
          if (cq = 0) or (q > cq) then ct.MaxResources.Qty[nm] := q;
        end;
      end;
    finally
      j.Free;
    end;
  except
  end;
end;

procedure TConstructionDepot.UpdateContribution(j: TJSONObject; cmdr,tms: string);
var jarr: TJSONArray;
    i,q: Integer;
begin
  try
    jarr := j.GetValue<TJSONArray>('Contributions');
    for i := 0 to jarr.Count - 1 do
    begin
      jarr[i].TryGetValue<Integer>('Amount',q);
      self.Contribution := self.Contribution + q;
      TransactionHistory.AddPair(tms,cmdr + '|CONTRIB|' + q.ToString);

      if Copy(tms,1,10) = Copy(DataSrc.CurrentTimeStamp,1,10) then
        DataSrc.CurrentContribution := DataSrc.CurrentContribution + q;
    end;
  except
  end;
end;

function TConstructionDepot.InProgress: Boolean;
begin
  Result := ConstrStatus = csInProgress; //not Planned and not Finished;
end;

function TConstructionDepot.Planned: Boolean;
begin
  Result := ConstrStatus = csPlanned;
end;

function TConstructionDepot.Finished: Boolean;
begin
  Result := ConstrStatus = csFinished;
end;

function TConstructionDepot.Cancelled: Boolean;
begin
  Result := ConstrStatus = csCancelled;
end;

function TConstructionDepot.Tentative: Boolean;
begin
  Result := ConstrStatus = csTentative;
end;

function TConstructionDepot.CheckDependencies(const constrList: TList = nil): Boolean;
var cl: TList;
begin
  Result := True;
  if not Planned then Exit;
  if GetConstrType = nil then Exit;
  if GetConstrType.Dependencies = '' then Exit;
  if (constrList = nil) and (GetSys = nil) then Exit;

  Result := False;
  cl := constrList;
  if cl = nil then cl := GetSys.Constructions;
  if cl = nil then Exit;
  Result := GetConstrType.CheckDependencies(cl);
end;


function CompareConstr(Item1, Item2: Pointer): Integer;
var s1, s2: string;
begin
  Result := 0;
  try
    s1 := Ord(TBaseMarket(Item1).IsOrbital).ToString + TBaseMarket(Item1).LastUpdate;
    s2 := Ord(TBaseMarket(Item2).IsOrbital).ToString + TBaseMarket(Item2).LastUpdate;
    Result := CompareText(s1, s2);
  except
  end;
end;

function CompareConstr2(Item1, Item2: Pointer): Integer;
var idx1, idx2: Integer;
begin
  Result := 0;
  try
    idx1 := 0;
    if not TConstructionDepot(Item1).Finished then idx1 := 1;
    if TConstructionDepot(Item1).Planned then idx1 := 2;
    if TConstructionDepot(Item1).Tentative then idx1 := 3;
    idx2 := 0;
    if not TConstructionDepot(Item2).Finished then idx2 := 1;
    if TConstructionDepot(Item2).Planned then idx2 := 2;
    if TConstructionDepot(Item2).Tentative then idx2 := 3;
    Result := CompareValue(idx1, idx2);
  except
  end;
end;

function TStarSystem.GetScore(Index: Integer): Integer;
begin
  Result := FScore[Index];
end;

function TStarSystem.GetSecLev(Index: Integer): Double;
begin
  Result := FSecLev[Index];
end;

function TStarSystem.GetDevLev(Index: Integer): Double;
begin
  Result := FDevLev[Index];
end;

function TStarSystem.GetTechLev(Index: Integer): Double;
begin
  Result := FTechLev[Index];
end;

function TStarSystem.GetWealthLev(Index: Integer): Double;
begin
  Result := FWealthLev[Index];
end;

function TStarSystem.GetLivLev(Index: Integer): Double;
begin
  Result := FLivLev[Index];
end;

function TStarSystem.GetCP2(Index: Integer): Integer;
begin
  Result := FCP2[Index];
end;

function TStarSystem.GetCP3(Index: Integer): Integer;
begin
  Result := FCP3[Index];
end;

function TStarSystem.GetOrbSlotsTaken(Index: Integer): Integer;
begin
  Result := FOrbSlotsTaken[Index];
end;

function TStarSystem.GetSurfSlotsTaken(Index: Integer): Integer;
begin
  Result := FSurfSlotsTaken[Index];
end;

function TStarSystem.GetWeakLinks(Index: Integer): TEconomyArray;
begin
  Result := FWeakLinks[Index];
end;

procedure TStarSystem.ResolveConstructions;
var i, i2: Integer;
    b, pb: TSystemBody;
    surfFirstSeq, orbFirstSeq: string;
    cd: TConstructionDepot;
    ct: TConstructionType;
    s: string;
    remcl: TList;
begin
  if Bodies.Count = 0 then Exit;
  if Constructions = nil then
    UpdateConstructions;

  remcl := TList.Create;
  remcl.Assign(self.Constructions);

  for i := 0 to remcl.Count - 1 do
    with TConstructionDepot(remcl[i]) do
    begin
      LinkHub := False;
      IsOrphan := False;
    end;

  for i := 0 to Bodies.Count - 1 do
  begin
    b := TSystemBody(Bodies.Objects[i]);
    if b.Constructions = nil then
      b.Constructions := TList.Create
    else
      b.Constructions.Clear;
    b.SurfLinkHub := nil;
    b.OrbLinkHub := nil;
  end;

  for i := 0 to Bodies.Count - 1 do
  begin
    b := TSystemBody(Bodies.Objects[i]);
    pb := nil;
    if b.IsRing then
      pb := b.ParentBody;
    for i2 := remcl.Count - 1 downto 0 do
      if TConstructionDepot(remcl[i2]).Body = b.BodyName then
      begin
        b.Constructions.Add(remcl[i2]);
        if pb <> nil then
          pb.Constructions.Add(remcl[i2]);
        remcl.Delete(i2);
      end;
  end;

  for i := 0 to remcl.Count - 1 do
  begin
    TConstructionDepot(remcl[i]).IsOrphan := True;
    TSystemBody(Bodies.Objects[0]).Constructions.Add(remcl[i]);
  end;

  for i := 0 to Bodies.Count - 1 do
  begin
    b := TSystemBody(Bodies.Objects[i]);
    if b.IsRing then continue;

    b.Constructions.Sort(@CompareConstr);

    surfFirstSeq := '';
    orbFirstSeq := '';

    for i2 := 0 to b.Constructions.Count - 1 do
    begin
      cd := TConstructionDepot(b.Constructions[i2]);
      ct := cd.GetConstrType;
      if ct <> nil then
      begin
        if ct.IsPort then
        begin
          s := IntToStr(9 - StrToIntDef(ct.Tier, 0));
          s := s + IntToStr(cd.BuildOrder).PadLeft(6, '0');
          s := s + cd.FirstUpdate;
          if ct.Location = 'Orbital' then
            if (orbFirstSeq = '') or (s < orbFirstSeq) then
            begin
              orbFirstSeq := s;
              b.OrbLinkHub := cd;
            end;

          if ct.Location = 'Surface' then
            if (surfFirstSeq = '') or (s < surfFirstSeq) then
            begin
              surfFirstSeq := s;
              b.SurfLinkHub := cd;
            end;
        end;
      end;
    end;
    if b.OrbLinkHub <> nil then b.OrbLinkHub.LinkHub := True;
    if b.SurfLinkHub <> nil then b.SurfLinkHub.LinkHub := True;
  end;
  remcl.Free;
end;

procedure TStarSystem.UpdateSystemLinks;
var i, idx: Integer;
    cd: TConstructionDepot;
    ct: TConstructionType;
    wLink: TEconomyArray;
    b: TSystemBody;
begin
  if Constructions = nil then
    UpdateConstructions;
  for i := 0 to Constructions.Count - 1 do
  begin
    cd := TConstructionDepot(Constructions[i]);
    if cd.LinkHub then continue;
    ct := cd.GetConstrType;
    if ct <> nil then
    begin
      idx := 0;
      if not cd.Finished then idx := 1;
      if cd.Planned then idx := 2;
      b := BodyByName(cd.Body);
      wLink := DataSrc.EconomySets.GetWeakLinkEconomies(cd, b);
      AddEconomies(FWeakLinks[idx], wLink);
      AddEconomies(FTotWeakLinks, wLink);
    end;
  end;
end;

procedure TStarSystem.ResolveBodyLinks(b: TSystemBody; var surfLinks, orbLinks, bwLinks: TEconomyArray);
var i: Integer;
    cd: TConstructionDepot;
    ct: TConstructionType;
    ei: TEconomy;
    cLink: TEconomyArray;
begin
  ClearEconomies(surfLinks);
  ClearEconomies(orbLinks);
  ClearEconomies(bwLinks);

  for i := 0 to b.Constructions.Count - 1 do
  begin
    cd := TConstructionDepot(b.Constructions[i]);
    if cd.LinkHub then continue;
    ct := cd.GetConstrType;
    if ct <> nil then
      AddEconomies(bwLinks, DataSrc.EconomySets.GetWeakLinkEconomies(cd, b));
  end;

  for i := 0 to b.Constructions.Count - 1 do
    if b.Constructions[i] <> b.OrbLinkHub then
    begin
      cd := TConstructionDepot(b.Constructions[i]);
      ct := cd.GetConstrType;
      if ct <> nil then
      begin
        if ct.Economy = 'Colony' then
          cLink := DataSrc.EconomySets.GetUpLinkEconomies(cd, b)
        else
          cLink := DataSrc.EconomySets.GetLinkEconomies(cd, b);

        for ei := Low(TEconomy) to High(TEconomy) do
        begin
          orbLinks[ei] := orbLinks[ei] + cLink[ei];

          if b.Constructions[i] <> b.SurfLinkHub then
            if not ct.IsOrbital or (b.OrbLinkHub = nil) then
              surfLinks[ei] := surfLinks[ei] + cLink[ei];
        end;
      end;
    end;
end;

procedure TStarSystem.CalculateEconomies;
var i, i2: Integer;
    b, eb: TSystemBody;
    bm: TBaseMarket;
    cd: TConstructionDepot;
    ct: TConstructionType;
    orbLinks, surfLinks, bwLinks: TEconomyArray;
begin
  for i := 0 to Bodies.Count - 1 do
  begin
    b := TSystemBody(Bodies.Objects[i]);

    if not b.IsRing then
      if b.Constructions.Count > 0 then
        ResolveBodyLinks(b, surfLinks, orbLinks, bwLinks);

    for i2 := 0 to b.Constructions.Count - 1 do
    begin
      bm := TBaseMarket(b.Constructions[i2]);

      ClearEconomies(bm.Economies_calc);
      ClearEconomies(bm.StationEconomies);
      ClearEconomies(bm.BodyEconomies);
      ClearEconomies(bm.SurfLinksEconomies);
      ClearEconomies(bm.OrbLinksEconomies);
      ClearEconomies(bm.WeakLinksEconomies);
      bm.CalculatedEconomies := '';

      if (bm.Body <> b.BodyName) and not bm.IsOrphan then continue;

      ct := DataSrc.ConstructionTypes.TypeById[bm.ConstructionType];
      if (bm is TConstructionDepot) and (ct <> nil) then
      begin
        cd := TConstructionDepot(bm);

         bm.StationEconomies := DataSrc.EconomySets.GetStationEconomies(cd, b);
        AddEconomies(bm.Economies_calc, bm.StationEconomies);

        if ct.Economy = 'Colony' then
        begin
          bm.BodyEconomies := b.Economies;
          AddEconomies(bm.Economies_calc, bm.BodyEconomies);
        end;

        eb := nil;
        if cd.LinkHub then
        begin
          eb := b;
          if b.IsRing then eb := b.ParentBody;
          if eb <> nil then
          begin
            if bm = eb.SurfLinkHub then
            begin
              bm.SurfLinksEconomies := surfLinks;
              AddEconomies(bm.Economies_calc, bm.SurfLinksEconomies);
            end;
            if bm = eb.OrbLinkHub then
            begin
              bm.OrbLinksEconomies := orbLinks;
              AddEconomies(bm.Economies_calc, bm.OrbLinksEconomies);
            end;
          end;

          // calculate this construction weaklinks (TotWeakLinks - BodyWeakLinks)
          AddEconomies(bm.WeakLinksEconomies, FTotWeakLinks);
          SubEconomies(bm.WeakLinksEconomies, bwLinks);
          AddEconomies(bm.Economies_calc, bm.WeakLinksEconomies);
        end;

        bm.CalculatedEconomies := FormatEconomies(bm.Economies_calc);
      end;
    end;
  end;
end;

procedure TStarSystem.UpdateConstructions;
var i: Integer;
begin
  if Constructions = nil then
    Constructions := TList.Create
  else
    Constructions.Clear;
  for i := 0 to DataSrc.Constructions.Count - 1 do
    with TConstructionDepot(DataSrc.Constructions.Objects[i]) do
      if StarSystem = self.StarSystem then
        if not Simulated and not Cancelled and (StationType <> 'FleetCarrier') then
          Constructions.Add(DataSrc.Constructions.Objects[i]);

  Constructions.Sort(@CompareConstr2);
end;

procedure TStarSystem.CalculateStats(const altStats: Boolean);
var i, idx, cp2idx, cp3idx, techBonus, t2penalty, t3penalty: Integer;
    s: string;
    sl, t23sl: TStringList;
    cd: TConstructionDepot;
    bm: TBaseMarket;
    ct: TConstructionType;
    syscl: TList;
begin
  UpdateMoons;

  UpdateConstructions;
  syscl := self.Constructions;

  sl := TStringList.Create;
  t23sl := TStringList.Create;
  try
    FT23PortOrderHint := 'T2/T3 Port Order:' + Chr(13);
    FNextT2Cost := 0;
    FNextT3Cost := 0;

    for i := 0 to 2 do
    begin
      ClearEconomies(FWeakLinks[i]);
      FOrbSlotsTaken[i] := 0;
      FSurfSlotsTaken[i] := 0;
      FScore[i] := 0;
      FSecLev[i] := 0;
      FDevLev[i] := 0;
      FTechLev[i] := 0;
      FWealthLev[i] := 0;
      FLivLev[i] := 0;
      FCP2[i] := 0;
      FCP3[i] := 0;
    end;
    ClearEconomies(FTotWeakLinks);
    techBonus := 35;

    for i := 0 to syscl.Count - 1 do
      with TConstructionDepot(syscl[i]) do
        if LinkedMarketId <> '' then sl.Add(LinkedMarketId);

    for i := 0 to syscl.Count - 1 do
      with TConstructionDepot(syscl[i]) do
      begin
        if Tentative then continue;

        ct := GetConstrType;
        if ct <> nil then
        begin
          idx := 0;
          if not Finished then idx := 1;
          if Planned then idx := 2;

          if not altStats then
          begin
            FSecLev[idx] := FSecLev[idx] + ct.SecLev;
            FDevLev[idx] := FDevLev[idx] + ct.DevLev;
            FTechLev[idx] := FTechLev[idx] + ct.TechLev;
            FWealthLev[idx] := FWealthLev[idx] + ct.WealthLev;
            FLivLev[idx] := FLivLev[idx] + ct.StdLivLev;
          end
          else if MarketId = PrimaryPortId then
          begin
            FSecLev[idx] := FSecLev[idx] + ct.SecLev * cPrimStatModifiers[sSec];
            FDevLev[idx] := FDevLev[idx] + ct.DevLev * cPrimStatModifiers[sDev];
            FTechLev[idx] := FTechLev[idx] + ct.TechLev * cPrimStatModifiers[sTech];
            FWealthLev[idx] := FWealthLev[idx] + ct.WealthLev * cPrimStatModifiers[sWealth];
            FLivLev[idx] := FLivLev[idx] + ct.StdLivLev * cPrimStatModifiers[sStdLiv];
          end
          else
          begin
            FSecLev[idx] := FSecLev[idx] + ct.SecLev * cStatModifiers[sSec];
            FDevLev[idx] := FDevLev[idx] + ct.DevLev * cStatModifiers[sDev];
            FTechLev[idx] := FTechLev[idx] + ct.TechLev * cStatModifiers[sTech];
            FWealthLev[idx] := FWealthLev[idx] + ct.WealthLev * cStatModifiers[sWealth];
            FLivLev[idx] := FLivLev[idx] + ct.StdLivLev * cStatModifiers[sStdLiv];
          end;

          FScore[idx] := FScore[idx] + ct.Score;

          if ct.IsOrbital then
            FOrbSlotsTaken[idx] := FOrbSlotsTaken[idx] + 1
          else
            FSurfSlotsTaken[idx] := FSurfSlotsTaken[idx] + 1;

          if MarketId = PrimaryPortId then
          begin
            if ct.CP2 > 0 then FCP2[idx] := FCP2[idx] + ct.CP2;
            if ct.CP3 > 0 then FCP3[idx] := FCP3[idx] + ct.CP3;
          end
          else
          begin
            cp2idx := idx;
            cp3idx := idx;
            if idx = 1 then
            begin
              if ct.CP2 < 0 then cp2idx := 0;
              if ct.CP3 < 0 then cp3idx := 0;
            end;
            FCP2[cp2idx] := FCP2[cp2idx] + ct.CP2;
            FCP3[cp3idx] := FCP3[cp3idx] + ct.CP3;
          end;

          if ct.IsT23Port then
          begin
            FTechLev[idx] := FTechLev[idx] + techBonus;
            techBonus := 0;

            if MarketId <> PrimaryPortId then
            begin
              s := 'B';
              if Status = '' then s := 'A';
              if not Finished then s := 'Y';
              if Planned then s := 'Z';
              s := s + IntToStr(BuildOrder).PadLeft(6, '0');
              s := s + FirstUpdate;
              t23sl.AddObject(s, syscl[i]);
            end
            else
              FT23PortOrderHint := FT23PortOrderHint + StationName + ' (primary)' + Chr(13);
          end;
        end;
      end;

    t23sl.Sort;
    for i := 1 to t23sl.Count do
    begin
      with TConstructionDepot(t23sl.Objects[i - 1]) do
      begin
        ct := GetConstrType;
        if i > 2 then
        begin
          t2penalty := -2 * (i - 2);
          t3penalty := -6 * (i - 2);
          idx := 0;
          if Planned then idx := 2;
          if ct.Tier = '2' then
            FCP2[idx] := FCP2[idx] + t2penalty;
          if ct.Tier = '3' then
            FCP3[idx] := FCP3[idx] + t3penalty;
        end;
        s := StationName;
        if s = '' then s := ct.StationType;
        FT23PortOrderHint := FT23PortOrderHint + s + ' T' + ct.Tier + Chr(13);
      end;
    end;

    if PrimaryPortId <> '' then
    begin
      i := Max(0, t23sl.Count - 1);
      FNextT2Cost := 3 + 2 * i;
      FNextT3Cost := 6 + 6 * i;
      //actually ... it's worse than that, the penalty gets nastier further into colonization
      //no personal data on that however...
    end;

    ResolveConstructions;
    UpdateSystemLinks;

    // assign orphans to the star
    if Bodies.Count > 0 then
      for i := 0 to DataSrc.RecentMarkets.Count - 1 do
        with TBaseMarket(DataSrc.RecentMarkets.Objects[i]) do
          if StarSystem = self.StarSystem then
            if StationType <> 'FleetCarrier' then
              if sl.IndexOf(MarketId) = -1 then
              begin
                bm := TBaseMarket(DataSrc.RecentMarkets.Objects[i]);
                bm.IsOrphan := True;
                TSystemBody(Bodies.Objects[0]).Constructions.Add(bm);
              end;

    CalculateEconomies;
  finally
    sl.Free;
    t23sl.Free;
  end;
end;

function TStarSystem.IsOwnColony;
begin
  Result := (Architect <> '') and (PrimaryDone or (Population > 0));
  if Result then
    if DataSrc.Commanders.Values[Architect] = '' then Result := False;
end;

function TStarSystem.IsColTarget;
begin
  Result := Architect = '(target)';
end;

function TStarSystem.ResourceReserve: string;
var i: Integer;
begin
  Result := FResourceReserve;
  if Result <> '' then Exit;
  if FBodies.Count > 0 then
    with TSystemBody(FBodies.Objects[0]) do
      Result := ReserveLevel;
end;

function TStarSystem.DistanceTo(s: TStarSystem): Double;
begin
  Result := Sqrt(Sqr(StarPosX-s.StarPosX) + Sqr(StarPosY-s.StarPosY) + Sqr(StarPosZ-s.StarPosZ));
end;

function TStarSystem.ImagePath: string;
begin
  Result := DataSrc.WorkingDir + 'colonies\' + StarSystem + '.png';
end;

procedure TStarSystem.ResetEconomies;
var i: Integer;
begin
  for i := 0 to FBodies.Count - 1 do
    TSystemBody(FBodies.Objects[i]).FEconomiesUpdated := False;
end;

function TStarSystem.PopForTimeStamp(tms: string): Int64;
var i: Integer;
begin
  Result := 0; //Population;
  for i := PopHistory.Count - 1 downto 0 do
  begin
    if PopHistory.Names[i] <= tms then
    begin
      Result := StrToInt64Def(PopHistory.ValueFromIndex[i],0);
      break;
    end;
  end;
end;

procedure TStarSystem.AddPopToHistory(tms: string; pop: Int64);
var i: Integer;
    dt,lastdt: string;
    lastpop: Int64;
begin
  if tms = '' then Exit;
  lastpop := 0;
  if PopHistory.Count > 0 then
  begin
    lastpop := StrToInt64Def(PopHistory.ValueFromIndex[PopHistory.Count-1],0);
    if lastpop = 0 then
      if pop = 0 then PopHistory.Clear; //for unclaimed systems keep only last visit
    if lastpop > 0 then
      if pop = 0 then Exit; //glitch in journals
  end;

  if PopHistory.Count > 0 then
  begin
    if pop = lastpop then
    begin
      dt := Copy(tms,1,10);
      lastdt := Copy(PopHistory.Names[PopHistory.Count-1],1,10);
      if (PopHistory.Count < 3) or (lastdt = dt) then //skip previously established colonies or visits on same day
        Exit;
    end;
  end;
  PopHistory.AddPair(tms,IntToStr(pop));
end;

function TStarSystem.PopDailyChange: Int64;
var idx,d: Integer;
    pop,lastpop: Int64;
    dt,lastdt: TDateTime;
begin
  Result := 0;
  if PopHistory.Count < 2 then Exit;
  try

    idx := PopHistory.Count - 1;
    lastpop := StrToInt64Def(PopHistory.ValueFromIndex[idx],0);
    lastdt := StrToDateTime(Copy(PopHistory.Names[idx],1,10));

    idx := idx - 1;
    while idx >= 0 do
    begin
      pop := StrToInt64Def(PopHistory.ValueFromIndex[idx],0);
      dt := StrToDateTime(Copy(PopHistory.Names[idx],1,10));
      if (dt <> lastdt) and (pop <> lastpop) then break;
      idx := idx - 1;
    end;
    d := Trunc(lastdt - dt);
    if d > 0 then
      Result := Trunc((lastpop-pop)/d);
  except

  end;
end;

function TStarSystem.PopMonthlyChange: Int64;
begin
  Result := PopChangeEstimate(30);
end;

function TStarSystem.PopChangeEstimate(maxDays: Integer): Int64;
var i: Integer;
    ct: TConstructionType;
    fastGrowthDays: Integer;
    dt,lastSysUpdt: TDateTime;
begin
  Result := 0;
  if LastUpdate = '' then Exit;

  Result := PopDailyChange;

  lastSysUpdt := ISO8601ToDate(LastUpdate);
  if maxDays = -1 then
    maxDays := Trunc(NowUTC - lastSysUpdt);

  //T3 orbitals grow very fast in first 14 days (usually +1 day)
  //if the system was visited in last 14 days and there is a T3 orbital built lately
  //the monthly growth needs to be scaled down
  //this actually fails if multiple T3 were built lately in same system
  if LastUpdate <> '' then
  if Constructions <> nil then
  for i := 0 to Constructions.Count - 1 do
    with TConstructionDepot(Constructions[i]) do
    if Finished then
    if LastUpdate <> '' then
    begin
      ct := GetConstrType;
      if ct <> nil then
      if ct.IsOrbital and (ct.Tier = '3') then
      begin
        dt := ISO8601ToDate(LastUpdate);
        if dt > lastSysUpdt - 15 then
        begin
          fastGrowthDays := Ceil(15 - (lastSysUpdt - dt));
          if fastGrowthDays < 0  then fastGrowthDays := 0;
          if fastGrowthDays > maxDays then fastGrowthDays := maxDays;

          Result := Ceil(fastGrowthDays * Result + (maxDays-fastGrowthDays) * Result * 0.25);
          Exit;
        end;
      end;
    end;

  Result := Result * maxDays;
end;

function TStarSystem.GetCurScore: Integer;
var i: Integer;
    ct: TConstructionType;
begin
  Result := 0;
  if Constructions = nil then Exit;
  for i := 0 to Constructions.Count - 1 do
    with TConstructionDepot(Constructions[i]) do
    if Finished then
    begin
      ct := GetConstrType;
      if ct <> nil then
         Result := Result + ct.Score;
    end;
end;

function TStarSystem.GetRawStat(styp: TSystemStat): Integer;
var i: Integer;
    ct: TConstructionType;
begin
  Result := 0;
  if Constructions = nil then Exit;
  for i := 0 to Constructions.Count - 1 do
    with TConstructionDepot(Constructions[i]) do
    if Finished then
    begin
      ct := GetConstrType;
      if ct <> nil then
      begin
        case styp of
          sDev: Result := Result + ct.DevLev;
          sSec: Result := Result + ct.SecLev;
          sStdLiv: Result := Result + ct.StdLivLev;
          sTech: Result := Result + ct.TechLev;
          sWealth: Result := Result + ct.WealthLev;
        end;
      end;
    end;
end;

//wip: do not use, check SystemInfo for proper algorithm
procedure TStarSystem.GetCP(var cp2,cp3: Integer);
var i: Integer;
    ct: TConstructionType;
begin
  cp2 := 0;
  cp3 := 0;
  if Constructions = nil then Exit;
  for i := 0 to Constructions.Count - 1 do
    with TConstructionDepot(Constructions[i]) do
    if Finished then
    begin
      ct := GetConstrType;
      if ct <> nil then
      begin
         cp2 := cp2 + ct.CP2;
         cp3 := cp3 + ct.CP3;
      end;
    end;
end;

procedure TStarSystem.UpdatePPStatus(const ForceUpd: Boolean = false);
var j: TJSONObject;
    jarr: TJSONArray;
    i: Integer;
    s,name: string;
begin
  if FPPUpdated and not ForceUpd then Exit;
  FPPInControl := '';
  FPPState := '';
  FPPProgress := 0.0;
  try
    j := TJSONObject.ParseJSONValue(Status) as TJSONObject;
    try
      jarr := j.GetValue<TJSONArray>('Powers');
      FPPInControl := jarr.Items[0].GetValue<string>;
      FPPState := j.GetValue<string>('PowerplayState');
      FPPProgress := j.GetValue<double>('PowerplayStateControlProgress');
    finally
      j.Free;
    end;
  except
  end;
  FPPUpdated := True;
end;

function TStarSystem.GetPowerPlayStatus: string;
begin
  UpdatePPStatus;
  Result := FPPInControl;
  if Result = '' then Exit;
  Result := Result + ', ' + FPPState;
end;

function TStarSystem.GetFactions(abbrevf: Boolean; majorOnlyf: Boolean; const addPrcf: Boolean = true): string;
var j: TJSONObject;
    jarr: TJSONArray;
    i,i2: Integer;
    s,s2,name: string;
    infl,previnfl: Extended;
    sl,sl2: TStringList;
begin
  Result := '';
  sl := TStringList.Create;
  sl2 := TStringList.Create;
  try
    j := TJSONObject.ParseJSONValue(Status) as TJSONObject;
    try
      jarr := j.GetValue<TJSONArray>('Factions');
      for i := 0 to jarr.Count - 1 do
      begin
        name := jarr.Items[i].GetValue<string>('Name');
        s := GetFactionAbbrev(name);

        if not abbrevf then
          s := s + '   ' + name;

        infl := jarr.Items[i].GetValue<Extended>('Influence') * 100;
        s2 := FloatToStrF(infl,ffFixed,7,1 - Ord(majorOnlyf));
        sl.Add(s2.PadLeft(10,' ') + s + '=' + s2);
      end;

      sl.Sort;
      previnfl := 0;
      for i := sl.Count - 1 downto 0 do
      begin

        if majorOnlyf then
        begin
          infl := sl.ValueFromIndex[i].ToExtended;
          if previnfl <> 0 then
            if previnfl - infl > 10 then
              break;
          previnfl := infl;
        end;


        if Result <> '' then
          if abbrevf then
            Result := Result + '; '
          else
            Result := Result + Chr(13);
        if addPrcf then
          Result := Result + Copy(sl.Names[i],11,200) + ' ' + sl.ValueFromIndex[i] + '%';
      end;

    finally
      j.Free;
    end;
  except
  end;
  sl.Free;
  sl2.Free;
end;

function TStarSystem.GetFactions_short: string;
begin
  Result := FFactions;
  if Result <> '' then Exit;
  FFactions := GetFactions(true,false);
  Result := FFactions;
end;

function TStarSystem.GetFactions_full: string;
begin
  Result := GetFactions(false,false);
end;

function TStarSystem.GetFactions_maxcnt(maxCnt: Integer = 3;  addEllipsisf: Boolean = True): string;
var
  Parts: TArray<string>;
begin
  Parts := Factions.Split([';']);
  if Length(Parts) > maxCnt then
  begin
    SetLength(Parts, maxCnt);
    Result := string.Join(';', Parts).Trim;
    if addEllipsisf then Result := Result + '; ...';
  end
  else
    Result := Factions;
end;

function TStarSystem.GetLastUpdate_nice: string;
begin
  Result := Copy(LastUpdate,1,10) + ' ' + Copy(LastUpdate,12,8);
end;


function TStarSystem.GetFactionList(const sep: string = ','): string;
var j: TJSONObject;
    jarr: TJSONArray;
    i: Integer;
begin
  Result := '';
  try
    j := TJSONObject.ParseJSONValue(Status) as TJSONObject;
    try
      jarr := j.GetValue<TJSONArray>('Factions');
      for i := 0 to jarr.Count - 1 do
      begin
        if Result <> '' then  Result := Result + sep;
        Result := Result + jarr.Items[i].GetValue<string>('Name');
      end;
    except
    end;
  finally
    j.Free;
  end;
end;

function TStarSystem.GetControllingFaction: string;
var j: TJSONObject;
    jarr: TJSONArray;
    i: Integer;
    infl,maxInfl: Extended;
begin
  Result := '';
  maxInfl := 0;
  try
    j := TJSONObject.ParseJSONValue(Status) as TJSONObject;
    try
      jarr := j.GetValue<TJSONArray>('Factions');
      for i := 0 to jarr.Count - 1 do
      begin
        infl := jarr.Items[i].GetValue<Extended>('Influence');
        if infl > maxInfl then
        begin
          Result := jarr.Items[i].GetValue<string>('Name');
          maxInfl := infl;
        end;
      end;
    except
    end;
  finally
    j.Free;
  end;
end;

function TStarSystem.TryAddBodyFromId(orgBodyId: string): TSystemBody;
var bodyId: string;
    b: TSystemBody;
    idx: Integer;
begin
  Result := nil;

//remove dummy body
  if FBodies.Count = 1 then
    if FBodies[0] = '?' then
    begin
      TSystemBody(FBodies.Objects[0]).Free;
      FBodies.Delete(0);
    end;

  bodyId := orgBodyId;
  bodyId := bodyId.PadLeft(6,'0');
  idx := FBodies.IndexOf(bodyId);
  if idx = -1 then
  begin
    b := TSystemBody.Create;
    b.SysData := self;
    b.BodyID := bodyId;
    FBodies.AddObject(bodyId,b);
  end
  else
    b := TSystemBody(FBodies.Objects[idx]);
  Result := b;
end;

function TStarSystem.BodyByName(name: string): TSystemBody;
var i: Integer;
begin
  Result := nil;
  for i := 0 to FBodies.Count - 1 do
    if TSystemBody(FBodies.Objects[i]).BodyName = name then
    begin
      Result := TSystemBody(FBodies.Objects[i]);
      Exit;
    end;
end;

function TStarSystem.BodyById(id: string): TSystemBody;
var idx: Integer;
begin
  Result := nil;
  idx := FBodies.IndexOf(id);
  if idx > -1 then
    Result := TSystemBody(FBodies.Objects[idx]);
end;


procedure TStarSystem.AddScan(js: string; j: TJSONObject);
var curId,curNm,s: string;
    b,b2: TSystemBody;
    i,idx: Integer;
    jarr: TJSONArray;
begin

  curId := '';
  j.TryGetValue<string>('BodyID',curId);
  curNm := '';
  j.TryGetValue<string>('BodyName',curNm);
  if Pos('Belt Cluster',curNm) > 0 then Exit;   //rings info taken from parent scan
  if Pos('Ring',curNm) > 0 then Exit;

  j.TryGetValue<string>('ScanType',s);
  if s = 'NavBeaconDetail' then NavBeaconScan := True;

  b := TryAddBodyFromId(curId);
  if b = nil then Exit;
  with b do
  begin
    Scan := js;
    BodyName := curNm;
    if LeftStr(BodyName,Length(StarSystem)) = StarSystem then
      BodyName := Copy(BodyName,Length(StarSystem) + 2,255);
    BodyType := '';
    j.TryGetValue<string>('StarType',BodyType);
    if BodyType = '' then
      j.TryGetValue<string>('PlanetClass',BodyType)
    else
      BodyType := BodyType + ' Star';
    j.TryGetValue<Extended>('DistanceFromArrivalLS',DistanceFromArrivalLS);
    j.TryGetValue<Boolean>('TidalLock',TidalLock);
    j.TryGetValue<string>('TerraformState',s);
    Terraformable := (s = 'Terraformable');

    j.TryGetValue<Boolean>('Landable',Landable);
    j.TryGetValue<string>('AtmosphereType',AtmosphereType);
    j.TryGetValue<string>('Atmosphere',Atmosphere);
    if Atmosphere.EndsWith('atmosphere') then
      Atmosphere := Copy(Atmosphere,1,Length(Atmosphere) - 11);

    j.TryGetValue<string>('Volcanism',Volcanism);
    if Volcanism.EndsWith('volcanism') then
      Volcanism := Copy(Volcanism,1,Length(Volcanism) - 10);
    if Volcanism.EndsWith('geysers') then
      Volcanism := Copy(Volcanism,1,Length(Volcanism) - 8);

    j.TryGetValue<Extended>('SurfaceGravity',SurfaceGravity);
    SurfaceGravity := SurfaceGravity / 9.80665;
    j.TryGetValue<Extended>('Radius',Radius);
    Radius := Radius / 1000;
    j.TryGetValue<Extended>('SemiMajorAxis',SemiMajorAxis);
    SemiMajorAxis := SemiMajorAxis / 1000000;
    j.TryGetValue<Extended>('OrbitalInclination',OrbitalInclination);
    j.TryGetValue<Extended>('OrbitalPeriod',OrbitalPeriod);
    OrbitalPeriod := OrbitalPeriod / (60*60*24);
    j.TryGetValue<Extended>('RotationPeriod',RotationPeriod);
    RotationPeriod := RotationPeriod / (60*60*24);
    j.TryGetValue<Extended>('AxialTilt',AxialTilt);

    if ReserveLevel = '' then
    begin
      j.TryGetValue<string>('ReserveLevel',ReserveLevel);
      if ReserveLevel.EndsWith('Resources') then
        ReserveLevel := Copy(ReserveLevel,1,Length(ReserveLevel) - 9);
    end;

    try
      jarr := nil;
      j.TryGetValue<TJSONArray>('Parents',jarr);
      if jarr <> nil then
      begin
        for i := 0 to jarr.Count - 1 do
        begin
          jarr[i].TryGetValue<string>('Planet',Parent);
          if Parent <> '' then
            IsMoon := True
          else
            jarr[i].TryGetValue<string>('Star',Parent);
          if Parent <> '' then
          begin
            Parent := Parent.PadLeft(6,'0');
            break;
          end;
        end;
      end;
    except
    end;

    try
      jarr := j.GetValue<TJSONArray>('Rings');
      for i := 0 to jarr.Count - 1 do
      begin
        b2 := TryAddBodyFromId(b.BodyID + '.' + IntToStr(i));
        if b2 = nil then Exit;
        with b2 do
        begin
          Parent := b.BodyID;
          jarr[i].TryGetValue<string>('Name',BodyName);
          if LeftStr(BodyName,Length(StarSystem)) = StarSystem then
            BodyName := Copy(BodyName,Length(StarSystem) + 2,255);
          jarr[i].TryGetValue<string>('RingClass',s);
          idx := Pos('_',s);
          s := Copy(s,idx+1,255);
          if s = 'Metalic' then s := 'Metallic';
          BodyType := 'Ring - ' + s;
          IsRing := True;
          b.HasRings := True;
          b.Rings.Add(b2);
          b2.FParentBody := b;
          jarr[i].TryGetValue<Extended>('OuterRad',SemiMajorAxis);
          SemiMajorAxis := SemiMajorAxis / 1000000;
        end;
      end;
    except
    end;
  end;
end;

procedure TStarSystem.UpdateBodies_EDSM;
var req: TNetHTTPClient;
    res: IHTTPResponse;
begin
//  FFullSystemScan_EDSM := '';
//  FBodies.Clear;

  req := TNetHTTPClient.Create(nil);
  try
    res := req.Get('https://www.edsm.net/api-system-v1/bodies?systemName=' + StarSystem);
    if res.StatusCode <> 200 then
      raise Exception.Create(res.StatusText);
    SystemScan_EDSM := res.ContentAsString;
  finally
    req.Free;
  end;
  UpdateFromScan_EDSM;
end;

procedure TStarSystem.UpdateMoons;
var i: Integer;
    pb: TSystemBody;
    s: string;
begin
  if FBodiesUpdated = FBodies.Count then Exit;

  for i := 0 to FBodies.Count - 1 do
    if FBodies[i] <> '?' then
    with TSystemBody(FBodies.Objects[i]) do
    begin
      s := LowerCase(BodyType);
      if Pos('ring',s) <= 0 then
      if Pos('belt',s) <= 0 then
      if Pos('star',s) <= 0 then
      begin
        pb := ParentBody;
        if pb <> nil then
        begin
          //this is weak for planet test...
          if (Length(pb.BodyName) > 1) or (StrToIntDef(pb.BodyName,0)>0) then
          begin
            IsMoon := True;
            pb.HasMoons := True;
          end;
        end;
      end;
    end;

  FBodiesUpdated := FBodies.Count;
end;

procedure TStarSystem.UpdateFromScan_EDSM;
var jdata: TJSONObject;
    jarr,jrings,jparents: TJSONArray;
    b,b2: TSystemBody;
    i,i2,idx: Integer;
    s,curId,curNm: string;
begin
  try
    jdata := TJSONObject.ParseJSONValue(SystemScan_EDSM) as TJSONObject;
    try
      jarr := jdata.GetValue<TJSONArray>('bodies');
      for i := 0 to jarr.Count - 1 do
      begin
        jarr[i].TryGetValue<string>('bodyId',curId);
        curId := curId.PadLeft(6,'0');
        jarr[i].TryGetValue<string>('name',curNm);
        if Pos('Belt Cluster',curNm) > 0 then continue;
        b := TryAddBodyFromId(curId);
        if b = nil then continue;
        with b do
        begin
          BodyName := curNm;
          if LeftStr(BodyName,Length(StarSystem)) = StarSystem then
            BodyName := Copy(BodyName,Length(StarSystem) + 2,255);
          BodyType := '';
          jarr[i].TryGetValue<string>('subType',BodyType);
          jarr[i].TryGetValue<Extended>('distanceToArrival',DistanceFromArrivalLS);
          jarr[i].TryGetValue<Boolean>('rotationalPeriodTidallyLocked',TidalLock);
          jarr[i].TryGetValue<string>('terraformingState',s);
          if s.StartsWith('Candidate') then Terraformable := True;
          jarr[i].TryGetValue<Boolean>('isLandable',Landable);
    //      j.TryGetValue<string>('AtmosphereType',AtmosphereType);
          jarr[i].TryGetValue<string>('atmosphereType',Atmosphere);
          if Atmosphere = 'No atmosphere' then Atmosphere := '';
          if Atmosphere.EndsWith('atmosphere') then
            Atmosphere := Copy(Atmosphere,1,Length(Atmosphere) - 11);
          jarr[i].TryGetValue<string>('volcanismType',Volcanism);
          if Volcanism = 'No volcanism' then Volcanism := '';
          if Volcanism.EndsWith('volcanism') then
            Volcanism := Copy(Volcanism,1,Length(Volcanism) - 10);
          if Volcanism.EndsWith('geysers') then
            Volcanism := Copy(Volcanism,1,Length(Volcanism) - 8);
          if Volcanism.EndsWith('Geysers') then
            Volcanism := Copy(Volcanism,1,Length(Volcanism) - 8);

          jarr[i].TryGetValue<Extended>('gravity',SurfaceGravity);
          jarr[i].TryGetValue<Extended>('radius',Radius);
          jarr[i].TryGetValue<Extended>('semiMajorAxis',SemiMajorAxis);
          SemiMajorAxis := SemiMajorAxis * 149597.8707;  //Mm
          jarr[i].TryGetValue<Extended>('orbitalInclination',OrbitalInclination);
          jarr[i].TryGetValue<Extended>('orbitalPeriod',OrbitalPeriod);
          //OrbitalPeriod := OrbitalPeriod / (60*60*24);
          jarr[i].TryGetValue<Extended>('rotationalPeriod',RotationPeriod);
          //RotationPeriod := RotationPeriod / (60*60*24);
          jarr[i].TryGetValue<Extended>('axialTilt',AxialTilt);
          if ReserveLevel = '' then
            jarr[i].TryGetValue<string>('reserveLevel',ReserveLevel);

          try
            jparents := nil;
            jarr[i].TryGetValue<TJSONArray>('parents',jparents);
            if jparents <> nil then
            begin
              for i2 := 0 to jparents.Count - 1 do
              begin
                jparents[i2].TryGetValue<string>('Planet',Parent);
                if Parent <> '' then
                  IsMoon := True
                else
                  jparents[i2].TryGetValue<string>('Star',Parent);
                if Parent <> '' then
                begin
                  Parent := Parent.PadLeft(6,'0');
                  break;
                end;
              end;
            end;
          except
          end;

          try
            try
              jrings := jarr[i].GetValue<TJSONArray>('belts');
            except
              jrings := jarr[i].GetValue<TJSONArray>('rings');
            end;
            for i2 := 0 to jrings.Count - 1 do
            begin
              b2 := TryAddBodyFromId(b.BodyId + '.' + IntToStr(i2));
              if b2 = nil then Exit;
              with b2 do
              begin
                Parent := b.BodyID;
                jrings[i2].TryGetValue<string>('name',BodyName);
                if LeftStr(BodyName,Length(StarSystem)) = StarSystem then
                  BodyName := Copy(BodyName,Length(StarSystem) + 2,255);
                jrings[i2].TryGetValue<string>('type',s);
                BodyType := 'Ring - ' + s;
                IsRing := true;
                b.HasRings := True;
                b.Rings.Add(b2);
                b2.FParentBody := b;
                jrings[i2].TryGetValue<Extended>('outerRadius',SemiMajorAxis);
                SemiMajorAxis := SemiMajorAxis / 1000; //000;
              end;
            end;
          except
          end;
        end;
      end;
    finally
      jdata.Free;
    end;
  except

  end;
end;

procedure TStarSystem.AddSignals(js: string; j: TJSONObject);
var bodyId,s: string;
    b: TSystemBody;
    i,idx,cnt: Integer;
    jarr: TJSONArray;
begin
  if FBodies.Count = 0 then Exit;
  bodyId := '';
  j.TryGetValue<string>('BodyID',bodyId);
  if bodyId = '' then Exit;
  b := TryAddBodyFromId(bodyId);
  if b = nil then Exit;

  jarr := j.GetValue<TJSONArray>('Signals');
  for i := 0 to jarr.Count - 1 do
  begin
    s := '';
    jarr[i].TryGetValue<string>('Type_Localised',s);
    jarr[i].TryGetValue<Integer>('Count',cnt);
    if s = 'Geological' then
      b.GeologicalSignals := cnt
    else
    if s = 'Biological' then
      b.BiologicalSignals := cnt
    else
    if s = 'Human' then
      b.HumanSignals := cnt
    else
      b.OtherSignals := cnt;
    b.FEconomiesUpdated := False;
  end;
end;

procedure TStarSystem.UpdateSave;
begin
  DataSrc.BeginUpdate;
  try
    Save;
  finally
    DataSrc.EndUpdate;
  end;
end;

procedure TStarSystem.Save(const sharedf: Boolean = false);
var j,j2: TJSONObject;
    s,fn,fld,fntmp: string;
    sarr: TJSONArray;
    st: TJSONObject;
    i: Integer;
begin
  j := TJSONObject.Create;
  j.AddPair(TJSONPair.Create('StarSystem', StarSystem));
  j.AddPair(TJSONPair.Create('SystemAddress', SystemAddress));
  j.AddPair(TJSONPair.Create('Architect', FArchitect));
  j.AddPair(TJSONPair.Create('ArchitectName', ArchitectName));
  j.AddPair(TJSONPair.Create('AlterName', AlterName));
  j.AddPair(TJSONPair.Create('Comment', Comment));
  j.AddPair(TJSONPair.Create('CurrentGoals', CurrentGoals));
  j.AddPair(TJSONPair.Create('Objectives', Objectives));
  j.AddPair(TJSONPair.Create('Ignored', Ignored));
  j.AddPair(TJSONPair.Create('FSystemScan_EDSM', SystemScan_EDSM));
  j.AddPair(TJSONPair.Create('PrimaryPortId', PrimaryPortId));
  j.AddPair(TJSONPair.Create('OrbitalSlots', OrbitalSlots));
  j.AddPair(TJSONPair.Create('SurfaceSlots', SurfaceSlots));
  j.AddPair(TJSONPair.Create('TaskGroup', TaskGroup));
  j.AddPair(TJSONPair.Create('MapKey', MapKey));
  j.AddPair(TJSONPair.Create('StarPosX', StarPosX));
  j.AddPair(TJSONPair.Create('StarPosY', StarPosY));
  j.AddPair(TJSONPair.Create('StarPosZ', StarPosZ));

  j.AddPair(TJSONPair.Create('Population', Population));
  j.AddPair(TJSONPair.Create('SystemSecurity', SystemSecurity));
  j.AddPair(TJSONPair.Create('Factions', FFactions));
  j.AddPair(TJSONPair.Create('LastUpdate', LastUpdate));

  if sharedf then
    j.AddPair(TJSONPair.Create('Shared', True));

  sarr := TJSONArray.Create;
  j.AddPair(TJSONPair.Create('Stations', sarr));

  for i := 0 to DataSrc.Constructions.Count - 1 do
    with TConstructionDepot(DataSrc.Constructions.Objects[i]) do
      if StationType <> 'FleetCarrier' then
      if Modified and (StarSystem = self.StarSystem) then
      begin
        st := TJSONObject.Create;
        st.AddPair(TJSONPair.Create('MarketType', 'depot'));
        st.AddPair(TJSONPair.Create('MarketId', MarketId));
        st.AddPair(TJSONPair.Create('Name', StationName));
        st.AddPair(TJSONPair.Create('Body', Body));
        st.AddPair(TJSONPair.Create('ConstructionType', ConstructionType));
//        st.AddPair(TJSONPair.Create('Planned', Planned));
//        st.AddPair(TJSONPair.Create('Finished', Finished));
        st.AddPair(TJSONPair.Create('ConstrStatus', Integer(ConstrStatus)));
        st.AddPair(TJSONPair.Create('Comment', Comment));
        st.AddPair(TJSONPair.Create('MarketLevel', Integer(MarketLevel)));
        st.AddPair(TJSONPair.Create('LinkedMarketId', LinkedMarketId));
        st.AddPair(TJSONPair.Create('BuildOrder', BuildOrder));
        st.AddPair(TJSONPair.Create('Layout', Layout));
        st.AddPair(TJSONPair.Create('NameModified', NameModified));
        st.AddPair(TJSONPair.Create('CustomRequest', CustomRequest));
        st.AddPair(TJSONPair.Create('Faction', Faction));
        if AutoMatch then
          st.AddPair(TJSONPair.Create('AutoMatch', AutoMatch));
        sarr.Add(st);
      end;

  sarr := TJSONArray.Create;
  j.AddPair(TJSONPair.Create('Bodies', sarr));
  for i := 0 to FBodies.Count - 1 do
    if FBodies[i] <> '?' then
    with TSystemBody(FBodies.Objects[i]) do
      if FeaturesModified or (LabelPos.X > 0) or (OrbSlots+SurfSlots>0) then
      begin
        st := TJSONObject.Create;
        st.AddPair(TJSONPair.Create('BodyID', BodyID));
        if FeaturesModified then
        begin
          st.AddPair(TJSONPair.Create('BodyName', BodyName));
          st.AddPair(TJSONPair.Create('BiologicalSignals', BiologicalSignals));
          st.AddPair(TJSONPair.Create('GeologicalSignals', GeologicalSignals));
          st.AddPair(TJSONPair.Create('ReserveLevel', ReserveLevel));
          st.AddPair(TJSONPair.Create('Comment', Comment));
          st.AddPair(TJSONPair.Create('PrimaryLoc', PrimaryLoc));
        end;
        if LabelPos.X > 0 then
        begin
          st.AddPair(TJSONPair.Create('LabelPosX', LabelPos.X));
          st.AddPair(TJSONPair.Create('LabelPosY', LabelPos.Y));
        end;
        if OrbSlots > 0 then
          st.AddPair(TJSONPair.Create('OrbSlots', OrbSlots));
        if SurfSlots > 0 then
          st.AddPair(TJSONPair.Create('SurfSlots', SurfSlots));
        sarr.Add(st);
      end;

   if ColonyPlanner.Modified then
   with ColonyPlanner do
   begin
     j2 := TJSONObject.Create;
     j2.AddPair(TJSONPair.Create('AsterSlots', AsterSlots));
     j2.AddPair(TJSONPair.Create('GoalT3Surf', GoalT3Surf));
     j2.AddPair(TJSONPair.Create('GoalT1Surf', GoalT1Surf));
     j2.AddPair(TJSONPair.Create('GoalT3Orb', GoalT3Orb));
     j2.AddPair(TJSONPair.Create('GoalT2Orb', GoalT2Orb));
     j2.AddPair(TJSONPair.Create('GoalT1Orb', GoalT1Orb));
     j2.AddPair(TJSONPair.Create('GoalIndex', GoalIndex));
     j2.AddPair(TJSONPair.Create('BalStats', BalStats));
     j2.AddPair(TJSONPair.Create('ReqDev', ReqDev));
     j2.AddPair(TJSONPair.Create('ReqTech', ReqTech));
     j2.AddPair(TJSONPair.Create('ReqSec', ReqSec));
     j2.AddPair(TJSONPair.Create('ReqWealth', ReqWealth));
     j2.AddPair(TJSONPair.Create('ReqStdLiv', ReqStdLiv));
     j2.AddPair(TJSONPair.Create('AllowOutposts', AllowOutposts));
     j2.AddPair(TJSONPair.Create('AllowHubs', AllowHubs));
     j2.AddPair(TJSONPair.Create('AllowPorts', AllowPorts));
     j2.AddPair(TJSONPair.Create('DependIndex', DependIndex));
     j2.AddPair(TJSONPair.Create('SlotsIndex', SlotsIndex));
     j2.AddPair(TJSONPair.Create('EcoInfl', EcoInfl));
     j2.AddPair(TJSONPair.Create('EcoInflList', EcoInflList));
     j2.AddPair(TJSONPair.Create('LimInflList', LimInflList));
     j2.AddPair(TJSONPair.Create('LimInflCnt', LimInflCnt));
     j.AddPair(TJSONPair.Create('ColonyPlanner', j2));
   end;

{
  for i := 0 to DataSrc.RecentMarkets.Count - 1 do
    with TMarket(DataSrc.RecentMarkets.Objects[i]) do
      if StationType <> 'FleetCarrier' then
      if Modified and (StarSystem = self.StarSystem) then
      begin
        st := TJSONObject.Create;
        st.AddPair(TJSONPair.Create('MarketType', 'market'));
        st.AddPair(TJSONPair.Create('MarketId', MarketId));
        st.AddPair(TJSONPair.Create('Name', StationName));
        st.AddPair(TJSONPair.Create('Body', Body));
        st.AddPair(TJSONPair.Create('Comment', Comment));
        st.AddPair(TJSONPair.Create('MarketLevel', Integer(MarketLevel)));
        sarr.Add(st);
      end;
}

  fld := 'colonies';
  if sharedf then fld := 'shared\colonies';
  
  fn := DataSrc.WorkingDir + fld + '\' + StarSystem + '.json';
  if SystemAddress <> '' then
  begin
    DeleteFile(PChar(fn));
    fn := DataSrc.WorkingDir + fld + '\' + SystemAddress + '.json';
  end;
  //only colony data is safeguarded, other file saves are not crucial
  fntmp := fn + '.tmp';
  TFile.WriteAllText(fntmp, j.Format(), TEncoding.UTF8);
  MoveFileEx(PChar(fntmp), PChar(fn), MOVEFILE_REPLACE_EXISTING);
  j.Free;
end;

procedure TStarSystem.SaveToShared;
var i: Integer;
begin
  try
    CreateDir(DataSrc.WorkingDir + 'shared');
    CreateDir(DataSrc.WorkingDir + 'shared\colonies');
    CreateDir(DataSrc.WorkingDir + 'shared\markets');
  except
  end;
  Save(true);
  CopyFile(
    PChar(DataSrc.WorkingDir + 'colonies\' + StarSystem + '.png'),
    PChar(DataSrc.WorkingDir + 'shared\colonies\' + StarSystem + '.png'), false
  );
  for i := 0 to DataSrc.RecentMarkets.Count - 1 do
    with TMarket(DataSrc.RecentMarkets.Objects[i]) do
      if StarSystem = self.StarSystem then
        CopyFile(
          PChar(DataSrc.WorkingDir + 'markets\' + MarketId + '.json'),
          PChar(DataSrc.WorkingDir + 'shared\markets\' + MarketId + '.json'), false
        );
end;

procedure TStarSystem.Delete;
var fn: string;
begin
  fn := DataSrc.WorkingDir + 'colonies\' + StarSystem + '.json';
  if SystemAddress <> '' then
    fn := DataSrc.WorkingDir + 'colonies\' + SystemAddress + '.json';
  DeleteFile(PChar(fn));
end;

function TStarSystem.GetOrbitalSlots: Integer;
var i: Integer;
begin
  Result := FOrbitalSlots;
  if Result = 0 then
    for i := 0 to FBodies.Count - 1 do
      Result := Result + TSystemBody(FBodies.Objects[i]).OrbSlots;
end;

function TStarSystem.GetSurfaceSlots: Integer;
var i: Integer;
begin
  Result := FSurfaceSlots;
  if Result = 0 then
    for i := 0 to FBodies.Count - 1 do
      Result := Result + TSystemBody(FBodies.Objects[i]).SurfSlots;
end;

function TStarSystem.GetArchitectName: string;
begin
  Result := DataSrc.Commanders.Values[Architect];
  if Result = '' then Result := FArchitectName;
  if Result = '' then Result := Architect;
end;

procedure TStarSystem.SetArchitect(s: string);
var i: Integer;
begin
  FArchitect := s;
  //update name???
end;

procedure TStarSystem.SetArchitectByName(s: string);
var i: Integer;
begin
  FArchitect := s;
  FArchitectName := s;
  for i := 0 to DataSrc.Commanders.Count - 1 do
    if DataSrc.Commanders.ValueFromIndex[i] = s then
    begin
      FArchitect := DataSrc.Commanders.Names[i];
      break;
    end;
end;

procedure TStarSystem.SetAlterName(s: string);
var i,idx: Integer;
begin
  if s = FAlterName then Exit;

  if FAlterName <> '' then
  begin
    idx := DataSrc.StarSystems.FAlterNames.IndexOf(FAlterName);
    if idx <> -1 then
      DataSrc.StarSystems.FAlterNames.Delete(idx);
  end;
  FAlterName := s;
  DataSrc.StarSystems.FAlterNames.AddObject(FAlterName,self);
end;

function TBodyList.GetBodyByIdx(Idx: Integer): TSystemBody;
begin
  Result := nil;
  if (Idx > -1) and (Idx < Count) then
    Result := TSystemBody(Objects[Idx]);
end;

constructor TStarSystem.Create;
var b: TSystemBody;
begin
  PopHistory := TStringList.Create;
  FBodies := TBodyList.Create;
  FBodies.Sorted := True;
  FBodies.Duplicates := dupIgnore;

  FResourceReserve := 'Pristine'; //99.9% of uncolonized systems are pristine

//dummy body for orphan stations
  b := TSystemBody.Create;
  b.SysData := self;
  b.BodyID := '?';
  b.BodyName := '?';
  FBodies.AddObject(b.BodyID,b);
end;

destructor TStarSystem.Destroy;
begin
  PopHistory.Free;
  FBodies.Free;
end;

procedure TSystemList.GetCenter(out AX, AY, AZ: Single);
var
  Sys: TStarSystem;
  i: Integer;
begin
  AX := 0; AY := 0; AZ := 0; //Sol
  if Count = 0 then Exit;

  for i := 0 to Count - 1 do
  begin
    Sys := SystemByIdx[i];
    AX := AX + Sys.StarPosX;
    AY := AY + Sys.StarPosY;
    AZ := AZ + Sys.StarPosZ;
  end;

  AX := AX / Count;
  AY := AY / Count;
  AZ := AZ / Count;
end;

function TSystemList.GetSystemByAlterName(const Name: string): TStarSystem;
var idx: Integer;
begin
  Result := nil;
  idx := FAlterNames.IndexOf(Name);
  if idx > -1 then
    Result := TStarSystem(FAlterNames.Objects[idx]);
end;

function TSystemList.GetSystemByAddr(const Addr: string): TStarSystem;
var idx: Integer;
begin
  Result := nil;
  idx := FAddresses.IndexOf(Addr);
  if idx > -1 then
    Result := TStarSystem(FAddresses.Objects[idx]);
end;

function TSystemList.GetSystemByName(const Name: string): TStarSystem;
var idx: Integer;
begin
  Result := nil;
  idx := IndexOf(Name);
  if idx > -1 then
    Result := TStarSystem(Objects[idx]);
end;

function TSystemList.GetSystemByName_IgnoreCase(const Name: string): TStarSystem;
var i,idx: Integer;
    s: string;
begin
  Result := nil;
  s := LowerCase(Name);
  idx := -1;
  for i := 0 to Count - 1 do
    if LowerCase(Strings[i]) = s then
    begin
      idx := i;
      break;
    end;
  if idx > -1 then
    Result := TStarSystem(Objects[idx]);
end;

function TSystemList.GetSystemByIdx(const idx: Integer): TStarSystem;
var i: Integer;
begin
  Result := TStarSystem(Objects[idx]);
end;

constructor TSystemList.Create;
begin
  FAlterNames := THashedStringList.Create;
  FAddresses := THashedStringList.Create;
//  StrictDelimiter := True;
  inherited;
end;

procedure TSystemList.UpdateFromFSDJump(js: string; j: TJSONObject);
var jarr: TJSONArray;
    name,s, tms: string;
    sys: TStarSystem;
    pop: Int64;
    px,py,pz: Extended;
begin
  try
    jarr := j.GetValue<TJSONArray>('StarPos');
    px := StrToFloat(jarr[0].Value,JSONFrmt);
    py := StrToFloat(jarr[1].Value,JSONFrmt);
    pz := StrToFloat(jarr[2].Value,JSONFrmt);
    if Opts.MaxColonyDist > 0 then
    begin
      if Abs(px) > Opts.MaxColonyDist then Exit;
      if Abs(py) > Opts.MaxColonyDist then Exit;
      if Abs(pz) > Opts.MaxColonyDist then Exit;
    end;

    tms := j.GetValue<string>('timestamp');
    name := j.GetValue<string>('StarSystem');
    pop := j.GetValue<Int64>('Population');
    sys := GetSystemByName(name);
    if sys <> nil then
    begin
      sys.AddPopToHistory(tms,pop);
      if tms < sys.LastUpdate then Exit;
    end
    else
    begin
      sys := TStarSystem.Create;
      with sys do
      begin
        StarSystem := name;
      end;
      AddObject(name,sys);
    end;

    if sys.LastUpdate = '' then  //loaded from file or added from name?
    begin
      sys.SystemAddress := j.GetValue<string>('SystemAddress');
      sys.StarPosX := px;
      sys.StarPosY := py;
      sys.StarPosZ := pz;
    end;
    sys.SystemSecurity := j.GetValue<string>('SystemSecurity_Localised');
    try sys.SystemSecurity := SplitString(sys.SystemSecurity,' ')[0]; except end;

    if pop > 0 then //glitch in journals, sometimes pop is zero for long colonized systems
      sys.Population := pop;
    sys.LastUpdate := tms;
    sys.LastCmdr := DataSrc.CurrentCmdr;
    sys.FFactions := ''; //extracted on demand
    sys.FPPUpdated := False;
    sys.Status := js;
    if sys.SystemAddress <> '' then
      FAddresses.AddObject(sys.SystemAddress,sys);
  except
  end;
end;

procedure TSystemList.AddFromJSON(js: string);
var j,j2: TJSONObject;
    jarr: TJSONArray;
    s, tms, mtyp, bodyId: string;
    sys: TStarSystem;
    pop: Int64;
    i,mlev,cs: Integer;
//    cd: TConstructionDepot;
//    m: TMarket;
    bm: TBaseMarket;
    ct: TConstructionType;
    b: TSystemBody;
    planf,finf,automatchf: Boolean;
begin
  try
    j := TJSONObject.ParseJSONValue(js) as TJSONObject;
    try
      sys := TStarSystem.Create;
      with sys do
      begin
        StarSystem := j.GetValue<string>('StarSystem');
        SystemAddress := j.GetValue<string>('SystemAddress');
        try Architect := j.GetValue<string>('Architect'); except end;
        try FArchitectName := j.GetValue<string>('ArchitectName'); except end;
        try AlterName := j.GetValue<string>('AlterName'); except end;
        try Comment := j.GetValue<string>('Comment'); except end;
        j.TryGetValue<string>('CurrentGoals',CurrentGoals);
        j.TryGetValue<string>('Objectives',Objectives);
        j.TryGetValue<Boolean>('Ignored',Ignored);
        j.TryGetValue<string>('FSystemScan_EDSM',SystemScan_EDSM);
        j.TryGetValue<string>('PrimaryPortId',PrimaryPortId);
        j.TryGetValue<Integer>('OrbitalSlots',FOrbitalSlots);
        j.TryGetValue<Integer>('SurfaceSlots',FSurfaceSlots);
        j.TryGetValue<string>('TaskGroup',TaskGroup);
        j.TryGetValue<Integer>('MapKey',MapKey);
        j.TryGetValue<double>('StarPosX',StarPosX);
        j.TryGetValue<double>('StarPosY',StarPosY);
        j.TryGetValue<double>('StarPosZ',StarPosZ);
        j.TryGetValue<Int64>('Population',Population);
        j.TryGetValue<string>('SystemSecurity',SystemSecurity);
        j.TryGetValue<string>('Factions',FFactions);
        j.TryGetValue<Boolean>('Shared',FShared);
        j.TryGetValue<string>('LastUpdate',LastUpdate);

        if SystemScan_EDSM <> '' then
          UpdateFromScan_EDSM;

        jarr := nil;
        j.TryGetValue<TJSONArray>('Stations',jarr);
        if jarr <> nil then
        begin
          for i := 0 to jarr.Count - 1 do
          begin
            jarr[i].TryGetValue<string>('MarketType',mtyp);
            bm := nil;
            if (mtyp = '') or (mtyp = 'depot') then bm := TConstructionDepot.Create;
            //if mtyp = 'market' then bm := TMarket.Create;
            if bm = nil then continue;

            bm.Modified := True;
            jarr[i].TryGetValue<string>('MarketId',bm.MarketId);
            jarr[i].TryGetValue<string>('Name',bm.StationName);
            jarr[i].TryGetValue<string>('Body',bm.Body);
            bm.Body := Trim(bm.Body);
            jarr[i].TryGetValue<string>('Comment',bm.Comment);
            jarr[i].TryGetValue<Integer>('MarketLevel',mlev);
            jarr[i].TryGetValue<string>('Layout',bm.Layout);
            jarr[i].TryGetValue<Boolean>('NameModified',bm.NameModified);
            bm.StarSystem := StarSystem;
            bm.FSysData := sys;

            bm.MarketLevel := TMarketLevel(mlev);
            if (mtyp = '') or (mtyp = 'depot') then
            begin
              jarr[i].TryGetValue<string>('ConstructionType',bm.ConstructionType);
              jarr[i].TryGetValue<string>('LinkedMarketId',bm.LinkedMarketId);
              jarr[i].TryGetValue<Integer>('BuildOrder',bm.BuildOrder);
              jarr[i].TryGetValue<Integer>('ConstrStatus',cs);
              TConstructionDepot(bm).ConstrStatus := TConstructionStatus(cs);

              //obsolete now, backward compatibility code
              planf := False;
              jarr[i].TryGetValue<Boolean>('Planned',planf);
              if planf then TConstructionDepot(bm).ConstrStatus := csPlanned;
              finf := False;
              jarr[i].TryGetValue<Boolean>('Finished',finf);
              if finf then TConstructionDepot(bm).ConstrStatus := csFinished;

              jarr[i].TryGetValue<string>('CustomRequest',TConstructionDepot(bm).CustomRequest);
              jarr[i].TryGetValue<string>('Faction',TConstructionDepot(bm).Faction);
              automatchf := false;
              jarr[i].TryGetValue<Boolean>('AutoMatch',automatchf);
              if automatchf then TConstructionDepot(bm).AutoMatch := automatchf;
              DataSrc.Constructions.AddObject(bm.MarketId,bm);
            end;
            if mtyp = 'market' then
            begin
              DataSrc.RecentMarkets.AddObject(bm.MarketId,bm);
            end;
          end;
        end;

        jarr := nil;
        j.TryGetValue<TJSONArray>('Bodies',jarr);
        if jarr <> nil then
        begin
          for i := 0 to jarr.Count - 1 do
          begin
            bodyId := '';
            jarr[i].TryGetValue<string>('BodyID',bodyId);
            b := TryAddBodyFromId(bodyId);
            if b = nil then continue;
            with b do
            begin
              jarr[i].TryGetValue<string>('BodyName',s);
              if s <> '' then b.BodyName := s;
              jarr[i].TryGetValue<Integer>('BiologicalSignals',b.BiologicalSignals);
              jarr[i].TryGetValue<Integer>('GeologicalSignals',b.GeologicalSignals);
              jarr[i].TryGetValue<string>('ReserveLevel',b.ReserveLevel);
              jarr[i].TryGetValue<string>('Comment',b.Comment);
              jarr[i].TryGetValue<Boolean>('PrimaryLoc',b.PrimaryLoc);
              jarr[i].TryGetValue<Integer>('LabelPosX',b.LabelPos.X);
              jarr[i].TryGetValue<Integer>('LabelPosY',b.LabelPos.Y);
              jarr[i].TryGetValue<Integer>('OrbSlots',b.OrbSlots);
              jarr[i].TryGetValue<Integer>('SurfSlots',b.SurfSlots);
              FeaturesModified := True;
            end;
          end;
        end;

        j.TryGetValue<TJSONObject>('ColonyPlanner',j2);
        if j2 <> nil then
        with ColonyPlanner do
        begin
          Modified := True;
          j2.TryGetValue<Integer>('AsterSlots',AsterSlots);
          j2.TryGetValue<Integer>('GoalT3Surf',GoalT3Surf);
          j2.TryGetValue<Integer>('GoalT1Surf',GoalT1Surf);
          j2.TryGetValue<Integer>('GoalT3Orb',GoalT3Orb);
          j2.TryGetValue<Integer>('GoalT2Orb',GoalT2Orb);
          j2.TryGetValue<Integer>('GoalT1Orb',GoalT1Orb);
          j2.TryGetValue<Integer>('GoalIndex',GoalIndex);
          j2.TryGetValue<Boolean>('BalStats',BalStats);
          j2.TryGetValue<Integer>('ReqDev',ReqDev);
          j2.TryGetValue<Integer>('ReqTech',ReqTech);
          j2.TryGetValue<Integer>('ReqSec',ReqSec);
          j2.TryGetValue<Integer>('ReqWealth',ReqWealth);
          j2.TryGetValue<Integer>('ReqStdLiv',ReqStdLiv);
          j2.TryGetValue<Boolean>('AllowOutposts',AllowOutposts);
          j2.TryGetValue<Boolean>('AllowHubs',AllowHubs);
          j2.TryGetValue<Boolean>('AllowPorts',AllowPorts);
          j2.TryGetValue<Integer>('DependIndex',DependIndex);
          j2.TryGetValue<Integer>('SlotsIndex',SlotsIndex);
          j2.TryGetValue<Boolean>('EcoInfl',EcoInfl);
          j2.TryGetValue<string>('EcoInflList',EcoInflList);
          j2.TryGetValue<string>('LimInflList',LimInflList);
          j2.TryGetValue<Integer>('LimInflCnt',LimInflCnt);
        end;

     end;

      AddObject(sys.StarSystem,sys);
      if sys.SystemAddress <> '' then
        FAddresses.AddObject(sys.SystemAddress,sys);
    finally
      j.Free;
    end;
  except
  end;
end;

function TSystemList.AddSystem_EDSM(sysname: string): Boolean;
var req: TNetHTTPClient;
    res: IHTTPResponse;
    i,bcnt: Integer;
    j: TJSONObject;
    jarr: TJSONArray;
    s: string;
    sys: TStarSystem;
begin
  Result := False;
  if GetSystemByName(sysname) <> nil then Exit;

  req := TNetHTTPClient.Create(nil);
  try
    s := sysname.Replace(' ','%20');
    res := req.Get('https://www.edsm.net/api-v1/system?systemName=' + s +
      '&showId=1&showCoordinates=1&showInformation=1');
    if res.StatusCode <> 200 then
      raise Exception.Create(sysname + ': EDSM response error: ' + IntToStr(res.StatusCode) + ' ' + res.StatusText);
    s := res.ContentAsString;
    if Length(s) < 10 then
      raise Exception.Create(sysname + ': EDSM response error: no data, try again later');

    j := TJSONObject.ParseJSONValue(s) as TJSONObject;
    //DataSrc.BeginUpdate;
    try
      sys := TStarSystem.Create;
      j.TryGetValue<string>('id64',sys.SystemAddress);;
      j.TryGetValue<string>('name',sys.StarSystem);;
      j.TryGetValue<double>('coords.x',sys.StarPosX);
      j.TryGetValue<double>('coords.y',sys.StarPosY);
      j.TryGetValue<double>('coords.z',sys.StarPosZ);
      j.TryGetValue<Int64>('information.population',sys.Population);
//      j.TryGetValue<string>('information.security',sys.SystemSecurity);
      j.TryGetValue<string>('information.faction',sys.FFactions);
      sys.Save;
      AddObject(sys.StarSystem,sys);
      Result := True;
    finally
      j.Free;
    end;
  finally
    req.Free;
  end;
end;

function TSystemList.UpdateSystem_EDSM(sysname: string): Boolean;
var req: TNetHTTPClient;
    res: IHTTPResponse;
    i,bcnt: Integer;
    j: TJSONObject;
    jarr: TJSONArray;
    s: string;
    sys: TStarSystem;
begin
  Result := False;
  sys := GetSystemByName(sysname);
  if sys = nil then Exit;
  if sys.IsOwnColony then Exit;
  if sys.Population > 0 then Exit;
  
  

  req := TNetHTTPClient.Create(nil);
  try
    s := sysname.Replace(' ','%20');
    res := req.Get('https://www.edsm.net/api-v1/system?systemName=' + s +
      '&showId=1&showCoordinates=1&showInformation=1');
    if res.StatusCode <> 200 then
      raise Exception.Create(sysname + ': EDSM response error: ' + IntToStr(res.StatusCode) + ' ' + res.StatusText);
    s := res.ContentAsString;
    if Length(s) < 10 then
      raise Exception.Create(sysname + ': EDSM response error: no data, try again later');

    j := TJSONObject.ParseJSONValue(s) as TJSONObject;
    //DataSrc.BeginUpdate;
    try
      j.TryGetValue<Int64>('information.population',sys.Population);
      j.TryGetValue<string>('information.faction',sys.FFactions);
      sys.Save;
      Result := True;
    finally
      j.Free;
    end;
  finally
    req.Free;
  end;
end;

function TSystemList.AddNeighbours_EDSM(origin: string; const rad: Integer = 15): Integer;
var req: TNetHTTPClient;
    res: IHTTPResponse;
    i,bcnt: Integer;
    j: TJSONObject;
    jarr: TJSONArray;
    s,radius: string;
    sys: TStarSystem;
begin
  Result := 0;
  req := TNetHTTPClient.Create(nil);
  radius := rad.ToString;
  try
    s := origin.Replace(' ','%20');
    res := req.Get('https://www.edsm.net/api-v1/sphere-systems?systemName=' + s +
      '&radius=' + radius + '&showCoordinates=1');
    if res.StatusCode <> 200 then
      raise Exception.Create('EDSM response error: ' + IntToStr(res.StatusCode) + ' ' + res.StatusText);
    s := res.ContentAsString;
    if Copy(s,1,1) <> '[' then
      raise Exception.Create('EDSM response error: no data, try again later');

    jarr := TJSONObject.ParseJSONValue(s) as TJSONArray;
    //DataSrc.BeginUpdate;
    try
//      jarr := j.GetValue<TJSONArray>('');
      for i := 0 to jarr.Count - 1 do
      begin
        s := '';
        jarr[i].TryGetValue<string>('name',s);
        if GetSystemByName(s) <> nil then continue;
        sys := TStarSystem.Create;
        sys.StarSystem := s;
        jarr[i].TryGetValue<double>('coords.x',sys.StarPosX);
        jarr[i].TryGetValue<double>('coords.y',sys.StarPosY);
        jarr[i].TryGetValue<double>('coords.z',sys.StarPosZ);
        bcnt := 0;
        jarr[i].TryGetValue<Integer>('bodyCount',bcnt);
        sys.Comment := 'unvisited, bodies: ' + IntToStr(bcnt) + '; col. from ' + origin;
        sys.Save;
        AddObject(sys.StarSystem,sys);

        Result := Result + 1;
        if Result > 100 then Exit; //just in case things get really bad...
      end;
    finally
      jarr.Free;
      //DataSrc.EndUpdate;
    end;
  finally
    req.Free;
  end;
end;


function TSystemList.AddNeighbours2_EDSM(originSys: TStarSystem): Integer;
var req: TNetHTTPClient;
    res: IHTTPResponse;
    i,i2,bcnt: Integer;
    j: TJSONObject;
    jarr: TJSONArray;
    s,radius: string;
    sys: TStarSystem;
    nearl,farl: TSystemList;
    newf,twohopf: Boolean;
begin
  Result := 0;
  nearl := TSystemList.Create;
  farl := TSystemList.Create;
  req := TNetHTTPClient.Create(nil);
  radius := '30';
  try
    s := originSys.StarSystem.Replace(' ','%20');
    res := req.Get('https://www.edsm.net/api-v1/sphere-systems?systemName=' + s +
      '&radius=' + radius + '&showCoordinates=1');
    if res.StatusCode <> 200 then
      raise Exception.Create('EDSM response error: ' + IntToStr(res.StatusCode) + ' ' + res.StatusText);
    s := res.ContentAsString;
    if Copy(s,1,1) <> '[' then
      raise Exception.Create('EDSM response error: no data, try again later');

    jarr := TJSONObject.ParseJSONValue(s) as TJSONArray;
    try
//      jarr := j.GetValue<TJSONArray>('');
      for i := 0 to jarr.Count - 1 do
      begin
        s := '';
        jarr[i].TryGetValue<string>('name',s);
        newf := false;
        sys := GetSystemByName(s);
        if sys = nil then
        begin
          sys := TStarSystem.Create;
          sys.StarSystem := s;
          jarr[i].TryGetValue<double>('coords.x',sys.StarPosX);
          jarr[i].TryGetValue<double>('coords.y',sys.StarPosY);
          jarr[i].TryGetValue<double>('coords.z',sys.StarPosZ);
          bcnt := 0;
          jarr[i].TryGetValue<Integer>('bodyCount',bcnt);
          sys.Comment := 'unvisited, bodies: ' + IntToStr(bcnt);
          newf := true;
        end;
        if originSys.DistanceTo(sys) <= 15 then
        begin
          s := '';
          if newf then
          begin
            sys.Comment := sys.Comment + '; col. from ' + originSys.StarSystem;
            s := '$new';
          end;
          nearl.AddObject(s,sys);
        end
        else
          if newf then
            farl.AddObject('',sys);

//        if Result > 100 then Exit; //just in case things get really bad...
      end;
    finally
      jarr.Free;
    end;
    for i := farl.Count - 1 downto 0 do
    begin
      twohopf := false;
      for i2 := 0 to nearl.Count - 1 do
         if farl[i].DistanceTo(nearl[i2]) <= 15 then
         begin
           twohopf := true;
           farl[i].Comment := farl[i].Comment + '; col. thru ' + nearl[i2].StarSystem;
           break;
         end;
      if not twohopf then
      begin
        farl[i].Free;
        farl.Delete(i);
      end;
    end;
    //DataSrc.BeginUpdate;
    try
      for i := 0 to nearl.Count - 1 do
        if nearl.Strings[i] = '$new' then
        begin
          nearl[i].Save;
          self.AddObject(nearl[i].StarSystem,nearl[i]);
          Result := Result + 1;
        end;
      for i := 0 to farl.Count - 1 do
      begin
        farl[i].Save;
        self.AddObject(farl[i].StarSystem,farl[i]);
        Result := Result + 1;
      end;
    finally
      //DataSrc.EndUpdate;
    end;
  finally
    req.Free;
    nearl.Free;
    farl.Free;
  end;
end;

function TSystemList.AddFromName(name: string): Boolean;
var s: string;
    sys: TStarSystem;
begin
  Result := False;
  if GetSystemByName(name) <> nil then Exit;

  try
    sys := TStarSystem.Create;
    with sys do
    begin
      StarSystem := name;
      Save;
    end;
    AddObject(sys.StarSystem,sys);
    //FAddresses.AddObject(sys.SystemAddress,sys);
  except
  end;
  Result := True;
end;

procedure TSystemList.RemoveFromName(name: string; const delf: Boolean = true);
var s: string;
    idx: Integer;
    sys: TStarSystem;
begin
  idx := IndexOf(name);
  if idx < 0  then Exit;
  if delf then
  with TStarSystem(Objects[idx]) do
  begin
    Delete;
    Free;
  end;
  self.Delete(idx);
end;

procedure TSystemList.UpdateArchitect(cmdr: string; j: TJSONObject);
var sys: TStarSystem;
    s,tms: string;
begin
  try
    s := j.GetValue<string>('StarSystem');
    tms := j.GetValue<string>('timestamp');
    sys := GetSystemByName(s);

    if sys <> nil then
    begin
      sys.Architect := cmdr;
      if cmdr = '' then
        sys.ClaimDate := ''
      else
        sys.ClaimDate := tms;
    end;
  except
  end;
end;

procedure TSystemList.UpdateBodyScan(js: string; j: TJSONObject);
var sys: TStarSystem;
    s: string;
begin
  try
    s := j.GetValue<string>('StarSystem');
    sys := GetSystemByName(s);
    if sys <> nil then
      sys.AddScan(js,j);
  except
  end;
end;

procedure TSystemList.UpdateBodySignals(js: string; j: TJSONObject);
var sys: TStarSystem;
    s: string;
begin
  try
    s := j.GetValue<string>('SystemAddress');
    sys := GetSystemByAddr(s);
    if sys <> nil then
      sys.AddSignals(js,j);
  except
  end;
end;


type
  T3DPoint = record
    x, y, z: double;
  end;

function TSystemList.OptimizedRoute(startSys: TStarSystem): TSystemList;
const  MAXN = 300;
var
  points: array[1..MAXN] of T3DPoint;
  visited: array[1..MAXN] of boolean;
  path: array[1..MAXN] of integer;
  i,n: integer;
  t: TStarSystem;

  function Dist(a, b: T3DPoint): double;
  begin
    Result := Sqrt(Sqr(a.x - b.x) + Sqr(a.y - b.y) + Sqr(a.z - b.z));
  end;

  procedure Reverse(i, j: integer);
  var
    temp: integer;
  begin
    while i < j do
    begin
      temp := path[i];
      path[i] := path[j];
      path[j] := temp;
      Inc(i);
      Dec(j);
    end;
  end;

  procedure NearestNeighbor;
  var
    i, j, current, next: integer;
    mind, d: double;
  begin
    for i := 1 to n do
      visited[i] := false;

    current := 1;
    path[1] := current;
    visited[current] := true;

    for i := 2 to n do
    begin
      mind := 1E30;
      next := -1;

      for j := 2 to n do
        if not visited[j] then
        begin
          d := Dist(points[current], points[j]);
          if d < mind then
          begin
            mind := d;
            next := j;
          end;
        end;

      path[i] := next;
      visited[next] := true;
      current := next;
    end;
  end;


  procedure TwoOpt;
  var
    i, j: integer;
    oldDist, newDist: real;
    improved: boolean;
  begin
    repeat
      improved := false;

      for i := 2 to n - 2 do
        for j := i + 1 to n - 1 do
        begin
          oldDist :=
            Dist(points[path[i-1]], points[path[i]]) +  Dist(points[path[j]], points[path[j+1]]);

          newDist :=
            Dist(points[path[i-1]], points[path[j]]) + Dist(points[path[i]], points[path[j+1]]);

          if newDist < oldDist then
          begin
            Reverse(i, j);
            improved := true;
          end;
        end;
    until not improved;
  end;

begin
  Result := TSystemList.Create;
  if startSys = nil then
  begin
    points[1].x := 0;
    points[1].y := 0;
    points[1].z := 0;
  end
  else
  with startSys do
  begin
    points[1].x := StarPosX;
    points[1].y := StarPosY;
    points[1].z := StarPosZ;
  end;
  n := 1;

  for i := 1 to self.Count do
  begin
    t := GetSystemByIdx(i-1);
 //   if t <> startSys then
    with t do
    begin
      Inc(n);
      points[n].x := StarPosX;
      points[n].y := StarPosY;
      points[n].z := StarPosZ;
    end;
  end;

  //initial path based on nearest neighbours only
  NearestNeighbor;
  //streamline the path by exchanging pairs
  TwoOpt;

  for i := 2 to n do
    Result.AddObject(self.Strings[path[i]-2],self.Objects[path[i]-2]);

end;

procedure TStarRoute.StartRoute(sl: TStringList);
begin
  if sl.Count < 2 then Exit;
  if DataSrc.CurrentSystem = nil then Exit;
  self.Assign(sl);
  if sl[0] = DataSrc.CurrentSystem.StarSystem then
  begin
    Clipboard.AsText := sl[1];
    self.Delete(0);
  end
  else
    Clipboard.AsText := sl[0];
  Active := True;
end;

procedure TStarRoute.StopRoute;
begin
  Active := False;
end;


function TConstructionList.GetConstrByName(const Sys,Name: string): TConstructionDepot;
var i: Integer;
    cd: TConstructionDepot;
begin
  Result := nil;
  for i := 0 to Count - 1 do
  begin
    cd := TConstructionDepot(Objects[i]);
    if cd.StarSystem = Sys then
    begin
      if cd.StationName = Name then
      begin
        Result := cd;
        break;
      end;

      if cd.IsPrimary then
      if Name = '' then
      begin
        Result := cd;
        break;
      end;

    end;
  end;
end;

function TConstructionList.FindConstrForMarket(m: TMarket): TConstructionDepot;
var i: Integer;
    cd,primcd,nearcd: TConstructionDepot;
    ct: TConstructionType;
begin
  Result := nil;
  primcd := nil;
  nearcd := nil;
  for i := 0 to Count - 1 do
  begin
    cd := TConstructionDepot(Objects[i]);
    if cd.Finished then
    if cd.StarSystem = m.StarSystem then
    begin
      if cd.LinkedMarketId = m.MarketID then
      begin
        Result := cd;
        break;
      end;

      if cd.LinkedMarketId = '' then
      begin
        if cd.StationName = m.StationName then
        begin
          Result := cd;
          break;
        end;

        ct := cd.GetConstrType;
        if ct = nil then continue;
        if ct.Category = 'Installation' then continue;
        if ct.Category = 'Hub' then continue;

        //this causes some mismatches, remove?
        if cd.IsPrimary then
          primcd := cd;
        if cd.DistFromStar <> 0 then
        begin
          if Abs(100*(cd.DistFromStar - m.DistFromStar)/cd.DistFromStar) <= 5  then
            nearcd := cd;
        end;
        //todo: station type to market type matching; eg. markets have types like "bernal" etc.
      end;
    end;
  end;
  if Result = nil then
    Result := nearcd;
  if Result = nil then
    Result := primcd;
end;


function TConstructionList.FindMatchConstr(Sys,Name,Body: string; ActHaul: Integer; isOrbital: Boolean): TConstructionDepot;
var i: Integer;
    cd: TConstructionDepot;
    ct: TConstructionType;
    d: Integer;
begin
  Result := nil;
  for i := 0 to Count - 1 do
  begin
    cd := TConstructionDepot(Objects[i]);
    //check if this is user-added construction, id being UUID would also be fine
    if cd.LastUpdate = '' then
    if (cd.Planned or not cd.Finished) and (cd.StarSystem = Sys) then
    begin
      if cd.StationName = Name then
      begin
        Result := cd;
        break;
      end;

      if isOrbital <> cd.IsOrbital then continue;

      if Body <> '' then
        if cd.Body <> body then continue;

      if cd.GetSys <> nil then
        if not cd.GetSys.PrimaryDone then
        begin
          Result := cd;
          break;
        end;


      ct := cd.GetConstrType;
      if ct <> nil then
      begin
        d := Abs(100 * (ActHaul - ct.EstCargo) div ct.EstCargo);
        if (d <= 5) then  //max. 5% dev.
        begin
          if (Result = nil) or not cd.Planned then //active constructions go first
            Result := cd;
        end;
      end;

      //todo: check constr. type against market data
    end;
  end;
end;

function TConstructionList.GetConstrByIdx(const idx: Integer): TConstructionDepot;
var i: Integer;
begin
  Result := TConstructionDepot(Objects[idx]);
end;


end.
