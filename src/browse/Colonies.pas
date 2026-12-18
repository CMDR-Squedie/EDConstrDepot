unit Colonies;

interface

uses
  Winapi.Windows, Winapi.Messages, System.SysUtils, System.Variants, System.Classes, Vcl.Graphics,
  Vcl.Controls, Vcl.Forms, Vcl.Dialogs, Vcl.ExtCtrls, Vcl.ComCtrls, DataTypes, DataSource,
  Vcl.StdCtrls, Vcl.Menus, System.Types, System.Math, System.IniFiles, System.StrUtils,
  System.DateUtils;

type
  TColoniesForm = class(TForm, IEDDataListener)
    ListView: TListView;
    Panel1: TPanel;
    Label1: TLabel;
    InclIgnoredCheck: TCheckBox;
    FilterEdit: TComboBox;
    ClearFilterButton: TButton;
    SelectModeCheck: TCheckBox;
    ColoniesCheck: TCheckBox;
    ColonTargetsCheck: TCheckBox;
    OtherSystemsCheck: TCheckBox;
    ColonCandidatesCheck: TCheckBox;
    PopupMenu: TPopupMenu;
    EditCommentMenuItem: TMenuItem;
    ToggleIgnoredMenuItem: TMenuItem;
    N5: TMenuItem;
    TaskGroupSubMenu: TMenuItem;
    askGroup2: TMenuItem;
    OtherGroupMenuItem: TMenuItem;
    N3: TMenuItem;
    Clear1: TMenuItem;
    N1: TMenuItem;
    CopyMenuItem: TMenuItem;
    CopyAllMenuItem: TMenuItem;
    CopySystemNameMenuItem: TMenuItem;
    EditAlterNameMenuItem: TMenuItem;
    EditArchitectMenuItem: TMenuItem;
    AddToTargetsMenuItem: TMenuItem;
    DistancesFromMenuItem: TMenuItem;
    DistFromLabel: TLabel;
    SystemPictureMenuItem: TMenuItem;
    N2: TMenuItem;
    CurrentGoalsMenuItem: TMenuItem;
    LongtermObjectivesMenuItem: TMenuItem;
    N6: TMenuItem;
    AddSystemToScanMenuItem: TMenuItem;
    RemoveSystemToScanMenuItem: TMenuItem;
    EditTimer: TTimer;
    AddNeighboursMenuItem: TMenuItem;
    SystemInfoMenuItem: TMenuItem;
    MapButton: TButton;
    AddTwoHopSystemsEDSMMenuItem: TMenuItem;
    ShowOnMapMenuItem: TMenuItem;
    RemoveTaskGroupMenuItem: TMenuItem;
    ShareAllMenuItem: TMenuItem;
    TotalsButton: TButton;
    FindBodyMenuItem: TMenuItem;
    FindBodyButton: TButton;
    CopyPopHistMenuItem: TMenuItem;
    CreateRouteMenuItem: TMenuItem;
    Change1: TMenuItem;
    PopulationChartMenuItem: TMenuItem;
    Chart1: TMenuItem;
    PopulationBySystemMenuItem: TMenuItem;
    ScoreBySystem1: TMenuItem;
    PopulationIncreaseBySystem1: TMenuItem;
    N8: TMenuItem;
    SelectAllMenuItem: TMenuItem;
    Colonization1: TMenuItem;
    PopulationIncrease2MenuItem: TMenuItem;
    DevelopmentMenuItem: TMenuItem;
    TechnologyLevelMenuItem: TMenuItem;
    MenuLabel: TLabel;
    procedure ListViewColumnClick(Sender: TObject; Column: TListColumn);
    procedure ListViewCompare(Sender: TObject; Item1, Item2: TListItem;
      Data: Integer; var Compare: Integer);
    procedure FormShow(Sender: TObject);
    procedure FilterEditChange(Sender: TObject);
    procedure ListViewMouseDown(Sender: TObject; Button: TMouseButton;
      Shift: TShiftState; X, Y: Integer);
    procedure ListViewAction(Sender: TObject);
    procedure CopyMenuItemClick(Sender: TObject);
    procedure FormCreate(Sender: TObject);
    procedure ClearFilterButtonClick(Sender: TObject);
    procedure TaskGroupMenuItemClick(Sender: TObject);
    procedure OtherGroupMenuItemClick(Sender: TObject);
    procedure FormClose(Sender: TObject; var Action: TCloseAction);
    procedure Panel1MouseDown(Sender: TObject; Button: TMouseButton;
      Shift: TShiftState; X, Y: Integer);
    procedure Panel1MouseMove(Sender: TObject; Shift: TShiftState; X,
      Y: Integer);
    procedure ColoniesCheckClick(Sender: TObject);
    procedure SelectModeCheckClick(Sender: TObject);
    procedure PopupMenuPopup(Sender: TObject);
    procedure AddToTargetsMenuItemClick(Sender: TObject);
    procedure ToggleIgnoredMenuItemClick(Sender: TObject);
    procedure AddSystemToScanMenuItemClick(Sender: TObject);
    procedure RemoveSystemToScanMenuItemClick(Sender: TObject);
    procedure EditTimerTimer(Sender: TObject);
    procedure AddNeighboursMenuItemClick(Sender: TObject);
    procedure ListViewCustomDrawItem(Sender: TCustomListView; Item: TListItem;
      State: TCustomDrawState; var DefaultDraw: Boolean);
    procedure MapButtonClick(Sender: TObject);
    procedure AddTwoHopSystemsEDSMMenuItemClick(Sender: TObject);
    procedure ShowOnMapMenuItemClick(Sender: TObject);
    procedure RemoveTaskGroupMenuItemClick(Sender: TObject);
    procedure ShareAllMenuItemClick(Sender: TObject);
    procedure TotalsButtonClick(Sender: TObject);
    procedure FindBodyMenuItemClick(Sender: TObject);
    procedure EditArchitectMenuItemClick(Sender: TObject);
    procedure CopyPopHistMenuItemClick(Sender: TObject);
    procedure CreateRouteMenuItemClick(Sender: TObject);
    procedure PopulationChartMenuItemClick(Sender: TObject);
    procedure SelectAllMenuItemClick(Sender: TObject);
    procedure MenuLabelClick(Sender: TObject);
  private
    { Private declarations }
    FUpdateAll: Boolean;
    FHoldUpdate: Boolean;
    FHighlightColor: TColor;
    SortColumn: Integer;
    ClickedColumn: Integer;
    SortAscending: Boolean;
    FSelectedItems: TStringList;
