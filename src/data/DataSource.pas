unit DataSource;

interface

uses Winapi.Windows, Winapi.Messages, Winapi.PsAPI, System.Classes, System.SysUtils,
  System.JSON, System.IOUtils, System.IniFiles, System.DateUtils, System.StrUtils,
  System.Types, Settings, Vcl.ExtCtrls,Vcl.Dialogs, System.Net.HttpClient,
  System.Net.HttpClientComponent,  System.Generics.Collections, System.Math, System.Hash,
  DataTypes;

type IEDDataListener = interface
  ['{C506D770-04B5-408D-99A0-261AC008D422}']
  procedure OnEDDataUpdate;
end;

type TEDDataSource = class (TDataModule)
    UpdTimer: TTimer;
    procedure UpdTimerTimer(Sender: TObject);
  private
    FListeners: array of IEDDataListener;
    FCommanders: TStringList;
    FCurrentCmdr: string;
    FCurrentSystem: string;
    FReferenceSystem: TStarSystem;
    FDepotIdSuffix: string;
    FCargo: TStock;
    FCargoRacks: TStock;
    FFileDates: THashedStringList;
    FFileOffsets: THashedStringList;
    FFileCommanders: THashedStringList;
    FLastConstrTimes: THashedStringList;
    FItemCategories: THashedStringList;
    FItemNames: THashedStringList;
    FRecentMarkets: THashedStringList;
    FMarketSnapshots: THashedStringList;
    FConstructions: TConstructionList;
    FCargoExt: TMarket;
    FSimDepot: TConstructionDepot;
    FMissions: TConstructionDepot;  //test
    FMarket: TMarket;
    FMarketComments: THashedStringList;
    FMarketLevels: THashedStringList;
    FMarketGroups: THashedStringList;
    FStarSystems: TSystemList;
    FWorkingDir,FJournalDir: string;
    FMarketJSON,FCargoJSON,FModuleInfoJSON: string;
    FCapacity: Integer;
    FMaxJumpRange: Extended;
    FHullMass: Extended;
    FLadenJumpRange: Extended;
    FBaseJumpRange: Extended;
    FFuelMass: Extended;
    FLastJrnlTimeStamps: THashedStringList;
    FDataChanged: Boolean;
    FInitialLoad: Boolean;
    FLastFC: string;
    FTaskGroup: string;
    FLastConstrDockTime: string;
    FLastDockDepotId: string;
    FLastMarketId: string;
    FLastDropId: string;
    FLastBody: string;
    FDoingBackup: Boolean;
    FBackupFile: string;
    FBackupFileNr,FBackupLineCnt: Integer;
    FLastConstructionDone: string;
    FConstructionTypes: TConstructionTypes;
    FEconomySets: TEconomySets;
    FEconomyList: THashedStringList;
    FPreventNotify: Boolean; //todo: change to counter!
    FCurrentRoute: TStarRoute;
    FRoutes: TStringList;
    FDocked: Boolean;
    FProcessedEvents: THashedStringList;
    FModules: THashedStringList;
    FLastLoadoutUpdTime: string;
    FMissionsMaxBackDate: string;
    FCurrentUTC: TDateTime;
    FCurrentTimeStamp: string;
    FCurrentContribution: Integer;

    FCmdrStates: THashedStringList;
    procedure ProcessJournalExport(const aCmdr, aEvent, aTms, aLineId, aJson: string);
    function UpdateCmdrState(const aCmdr, aTms, aLineId: string): Boolean;
    procedure FlushCmdrStates;

    procedure DailyReset;
    procedure SetDataChanged;
    function CheckLoadFromFile(var sl: TStringList; fn: string): Boolean;
    function ReadNewLogLines(const fn: string; sl: TStringList; var offsetId: Int64;
      const trackOffsetf: Boolean = True): Boolean;
    procedure MarketFromJSON(m: TMarket; js: string);
    procedure LoadMarket(fn: string);
    procedure LoadAllMarkets;
    procedure LoadColony(fn: string);
    procedure LoadAllColonies;
    procedure UpdateCargo;
    procedure UpdateMarket;
    procedure UpdateCapacity;
    procedure UpdateCapacity2(js: string);
    procedure UpdateMissions(js: string);
    procedure UpdateSimDepot;
    procedure UpdateFromJournal(fn: string; jrnl: TStringList; offsetId: Int64; exportf: Boolean);
    procedure NotifyListeners;
    procedure Update;
    procedure SetTaskGroup(s: string);
    procedure UpdateDockTime(tms: string; m: TBaseMarket);
    procedure RemoveIdleDockTime(tms: string);
    procedure UpdateModules(j: TJSONObject);
    procedure AppendToBackupFile(js: string);
    procedure SetReferenceSystem(sys: TStarSystem);
  public
    //todo: switch to THashedStringList and TDictionary

    property Constructions: TConstructionList read FConstructions;
    property StarSystems: TSystemList read FStarSystems;
    property Commanders: TStringList read FCommanders;
    property RecentMarkets: THashedStringList read FRecentMarkets;
    property MarketSnapshots: THashedStringList read FMarketSnapshots;
    property LastConstrTimes: THashedStringList read FLastConstrTimes;
    property CurrentTimeStamp: string read FCurrentTimeStamp;

    //alpha version txt files, still used
    //todo: gradually move all to TBaseMarket
    property MarketComments: THashedStringList read FMarketComments;
    property MarketLevels: THashedStringList read FMarketLevels;
    property MarketGroups: THashedStringList read FMarketGroups;

    property Market: TMarket read FMarket;
    property ItemNames: THashedStringList read FItemNames;
    property ItemCategories: THashedStringList read FItemCategories;
    property Cargo: TStock read FCargo;
    property CargoExt: TMarket read FCargoExt;
    property Capacity: Integer read FCapacity;
    property MaxJumpRange: Extended read FMaxJumpRange;
    property JumpRange: Extended read FLadenJumpRange;
    property TaskGroup: string read FTaskGroup write SetTaskGroup;
    property LastDockDepotId: string read FLastDockDepotId;
    property LastMarketId: string read FLastMarketId;
    property LastConstructionDone: string read FLastConstructionDone;
    property WorkingDir: string read FWorkingDir;
    property ConstructionTypes: TConstructionTypes read FConstructionTypes;
    property EconomySets: TEconomySets read FEconomySets;
    property CurrentRoute: TStarRoute read FCurrentRoute;
    property Routes: TStringList read FRoutes;
    property Docked: Boolean read FDocked;
    property CurrentCmdr: string read FCurrentCmdr;
    property CurrentContribution: Integer read FCurrentContribution write FCurrentContribution;
    property ReferenceSystem: TStarSystem read FReferenceSystem write SetReferenceSystem;
    procedure MarketToSimDepot(mID: string);
    procedure MarketToCargoExt(mID: string);
    procedure CreateMarketSnapshot(mID: string);
    procedure RemoveMarketSnapshot(mID: string);
    function MarketFromID(id: string): TMarket;
    function LastFC: TMarket;
    function CurrentSystem: TStarSystem;
    function DepotFromID(id: string): TConstructionDepot;
    procedure UpdateSecondaryMarket(forcef: Boolean);
    procedure RemoveSecondaryMarket(m: TMarket);
    procedure RemoveConstruction(cd: TConstructionDepot);
    procedure UpdateSystemStations;
    procedure SetMarketLevel(mID: string; level: TMarketLevel);
    function GetMarketLevel(mID: string): TMarketLevel;
    procedure UpdateMarketComment(mID: string; s: string);
    procedure UpdateMarketGroup(mID: string; s: string; delf: Boolean);
    procedure AddListener(Sender: IEDDataListener);
    procedure RemoveListener(Sender: IEDDataListener);
    procedure GetUniqueGroups(sl: TStringList; const coloniesOnly: Boolean = false);
    procedure ResetDockTimes;
    function EcoFromName(s: string): TEconomy;
    procedure SetRoute(name,systems:string);
//    property DataChanged: Boolean read FDataChanged;
    procedure LoadPlayerData;
    procedure LoadJournals;
    procedure BeginUpdate;
    procedure EndUpdate(const forceNotifyf: Boolean = True);
    procedure DoBackup;
    constructor Create(Owner: TComponent); override;
end;

procedure __log_except(fname: string;info: string);
function NowUTC: TDateTime;

const cMinDockToDockTime: Integer = 3; //minutes
      cMaxDockToDockTime: Integer = 60;

var DataSrc: TEDDataSource;
    JSONFrmt: TFormatSettings;

implementation

{$R *.dfm}

uses Main, Clipbrd, Splash;


procedure __log_except(fname: string;info: string);
begin
  if ExceptObject is Exception then
    if Opts.Flags['Debug'] then
    begin
      System.IOUtils.TFile.AppendAllText(DataSrc.FWorkingDir + 'EDConstrDepot.log',
        DateTimeToStr(Now) + Chr(9) + fname + Chr(9) + info + Chr(9) +
        Exception(ExceptObject).Message + Chr(9) +
        Exception(ExceptObject).StackTrace + Chr(13),
        TEncoding.ASCII);
    end;
end;

function NowUTC: TDateTime;
begin
  Result := TTimeZone.Local.ToUniversalTime(Now);
end;

