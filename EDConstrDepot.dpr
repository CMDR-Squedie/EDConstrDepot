program EDConstrDepot;

uses
  Vcl.Forms,
  Vcl.Themes,
  Vcl.Styles,
  System.SysUtils,
  Splash in 'src\utils\Splash.pas' {SplashForm},
  Toolbar in 'src\utils\Toolbar.pas' {ToolbarForm},
  ToolTip in 'src\utils\ToolTip.pas' {TooltipForm},
  Memo in 'src\utils\Memo.pas' {MemoForm},
  Main in 'src\Main.pas' {EDCDForm},
  DataTypes in 'src\data\DataTypes.pas',
  DataSource in 'src\data\DataSource.pas',
  Settings in 'src\settings\Settings.pas',
  SettingsGUI in 'src\settings\SettingsGUI.pas' {SettingsForm},
  Markets in 'src\browse\Markets.pas' {MarketsForm},
  Colonies in 'src\browse\Colonies.pas' {ColoniesForm},
  Bodies in 'src\browse\Bodies.pas' {BodiesForm},
  ConstrTypes in 'src\browse\ConstrTypes.pas' {ConstrTypesForm},
  MaterialList in 'src\browse\details\MaterialList.pas' {MaterialListForm},
  MarketInfo in 'src\browse\details\MarketInfo.pas' {MarketInfoForm},
  BodyInfo in 'src\browse\details\BodyInfo.pas' {BodyInfoForm},
  StarMap in 'src\map\StarMap.pas' {StarMapForm},
  SystemPict in 'src\colony\SystemPict.pas' {SystemPictForm},
  SystemInfo in 'src\colony\SystemInfo.pas' {SystemInfoForm},
  StationInfo in 'src\colony\StationInfo.pas' {StationInfoForm},
  Solver in 'src\colony\Solver.pas' {SolverForm},
  Chart in 'src\dashboard\Chart.pas' {ChartForm},
  Summary in 'src\dashboard\Summary.pas' {SummaryForm},
  Dashboard in 'src\dashboard\Dashboard.pas' {DashboardForm},
  TradeRoutes in 'src\wip\TradeRoutes.pas' {TradeRoutesForm},
  StarMap3D in 'src\map\StarMap3D.pas' {StarMap3DForm},
  SystemMap in 'src\map\SystemMap.pas' {SystemMapForm},
  SystemActions in 'src\colony\SystemActions.pas' {SysActions: TFrame};

{$R *.res}

const gNiceVersion: string = 'Release 35, build 1';

{
  changes
   - auxiliary 3D Map and a new system map (all functional alpha)
   - System Info window revised, a toggle between system picture and system map added
   - System Info construction stats added (and auto-filters)
   - journals are now live-copied to app 'journals' folder and used as local db
     (first run after upgrade may take some time)
   - journal backup goes to a separate app folder
   - Operations stations (damaged stations, Frontline Runner etc.) removed from tracking
   - fix to sorting for List Neighbours
   - more Star Map (2D) toggles (inactive labels, colonization/expansion range)
   - Star Map (2D) now zooms on map center, not Task Group center
   - Faction and Services columns in Markets list
   - Solver now includes bonus for unlocking future constructions
   - Solver now more forgiving of negative stats
   - Interstellar Factors are replaced by Record Cleaners
   - Record Cleaners and metallic magma rocky bodies (Rhino bliss) added to summary

  future builds:
 - 'asteroid' slots
 - find similar economy market
 - force show system on map  (other than objective)
 - custom star lanes
 - merge routes, edit routes
 - biggest station name layer  +  show biggest station on select

  tentative:
 - POIs
}

begin
  Application.Initialize;
  Application.MainFormOnTaskbar := True;
  Application.ShowMainForm := False;
  Application.Title := 'ED Construction Depot';

  Opts := TSettings.Create(GetCurrentDir + '\' + 'EDConstrDepot.ini');
  Opts.Load;
  TEDDataSource.Create(Application);

  Application.CreateForm(TEDCDForm, EDCDForm);
  Application.CreateForm(TSplashForm, SplashForm);
  Application.CreateForm(TToolbarForm, ToolbarForm);
  Application.CreateForm(TMarketsForm, MarketsForm);
  Application.CreateForm(TColoniesForm, ColoniesForm);
  Application.CreateForm(TSettingsForm, SettingsForm);
  Application.CreateForm(TMarketInfoForm, MarketInfoForm);
  Application.CreateForm(TSystemPictForm, SystemPictForm);
  Application.CreateForm(TSystemInfoForm, SystemInfoForm);
  Application.CreateForm(TStationInfoForm, StationInfoForm);
  Application.CreateForm(TConstrTypesForm, ConstrTypesForm);
  Application.CreateForm(TTooltipForm, TooltipForm);
  Application.CreateForm(TStarMapForm, StarMapForm);
  Application.CreateForm(TSummaryForm, SummaryForm);
  Application.CreateForm(TBodiesForm, BodiesForm);
  Application.CreateForm(TMemoForm, MemoForm);
  Application.CreateForm(TSolverForm, SolverForm);
  Application.CreateForm(TBodyInfoForm, BodyInfoForm);
  Application.CreateForm(TTradeRoutesForm, TradeRoutesForm);
  Application.CreateForm(TMaterialListForm, MaterialListForm);
  Application.CreateForm(TDashboardForm, DashboardForm);
  Application.CreateForm(TStarMap3DForm, StarMap3DForm);
  Application.CreateForm(TSystemMapForm, SystemMapForm);
  SettingsForm.VersionLabel.Caption := gNiceVersion;


  SplashForm.ShowInfo('Reading colonies and markets...',0);
  SplashForm.UpdateDisplay;
  DataSrc.LoadPlayerData;

  if not FindCmdLineSwitch('no-jrnl') then
  begin
    SplashForm.ShowInfo('Reading journal files...',0);
    SplashForm.UpdateDisplay;
    DataSrc.LoadJournals;
  end;

  //Application.ProcessMessages;

  EDCDForm.UpdateConstrDepot;
  EDCDForm.Show;
  EDCDForm.BringToFront;

  if not FindCmdLineSwitch('no-jrnl') then
  begin
    EDCDForm.UpdTimer.Enabled := True;
    DataSrc.UpdTimer.Enabled := True;
  end;

  //SplashForm.Hide;  //this sometimes fails from wrong message processing
  SplashForm.ShowInfo('Ready.',1);
  SplashForm.UpdateDisplay;

  Application.OnActivate :=  EDCDForm.AppActivate;
  Application.OnDeactivate :=  EDCDForm.AppDeactivate;

  Application.Run;
end.