//    FReferenceSystem: TStarSystem;
    FColonies: TSystemList;
    FColMaxWidths: array [0..100] of Integer;
    function IsSelected(item: TListItem): Boolean;
    procedure SaveSelection;
    procedure RestoreSelection;
    procedure UpdateTaskGroups(s: string; const delf: Boolean = false);
    function GetSelectedSystems(const sl: TStringList = nil): TStringList;
  public
    { Public declarations }
    procedure SetReferenceSystem(sys: TStarSystem; const showallf: Boolean = false);
    procedure BeginFilterChange;
    procedure EndFilterChange;
    procedure OnEDDataUpdate;
    procedure ApplySettings;
    procedure UpdateItems(const _autoSizeCol: Boolean = false);
    procedure UpdateAndShow;

  end;

var
  ColoniesForm: TColoniesForm;

implementation

uses Main,Clipbrd,Settings,Splash, Markets, SystemPict, SystemInfo, StarMap,
  Summary, Bodies, Chart;

{$R *.dfm}

procedure TColoniesForm.BeginFilterChange;
begin
  FHoldUpdate := True;

  //this is only needed because changing checkboxes immediately trigger their Clicked event
  //not the case with edits
end;

procedure TColoniesForm.EndFilterChange;
begin
  FHoldUpdate := False;
end;


procedure TColoniesForm.OnEDDataUpdate;
begin
  if Visible then
  if (ListView.Items.Count < 1000) or FUpdateAll then
  begin
    SaveSelection;
    UpdateItems;
    RestoreSelection;
    FUpdateAll := false;
  end;
  if DataSrc.ReferenceSystem <> nil then
    DistFromLabel.Caption := 'Dist. from: ' + DataSrc.ReferenceSystem.StarSystem;
end;


procedure TColoniesForm.UpdateAndShow;
begin
  if Visible then
    UpdateItems
  else
    Show;
  if WindowState = wsMinimized then WindowState := wsNormal;
  BringToFront;
end;


procedure TColoniesForm.UpdateTaskGroups(s: string; const delf: Boolean = false);
var i: Integer;
    sys: TStarSystem;
    sl: TStringList;
begin
  sl := TStringList.Create;
  sl.StrictDelimiter := True;
  DataSrc.BeginUpdate;
  try
    for i := 0 to ListView.Items.Count -1 do
      if IsSelected(ListView.Items[i]) then
      begin
        sys := TStarSystem(ListView.Items[i].Data);
        if delf then
        begin
          sl.CommaText := sys.TaskGroup;
          if sl.IndexOf(s) > -1 then
          begin
            sl.Delete(sl.IndexOf(s));
            sys.TaskGroup := sl.CommaText;
          end;
        end
        else
        begin
          if (s = '') or (sys.TaskGroup = '') then
            sys.TaskGroup := s
          else
            if Pos(s,sys.TaskGroup) <= 0 then
              sys.TaskGroup := sys.TaskGroup + ',' + s;
        end;
        sys.Save;
      end;
  finally
    sl.Free;
    DataSrc.EndUpdate;
  end;
end;

procedure TColoniesForm.OtherGroupMenuItemClick(Sender: TObject);
var s: string;
begin
  s := Vcl.Dialogs.InputBox('Task Group', 'Name', '');
  if s <> '' then
    UpdateTaskGroups(s);
end;


procedure TColoniesForm.TaskGroupMenuItemClick(Sender: TObject);
var s: string;
begin
  s := TMenuItem(Sender).Hint;
  UpdateTaskGroups(s);
end;


procedure TColoniesForm.Panel1MouseDown(Sender: TObject; Button: TMouseButton;
  Shift: TShiftState; X, Y: Integer);
begin
  gLastCursorPos := Mouse.CursorPos;
end;

procedure TColoniesForm.Panel1MouseMove(Sender: TObject; Shift: TShiftState; X,
  Y: Integer);
var pt: TPoint;
begin
  Exit;
  if ssLeft in Shift then
  begin
    pt := Mouse.CursorPos;
    self.Left := self.Left + pt.X - gLastCursorPos.X;
    self.Top := self.Top + pt.Y - gLastCursorPos.Y;
    gLastCursorPos := pt;
  end;