//you'd have thought that switching to streams speeds up things
//not substantially, so will keep this for now
function TEDDataSource.CheckLoadFromFile(var sl: TStringList; fn: string): Boolean;
var fa: Integer;
begin
  Result := False;
  fa := FileAge(fn);
  if fa <= 0  then Exit;
  if FFileDates.Values[fn] <> IntToStr(fa) then
  begin
    sl := TStringList.Create;
    try
      sl.LoadFromFile(fn);
      FFileDates.Values[fn] := IntToStr(fa);
      Result := true;
    except
      __log_except('CheckLoadFromFile',fn);
    end;
  end;
end;

function TEDDataSource.ReadNewLogLines(const fn: string; sl: TStringList;
  var offsetId: Int64; const trackOffsetf: Boolean = True): Boolean;
var
  fs: TFileStream;
  lastOffset, safeEndOffset, bytesToRead: Int64;
  buf: TBytes;
  i, lastLFIdx: Integer;
  rawText: string;
begin
  Result := False;
  sl.Clear;

  offsetId := 0;

  if not FileExists(fn) then Exit;

  if trackOffsetf then
    lastOffset := StrToInt64Def(FFileOffsets.Values[fn], 0)
  else
    lastOffset := 0;

  fs := TFileStream.Create(fn, fmOpenRead or fmShareDenyNone);
  try
    if fs.Size = lastOffset then Exit;

    if fs.Size < lastOffset then
      lastOffset := 0;

    bytesToRead := fs.Size - lastOffset;
    if bytesToRead <= 0 then Exit;

    fs.Position := lastOffset;
    SetLength(buf, bytesToRead);
    fs.ReadBuffer(buf[0], bytesToRead);

    lastLFIdx := -1;
    for i := High(buf) downto 0 do
    begin
      if (buf[i] = $0A) or (buf[i] = $0D) then
      begin
        lastLFIdx := i;
        Break;
      end;
    end;

    if lastLFIdx < 0 then Exit;

    safeEndOffset := lastOffset + Int64(lastLFIdx) + 1;
    SetLength(buf, lastLFIdx + 1);

    rawText := TEncoding.UTF8.GetString(buf);

    sl.BeginUpdate;
    try
      sl.Text := rawText;
      while (sl.Count > 0) and (Trim(sl[sl.Count - 1]) = '') do
        sl.Delete(sl.Count - 1);
    finally
      sl.EndUpdate;
    end;

    if trackOffsetf then
      FFileOffsets.Values[fn] := IntToStr(safeEndOffset);

    Result := sl.Count > 0;
  finally
    fs.Free;
  end;
  offsetId := lastOffset;
end;


//ModuleInfo is NOT updated when swapping accounts or modules
//so this routine is not used
procedure TEDDataSource.UpdateCapacity;
var j: TJSONObject;
    jarr: TJSONArray;
    sl: TStringList;
    s: string;
    i,orgCapacity: Integer;
begin
  if CheckLoadFromFile(sl,FModuleInfoJSON) = false then Exit;
  orgCapacity := FCapacity;
  FCapacity := 0;
  try
    j := TJSONObject.ParseJSONValue(sl.Text) as TJSONObject;
    jarr := j.GetValue<TJSONArray>('Modules');
    for i := 0 to jarr.Count - 1 do
    begin
      s := jarr.Items[i].GetValue<string>('Item');
      if Copy(s,1,18) = 'int_cargorack_size' then
      begin
        s := Copy(s,19,1);
        FCapacity := FCapacity + (1 shl StrToInt(s));
      end;
    end;
    j.Free;
  except
    FCapacity := orgCapacity;
  end;
  sl.Free;
end;

procedure TEDDataSource.UpdateCapacity2(js: string);
var j: TJSONObject;
    jarr: TJSONArray;
    i: Integer;
    ev,tms,s,eng,slot,curmod,newmod: string;

begin
  try
    j := TJSONObject.ParseJSONValue(js) as TJSONObject;
    try
      j.TryGetValue<string>('event',ev);
      j.TryGetValue<string>('timestamp',tms);
      if tms <= FLastLoadoutUpdTime then Exit;
      if tms < DateToISO8601(Now-1) then Exit;

      slot := '';
      newmod := '';
      eng := '';

      if (ev = 'ModuleRetrieve') or (ev = 'ModuleBuy') then
      begin
        j.TryGetValue<string>('Slot',slot);
        if slot = '' then Exit;
        curmod := FModules.Values[slot];
        newmod := '';
        j.TryGetValue<string>('RetrievedItem',newmod);
        if newmod = '' then
          j.TryGetValue<string>('BuyItem',newmod);
        newmod := Copy(newmod,2,Length(newmod)-7);

        j.TryGetValue<string>('EngineerModifications',eng);
        s := newmod + ';' + eng;

        FCapacity := FCapacity + FCargoRacks.Qty[s];

        if curmod <> '' then
          FCapacity := FCapacity - FCargoRacks.Qty[curmod];
        FModules.Values[slot] := s;
      end;

      if (ev = 'ModuleStore') or (ev = 'ModuleSell') then
      begin
        j.TryGetValue<string>('Slot',slot);
        if slot = '' then Exit;
        curmod := FModules.Values[slot];
        if curmod <> '' then
          FCapacity := FCapacity - FCargoRacks.Qty[curmod];
        FModules.Values[slot] := '';
      end;

      if ev = 'MassModuleStore' then
      begin
        jarr := nil;
        j.TryGetValue<TJSONArray>('Items',jarr);
        if jarr <> nil then
        for i := 0 to jarr.Count - 1 do
        begin
          jarr[i].TryGetValue<string>('Slot',slot);
          if slot = '' then continue;
          curmod := FModules.Values[slot];
          if curmod <> '' then
            FCapacity := FCapacity - FCargoRacks.Qty[curmod];
          FModules.Values[slot] := '';
        end;
      end;

      FLastLoadoutUpdTime := tms;
    finally
      j.Free;
    end;
  except
  end;

end;

procedure TEDDataSource.UpdateMissions(js: string);
var j: TJSONObject;
    jarr: TJSONArray;
    i,qty,prevQty,mcnt: Integer;
    ev,tms,s,mid,cname,cmdr,sys: string;
    csl: TStringList;
    varr: TArray<string>;
label LUpdateRequest;
begin
  try
    j := TJSONObject.ParseJSONValue(js) as TJSONObject;
    csl := TStringList.Create;
    try

      j.TryGetValue<string>('timestamp',tms);
      if tms <= FMissionsMaxBackDate then Exit;
      j.TryGetValue<string>('event',ev);
      j.TryGetValue<string>('MissionID',mid);

      if ev = 'Commander' then
      begin
        goto LUpdateRequest;
      end;

      if (ev = 'MissionCompleted') or (ev = 'MissionAbandoned') or (ev = 'MissionFailed')then
      begin
        try
          FMissions.TransactionHistory.Delete(FMissions.TransactionHistory.IndexOfName(mid));
        except
        end;
        goto LUpdateRequest;
      end;

      cname := '';
      qty := 0;
      if ev = 'CargoDepot' then
      begin
        varr := FMissions.TransactionHistory.Values[mid].Split(['|']);
        cmdr := varr[0];
        sys := varr[1];
        cname := varr[2];
{
        cname := '';
        j.TryGetValue<string>('CargoType_Localised',cname);
        if cname = '' then
          j.TryGetValue<string>('CargoType',cname);
}
        j.TryGetValue<Integer>('TotalItemsToDeliver',qty);
        j.TryGetValue<Integer>('ItemsDelivered',prevQty);
        qty := qty - prevQty;
        if qty = 0 then
        try
          FMissions.TransactionHistory.Delete(FMissions.TransactionHistory.IndexOfName(mid));
        except
        end;
      end
      else
      if ev = 'MissionAccepted' then
      begin
        j.TryGetValue<string>('Commodity_Localised',cname);
        if cname = '' then
          j.TryGetValue<string>('Commodity',cname);
        j.TryGetValue<Integer>('Count',qty);
        cmdr := FCurrentCmdr;
        j.TryGetValue<string>('DestinationSystem',sys);
      end;
      if cname = '' then Exit;
      if qty = 0 then Exit;

      //FMissions.FSysData := nil;

      FMissions.TransactionHistory.Values[mid] := cmdr + '|' + sys + '|' + cname + '|'  + qty.ToString;

LUpdateRequest:;

      mcnt := 0;
//temp, this needs separate function and trigger
      for i := 0 to FMissions.TransactionHistory.Count - 1 do
      begin
        varr := FMissions.TransactionHistory.ValueFromIndex[i].Split(['|']);
        if varr[0] <> FCurrentCmdr then continue;
        qty := StrToIntDef(varr[3],0);
        csl.Values[varr[2]] := IntToStr(StrToIntDef(csl.Values[varr[2]],0) + qty);
        FMissions.StarSystem := varr[1];
        Inc(mcnt);
      end;
      FMissions.StationName := 'Missions (' + mcnt.ToString + ')';
      FMissions.CustomRequest := csl.Text;

    finally
      j.Free;
      csl.Free;
    end;
  except
  end;

end;

procedure TEDDataSource.UpdateCargo;
var j: TJSONObject;
    jarr: TJSONArray;
    sl: TStringList;
    s: string;
    i: Integer;
begin
  if CheckLoadFromFile(sl,FCargoJSON) = false then Exit;
  FCargo.Clear;
  try
    j := TJSONObject.ParseJSONValue(sl.Text) as TJSONObject;
    try
      FCargo.ShipTotal := StrToIntDef(j.GetValue<string>('Count'),0);
      jarr := j.GetValue<TJSONArray>('Inventory');
      for i := 0 to jarr.Count - 1 do
      begin
        s := '';
        try s := jarr.Items[i].GetValue<string>('Name_Localised'); except end;
        if s = '' then s := jarr.Items[i].GetValue<string>('Name');
          FCargo.AddPair(LowerCase(s),jarr.Items[i].GetValue<string>('Count'));
      end;
    finally
      j.Free;
    end;
  except
    __log_except('UpdateCargo','');
  end;
  SetDataChanged;
  sl.Free;