end;

procedure TColoniesForm.PopulationChartMenuItemClick(Sender: TObject);
begin
  with TChartForm.Create(Application) do
    CreateChartById(TMenuItem(Sender).Hint,'C','','',GetSelectedSystems);
end;

procedure TColoniesForm.PopupMenuPopup(Sender: TObject);
var colf,canf,tf,othf,visitedf: Boolean;
    sys: TStarSystem;
    sl: TStringList;
    i: Integer;
    mitem: TMenuItem;
begin
  colf := False;
  canf := False;
  tf := False;
  othf := False;
  visitedf := True;
  sys := nil;
  if ListView.Selected <> nil then
  begin
    sys :=  TStarSystem(ListView.Selected.Data);
    if (sys.Architect <> '') and ((sys.Population > 0) or sys.PrimaryDone) then colf := True;
    if (sys.Architect <> '') and (sys.Population = 0) and not sys.PrimaryDone then tf := True;
    if (sys.Architect = '') and (sys.Population = 0) and (sys.Factions = '') then canf := True;
    if (sys.Architect = '') and ((sys.Population > 0) or (sys.Factions <> '')) then othf := True;
    visitedf := sys.LastUpdate <> '';
  end;
  EditArchitectMenuItem.Enabled := sys <> nil;
  EditCommentMenuItem.Enabled := sys <> nil;
  EditAlterNameMenuItem.Enabled := sys <> nil;
  CurrentGoalsMenuItem.Enabled := sys <> nil;
  LongTermObjectivesMenuItem.Enabled := sys <> nil;
  ShowOnMapMenuItem.Enabled := sys <> nil;
  AddToTargetsMenuItem.Enabled := canf;
  RemoveSystemToScanMenuItem.Enabled := (sys <> nil) and not visitedf;
{
  TaskGroupSubMenu.Enabled := colf or tf;
  AddToDepotGroupMenuItem.Enabled := colf or tf;
  GroupDepotGroupMenuItem.Enabled := colf or tf;
  ToggleIgnoredMenuItem.Enabled := colf;
}
  CopyMenuItem.Enabled := sys <> nil;
  CopySystemNameMenuItem.Enabled := sys <> nil;

  for i := TaskGroupSubMenu.Count - 1 downto 0 do
  begin
    if TaskGroupSubMenu.Items[i].Tag > 0 then
      TaskGroupSubMenu.Items[i].Free;
  end;

  sl := TStringList.Create;
  DataSrc.GetUniqueGroups(sl);
  for i := sl.Count - 1 downto 0  do
  begin
    mitem := TMenuItem.Create(TaskGroupSubMenu);
    mitem.Caption := sl[i];
    mitem.Hint := sl[i];
    mitem.Tag := 1;
    mitem.OnClick := TaskGroupMenuItemClick;
    TaskGroupSubMenu.Insert(0,mitem);
  end;
  sl.Free;

end;

procedure TColoniesForm.ClearFilterButtonClick(Sender: TObject);
begin
   FilterEdit.Text := '';
   UpdateItems;
end;


procedure TColoniesForm.SelectAllMenuItemClick(Sender: TObject);
begin
  ListView.SelectAll;
end;

procedure TColoniesForm.SelectModeCheckClick(Sender: TObject);
begin
  ListView.Checkboxes := SelectModeCheck.Checked;
end;


procedure TColoniesForm.ToggleIgnoredMenuItemClick(Sender: TObject);
var i: Integer;
begin
  if Vcl.Dialogs.MessageDlg('Toggle all selected systems Ignored status?',
    mtConfirmation, [mbYes, mbNo], 0, mbNo) = mrNo then Exit;
  for i := 0 to ListView.Items.Count -1 do
  begin
    if not IsSelected(ListView.Items[i]) then continue;
    with TStarSystem(ListView.Items[i].Data) do
    begin
      Ignored := not Ignored;
      Save;
    end;
  end;
  UpdateItems;
end;

procedure TColoniesForm.TotalsButtonClick(Sender: TObject);
begin
  SummaryForm.RestoreAndShow;
end;

function TColoniesForm.IsSelected(item: TListItem): Boolean;
begin
  if SelectModeCheck.Checked then
    Result := item.Checked
  else
    Result := item.Selected;
end;

procedure TColoniesForm.ColoniesCheckClick(Sender: TObject);
begin
  UpdateItems(true);
end;



procedure TColoniesForm.CopyMenuItemClick(Sender: TObject);
var s: string;
    i,j,duplCols: Integer;
    selonlyf: Boolean;
begin
  selonlyf := (Sender = CopyMenuItem);
  duplCols := 1;  //duplicated columns at far right

  s := '';
  for i := 0 to ListView.Columns.Count - 1 - duplCols do
  begin
    if ListView.Columns[i].Caption <> '' then
      s := s + ListView.Columns[i].Caption + Chr(9);
  end;
  //s := s + 'Pop. Change' + Chr(9);
  s := s + Chr(13);


  for i := 0 to ListView.Items.Count - 1 do
  begin
    if selonlyf then
      if not IsSelected(ListView.Items[i]) then continue;
    s := s + ListView.Items[i].Caption + Chr(9);
    for j := 0 to ListView.Items[i].SubItems.Count - 1 - duplCols do
      if j < ListView.Columns.Count - 1 then
        if ListView.Columns[j+1].Caption <> '' then
          s := s + ListView.Items[i].SubItems[j] + Chr(9);

    //s := s + TStarSystem(ListView.Items[i].Data).PopDailyChange + Chr(9);
    s := s + Chr(13);
  end;
  Clipboard.SetTextBuf(PChar(s));
end;

procedure TColoniesForm.CopyPopHistMenuItemClick(Sender: TObject);
var sys: TStarSystem;
    s,cs: string;
    i,d: Integer;
    pop,lastpop: Int64;
    dt,lastdt: TDateTime;
begin
  if ListView.Selected <> nil then
  begin
    sys :=  TStarSystem(ListView.Selected.Data);
    lastpop := 0;
    lastdt := 0;
    cs := sys.StarSystem + Chr(13);
    cs := cs + 'DateTime' + Chr(9) + 'Date' + Chr(9) +
        'Population' + Chr(9) + 'Pop. Change' + Chr(9) +
        'Days' + Chr(9) + 'Daily Change' + Chr(13);

    for i := 0 to sys.PopHistory.Count - 1 do
    begin
      pop := StrToInt64Def(sys.PopHistory.ValueFromIndex[i],0);

      //this line was filtering out zeroes, no longer needed as AddPopToHistory keeps one zero now
      //if pop <=0 then continue;
      
      s := Copy(sys.PopHistory.Names[i],1,10);
      dt := StrToDateTime(s);
      d := 0;
      if lastdt > 0 then d := Trunc(dt - lastdt);
      lastdt := dt;


      cs := cs + sys.PopHistory.Names[i] + Chr(9) + s + Chr(9) +
        IntToStr(pop) + Chr(9) + IntToStr(pop-lastpop) + Chr(9) +
        IntToStr(d) + Chr(9) + IfThen(d>0,IntToStr(Trunc((pop-lastpop)/d)),'') + Chr(9) +
        Chr(13);
      lastpop := pop;
    end;
    Clipboard.AsText := cs;
  end;
end;

procedure TColoniesForm.CreateRouteMenuItemClick(Sender: TObject);
var i: Integer;
    sys: TStarSystem;
    sl: TSystemList;
begin
  sl := TSystemList.Create;
  sl.StrictDelimiter := True;
  for i := 0 to ListView.Items.Count -1 do
    if IsSelected(ListView.Items[i]) then
    begin
      sys := TStarSystem(ListView.Items[i].Data);
      sl.AddObject(sys.StarSystem,sys);
    end;
  if sl.Count > 1 then
  begin
    StarMapForm.Show;
    StarMapForm.SetRoute(sl);
  end;
  sl.Free;
end;

procedure TColoniesForm.EditArchitectMenuItemClick(Sender: TObject);
var i: Integer;
    sys: TStarSystem;
    s,orgs: string;
begin
  s := Vcl.Dialogs.InputBox('Architect', 'Name', '');
  DataSrc.BeginUpdate;
  try
    for i := 0 to ListView.Items.Count -1 do
      if IsSelected(ListView.Items[i]) then
      begin
        sys := TStarSystem(ListView.Items[i].Data);
        sys.ArchitectName := s;
        sys.Save;
      end;
  finally
    DataSrc.EndUpdate;
  end;
  //UpdateItems;
end;

procedure TColoniesForm.EditTimerTimer(Sender: TObject);
begin
  try
    UpdateItems;
  finally
    EditTimer.Enabled := False;
  end;
end;

procedure TColoniesForm.FilterEditChange(Sender: TObject);
begin
  EditTimer.Enabled := False;
  EditTimer.Enabled := True;
end;

procedure TColoniesForm.FindBodyMenuItemClick(Sender: TObject);
begin
  BodiesForm.UpdateAndShow;
end;

procedure TColoniesForm.AddNeighboursMenuItemClick(Sender: TObject);
var cnt: Integer;
begin
  cnt := DataSrc.StarSystems.AddNeighbours_EDSM(TStarSystem(ListView.Selected.Data).StarSystem);
  ShowMessage('EDSM query successful, ' + IntToStr(cnt) + ' new systems added.');
  if cnt > 0 then UpdateItems;
end;

procedure TColoniesForm.AddSystemToScanMenuItemClick(Sender: TObject);
var s: string;
begin
  s := '';
{
  try
    if Clipboard.HasFormat(CF_TEXT) then
    begin
      s := Clipboard.AsText;
      if Length(s) > 60 then s := '';
  except
  end;
}
  s := Vcl.Dialogs.InputBox('Add System To Scan', 'System Name', s);
  if s = '' then Exit;
  if not DataSrc.StarSystems.AddSystem_EDSM(s)  then   //StarSystems.AddFromName(s)
  begin
    ShowMessage('System already listed, check filters if not visible.');
    Exit;
  end;
  UpdateItems;
end;

procedure TColoniesForm.AddToTargetsMenuItemClick(Sender: TObject);
var i: Integer;
begin
  DataSrc.BeginUpdate;
  try
    for i := 0 to ListView.Items.Count -1 do
      if IsSelected(ListView.Items[i]) then
        with TStarSystem(ListView.Items[i].Data) do
          if Architect = '' then
          begin
            Architect := '(target)';
            Save;
          end;
  finally
    DataSrc.EndUpdate;
  end;