end;


procedure TEDDataSource.MarketFromJSON(m: TMarket; js: string);
var  j: TJSONObject;
     jarr: TJSONArray;
     i: Integer;
     s,normItem: string;
     additemf: Boolean;
begin
  try
    j := TJSONObject.ParseJSONValue(js) as TJSONObject;
    try
      m.MarketID := j.GetValue<string>('MarketID');
      if Pos('.',m.MarketID) > 0 then m.Snapshot := True;

      m.Status := js;
      try
        m.StationName := j.GetValue<string>('StationName');
        if m.Snapshot then
          m.StationName := m.StationName + ' (S)';
        m.StationType := j.GetValue<string>('StationType');
        m.StarSystem := j.GetValue<string>('StarSystem');
        try
          s := j.GetValue<string>('sEconomies'); //snapshots
          if s <> '' then
          begin
            m.Economies := s;
            m.MarketEconomies := s;
          end;
        except end;
        m.LastUpdate := j.GetValue<string>('timestamp');
        m.Stock.Clear;
        jarr := j.GetValue<TJSONArray>('Items');
        for i := 0 to jarr.Count - 1 do
        begin
          additemf := False;
          s := jarr.Items[i].GetValue<string>('Stock');
          if s > '0' then
          begin
            m.Stock.AddPair(LowerCase(jarr.Items[i].GetValue<string>('Name_Localised')), s);
            additemf := True;
          end;

          if m.StationType = 'FleetCarrier' then
          begin
            s := jarr.Items[i].GetValue<string>('Demand');
            if s > '0' then
             m.Stock.AddPair('$' + LowerCase(jarr.Items[i].GetValue<string>('Name_Localised')), s);
             additemf := True;
          end;

          //if not FInitialLoad then additemf = False;
          if additemf then
          begin
            s := LowerCase(jarr.Items[i].GetValue<string>('Name_Localised'));
            FItemNames.Values[s] := jarr.Items[i].GetValue<string>('Name_Localised');
            FItemCategories.Values[s] := jarr.Items[i].GetValue<string>('Category_Localised');
          end;

        end;
      except
        __log_except('MarketFromJSON',m.MarketID);
      end;
    finally
      j.Free;
    end;
  except
    __log_except('MarketFromJSON','');
  end;
end;

procedure TEDDataSource.UpdateMarket;
var sl: TStringList;
    s: string;
    i: Integer;
begin
  if CheckLoadFromFile(sl,FMarketJSON) = false then Exit;
  FMarket.Clear;
  try
    MarketFromJSON(FMarket,sl.Text);
    UpdateSecondaryMarket(false);
  except
  end;
  SetDataChanged;
  sl.Free;
end;

procedure TEDDataSource.UpdateSimDepot;
var m: TMarket;
    sl: TStringList;
    s: string;
    i: Integer;
begin
  if FSimDepot.MarketID = '' then Exit;
  m := MarketFromId(FSimDepot.MarketID);
  if m = nil then Exit;
  if FSimDepot.LastUpdate = m.LastUpdate then Exit;
  FSimDepot.Stock.Clear; //temporary updates
  FSimDepot.StationName := m.StationName;
  FSimDepot.StationName2 := m.StationName2;
  FSimDepot.StarSystem := m.StarSystem;
  FSimDepot.Status := m.Status;
  FSimDepot.LastUpdate := m.LastUpdate;
  FSimDepot.Stock.Assign(m.Stock);
  SetDataChanged;
end;

procedure TEDDataSource.UpdTimerTimer(Sender: TObject);
begin
  //would be a good idea to turn off the timer, but it also renews
  //the timer resource altogether...
  if gTimersSuspended then Exit;

  try
    Update;
    if FDataChanged then
      NotifyListeners;
    FDataChanged := False;
  except
    //suppress all errors on timers!
  end;
end;

procedure TEDDataSource.AddListener(Sender: IEDDataListener);
begin
  SetLength(FListeners,Length(FListeners)+1);
  FListeners[High(FListeners)] := Sender;
end;

procedure TEDDataSource.RemoveListener(Sender: IEDDataListener);
var i: Integer;
begin
  for i := 0 to High(FListeners) do
    if FListeners[i] = Sender then
    begin
      FListeners[i] := FListeners[High(FListeners)];
      SetLength(FListeners, Length(FListeners)-1);
      break;
    end;

end;

procedure TEDDataSource.NotifyListeners;
var i: Integer;
begin
  if FPreventNotify then Exit;
  for i := 0 to High(FListeners) do
  begin
    FListeners[i].OnEDDataUpdate;
  end;
  FLastConstructionDone := '';
end;

procedure TEDDataSource.UpdateDockTime(tms: string; m: TBaseMarket);
var s: string;
    d: Extended;
begin
  s := Copy(tms,12,8);
  if m.MarketId = FLastDockDepotId then
    if FLastConstrDockTime <> '' then
    begin
      d := (StrToDateTime(s) - StrToDateTime(FLastConstrDockTime)) * 1440;
      if d < 0 then d := d + 1;
      m.DockToDockTimes.Add(d,FLastMarketId);
    end;
  FLastConstrDockTime := s;
  FLastDockDepotId := m.MarketId;
end;

procedure TEDDataSource.RemoveIdleDockTime(tms: string);
var s: string;
    d: Extended;
begin
  if Opts.MaxIdleDockTime <= 0 then Exit;
  s := Copy(tms,12,8);
  d := (StrToDateTime(s) - StrToDateTime(FLastConstrDockTime)) * 86400;
  if d > Opts.MaxIdleDockTime then //60 seconds for checking missions, news etc.
  begin
    d := StrToDateTime(s) - Opts.DockToUndockTime/86400;  //15 seconds dock-to-undock
    FLastConstrDockTime := Copy(DateToISO8601(d),12,8);
  end;
end;

procedure TEDDataSource.UpdateModules(j: TJSONObject);
var jarr: TJSONArray;
    i: Integer;
    nominalRange,rangeBoost, minFuel: Extended;
    slot,item,eng,s: string;
begin
  //MaxJumpRange seems to be calculated with fuel tank filled to one jump...
  //all subsequent calculations match perfectly in-game calculations
  //if FHullMass is increased by minFuel
  // eg. ~12t for Cutter which is minimum fuel for 7A SCO FSD
  nominalRange := j.GetValue<Extended>('MaxJumpRange');
  minFuel := 0;  //max fuel per one jump
  rangeBoost := 0;

  FModules.Clear;
  try
    jarr := j.GetValue<TJSONArray>('Modules');
    for i := 0 to jarr.Count - 1 do
    begin
      item := '';
      slot := '';
      eng := '';
      jarr[i].TryGetValue('Item',item);
      jarr[i].TryGetValue('Slot',slot);
      jarr[i].TryGetValue('Engineering.BlueprintName',eng);

      if item = 'int_guardianfsdbooster_size1' then rangeBoost := 4.00 else
      if item = 'int_guardianfsdbooster_size2' then rangeBoost := 6.00 else
      if item = 'int_guardianfsdbooster_size3' then rangeBoost := 7.75 else
      if item = 'int_guardianfsdbooster_size4' then rangeBoost := 9.25 else
      if item = 'int_guardianfsdbooster_size5' then rangeBoost := 10.50 else
      if item = 'int_hyperdrive_overcharge_size7_class5' then minFuel := 12.00;

      jarr[i].TryGetValue('Item',item);

      FModules.Values[slot] := item + ';' + eng;
    end;
  except
  end;

  FBaseJumpRange := nominalRange - rangeBoost;
  FHullMass := j.GetValue<Extended>('UnladenMass');
  FFuelMass := j.GetValue<Extended>('FuelCapacity.Main');

  FMaxJumpRange := FBaseJumpRange * (FHullMass + minFuel)/ (FHullMass + FFuelMass) + rangeBoost;
  FLadenJumpRange := FBaseJumpRange * (FHullMass  + minFuel) / (FHullMass + FFuelMass + FCapacity) + rangeBoost;
end;

procedure TEDDataSource.AppendToBackupFile(js: string);
var fn: string;
    dt: TDateTime;
begin
  if FBackupLineCnt = 0 then
  begin
    dt := Now;
    FBackupFile := 'backup\journal.' + DateToISO8601(dt).Replace(':','') + '.backup' + IntToStr(FBackupFileNr).PadLeft(3,'0') + '.log';
  end;
  System.IOUtils.TFile.AppendAllText(FWorkingDir + FBackupFile,js+Chr(13),TEncoding.ASCII);
  Inc(FBackupLineCnt);
  if FBackupLineCnt > 32000 then
  begin
    FBackupLineCnt := 0;
    Inc(FBackupFileNr);
  end;

end;

// switched to TTextReader and JSON.Readers
// the code runs 25% faster but is much more complicated

procedure TEDDataSource.UpdateFromJournal(fn: string; jrnl: TStringList; offsetId: Int64; exportf: Boolean);
var j: TJSONObject;
    jarr: TJSONArray;
    js,s,s2,tms,event,orgevent,mID,sysname,entryId,lastEntryId,lineId: string;
    i,i2,cpos,q,idx: Integer;
    cd,cd2: TConstructionDepot;
    m: TMarket;
    sys: TStarSystem;
    newstationf: Boolean;
    tcnt: Int64;