end;

procedure TColoniesForm.AddTwoHopSystemsEDSMMenuItemClick(Sender: TObject);
var cnt: Integer;
begin
  cnt := DataSrc.StarSystems.AddNeighbours2_EDSM(TStarSystem(ListView.Selected.Data));
  ShowMessage('EDSM query successful, ' + IntToStr(cnt) + ' systems added.');
  if cnt > 0 then UpdateItems;
end;

procedure TColoniesForm.ApplySettings;
var i,fs: Integer;
    fn: string;
    clr: TColor;
    crec: System.UITypes.TColorRec;
begin
  ShowInTaskBar := Opts.Flags['ShowInTaskbar'];
  FHighlightColor := clBlack;

  if not Opts.Flags['DarkMode'] then
  begin
    with ListView do
    begin
      Color := clSilver;
      Font.Color := clBlack;
      GridLines := True;
    end;
  end
  else
  begin
    clr := EDCDForm.TextColLabel.Font.Color;
    with ListView do
    begin
      Color := $4A4136; //$484848;
      Font.Color := clr;
      GridLines := False;
      //GridLines := False;
    end;

    crec.Color := clr;
    crec.R := Min(255,48 + crec.R);
    crec.G := Min(255,48 + crec.G);
    crec.B := Min(255,48 + crec.B);
    FHighlightColor := crec.Color;
  end;
  with ListView do
  begin
    Font.Name := Opts['FontName2'];
    Font.Size := Opts.Int['FontSize2'];
    try
      Canvas.Font.Name := Opts['FontName2'];
      Canvas.Font.Size := Opts.Int['FontSize2'];
    except
    end;
  end;

  if Visible then UpdateItems(true);
end;

procedure TColoniesForm.FormClose(Sender: TObject; var Action: TCloseAction);
begin
  SaveWindowOpts(self,'Colonies');
end;

procedure TColoniesForm.FormCreate(Sender: TObject);
var i: Integer;
begin
  SortColumn := 10; //current goals
  SortAscending := True;
  FSelectedItems := TStringList.Create;
  FColonies := TSystemList.Create;

  DataSrc.AddListener(self);
  ApplySettings;

  ApplyWindowOpts(self,'Colonies');
  {
  self.Width := StrToIntDef(Opts['Colonies.Width'],self.Width);
  self.Height := StrToIntDef(Opts['Colonies.Height'],self.Height);
  self.Left := StrToIntDef(Opts['Colonies.Left'],(Screen.Width - self.Width) div 2);
  self.Top := StrToIntDef(Opts['Colonies.Top'],0);
  }

  if Opts['Markets.AlphaBlend'] <> '' then
  begin
    AlphaBlendValue := StrToIntDef(Opts['Markets.AlphaBlend'],255);
    AlphaBlend := True;
  end;

  for i := 0 to ListView.Columns.Count - 1 do
  begin
    FColMaxWidths[i] := ListView.Columns[i].MaxWidth;
    ListView.Columns[i].MaxWidth := 0;
  end;

end;

procedure TColoniesForm.FormShow(Sender: TObject);
var i: Integer;
begin
  ReApplyWindowStyles(self);
  if FilterEdit.Items.Count = 0 then
    for i := 0 to DataSrc.Commanders.Count - 1 do
      FilterEdit.Items.Add(DataSrc.Commanders.ValueFromIndex[i]);

  //minimizing works really bad in Delphi...
  //need to restore original pos & size if set to -32000 by TForm
  ApplyWindowOpts(self,'Colonies',true);

  UpdateItems(true);
  FilterEdit.SetFocus;
end;

procedure TColoniesForm.SaveSelection;
var i: Integer;
begin
  FSelectedItems.Clear;
  for i := 0 to ListView.Items.Count - 1 do
    if IsSelected(ListView.Items[i]) then
      FSelectedItems.Add(TStarSystem(ListView.Items[i].Data).StarSystem);
end;

procedure TColoniesForm.RemoveSystemToScanMenuItemClick(Sender: TObject);
var i: Integer;
begin
  for i := 0 to ListView.Items.Count - 1 do
    if IsSelected(ListView.Items[i]) then
      DataSrc.StarSystems.RemoveFromName(TStarSystem(ListView.Items[i].Data).StarSystem);
  UpdateItems;
end;

procedure TColoniesForm.RemoveTaskGroupMenuItemClick(Sender: TObject);
var s: string;
begin
  s := Vcl.Dialogs.InputBox('Task Group to Remove', 'Name', '');
  UpdateTaskGroups(s,true);
end;

procedure TColoniesForm.RestoreSelection;
var i: Integer;
begin
  for i := 0 to ListView.Items.Count - 1 do
  begin
    if ListView.Items[i].Data <> nil then
    if FSelectedItems.IndexOf(TStarSystem(ListView.Items[i].Data).StarSystem) > -1 then
      if SelectModeCheck.Checked then
        ListView.Items[i].Checked := True
      else
        ListView.Items[i].Selected := True;
  end;
end;

procedure TColoniesForm.UpdateItems(const _autoSizeCol: Boolean = false);
var
  i,i2,j,curCol,w,maxw: Integer;
  sys: TStarSystem;
  s: string;
  row: TStringList;
  hsysl: TList;
  fs,orgfs,cs,sups: string;
  items: THashedStringList;
  coloniesf,targetf,candidf,otherf,okf,ignf: Boolean;
  d: Extended;
  colMaxLen: array [0..100] of Integer;
  colMaxTxt: array [0..100] of string;
  autoSizeCol: Boolean;
  fsarr: TStringDynArray;

  procedure addRow(data: TObject);
  var i,ln: Integer;
      item: TListItem;
  begin
    for i := 0 to row.Count - 1 do
    begin
      ln := Min(Length(row[i]),35);
      if ln > colMaxLen[i] then
      begin
        colMaxLen[i] := ln;
        colMaxTxt[i] := row[i];
      end;
    end;

    item := ListView.Items.Add;
    item.Data := data;
    item.Caption := row[0];
    row.Delete(0);
    item.SubItems.Assign(row);
  end;

  procedure addCaption(s: string);
  begin
    row.Clear;
    row.Add(s);
  end;

  procedure addSubItem(s: string);
  begin
    row.Add(s);
  end;

  function CheckFilter: Boolean;
  var i,i2,mcnt: Integer;
      s: string;
  begin
    Result := True;
    if fs <> '' then
    begin
      for i2 := 0 to High(fsarr) do
        if fsarr[i2] <> '' then
        begin
          Result := False;
          for i := 0 to row.Count - 1 do
          if Pos(fsarr[i2],LowerCase(row[i])) > 0 then
          begin
            Result := true;
            break;
          end;
          if not Result then break;
        end;
    end;
  end;

  function niceTime(tms: string): string;
  begin
    Result := Copy(tms,1,10) + ' ' + Copy(tms,12,8);
  end;

begin
  if FHoldUpdate then Exit;

  autoSizeCol := _autoSizeCol;
  if ListView.Items.Count = 0 then autoSizeCol := True;
  //autoSizeCol := autoSizeCol and Opts.Flags['AutoSizeColumns'];

  row := TStringList.Create;
  hsysl := TList.Create;

  coloniesf := ColoniesCheck.Checked;
  targetf := ColonTargetsCheck.Checked;
  candidf := ColonCandidatesCheck.Checked;
  otherf := OtherSystemsCheck.Checked;
  ignf := InclIgnoredCheck.Checked;

  for i := 0 to ListView.Columns.Count - 1 do
  begin
    colMaxLen[i] := Length(ListView.Columns[i].Caption);
    colMaxTxt[i] := ListView.Columns[i].Caption;
  end;

  ListView.Items.BeginUpdate;
  try
    ListView.Items.Clear;
    ListView.SortType := stNone;

    DataSrc.UpdateSystemStations;


    orgfs := FilterEdit.Text;
    fs := LowerCase(orgfs);
    fsarr := SplitString(fs,'+');

    if Opts.Flags['HighlightGoals'] then
      for i := 0 to DataSrc.Constructions.Count - 1 do
        if not DataSrc.Constructions.ConstrByIdx[i].Finished then
          if Pos('!',DataSrc.Constructions.ConstrByIdx[i].Comment) > 0 then
            hsysl.Add(DataSrc.Constructions.ConstrByIdx[i].GetSys);

//stress test
//for j := 1 to 100 do

{
    FColonies.Clear;
    for i := 0 to DataSrc.StarSystems.Count - 1 do
    begin
      sys := DataSrc.StarSystems[i];
      if sys.IsOwnColony then FColonies.AddObject(sys.StarSystem,sys);
    end;
}

    for i := 0 to DataSrc.StarSystems.Count - 1 do
    begin
      sys := DataSrc.StarSystems[i];

      if not ignf and sys.Ignored then continue;

      okf := false;
      if coloniesf then
        if (sys.Architect <> '') and ((sys.Population > 0) or sys.PrimaryDone) then okf := True;
      if targetf then
        if (sys.Architect <> '') and (sys.Population = 0) and not sys.PrimaryDone then okf := True;
      if candidf then
        if (sys.Architect = '') and (sys.Population = 0) and (sys.Factions = '') then okf := True;
      if otherf then
        if (sys.Architect = '') and ((sys.Population > 0) or (sys.Factions <> '')) then okf := True;
      if not okf then continue;

      addCaption(sys.StarSystem);
      addSubItem(sys.ArchitectName);
      s := '';
      if sys.Population >= 0 then
        s := Format('%.0n', [double(sys.Population)]);
      addSubItem(s);
      s := '';
      if sys.ArchitectName <> '' then
        s := sys.GetCurScore.ToString;
      addSubItem(s);
      s := '';
      if DataSrc.ReferenceSystem <> nil then
        if (sys.LastUpdate = '') and (sys.StarPosX = 0) then
          s := '?'
        else
        begin
          d := sys.DistanceTo(DataSrc.ReferenceSystem);
          if d > 0 then
            s := FloatToStrF(d,ffFixed,7,2);
        end;
      addSubItem(s);
      addSubItem(niceTime(sys.LastUpdate));
      addSubItem(sys.AlterName);
      addSubItem(sys.SystemSecurity);
      s := sys.Factions;
      if s <> '' then s := '*' + s;
      addSubItem(s);
      addSubItem(sys.Comment);
      s := '';
      if FileExists(sys.ImagePath) then
        s := '✓';
      addSubItem(s);
      s := sys.CurrentGoals;
      if hsysl.IndexOf(sys) > -1 then
        if Pos('!',s) <= 0 then
          s := s + '(!)';
      addSubItem(s);
      addSubItem(sys.Objectives);
      s := '';
      if sys.Ignored then s := '●';
      addSubItem(s);
      addSubItem(sys.TaskGroup);

      s := '';
      if sys.Population >= 0 then
        s := Format('%.0n', [double(sys.PopDailyChange)]);
      addSubItem(s);
      addSubItem(sys.StarSystem);

      s := '';
{
      if candidf then
      begin
        for i2 := 0 to FColonies.Count - 1 do
        begin
          if FColonies[i2].DistanceTo(sys) <= 15 then
          begin
            s := FColonies[i2].StarSystem + ' @' + FColonies[i2].Factions;
            break;
          end;
        end;
      end;
}
      addSubItem(s);


      if CheckFilter then
        addRow(sys);
    end;

    if autoSizeCol then
    begin
      //colMaxTxt[7] := Copy(colMaxTxt[7],1,30); //factions

      for i := 0 to ListView.Columns.Count - 1 do
      begin
        w := ListView.Canvas.TextWidth(colMaxTxt[i]) + 15 + ListView.Font.Size div 6; //margins
        if FColMaxWidths[i] > 0 then
        begin
          maxw := FColMaxWidths[i] * ListView.Font.Size div 10;
          if w > maxw then
            w := maxw;
        end;
        ListView.Column[i].Width := w;
      end;
    end;