label LUpdateTms;

    function DepotForMarketId(mID: string): TConstructionDepot;
    var midx: Integer;
    begin
      Result := nil;
      newstationf := False;
      midx := FConstructions.IndexOf(mID);
      if midx < 0 then
      begin
        newstationf := true;
        Result := TConstructionDepot.Create;
        Result.MarketID := mID;
        Result.StationName := '#' + mID;
        midx := FConstructions.AddObject(mID,Result);
        if FTaskGroup <> '' then
          UpdateMarketGroup(mID,FTaskGroup,false);
      end;
      Result := TConstructionDepot(FConstructions.Objects[midx]);
    end;

    function MarketForMarketId(mID: string): TMarket;
    var midx: Integer;
    begin
      Result := nil;
      newstationf := False;
      midx := FRecentMarkets.IndexOf(mID);
      if midx < 0 then
      begin
        newstationf := true;
        Result := TMarket.Create;
        Result.MarketID := mID;
        Result.StationName := '#' + mID;
        midx := FRecentMarkets.AddObject(mID,Result);
        if FTaskGroup <> '' then
          UpdateMarketGroup(mID,FTaskGroup,false);
      end;
      Result := TMarket(FRecentMarkets.Objects[midx]);
    end;

    function GetEvent(js: string): string;
    var cpos: Integer;
        s: string;
    begin
      cpos := Pos('"event":"',js);
      s := Copy(js,cpos+9,100);
      Result := Copy(s,1,Pos('"',s)-1);
    end;

begin
  //lastEntryId := FLastJrnlTimeStamps.Values[fn];

  for i := 0 to jrnl.Count - 1 do
  begin
    j := nil;
    try

      try
        js := jrnl[i];
        //get event "manually" to skip irrelevant entries and speed up JSON processing
        s := GetEvent(js);

        //automatic ColonisationConstructionDepot event every 15s
        //that's not perfect as there are other events in between, but will do for now
        if s = 'ColonisationConstructionDepot' then
          if i < jrnl.Count - 1 then
            if GetEvent(jrnl[i+1]) = 'ColonisationConstructionDepot' then
              continue;

//        if FProcessedEvents.IndexOf(s) < 0  then continue; //no significant speed improvement...

        //temp, crosshair checks need to include active ED window
        if s = 'Shutdown' then
        begin
          FDocked := True;
          SetDataChanged;
          continue;
        end;


        if (s = 'ModuleStore') or (s = 'ModuleRetrieve') or (s = 'MassModuleStore') or
           (s = 'ModuleBuy') or (s = 'ModuleSell') then
        begin
          UpdateCapacity2(js);
          SetDataChanged;
          continue;
        end;

        if (s = 'MissionAccepted') or (s = 'MissionCompleted') or (s = 'MissionAbandoned') or
           (s = 'MissionFailed') or (s = 'CargoDepot') then
        begin
          UpdateMissions(js);
          SetDataChanged;
          continue;
        end;


        if (s<>'Commander') and
           (s<>'Shutdown') and
//core events
           (s<>'Loadout') and
           (s<>'Docked') and
           (s<>'ColonisationConstructionDepot') and
           (s<>'ColonisationContribution') and

//delivery time only
           (s<>'Undocked') and

//fleet carrier names, body names
          (s<>'SupercruiseDestinationDrop') and
          (s<>'SupercruiseExit') and
          (s<>'ApproachSettlement') and

//updates to all markets
           (s<>'MarketBuy') and
//updates to fleet carriers only
           (s<>'MarketSell') and
           (s<>'CarrierTradeOrder') and
           (s<>'CargoTransfer') and
//star system info
           (s<>'FSDJump') and
           (s<>'Location') and
           (s<>'ColonisationSystemClaim') and
           (s<>'ColonisationSystemClaimRelease') and
           (s<>'Scan') and

           (s<>'FSSBodySignals')


//ModuleStore/ModuleRetrieve - to supplement Loadout event?

            then continue;


        event := s;
        orgevent := event;

        if FDoingBackup then
        begin
        {
          if event = 'Loadout' then continue;
          if event = 'ColonisationConstructionDepot' then
          begin
            j := TJSONObject.ParseJSONValue(jrnl[i]) as TJSONObject;
            tms := j.GetValue<string>('timestamp');
            mID := '';
            try mID := j.GetValue<string>('MarketID'); except end;
            cd := DepotForMarketId(mID);
            if (cd <> nil) and cd.DepotComplete then
            begin
              if (tms > cd.FirstUpdate) and (tms < cd.LastUpdate) then
                continue;
            end;
          end;
         }
          AppendToBackupFile(js);
          continue;
        end;

        j := TJSONObject.ParseJSONValue(jrnl[i]) as TJSONObject;


        tms := j.GetValue<string>('timestamp');
        lineId := (offsetId+i).ToString.PadLeft(9,'0');
        entryId := tms + '|' + lineId;

        //for actual game logs (exportf=true) check if the commander has new log entries
        //for same second issues, line number within initial file offset is fine for sequence
        if exportf and (event <> 'Commander') then
        begin
          if FCurrentCmdr = '' then continue;
          lastEntryId := FCmdrStates.Values[FCurrentCmdr];
          if lastEntryId <> '' then
            if entryId < lastEntryId then
              continue;
        end;

        if FInitialLoad then
        begin
          s := Copy(tms,1,10);
          if SplashForm.InfoTag <> s then
          begin
            SplashForm.ShowInfo('Reading journal files... (' + s + ')',0);
            SplashForm.InfoTag := s;
            SplashForm.UpdateDisplay;
          end;
        end;

//        event := j.GetValue<string>('event');
        if event = 'Commander' then
        begin
          s := j.GetValue<string>('FID');
          FFileCommanders.Values[fn] := s;
          if not FCommanders.Sorted then //preloaded for testing only!
            FCommanders.Values[s] := j.GetValue<string>('Name');
          if s <> FCurrentCmdr then
          begin
            //todo: reset all commander-specific data here
            FLastDropId := '';
            FLastBody := '';
          end;
          FCurrentCmdr := s;
          //temp
          UpdateMissions(js);
          goto LUpdateTms;
        end;

        if event = 'Loadout' then
        begin
          FCapacity := j.GetValue<Integer>('CargoCapacity');
          FLastLoadoutUpdTime := tms;
          UpdateModules(j);
          goto LUpdateTms;
        end;

        if event = 'FSDJump' then
        begin
          FLastDropId := '';
          j.TryGetValue<string>('StarSystem',FCurrentSystem);
          StarSystems.UpdateFromFSDJump(js,j);

          if FCurrentRoute.Active then
          begin
            idx := FCurrentRoute.IndexOf(FCurrentSystem);
            if idx > - 1 then
            begin
              FCurrentRoute.Delete(idx);
              if FCurrentRoute.Count > 0 then
                Clipboard.AsText := FCurrentRoute[0];
            end;
            if FCurrentRoute.Count < 1 then
              FCurrentRoute.Active := False;
          end;

          goto LUpdateTms;
        end;

        if event = 'Location' then
        begin
          //reset all commander-specific data - here or on 'commander' event?
          FLastDropId := '';
//          FLastBody := '';

          j.TryGetValue<string>('StarSystem',FCurrentSystem);
          try StarSystems.UpdateFromFSDJump(js,j); except end;

          FDocked := false;
          j.TryGetValue<Boolean>('Docked',FDocked);
          if FDocked then
            event := 'Docked'
          else
            goto LUpdateTms;
        end;


        if event = 'ColonisationSystemClaim' then
        begin
          StarSystems.UpdateArchitect(FCurrentCmdr,j);
          goto LUpdateTms;
        end;

        if event = 'ColonisationSystemClaimRelease' then
        begin
          StarSystems.UpdateArchitect('',j);
          goto LUpdateTms;
        end;

        if event = 'Scan' then
        begin
          StarSystems.UpdateBodyScan(js,j);
          goto LUpdateTms;
        end;

        if event = 'FSSBodySignals' then
        begin
          StarSystems.UpdateBodySignals(js,j);
          goto LUpdateTms;
        end;

        if event = 'SupercruiseExit' then  //this fails when using team nav locks
        begin
          if FLastDropId <> '' then
          begin
            FLastBody := '';
            s := j.GetValue<string>('StarSystem');
            try
              FLastBody := j.GetValue<string>('Body');
              if not FLastBody.StartsWith(s) then
                FLastBody := ''
              else
                FLastBody := Copy(FLastBody,Length(s)+2,200);
            except end;
            if FLastBody <> '' then
            begin
              cd := DepotFromId(FLastDropId);
              if (cd <> nil) and (cd.Body = '-') and (cd.StarSystem = s) then
                cd.Body := FLastBody
              else
              begin
                m := MarketFromId(FLastDropId); //station drops are at 'Station' body after weekly tick! :(((
                if (m <> nil) and (m.Body = '-')  and (m.StarSystem = s) then
                  m.Body := FLastBody;
              end;
            end;
            FLastDropId := '';
          end;
          goto LUpdateTms;
        end;

        mID := '';
        try mID := j.GetValue<string>('MarketID'); except end;
        if mID = '' then
          try mID := j.GetValue<string>('CarrierID'); except end;
        if (mID = '') and (event = 'CargoTransfer') then
          mID := FLastFC;
        if mID = '' then continue;


//if mID = '3958754818' then
//  s2 := s2;

        if event = 'SupercruiseDestinationDrop' then
        begin
          m := MarketFromId(mID);
          if m <> nil then m.FOrbital_JRNL := 1;
          if (m <> nil) and (m.StationType = 'FleetCarrier') then
          begin
            s := j.GetValue<string>('Type');
            if s <> '' then
            begin
              m.StationName2 := s;
              if FSimDepot.MarketID = mID then
                FSimDepot.StationName2 := m.StationName2;
            end;
          end;
          FLastDropId := mID;
        end;

        if event = 'ApproachSettlement' then
        begin
//          FLastDropId := mID;
          FLastDropId := '';

          s := j.GetValue<string>('SystemAddress');
          sys := FStarSystems.SystemByAddr[s];
          if sys <> nil then
          begin
            FLastBody := '';
            try
              FLastBody := j.GetValue<string>('BodyName');
              if not FLastBody.StartsWith(sys.StarSystem) then
                FLastBody := ''
              else
                FLastBody := Copy(FLastBody,Length(sys.StarSystem)+2,200);
            except end;
            if FLastBody <> '' then
            begin
              cd := DepotFromId(mID);
              if (cd <> nil) and (cd.Body = '-') then
                cd.Body := FLastBody
              else
              begin
                m := MarketFromId(mID);
                if (m <> nil) and (m.Body = '-') then
                  m.Body := FLastBody;
              end;
            end;
          end;
        end;

        if event = 'Undocked' then
        begin
          FDocked := False;
          if mID = FLastDockDepotId then
            if FLastConstrDockTime <> '' then
              RemoveIdleDockTime(tms);
        end;

        if event = 'Docked' then
        begin
          FDocked := True;
          FLastDropId := '';
          s := j.GetValue<string>('StationType');
          if s = 'FleetCarrier' then FLastFC := mID;
          s2 := j.GetValue<string>('StationName');

          sysname := j.GetValue<string>('StarSystem');

          if (Pos('Construction',s) > 0) or (Pos('ColonisationShip',s2) > 0) then
          begin
            s := '';
            try s := j.GetValue<string>('StationName_Localised'); except end;
            if s = '' then s := j.GetValue<string>('StationName');
            if s.Contains('_inactive') then
              goto LUpdateTms; //docking to finished primary

            cd := DepotForMarketId(mID);
            //SHIT!  FDev started re-using MarketIDs for construction depots!!!
            FDepotIdSuffix := '';
            if (cd.StarSystem <> '') and (cd.StarSystem <> sysname) then
            begin
              FDepotIdSuffix := '.' + sysname;
              mID := mID + FDepotIdSuffix;
              cd := DepotForMarketId(mID);
            end;

            //todo: better multi-accounting support
            if (cd.LastUpdate <> '')and (cd.Status <> '') then
              if tms < cd.LastUpdate then goto LUpdateTms;

            //if newstationf then
            if cd.Status = '' then
              cd.FOrbital_JRNL := Ord((Pos('Orbital ',s) > 0));
            cpos := Pos(': ',s);
            if cpos > 0 then
              s := Copy(s,cpos+2,200);
            cpos := Pos('_ColonisationShip; ',s);
            if cpos > 0 then
            begin
              s := Copy(s,cpos+19,200) + '/Primary';
              cd.FOrbital_JRNL := 1;
              if cd.GetSys <> nil then
                cd.GetSys.PrimaryPortId := mID;
            end;
            if not cd.NameModified then
              cd.StationName := s;
            try
              cd.DistFromStar := Trunc(j.GetValue<single>('DistFromStarLS'));
            except end;
            cd.StarSystem := sysname;
            if cd.Body = '-' then cd.Body := FLastBody;

            cd.LastDock := tms;
            cd.LastUpdate := tms;

            //if not FInitialLoad then
            if orgevent <> 'Location' then
              UpdateDockTime(tms,cd);
          end
          else
          begin
            try
              if mID.StartsWith('1270') then continue; //Frontline Runners, megaships
              s := '';
              try s := j.GetValue<string>('StationState'); except end;
              if s.StartsWith('Damaged') then continue;

              m := MarketForMarketId(mID);
//              m := MarketFromId(mID);
              if m <> nil then
              begin


                if (m.Status = '') or (tms > m.LastUpdate) then //markets with no stored data
                begin
                  m.StarSystem := j.GetValue<string>('StarSystem');
                  m.StationType := j.GetValue<string>('StationType');
                  s := '';
                  try s := j.GetValue<string>('StationName_Localised'); except end;
                  if s = '' then s := j.GetValue<string>('StationName');
                  if not m.NameModified then
                    m.StationName := s;
                  //some planetary ports have no LandingPads info!
                  if m.StationType.StartsWith('Crater') then
                    if m.FLPads = -1 then m.FLPads := 1;
                end;

                try
                  m.DistFromStar := Trunc(j.GetValue<single>('DistFromStarLS'));
                  //these should stay with default value of -1 if getValue fails!
                  m.FMPads := j.GetValue<Integer>('LandingPads.Medium');
                  m.FLPads := j.GetValue<Integer>('LandingPads.Large');
                except
                end;

                m.LastDock := tms;
                if m.StationType = 'FleetCarrier' then
                  //if FCargo.ShipTotal = FCapacity then  //track only full deliveries to FC?
                  begin
                    if mID = FSimDepot.MarketID then
                      UpdateDockTime(tms,FSimDepot);
                  end;

                j.TryGetValue<string>('StationFaction.Name',m.Faction);
                if j.TryGetValue<TJSONArray>('StationServices',jarr) then
                begin
                  m.Services := '';
                  for i2 := 0 to jarr.Count - 1 do
                    m.Services := m.Services + jarr[i2].Value + ',';
                end;
                if j.TryGetValue<TJSONArray>('StationEconomies',jarr) then
                begin
                  s := '';
                  for i2 := 0 to jarr.Count - 1 do
                  begin
                    s := s +
                      Copy(jarr.Items[i2].GetValue<string>('Name_Localised'),1,4) + ' ' +
                      Copy(jarr.Items[i2].GetValue<string>('Proportion'),1,4) + '; ';
                  end;
                  m.Economies := s;
                  if tms <= m.LastUpdate then
                    m.MarketEconomies := s;

                  if FMarket.MarketID = mID then
                    FMarket.MarketEconomies := s;
                end;

//                if newstationf and not FInitialLoad then

                if not m.FLinkChecked then
                if m.StationType <> 'FleetCarrier' then
                if m.GetSys <> nil then
                if m.GetSys.Architect <> '' then
                begin
                  cd2 := FConstructions.FindConstrForMarket(m);
                  {
                  cd2 := FConstructions.ConstrByName[m.StarSystem,m.StationName];
                  if cd2 = nil then
                    cd2 := FConstructions.ConstrByName[m.StarSystem,''];
                  }
                  if (cd2 <> nil) and (cd2.LinkedMarketId = '') then
                  begin
                    cd2.LinkedMarketId := m.MarketId;
                    cd2.Modified := True;
                    cd2.GetSys.Save;
                  end;
                end;
                m.FLinkChecked := True;


              end;
            except

            end;
          end;
        end;

        if event = 'ColonisationContribution' then
        begin
          cd := DepotForMarketId(mID + FDepotIdSuffix);
          if cd <> nil then
            cd.UpdateContribution(j,FCurrentCmdr,tms);
        end;


        if event = 'ColonisationConstructionDepot' then
        begin
          cd := DepotForMarketId(mID + FDepotIdSuffix);
          if (cd <> nil) and not cd.DepotComplete then
          begin
            //todo: better multi-accounting support
            if (cd.LastUpdate <> '')and (cd.Status <> '') then
              if tms < cd.LastUpdate then goto LUpdateTms;

            newstationf := (cd.Status = '');
            cd.Status := jrnl[i];
            if cd.ActualHaul = 0 then cd.UpdateHaul;
            if (cd.FirstUpdate = '') or (tms < cd.FirstUpdate) then cd.FirstUpdate := tms;
            cd.LastUpdate := tms;
            s := j.GetValue<string>('ConstructionComplete');
            if s = 'true' then
            begin
              cd.DepotComplete := true;
              if not cd.Cancelled then
                cd.ConstrStatus := csFinished;
              sys := FStarSystems.SystemByName[cd.StarSystem];
              if sys <> nil then sys.PrimaryDone := True;
              FLastConstructionDone := mID;
              if FLastConstrTimes.Values[cd.StarSystem] < tms  then
                FLastConstrTimes.Values[cd.StarSystem] := tms;
            end;

            if newstationf and not FInitialLoad then
            begin
              cd2 := FConstructions.FindMatchConstr(cd.StarSystem,cd.StationName,
                cd.Body,cd.ActualHaul,cd.IsOrbital);
              if cd2 <> nil then
              begin
                cd.ConstructionType := cd2.ConstructionType;
                cd.Comment := cd2.Comment;
                cd.Modified := True;
                cd2.ReplacedWith := cd.MarketID;
                RemoveConstruction(cd2);
                cd.GetSys.Save;
              end;
            end;

          end;
        end;

        if (event = 'MarketBuy') or (event = 'MarketSell') then
        begin
          m := MarketFromId(mID);
          if m = nil then continue;
          if (event = 'MarketSell') and (m.StationType <> 'FleetCarrier') then continue;
          q := StrToIntDef(j.GetValue<string>('Count'),0);
          if event = 'MarketBuy' then
            m.PurchaseQty := m.PurchaseQty + q;
          if m.LastUpdate < tms then
          begin
            s := '';
            try s := j.GetValue<string>('Type_Localised'); except end;
            if s = '' then
              s := j.GetValue<string>('Type');
            s := LowerCase(s);
            if event = 'MarketBuy' then
              m.Stock.Qty[s] := m.Stock.Qty[s] - q
            else
              m.Stock.Qty['$' + s] := m.Stock.Qty['$' + s] - q;
            m.LastUpdate := tms;

            if FMarket.MarketID = mID then
            begin
              FMarket.Stock.Assign(m.Stock);
              FMarket.LastUpdate := tms;
            end;