//    if FReferenceSystem = nil then
//      ListView.Column[3].Width := 0;

    ListView.SortType := stText;
  finally
    ListView.Items.EndUpdate;
    row.Free;
  end;
end;

procedure TColoniesForm.ListViewColumnClick(Sender: TObject;
  Column: TListColumn);
begin
   TListView(Sender).SortType := stNone;
  if SortColumn = Column.Index then
    SortAscending := not SortAscending
  else
    SortColumn := Column.Index;
  TListView(Sender).SortType := stText;
end;

procedure TColoniesForm.ListViewCompare(Sender: TObject; Item1, Item2: TListItem;
  Data: Integer; var Compare: Integer);
var s,s2: string;
begin
  Compare := 0;
  if SortColumn <= 0 then
  begin
    Compare := CompareText(Item1.Caption, Item2.Caption);
  end
  else
  begin
    if SortColumn = 2 then
      Compare := CompareValue(TStarSystem(Item1.Data).Population,TStarSystem(Item2.Data).Population)
    else
    if (SortColumn = 3) or (SortColumn = 4) then
      Compare := CompareText(
        Item1.SubItems[SortColumn-1].PadLeft(10),
        Item2.SubItems[SortColumn-1].PadLeft(10))
    else
    if SortColumn = 15 then //pop daily change
      Compare := CompareText(
        Item1.SubItems[SortColumn-1].PadLeft(12),
        Item2.SubItems[SortColumn-1].PadLeft(12))
    else
    if (SortColumn = 11) or (SortColumn = 12) then
    begin
      s := Item1.SubItems[SortColumn-1];
      if s = '' then s := 'ZZZ';
      s := s + '    ' + Item1.Caption; //TStarSystem(Item1.Data).LastUpdate;
      s2 := Item2.SubItems[SortColumn-1];
      if s2 = '' then s2 := 'ZZZ';
      s2 := s2 + '    ' + Item2.Caption; //TStarSystem(Item2.Data).LastUpdate;

      Compare := CompareText(s,s2);
    end
    else
      Compare := CompareText(
        Item1.SubItems[SortColumn-1] + '    ' + Item1.Caption,
        Item2.SubItems[SortColumn-1] + '    ' + Item2.Caption);
  end;

  if not SortAscending then Compare := -Compare;
end;

procedure TColoniesForm.ListViewCustomDrawItem(Sender: TCustomListView;
  Item: TListItem; State: TCustomDrawState; var DefaultDraw: Boolean);
begin
  if cdsSelected in State then
  begin
    Sender.Canvas.Brush.Color := clHighLight;
  end
  else
  begin
    Sender.Canvas.Brush.Color := ListView.Color;
    if Item.Index mod 2 = 0 then
      Sender.Canvas.Brush.Color := Sender.Canvas.Brush.Color - $202020;
  end;

  if Opts.Flags['HighlightGoals'] then
  if TObject(Item.Data) is TStarSystem then
    if Item.SubItems[10] <> '' then
    begin
      if Pos('!',Item.SubItems[10]) > 0 then
      begin
        if not Opts.Flags['DarkMode'] then
          Sender.Canvas.Font.Color := clBlue
        else
          Sender.Canvas.Font.Color := clWhite;
      end
      else
        if not Opts.Flags['DarkMode'] then
          Sender.Canvas.Font.Color := clNavy
        else
          Sender.Canvas.Font.Color := FHighlightColor;
    end
    else
      Sender.Canvas.Font.Color := ListView.Font.Color;
end;

procedure TColoniesForm.SetReferenceSystem(sys: TStarSystem; const showallf: Boolean = false);
begin
  if (sys.LastUpdate = '') and (sys.StarPosX = 0) then Exit; //no xyz
  if showallf then
  begin
    BeginFilterChange;
    try
      ColoniesCheck.Checked := true;
      ColonTargetsCheck.Checked := true;
      ColonCandidatesCheck.Checked := true;
      OtherSystemsCheck.Checked := true;
      InclIgnoredCheck.Checked := true;
    finally
      EndFilterChange;
    end;
  end;
  SortColumn := 4;
  SortAscending := True;
  FUpdateAll := True;
  DataSrc.ReferenceSystem := sys;