//            if FCargoExt.MarketID = mID then
//              FCargoExt.Stock.Qty[s] := FCargoExt.Stock.Qty[s] + q;

          end;

          if (event = 'MarketBuy') then
            FLastMarketId := mID;
        end;

        if event = 'CarrierTradeOrder' then
        begin
          s := '';
          try s := j.GetValue<string>('Commodity_Localised'); except end;
          if s = '' then
            s := j.GetValue<string>('Commodity');
          s := LowerCase(s);
          s2 := '';
          try s2 := j.GetValue<string>('CancelTrade'); except end;

          m := MarketFromId(mID);
          if (m <> nil) and (m.LastUpdate < tms) then
          begin
            m.LastUpdate := tms;
            if s2 = 'true' then
            begin
              m.Stock.Qty[s] := 0;
              m.Stock.Qty['$' + s] := 0;
            end
            else
            begin
              try
                q := StrToIntDef(j.GetValue<string>('SaleOrder'),0);
                m.Stock.Qty[s] := q;
              except
              end;
              try
                q := StrToIntDef(j.GetValue<string>('PurchaseOrder'),0);
                m.Stock.Qty['$' + s] := q;
              except
              end;
            end;
          end;

        end;

        if event = 'CargoTransfer' then
        begin
          m := MarketFromId(mID);
          if (m <> nil) and (m.LastUpdate < tms) then
          begin

            jarr := j.GetValue<TJSONArray>('Transfers');
            for i2 := 0 to jarr.Count - 1 do
            begin
              s := '';
              try s := jarr.Items[i2].GetValue<string>('Type_Localised'); except end;
              if s = '' then
                s := jarr.Items[i2].GetValue<string>('Type');
              s := LowerCase(s);
              try
                q := StrToIntDef(jarr.Items[i2].GetValue<string>('Count'),0);
                if jarr.Items[i2].GetValue<string>('Direction') = 'toship' then
                  q := -q;
                m.Stock.Qty[s] := m.Stock.Qty[s] + q;
              except
              end;
            end;
            if FMarket.MarketID = mID then
            begin
              FMarket.Stock.Assign(m.Stock);
              FMarket.LastUpdate := tms;
            end;

          end;
        end;

LUpdateTms:;
        if exportf then
          ProcessJournalExport(FCurrentCmdr, event, tms, lineId, js)
        else
        if FInitialLoad then
          UpdateCmdrState(FCurrentCmdr, tms, lineId);

        //lastEntryId := entryId;
        SetDataChanged;
      except
        __log_except('UpdateFromJournal',tms);
      end;

    finally
      j.Free;
    end;

  end;

  if exportf or FInitialLoad then
    FlushCmdrStates;

  //FLastJrnlTimeStamps.Values[fn] := lastEntryId;
end;

procedure TEDDataSource.ResetDockTimes;
begin
  FLastConstrDockTime := '';
  FLastDockDepotId := '';
  FLastMarketId := '';
end;

function TEDDataSource.LastFC;
begin
  LastFC := MarketFromId(FLastFC);
end;

function TEDDataSource.CurrentSystem;
begin
  Result := TStarSystem(self.FStarSystems.SystemByName[FCurrentSystem]);
end;

procedure TEDDataSource.LoadMarket(fn: string);
var sl: TStringList;
    m: TMarket;
    idx,fa: Integer;
begin
  sl := TStringList.Create;
  try
    fa := FileAge(fn);
    if FFileDates.Values[fn] <> IntToStr(fa) then
    begin
      try sl.LoadFromFile(fn); except end;
      m := TMarket.Create;
      try
        MarketFromJSON(m,sl.Text);
      except
         m.Free;
         Exit;
      end;
      if (m.MarketID <> '') and (m.Status <> '') then
      begin
        if not m.Snapshot then
        begin
          idx := FRecentMarkets.IndexOf(m.MarketID);
          if idx = -1 then
          begin
            m.MarketEconomies := m.Economies;
            FRecentMarkets.AddObject(m.MarketID,m);
          end
          else
          begin
            with TMarket(FRecentMarkets.Objects[idx]) do
            begin
              Status := m.Status;
              LastUpdate := m.LastUpdate;
              MarketEconomies := Economies; //copy from station
              Stock.Assign(m.Stock);
            end;
            m.Free;
          end;
        end
        else
        begin
          FMarketSnapshots.AddObject(m.MarketID,m);
        end;
      end;
      FFileDates.Values[fn] := IntToStr(fa);
    end;
  finally
    sl.Free;
  end;
end;

procedure TEDDataSource.UpdateSecondaryMarket(forcef: Boolean);
var fn: string;
    ams: TMarket;
begin
  if FInitialLoad then Exit;

  ams := nil;
  if Opts.Flags['AutoSnapshots'] then
  begin
    ams := MarketFromId(FMarket.MarketID);
    if ams <> nil then
//      if DataSrc.LastConstrTimes.Values[m.StarSystem] > m.LastUpdate then
      if not ams.HoldSnapshots and (ams.MarketEconomies <> '') and (ams.Economies <> ams.MarketEconomies) then
      begin
        ams.HoldSnapshots := True; //prevent further auto snapshots in case market update fails
        CreateMarketSnapshot(ams.MarketId);
      end;
  end;

  fn := FWorkingDir + 'markets\' + FMarket.MarketID + '.json';
  if forcef or FileExists(fn) or Opts.Flags['TrackMarkets'] then
  begin
    CopyFile(PChar(FMarketJSON),PChar(fn),false);
    LoadMarket(fn);
    if ams <> nil then
      if ams.MarketEconomies = ams.Economies then
        ams.HoldSnapshots := False;
    SetDataChanged;
  end;
end;

procedure TEDDataSource.RemoveSecondaryMarket(m: TMarket);
var fn: string;
    idx: Integer;
begin
  idx := FRecentMarkets.IndexOf(m.MarketID);
  if idx < 0 then Exit;
  fn := FWorkingDir + 'markets\' + m.MarketID + '.json';
  DeleteFile(PChar(fn));
  FFileDates.Values[fn] := '';
  //FRecentMarkets.Objects[idx].Free;
  FRecentMarkets.Delete(idx);
  SetDataChanged;
end;

procedure TEDDataSource.SetMarketLevel(mID: string; level: TMarketLevel);
var fn: string;
    idx: Integer;
begin
  FMarketLevels.Values[mID] := IntToStr(Ord(level));
  try FMarketLevels.SaveToFile(FWorkingDir + 'market_level.txt'); except end;
//  SetDataChanged;
  NotifyListeners;
end;

function TEDDataSource.GetMarketLevel(mID: string): TMarketLevel;
var fn: string;
    idx: Integer;
begin
  Result := TMarketLevel(StrToIntDef(FMarketLevels.Values[mID],Ord(miNormal)));
end;

procedure TEDDataSource.LoadAllMarkets;
var i,res: Integer;
    srec: TSearchRec;