//  UpdateItems; //triggered in DataSrc
end;

procedure TColoniesForm.ShareAllMenuItemClick(Sender: TObject);
var i,cnt: Integer;
begin
  cnt := 0;
  for i := 0 to ListView.Items.Count -1 do
  begin
    if not IsSelected(ListView.Items[i]) then continue;
    TStarSystem(ListView.Items[i].Data).SaveToShared;
    cnt := cnt + 1;
  end;
  ShowMessage(cnt.ToString + ' system(s) saved to "shared" folder.');
end;

procedure TColoniesForm.ShowOnMapMenuItemClick(Sender: TObject);
begin
  if ListView.Selected = nil then Exit;
  StarMapForm.SelectSystem(TStarSystem(ListView.Selected.Data));
  StarMapForm.RestoreAndShow;
end;

procedure TColoniesForm.ListViewAction(Sender: TObject);
var sid: string;
    s,orgs: string;
    action: Integer;
    sys: TStarSystem;
begin
  if ListView.Selected = nil then Exit;
  action := -1;
  if Sender is TListView then
  begin
    if ClickedColumn = -1 then Exit;
    action := ListView.Columns[ClickedColumn].Tag;
  end;
  ClickedColumn := -1;
  if Sender is TMenuItem then action := TMenuItem(Sender).Tag;
  if action = -1 then Exit;
  sys := TStarSystem(ListView.Selected.Data);
  sid := sys.StarSystem;
  case action of
  2:
    begin
      orgs := sys.ArchitectName;
      s := Vcl.Dialogs.InputBox(sys.StarSystem, 'Architect', orgs);
      if s <> orgs then
      begin
        sys.ArchitectName := s;
        sys.UpdateSave;
      end;
    end;
  5:
    begin
      s := sys.Factions_full;
      if s <> '' then
        ShowMessage(s);
    end;
  6:
    begin
      sys.Ignored := not sys.Ignored;
      sys.UpdateSave;
    end;
  7:
    begin
      orgs := sys.AlterName;
      s := Vcl.Dialogs.InputBox(sys.StarSystem, 'Alternative Name', orgs);
      if s <> orgs then
      begin
        sys.AlterName := s;
        sys.UpdateSave;
      end;
    end;
  8:
    begin
      orgs := sys.Comment;
      s := Vcl.Dialogs.InputBox(sys.StarSystem, 'Comment', orgs);
      if s <> orgs then
      begin
        sys.Comment := s;
        sys.UpdateSave;
      end;
    end;
  9:
    begin
      orgs := sys.CurrentGoals;
      s := Vcl.Dialogs.InputBox(sys.StarSystem, 'Current Goals', orgs);
      if s <> orgs then
      begin
        sys.CurrentGoals := s;
        sys.UpdateSave;
      end;
    end;
  10:
    begin
      orgs := sys.Objectives;
      s := Vcl.Dialogs.InputBox(sys.StarSystem, 'Long-term Objectives', orgs);
      if s <> orgs then
      begin
        sys.Objectives := s;
        sys.UpdateSave;
      end;
    end;
  15:
      Clipboard.SetTextBuf(PChar(sys.StarSystem));
  16:
    begin
      SetReferenceSystem(sys);
    end;
  17:
    begin
      SystemPictForm.SetSystem(sid);
      SystemPictForm.Show;
    end;
  else
    begin
      //if MarketsForm.Visible then MarketsForm.SetColony(sid);
      SystemInfoForm.SetSystem(sys);
      SystemInfoForm.RestoreAndShow;
    end;

  end;
end;

procedure TColoniesForm.ListViewMouseDown(Sender: TObject; Button: TMouseButton;
  Shift: TShiftState; X, Y: Integer);
var
  l: TListItem;
  i: integer;
  w,xm: integer;
begin
  ClickedColumn := -1;
  w := 0;
  xm := x + GetScrollPos(ListView.Handle,SB_HORZ);
  for i := 0 to ListView.Columns.Count -1  do
  begin
    w := w + ListView.Column[i].Width;
    if w >= xm then
    begin
      ClickedColumn := i;
      break;
    end;
  end;
end;

procedure TColoniesForm.MapButtonClick(Sender: TObject);
begin
  StarMapForm.RestoreAndShow;
end;

procedure TColoniesForm.MenuLabelClick(Sender: TObject);
var pt: TPoint;
begin
  pt.X := MenuLabel.Left;
  pt.Y := MenuLabel.Top + MenuLabel.Height;
  pt := self.ClientToScreen(pt);
  PopupMenu.Popup(pt.X,pt.Y);
end;

function TColoniesForm.GetSelectedSystems(const sl: TStringList = nil): TStringList;
var i: Integer;
begin
  Result := sl;
  if Result = nil then
    Result := TStringList.Create;
  Result.Clear;
  for i := 0 to ListView.Items.Count -1 do
    if IsSelected(ListView.Items[i]) then
      Result.AddObject(TStarSystem(ListView.Items[i].Data).StarSystem,TStarSystem(ListView.Items[i].Data))
end;

end.