begin
  res := FindFirst(FWorkingDir + 'markets\*.json', faAnyFile, srec);
  while res = 0 do
  begin
    LoadMarket(FWorkingDir + 'markets\' + srec.Name);
    res := FindNext(srec);
  end;
  FindClose(srec);

end;

procedure TEDDataSource.LoadColony(fn: string);
var sl: TStringList;
    js: string;
begin
  sl := TStringList.Create;
  try
    sl.LoadFromFile(fn,TEncoding.UTF8);
    js := sl.Text;
    StarSystems.AddFromJSON(js);
  finally
    sl.Free;
  end;
end;

procedure TEDDataSource.LoadAllColonies;
var i,res: Integer;
    srec: TSearchRec;
begin
  res := FindFirst(FWorkingDir + 'colonies\*.json', faAnyFile, srec);
  while res = 0 do
  begin
    LoadColony(FWorkingDir + 'colonies\' + srec.Name);
    res := FindNext(srec);
  end;
  FindClose(srec);

end;

procedure _share_LoadFromFile(sl: TStringList; const FileName: string);
var s: TStream;
begin
  s := TFileStream.Create(FileName, fmOpenRead or fmShareDenyNone);
  try
    sl.LoadFromStream(s, nil);
  finally
    s.Free;
  end;
end;


procedure TEDDataSource.DailyReset;
begin
  FCurrentContribution := 0;
end;

procedure TEDDataSource.Update;
var sl,fnames: TStringList;
    fn,jsd,s: string;
    i,res: Integer;
    srec: TSearchRec;
    offsetId: Int64;
begin

  sl := TStringList.Create;
  fnames := TStringList.Create;

  BeginUpdate;
  try

    if Trunc(FCurrentUTC) <> Trunc(NowUTC) then
      DataSrc.DailyReset;
    FCurrentUTC := NowUTC;
    FCurrentTimeStamp := DateToISO8601(FCurrentUTC);

    UpdateCargo;
    UpdateMarket;

{
    if FInitialLoad then
    begin
      res := FindFirst(FWorkingDir + 'backup\*.log', faAnyFile, srec);
      while res = 0 do
      begin
        try
          if ReadNewLogLines(FWorkingDir + 'backup\' + srec.Name, sl, false) then
            UpdateFromJournal(srec.Name, sl, false);
        except
          __log_except('UpdateFromBackup', srec.Name);
        end;
        res := FindNext(srec);
      end;
      FindClose(srec);
    end;
}

    //all stored journals (including original journals) are loaded at startup ordered by file name
    //this is far from perfect, entries in 2 files may overlap which causes issues with multi-accounting
    //but since I don't fully support simultaneous multi-accounting yet, this is neglected
    //(one solution could be to give up on Date-Cmdr files and inject 'Commander' event into copied journals)
    //also, high offset is to make sure stored journals are "newest" in case of same second tests

    //all files are supposedly sorted alphabetically on NTFS
    //but sort them anyway!

    if FInitialLoad and Opts.Flags['JournalCopy'] then
    begin
      res := FindFirst(FWorkingDir + 'journals\*.log', faAnyFile, srec);
      while res = 0 do
      begin
        fnames.Add(srec.Name);
        res := FindNext(srec);
      end;
      FindClose(srec);

      fnames.Sort;
      for i := 0 to fnames.Count - 1 do
      begin
        try
          if ReadNewLogLines(FWorkingDir + 'journals\' + fnames[i], sl, offsetId, false) then
            UpdateFromJournal(fnames[i], sl, 1000000, false);
        except
          __log_except('UpdateFromLocal', fnames[i]);
        end;
      end;
    end;


    fn := '';
    jsd := Opts['JournalStart'];
    //this full folder scan supports multiple game clients on one machine
    res := FindFirst(FJournalDir + 'journal.*.log', faAnyFile, srec);
    while res = 0 do
    begin
      if LowerCase(srec.Name) >= ('journal.' + jsd) then
      begin
        try
          if ReadNewLogLines(FJournalDir + srec.Name, sl, offsetId) then
          begin
            s := FFileCommanders.Values[srec.Name];
            if s = '' then
              FCurrentCmdr := ''
            else
            if s <> FCurrentCmdr then
            begin
              FLastDropId := '';
              FLastBody := '';
              FCurrentCmdr := s;
            end;
            UpdateFromJournal(srec.Name, sl, offsetId, true);
          end;
        except
          __log_except('Update', srec.Name);
        end;
      end;
      res := FindNext(srec);
    end;
    FindClose(srec);

    UpdateSimDepot;
    //UpdateCapacity; //if Loadout event turns out to be not enough

  finally
    EndUpdate(false);
    sl.Free;
    fnames.Free;
  end;

end;

procedure TEDDataSource.DoBackup;
var sl: TStringList;
    fn,jsd: string;
    res: Integer;
    fa: DWord;
    srec: TSearchRec;
begin
  sl := TStringList.Create;
  try
    FDoingBackup := True;
    FBackupLineCnt := 0;
    FBackupFileNr := 1;

    fn := '';
    jsd := Opts['JournalStart'];
    res := FindFirst(FJournalDir + 'journal.*.log', faAnyFile, srec);
    while res = 0 do
    begin
      fn := LowerCase(srec.Name);
      if fn >= ('journal.' + jsd) then
      //if fn <= FBackupFile then
      begin
        sl.Clear;
        try _share_LoadFromFile(sl,FJournalDir + srec.Name); except end;
        UpdateFromJournal(srec.Name,sl,0,false);
      end;
      res := FindNext(srec);
    end;
    FindClose(srec);
  finally
    sl.Free;
    FDoingBackup := False;
  end;
end;

procedure TEDDataSource.LoadJournals;
var sl: TStringList;
begin
  DataSrc.Update;

  {
  sl := TStringList.Create;
  try
    sl.LoadFromFile(FWorkingDir + 'journal_backup.json');
    UpdateFromJournal'journal_backup.json',sl);

    sl.LoadFromFile(FWorkingDir + 'journal_custom.json');
    UpdateFromJournal'journal_custom.json',sl);
  except end;
  sl.Free;
   }

  FInitialLoad := False;
  //automatic task group for new stations - after historical data is loaded
  FTaskGroup := Opts['SelectedTaskGroup'];
end;

procedure TEDDataSource.BeginUpdate;
begin
  FPreventNotify := True;
end;

procedure TEDDataSource.EndUpdate(const forceNotifyf: Boolean);
begin
  FPreventNotify := False;
  if forceNotifyf then
    NotifyListeners;
end;

procedure TEDDataSource.RemoveConstruction(cd: TConstructionDepot);
var idx: Integer;
begin
  idx := FConstructions.IndexOf(cd.MarketID);
  if idx > -1 then
  begin
    FConstructions.Delete(idx);
    //FMarketLevels.Values[cd.MarketID] := '';
  end;
  NotifyListeners;
//  cd.Free;
end;

procedure TEDDataSource.UpdateSystemStations;
var i: Integer;
    sys: TStarSystem;
begin
  for i := 0 to DataSrc.StarSystems.Count - 1 do
  begin
    sys := DataSrc.StarSystems[i];
    if sys.Constructions = nil then
      sys.Constructions := TList.Create
    else
      sys.Constructions.Clear;
    if sys.Stations = nil then
      sys.Stations := TList.Create
    else
      sys.Stations.Clear;
  end;

  for i := 0 to DataSrc.Constructions.Count - 1 do
  begin
    sys := DataSrc.Constructions[i].GetSys;
    if sys <> nil then
      if sys.Constructions <> nil then
        if not DataSrc.Constructions[i].Cancelled then
        if not DataSrc.Constructions[i].Simulated then
          sys.Constructions.Add(DataSrc.Constructions[i]);
  end;

  for i := 0 to DataSrc.RecentMarkets.Count - 1 do
  begin
    sys := TMarket(DataSrc.RecentMarkets.Objects[i]).GetSys;
    if sys <> nil then
      if sys.Stations <> nil then
        sys.Stations.Add(DataSrc.RecentMarkets.Objects[i]);
  end;

end;

procedure TEDDataSource.MarketToSimDepot(mID: string);
var midx: Integer;
begin
  if FSimDepot.MarketID <> '' then
  begin
    midx := FConstructions.IndexOf(FSimDepot.MarketID);
    if midx >= 0 then
      FConstructions.Delete(midx);
    FSimDepot.Clear;
  end;
  FSimDepot.MarketID := mID;
  UpdateSimDepot;
  FConstructions.AddObject(FSimDepot.MarketID,FSimDepot);
  SetDataChanged;
end;

procedure TEDDataSource.MarketToCargoExt(mID: string);
begin
  FCargoExt := MarketFromId(mID);
  Opts['CargoExt'] := mID;
  SetDataChanged;
end;

procedure TEDDataSource.CreateMarketSnapshot(mID: string);
var sID,fn,fn2,s: string;
    snr,p: Integer;
    sl: TStringList;
    m: TMarket;
begin
  m := MarketFromId(mID);
  if m = nil then Exit;
  if m.Snapshot then Exit;
  fn := FWorkingDir + 'markets\' + mID + '.json';
  snr := 1;
  while snr < 100 do
  begin
    sID := mID + '.' + IntToStr(snr);
    if FMarketSnapshots.IndexOf(sID) = -1 then break;
    snr := snr + 1;
  end;
  if FileExists(fn) then
  begin
    fn2 := FWorkingDir + 'markets\' + sID + '_snapshot.json';
    sl := TStringList.Create;
    try
      sl.LoadFromFile(fn);
      s := sl.Text;
      p := Pos(', "StationName"',s);
      if p = 0 then raise Exception.Create('Unable to modify MarketID');
      s := Copy(s,1,p-1) + '.' + IntToStr(snr) +
        ', "sEconomies":"' + m.MarketEconomies + '"' +
        Copy(s,p,Length(s));
      sl.Text := s;
      sl.SaveToFile(fn2);
      LoadMarket(fn2);
      SetDataChanged;
    finally
      sl.Free;
    end;
  end;
end;

procedure TEDDataSource.RemoveMarketSnapshot(mID: string);
var fn: string;
    idx: Integer;
begin
  idx := FMarketSnapshots.IndexOf(mID);
  if idx < 0 then Exit;
  fn := FWorkingDir + 'markets\' + mID + '_snapshot.json';
  DeleteFile(PChar(fn));
  FFileDates.Values[fn] := '';
//  FMarketSnapshots.Objects[idx].Free;
  FMarketSnapshots.Delete(idx);
  SetDataChanged;
end;

function TEDDataSource.MarketFromID(id: string): TMarket;
var idx: Integer;
begin
  Result := nil;
  idx := FRecentMarkets.IndexOf(id);
  if idx >=0 then
    Result := TMarket(FRecentMarkets.Objects[idx])
  else
  begin
    idx := FMarketSnapshots.IndexOf(id);
    if idx >=0 then
      Result := TMarket(FMarketSnapshots.Objects[idx]);
  end;
end;

function TEDDataSource.DepotFromID(id: string): TConstructionDepot;
var idx: Integer;
begin
  Result := nil;
  idx := FConstructions.IndexOf(id);
  if idx >=0 then
    Result := TConstructionDepot(FConstructions.Objects[idx]);
end;

procedure TEDDataSource.SetDataChanged;
begin
  if not FDataChanged then
  begin
    FDataChanged := true;
    //nothing else for now
  end;
end;

procedure TEDDataSource.UpdateMarketComment(mID: string; s: string);
begin
  FMarketComments.Values[mID] := s;
  try FMarketComments.SaveToFile(FWorkingDir + 'market_info.txt'); except end;
//  SetDataChanged;
  NotifyListeners;
end;

procedure TEDDataSource.UpdateMarketGroup(mID: string; s: string; delf: Boolean);
begin
  FMarketGroups.Values[mID] := s;
  try FMarketGroups.SaveToFile(FWorkingDir + 'market_groups.txt'); except end;
//  SetDataChanged;
//  NotifyListeners;
end;

procedure TEDDataSource.GetUniqueGroups(sl: TStringList; const coloniesOnly: Boolean = false);
var i: Integer;
    s: string;
begin
  sl.Clear;
  sl.Sorted := True;
  sl.Duplicates := dupIgnore;
  if not coloniesOnly then
  for i := 0 to FMarketGroups.Count - 1 do
  begin
    s := FMarketGroups.ValueFromIndex[i];
    if s <> '' then sl.Add(s);
  end;

  for i := 0 to FStarSystems.Count - 1 do
  begin
    if coloniesOnly then
      if not FStarSystems[i].IsOwnColony then continue;
    if FStarSystems[i].TaskGroup <> '' then sl.Add(FStarSystems[i].TaskGroup);
  end;
  if FTaskGroup <> '' then
    sl.Add(FTaskGroup);
  s := sl.Text;
  sl.Text := s.Replace(',',Chr(13));
end;

procedure TEDDataSource.SetTaskGroup(s: string);
begin
  FTaskGroup := s;
  Opts['SelectedTaskGroup'] := s;
  Opts.Save;
  NotifyListeners;
end;

procedure TEDDataSource.SetReferenceSystem(sys: TStarSystem);
begin
  FReferenceSystem := sys;
  NotifyListeners;
end;

function TEDDataSource.EcoFromName(s: string): TEconomy;
var idx: Integer;
begin
  Result := ecoInhe;
  idx := FEconomyList.IndexOf(s);
  if idx > -1 then Result := TEconomy(idx);
end;

procedure TEDDataSource.SetRoute(name,systems:string);
begin
  FRoutes.Values[name] := systems;
  FRoutes.SaveToFile(FWorkingDir + 'routes.txt',TEncoding.UTF8);
end;

constructor TEDDataSource.Create(Owner: TComponent);
var ei: TEconomy;
begin
  inherited Create(Owner);

  DataSrc := self;

  FWorkingDir := GetCurrentDir + '\';

  FMissionsMaxBackDate := DateToISO8601(Now-7); //should be UTC actually

  FillChar(JSONFrmt, SizeOf(JSONFrmt), 0);
//  JSONFrmt.ThousandSeparator := '';
  JSONFrmt.DecimalSeparator := '.';

  try CreateDir(FWorkingDir + 'markets'); except end;
  try CreateDir(FWorkingDir + 'colonies'); except end;
  try CreateDir(FWorkingDir + 'journals'); except end;
  try CreateDir(FWorkingDir + 'backup'); except end;

  FCmdrStates := THashedStringList.Create;
  FCommanders := TStringList.Create;

  //tests only
  try
    FCommanders.LoadFromFile(FWorkingDir + 'commanders.txt');
    FCommanders.Sorted := True;
  except end;

  FMarket := TMarket.Create;
  FCargo := TStock.Create;
  FSimDepot := TConstructionDepot.Create;
  FSimDepot.Simulated := True;
  FFileDates := THashedStringList.Create;
  FFileOffsets := THashedStringList.Create;
  FFileCommanders := THashedStringList.Create;
  FLastConstrTimes := THashedStringList.Create;
  FConstructions := TConstructionList.Create;
  FRecentMarkets := THashedStringList.Create;
  FMarketSnapshots := THashedStringList.Create;
  FMarketComments := THashedStringList.Create;
  FMarketLevels := THashedStringList.Create;
  FMarketGroups := THashedStringList.Create;
  FStarSystems := TSystemList.Create;
  FItemCategories := THashedStringList.Create;
  FItemNames := THashedStringList.Create;
  FLastJrnlTimeStamps := THashedStringList.Create;
  FConstructionTypes := TConstructionTypes.Create;
  FEconomySets := TEconomySets.Create;
  FCurrentRoute := TStarRoute.Create;
  FRoutes := TStringList.Create;
  FCargoRacks := TStock.Create;
  FModules := THashedStringList.Create;
  FDataChanged := false;

//test
  FMissions := TConstructionDepot.Create;
  FMissions.MarketID := '$missions';
  FMissions.StationName := 'Missions';
  FMissions.Simulated := True;
  FConstructions.AddObject(FMissions.MarketID,FMissions);


  FInitialLoad := true;


  FConstructionTypes.Load;
  FEconomyList := THashedStringList.Create;
  for ei := Low(TEconomy) to High(TEconomy) do
    FEconomyList.Add(cEconomyNames[ei]);
  FEconomySets.Load;

{
  LoadAllColonies;
  LoadAllMarkets;

  if Opts['SimDepot'] <> '' then
    MarketToSimDepot(Opts['SimDepot']);
  if Opts['CargoExt'] <> '' then
    MarketToCargoExt(Opts['CargoExt']);
}

  FJournalDir := System.SysUtils.GetEnvironmentVariable('USERPROFILE') +
       '\Saved Games\Frontier Developments\Elite Dangerous\';
  if Opts['JournalDir'] <> '' then
    FJournalDir := Opts['JournalDir'];

  FMarketJSON := FJournalDir + 'market.json';
  FCargoJSON := FJournalDir + 'cargo.json';
  FModuleInfoJSON := FJournalDir + 'modulesinfo.json';
{
  //todo: combine into one file and add attributes to TMarket
  try FMarketComments.LoadFromFile(FWorkingDir + 'market_info.txt') except end;
  try FMarketLevels.LoadFromFile(FWorkingDir + 'market_level.txt') except end;
  try FMarketGroups.LoadFromFile(FWorkingDir + 'market_groups.txt') except end;
  try FRoutes.LoadFromFile(FWorkingDir + 'routes.txt',TEncoding.UTF8) except end;
}
  try FCargoRacks.LoadFromFile(FWorkingDir + 'cargo_racks.txt') except end;


//  UpdTimer.Enabled := True;
end;

procedure TEDDataSource.LoadPlayerData;
begin
  LoadAllColonies;
  LoadAllMarkets;

  if Opts['SimDepot'] <> '' then
    MarketToSimDepot(Opts['SimDepot']);
  if Opts['CargoExt'] <> '' then
    MarketToCargoExt(Opts['CargoExt']);


  //todo: combine into one file and add attributes to TMarket
  try FMarketComments.LoadFromFile(FWorkingDir + 'market_info.txt') except end;
  try FMarketLevels.LoadFromFile(FWorkingDir + 'market_level.txt') except end;
  try FMarketGroups.LoadFromFile(FWorkingDir + 'market_groups.txt') except end;
  try FRoutes.LoadFromFile(FWorkingDir + 'routes.txt',TEncoding.UTF8) except end;
end;

function TEDDataSource.UpdateCmdrState(const aCmdr, aTms, aLineId: string): Boolean;
var
  idx: Integer;
  curId, newId, stateFn: string;
  sl: TStringList;
begin
  Result := False;
  if FDoingBackup or (aCmdr = '') or (Length(aTms) < 10) then Exit;

  idx := FCmdrStates.IndexOfName(aCmdr);
  if idx = -1 then
  begin
    //leftover from my original solution, saving states to disk is no longer necessary...
    {
    stateFn := FWorkingDir + 'journals\' + aCmdr + '.state';
    if FileExists(stateFn) then
    begin
      sl := TStringList.Create;
      try
        sl.LoadFromFile(stateFn, TEncoding.UTF8);
        raw := Trim(sl.Text);
      finally
        sl.Free;
      end;
    end;
    }
    idx := FCmdrStates.Add(aCmdr + '=');
  end
  else
    curId := FCmdrStates.ValueFromIndex[idx];

  newId := aTms + '|' + aLineId;  //check other 'pipe' places if you change this

  if newId > curId then
  begin
    FCmdrStates.ValueFromIndex[idx] := newId;
    //FCmdrStates.Objects[idx] := Pointer(1);
    Result := True;
  end;
end;

procedure TEDDataSource.ProcessJournalExport(const aCmdr, aEvent, aTms, aLineId, aJson: string);
var
  logFn: string;
begin
  if UpdateCmdrState(aCmdr, aTms, aLineId) then
  begin
    logFn := FWorkingDir + 'journals\' + Copy(aTms, 1, 10) + '_' + aCmdr + '.log';
    try
      TFile.AppendAllText(logFn, aJson + sLineBreak, TEncoding.UTF8);
    except
      __log_except('ProcessJournalExport', logFn);
    end;
  end;
end;


procedure TEDDataSource.FlushCmdrStates;
var
  i: Integer;
begin
  Exit;
  //leftover from my original solution, saving states to disk is no longer necessary...
{
  for i := 0 to FCmdrStates.Count - 1 do
  begin
    if FCmdrStates.Objects[i] <> nil then
    begin
      FCmdrStates.Objects[i] := nil;
      try
        TFile.WriteAllText(FWorkingDir + 'journals\' + FCmdrStates.Names[i] + '.state',
          FCmdrStates.ValueFromIndex[i], TEncoding.UTF8);
      except
        __log_except('FlushCmdrStates', FCmdrStates.Names[i]);
      end;
    end;
  end;
}
end;

end.

