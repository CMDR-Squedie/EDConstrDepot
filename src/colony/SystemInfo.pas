unit SystemInfo;

interface

uses
  Winapi.Windows, Winapi.Messages, Winapi.CommCtrl, System.SysUtils, System.Variants, System.Classes, Vcl.Graphics,
  Vcl.Controls, Vcl.Forms, Vcl.Dialogs, Vcl.StdCtrls, Vcl.ExtCtrls, Vcl.ComCtrls,
  DataTypes, DataSource, System.Types, System.Math, System.JSON, System.StrUtils, Vcl.Menus,  Vcl.Imaging.pngimage,
  Winapi.ShellAPI, System.Skia, Vcl.Skia, SystemMap, SystemActions;

type
  TSystemInfoForm = class(TForm, IEDDataListener)
    ListView: TListView;
    ScrollBox: TScrollBox;
    SysImage: TImage;
    Splitter1: TSplitter;
    PopupMenu: TPopupMenu;
    PastePictureMenuItem: TMenuItem;
    SavePictureMenuItem: TMenuItem;
    EditPictureMenuItem: TMenuItem;
    N1: TMenuItem;
    ClearPictureMenuItem: TMenuItem;
    N2: TMenuItem;
    FullPictureMenuItem: TMenuItem;
    NoPictureLabel: TLabel;
    ReloadPictureMenuItem: TMenuItem;
    FiltersPanel: TPanel;
    Label9: TLabel;
    PlannedCheck: TCheckBox;
    FilterEdit: TComboBox;
    ClearFilterButton: TButton;
    BodiesCheck: TCheckBox;
    StationsCheck: TCheckBox;
    InProgressCheck: TCheckBox;
    FinishedCheck: TCheckBox;
    PopupMenu3: TPopupMenu;
    LabelsSubMenu: TMenuItem;
    N8: TMenuItem;
    ClearAllLabelsMenuItem: TMenuItem;
    UndoBodyLabelMenuItem: TMenuItem;
    AddLabelsMenuItem: TMenuItem;
    NextPictLabel: TLabel;
    Label25: TLabel;
    NoLabelsLabel: TLabel;
    BodyInfoPanel: TPanel;
    BodyInfoFrame: TShape;
    BodyInfoLabel: TLabel;
    BodySlotsPanel: TPanel;
    Label23: TLabel;
    OrbSlotsLabel: TLabel;
    SurfSlotsLabel: TLabel;
    Label18: TLabel;
    Label16: TLabel;
    Label19: TLabel;
    Label21: TLabel;
    Label24: TLabel;
    Label30: TLabel;
    Label33: TLabel;
    Label34: TLabel;
    Label35: TLabel;
    Label36: TLabel;
    Label37: TLabel;
    Label38: TLabel;
    Label39: TLabel;
    Label40: TLabel;
    Label41: TLabel;
    Label42: TLabel;
    Label43: TLabel;
    Label44: TLabel;
    Label45: TLabel;
    HideSlotEditLabel: TLabel;
    BodyStationsLabel: TLabel;
    MapScrollBox: TScrollBox;
    MapPanel: TPanel;
    RightBox: TPanel;
    LeftBox: TScrollBox;
    Panel1: TPanel;
    SystemNameLabel: TLabel;
    FactionsLabel: TLabel;
    LastUpdateLabel: TLabel;
    SystemAddrLabel: TLabel;
    ArchitectLabel: TLabel;
    PopulationLabel: TLabel;
    SecurityLabel: TLabel;
    Label3: TLabel;
    Label5: TLabel;
    Label7: TLabel;
    Label15: TLabel;
    EDSMScanLabel: TLabel;
    IgnoredLabel: TLabel;
    Label26: TLabel;
    Label27: TLabel;
    Label28: TLabel;
    Label29: TLabel;
    Label17: TLabel;
    EDSMScanButton: TButton;
    CommentEdit: TEdit;
    SaveDataButton: TButton;
    GoalsEdit: TEdit;
    ObjectivesEdit: TEdit;
    TaskGroupEdit: TEdit;
    IgnoredCheck: TCheckBox;
    AlterNameEdit: TEdit;
    ToggleViewButton: TButton;
    InfoPanel2: TPanel;
    Label1: TLabel;
    SecLabel: TLabel;
    Label2: TLabel;
    DevLabel: TLabel;
    Label4: TLabel;
    TechLabel: TLabel;
    Label6: TLabel;
    WealthLabel: TLabel;
    Label8: TLabel;
    LivLabel: TLabel;
    PrimaryLabel: TLabel;
    Label11: TLabel;
    CP2Label: TLabel;
    T2Label: TLabel;
    CP3Label: TLabel;
    Label10: TLabel;
    InduLinksLabel1: TLabel;
    HighLinksLabel1: TLabel;
    RefiLinksLabel1: TLabel;
    AgriLinksLabel1: TLabel;
    ExtrLinksLabel1: TLabel;
    TourLinksLabel1: TLabel;
    MiliLinksLabel1: TLabel;
    SlotsLabel: TLabel;
    Label0: TLabel;
    ScoreLabel: TLabel;
    Label22: TLabel;
    AlteredStatsCheck: TCheckBox;
    EconomiesCheck: TCheckBox;
    FreeSlotsCheck: TCheckBox;
    ShowUpLinksCheck: TCheckBox;
    ServLinksLabel1: TLabel;
    TerrLinksLabel1: TLabel;
    Label12: TLabel;
    Label13: TLabel;
    Shape1: TShape;
    PlannerButton: TButton;
    Label14: TLabel;
    Label20: TLabel;
    StatsCheck: TCheckBox;
    procedure FormCreate(Sender: TObject);
    procedure FormClose(Sender: TObject; var Action: TCloseAction);
    procedure EDSMScanButtonClick(Sender: TObject);
    procedure SysImageMouseUp(Sender: TObject; Button: TMouseButton;
      Shift: TShiftState; X, Y: Integer);
    procedure ListViewCustomDrawItem(Sender: TCustomListView; Item: TListItem;
      State: TCustomDrawState; var DefaultDraw: Boolean);
    procedure SysImageMouseDown(Sender: TObject; Button: TMouseButton;
      Shift: TShiftState; X, Y: Integer);
    procedure SysImageMouseMove(Sender: TObject; Shift: TShiftState; X,
      Y: Integer);
    procedure SysImageDblClick(Sender: TObject);
    procedure PopupMenuPopup(Sender: TObject);
    procedure PastePictureMenuItemClick(Sender: TObject);
    procedure SavePictureMenuItemClick(Sender: TObject);
    procedure EditPictureMenuItemClick(Sender: TObject);
    procedure ClearPictureMenuItemClick(Sender: TObject);
    procedure FormCloseQuery(Sender: TObject; var CanClose: Boolean);
    procedure ListViewDblClick(Sender: TObject);
    procedure SysImageClick(Sender: TObject);
    procedure ListViewClick(Sender: TObject);
    procedure CopyAllMenuItemClick(Sender: TObject);
    procedure SystemAddrLabelDblClick(Sender: TObject);
    procedure CommentEditChange(Sender: TObject);
    procedure SaveDataButtonClick(Sender: TObject);
    procedure ListViewMouseDown(Sender: TObject; Button: TMouseButton;
      Shift: TShiftState; X, Y: Integer);
    procedure ReloadPictureMenuItemClick(Sender: TObject);
    procedure SlotsLabelClick(Sender: TObject);
    procedure ClearFilterButtonClick(Sender: TObject);
    procedure BodiesCheckClick(Sender: TObject);
    procedure EconomiesCheckClick(Sender: TObject);
    procedure FilterEditChange(Sender: TObject);
    procedure Label12Click(Sender: TObject);
    procedure ShowUpLinksCheckClick(Sender: TObject);
    procedure Label14Click(Sender: TObject);
    procedure SystemNameLabelClick(Sender: TObject);
    procedure MiliLinksLabel1DblClick(Sender: TObject);
    procedure ListViewCompare(Sender: TObject; Item1, Item2: TListItem;
      Data: Integer; var Compare: Integer);
    procedure EDSMScanLabelClick(Sender: TObject);
    procedure PopupMenu3Popup(Sender: TObject);
    procedure ArchitectLabelClick(Sender: TObject);
    procedure ChangeArchitectMenuItemClick(Sender: TObject);
    procedure IgnoredLabelClick(Sender: TObject);
    procedure IgnoredCheckClick(Sender: TObject);
    procedure FactionsLabelDblClick(Sender: TObject);
    procedure SolverMenuItemClick(Sender: TObject);
    procedure ConstructionTypesMenuItemClick(Sender: TObject);
    procedure AddLabelsMenuItemClick(Sender: TObject);
    procedure ClearAllLabelsMenuItemClick(Sender: TObject);
    procedure BodyLabelClick(Sender: TObject);
    procedure UndoBodyLabelMenuItemClick(Sender: TObject);
    procedure Label16Click(Sender: TObject);
    procedure Label37Click(Sender: TObject);
    procedure OrbSlotsLabelClick(Sender: TObject);
    procedure HideSlotEditLabelClick(Sender: TObject);
    procedure Label20Click(Sender: TObject);
    procedure Label22Click(Sender: TObject);
    procedure FormShow(Sender: TObject);
    procedure MapPaintBoxClick(Sender: TObject);
    procedure MapPaintBoxDblClick(Sender: TObject);
    procedure ToggleViewButtonClick(Sender: TObject);
    procedure ListViewSelectItem(Sender: TObject; Item: TListItem;
      Selected: Boolean);
    procedure WealthLabelDblClick(Sender: TObject);
    procedure StatsCheckClick(Sender: TObject);
  private
    { Private declarations }
    FCP2,FCP3: Integer;
    FCurrentSystem: TStarSystem;
    FStartPos,FScrollPos: TPoint;
    FImageChanged: Boolean;
    FDataChanged: Boolean;
    FSelectedObj: TObject;
    FListViewVScrollPos: Integer;
    FClickedColumn: Integer;
    FSortColumn: Integer;
    FSortAscending: Boolean;
    FShowEconomies: Boolean;
    FShowStats: Boolean;
    FHoldUpdate: Boolean;
    FBodyLabelNr: Integer;
    FLabelMode: Boolean;
    FMouseScroll: Boolean;
    FBodyLabels: TList;
    FSelBodyLabel: TLabel;
    FSystemMapDonor: TSystemMapForm;
    FSysActions: TSysActions;
    FShowPicture: Boolean;
    procedure TryPasteImage;
    procedure SavePicture;
    procedure SaveData;
    procedure SystemSaveQuery;
    procedure SaveSelection;
    procedure RestoreSelection;
    function TryOpenMarket: Boolean;
    procedure ResetFilters;
    function SelectedMarket: TMarket;
    procedure AddPictureLabels;
    procedure UpdateNextBodyLabel;
    procedure ClearBodyLabels;
    procedure AddBodyLabel(x,y: Integer; bodyNr: Integer);
    procedure SelectNearestBody;
    procedure UnselectBodyLabel;
    procedure UpdateSystemMap;
    procedure SetViewMode;
    procedure SystemMapChange(Sender: TObject);
    procedure SystemModified(Sender: TObject);
  public
    { Public declarations }
    procedure BeginFilterChange;
    procedure EndFilterChange;
    procedure SetSystem(s: TStarSystem; const selObj: TObject = nil; const stationsOnly: Boolean = false);
    procedure ShowSystem(s: TStarSystem);
    procedure ApplySettings;
    procedure OnEDDataUpdate;
    procedure UpdateView(const keepSel: Boolean = true);
    procedure RestoreAndShow;
    property CurrentSystem: TStarSystem read FCurrentSystem;
    function GetNextConstruction(bm: TBaseMarket): TBaseMarket;
  end;

var
  SystemInfoForm: TSystemInfoForm;

implementation

{$R *.dfm}

uses Markets, Main, Settings, SystemPict, Colonies, Clipbrd, StationInfo,
  MarketInfo, Splash, Solver, ConstrTypes, BodyInfo;

procedure TSystemInfoForm.BeginFilterChange;
begin
  FHoldUpdate := True;

  //this is only needed because clicking checkboxes immediately triggers their Clicked event
  //not the case with edits
end;

procedure TSystemInfoForm.EndFilterChange;
begin
  FHoldUpdate := false;
//  UpdateItems;
end;

procedure TSystemInfoForm.ResetFilters;
begin
  BeginFilterChange;
  try
    FilterEdit.Text := '';
    BodiesCheck.Checked := True;
    StationsCheck.Checked := True;
    FinishedCheck.Checked := True;
    InProgressCheck.Checked := True;
    PlannedCheck.Checked := True;
  finally
    EndFilterChange;
  end;
end;

procedure TSystemInfoForm.RestoreAndShow;
begin
  if WindowState = wsMinimized then WindowState := wsNormal;
  Show;
end;

function TSystemInfoForm.GetNextConstruction(bm: TBaseMarket): TBaseMarket;
var i: Integer;
    data: TObject;
    nextFlag: Boolean;
begin
  Result := nil;
  nextFlag := False;
  for i := 0 to ListView.Items.Count - 1 do
  begin
    data := TObject(ListView.Items[i].Data);
    if data is TConstructionDepot then
    begin
      if TConstructionDepot(data).Simulated then continue;
      if Result = nil then Result := TBaseMarket(data);
      if nextFlag then
      begin
        Result := TBaseMarket(data);
        break;
      end;
      if data = bm then nextFlag := True;
    end;
  end;
end;

procedure TSystemInfoForm.UndoBodyLabelMenuItemClick(Sender: TObject);
begin
  if FBodyLabelNr = 0 then Exit;
  UnselectBodyLabel;
  FBodyLabelNr := FBodyLabelNr - 1;
  TLabel(FBodyLabels[FBodyLabelNr]).Free;
  FBodyLabels.Delete(FBodyLabelNr);
  FDataChanged := True;
  BodyInfoPanel.Visible := False;
  UpdateNextBodyLabel;
end;

procedure TSystemInfoForm.UpdateNextBodyLabel;
begin
  if not FLabelMode then Exit;
  if FBodyLabelNr < FCurrentSystem.Bodies.Count then
    NextPictLabel.Caption :=
      'Next Body: ' +
        TSystemBody(FCurrentSystem.Bodies.Objects[FBodyLabelNr]).BodyName  + '   ' +
        TSystemBody(FCurrentSystem.Bodies.Objects[FBodyLabelNr]).BodyType
  else
    NextPictLabel.Caption := '( no more bodies )';
end;


procedure TSystemInfoForm.ClearAllLabelsMenuItemClick(Sender: TObject);
begin
  ClearBodyLabels;
  BodyInfoPanel.Visible := False;
  FDataChanged := True;
end;

procedure TSystemInfoForm.UnselectBodyLabel;
begin
  if FSelBodyLabel <> nil then
  begin
    FSelBodyLabel.Color := clBlack;
    FSelBodyLabel.Font.Color := clSilver;
  end;
  FSelBodyLabel := nil;
  BodyInfoPanel.Visible := False;
end;

procedure TSystemInfoForm.ClearBodyLabels;
var i: Integer;
begin
  UnselectBodyLabel;
  for i := 0 to FBodyLabels.Count - 1 do
    TLabel(FBodyLabels[i]).Free;
  FBodyLabels.Clear;
  FBodyLabelNr := 0;
  UpdateNextBodyLabel;
end;

procedure TSystemInfoForm.ClearFilterButtonClick(Sender: TObject);
begin
  FilterEdit.Text := '';
  UpdateView(false);
end;

procedure TSystemInfoForm.ClearPictureMenuItemClick(Sender: TObject);
begin
  if FCurrentSystem = nil then Exit;

  if Vcl.Dialogs.MessageDlg('Delete the system picture?',
     mtConfirmation, [mbYes, mbNo], 0, mbNo) = mrNo then Exit;

  DeleteFile(PChar(FCurrentSystem.ImagePath));
  FImageChanged := False;
  SysImage.Picture := nil;
  NoPictureLabel.Visible := True;
  NoLabelsLabel.Visible := False;
  if ColoniesForm.Visible then
    ColoniesForm.UpdateItems;
end;

procedure TSystemInfoForm.BodiesCheckClick(Sender: TObject);
begin
  UpdateView(false);
end;

procedure TSystemInfoForm.CommentEditChange(Sender: TObject);
begin
  FDataChanged := True;
end;

procedure TSystemInfoForm.ConstructionTypesMenuItemClick(Sender: TObject);
begin
  ConstrTypesForm.Show;
end;

procedure TSystemInfoForm.CopyAllMenuItemClick(Sender: TObject);
var s: string;
    i,j: Integer;
    selonlyf: Boolean;
begin
  s := '';
  for i := 0 to ListView.Columns.Count -1 do
  begin
    if ListView.Columns[i].Caption <> '' then
      s := s + ListView.Columns[i].Caption + Chr(9);
  end;
  s := s + Chr(13);

  for i := 0 to ListView.Items.Count -1 do
  begin
    s := s + ListView.Items[i].Caption + Chr(9);
    for j := 0 to ListView.Items[i].SubItems.Count - 1 do
      if j < ListView.Columns.Count - 1 then
        if ListView.Columns[j+1].Caption <> '' then
          s := s + ListView.Items[i].SubItems[j] + Chr(9);
    s := s + Chr(13);
  end;
  Clipboard.SetTextBuf(PChar(s));
end;

procedure TSystemInfoForm.EconomiesCheckClick(Sender: TObject);
var margin: Integer;
begin
  FShowEconomies := not FShowEconomies;
//  margin := SecLabel.Top + 4;
//  if FShowEconomies then
//    InfoPanel2.Height := MiliLinksLabel1.Top + MiliLinksLabel1.Height + margin
//  else
//    InfoPanel2.Height := MiliLinksLabel1.Top - 4;
  UpdateView;
end;

procedure TSystemInfoForm.EditPictureMenuItemClick(Sender: TObject);
begin
  if SysImage.Picture.Width = 0 then Exit;
  ShellExecute(0,'edit',PChar(FCurrentSystem.ImagePath),nil,nil,SW_SHOWNORMAL);
end;

procedure TSystemInfoForm.FormCloseQuery(Sender: TObject;
  var CanClose: Boolean);
var res: TMsgDlgBtn;
begin
  CanClose := True;
  SystemSaveQuery;
end;

procedure TSystemInfoForm.SystemSaveQuery;
begin
  if FImageChanged or FDataChanged then
  begin
    self.BringToFront;
    if Vcl.Dialogs.MessageDlg('Save system data?',
      mtConfirmation, [mbYes, mbNo], 0, mbNo) = mrYes then
      SaveDataButtonClick(nil);
  end;
  FImageChanged := False;
  FDataChanged := False;
end;


procedure TSystemInfoForm.PastePictureMenuItemClick(Sender: TObject);
begin
  TryPasteImage;
end;

procedure TSystemInfoForm.SavePictureMenuItemClick(Sender: TObject);
begin
  SavePicture;
  if ColoniesForm.Visible then
    ColoniesForm.UpdateItems;
end;

procedure TSystemInfoForm.PopupMenu3Popup(Sender: TObject);
var mitem: TMenuItem;
    var i: Integer;
begin
  PopupMenu3.Items.Clear;
  for i := 0 to DataSrc.Commanders.Count - 1 do
  begin
    mitem := TMenuItem.Create(PopupMenu3);
    mitem.Caption := DataSrc.Commanders.ValueFromIndex[i];
    mitem.Hint := DataSrc.Commanders.ValueFromIndex[i];
    mitem.OnClick := ChangeArchitectMenuItemClick;
    PopupMenu3.Items.Add(mitem);
  end;
  if (FCurrentSystem.Population = 0) and (FCurrentSystem.Architect = '') then
  begin
    mitem := TMenuItem.Create(PopupMenu3);
    mitem.Caption := '(target)';
    mitem.Hint := '(target)';
    mitem.OnClick := ChangeArchitectMenuItemClick;
    PopupMenu3.Items.Add(mitem);
  end;
  mitem := TMenuItem.Create(PopupMenu3);
  mitem.Caption := '-';
  PopupMenu3.Items.Add(mitem);
  mitem := TMenuItem.Create(PopupMenu3);
  mitem.Caption := 'Other...';
  mitem.Hint := '?';
  mitem.OnClick := ChangeArchitectMenuItemClick;
  PopupMenu3.Items.Add(mitem);
  mitem := TMenuItem.Create(PopupMenu3);
  mitem.Caption := 'Clear';
  mitem.Hint := '';
  mitem.OnClick := ChangeArchitectMenuItemClick;
  PopupMenu3.Items.Add(mitem);
end;

procedure TSystemInfoForm.ChangeArchitectMenuItemClick(Sender: TObject);
var s: string;
begin
  s := TMenuItem(Sender).Hint;
  if s = '?' then
  begin
    s := Vcl.Dialogs.InputBox('Architect', 'Name', '');
    if s = '' then Exit;
  end;
  FCurrentSystem.ArchitectName := s;
  FCurrentSystem.UpdateSave;
end;

procedure TSystemInfoForm.ArchitectLabelClick(Sender: TObject);
var pt: TPoint;
begin
  pt.X := ArchitectLabel.Left;
  pt.Y := ArchitectLabel.Top + ArchitectLabel.Height;
  pt := Panel1.ClientToScreen(pt);
  PopupMenu3.Popup(pt.X,pt.Y);
end;

procedure TSystemInfoForm.PopupMenuPopup(Sender: TObject);
var picf: Boolean;
begin
  picf := SysImage.Picture.Width > 0;
  SavePictureMenuItem.Enabled := picf;
  EditPictureMenuItem.Enabled := picf;
  FullPictureMenuItem.Enabled := picf;
  //LabelsSubMenu.Visible := Opts.Flags['DevMode'];
  AddLabelsMenuItem.Checked := FLabelMode;
  UndoBodyLabelMenuItem.Enabled := FLabelMode;
//  ClearAllLabelsMenuItem.Enabled := FLabelMode;
end;

procedure TSystemInfoForm.TryPasteImage;
var
  bmp: TBitmap;
begin
  if FCurrentSystem = nil then Exit;
  bmp := TBitmap.Create;
  if Clipboard.HasFormat(CF_BITMAP) then
  begin
    bmp.Assign(Clipboard);
    SysImage.Picture.Assign(bmp);
    NoPictureLabel.Visible := False;
    NoLabelsLabel.Visible := FBodyLabelNr = 0;

    FImageChanged := True;
  end;
  bmp.Free;
end;

procedure SetChecked(box: TCheckBox; checkedf: Boolean);
var ev: TNotifyEvent;
begin
  ev := box.OnClick;
  box.OnClick := nil;
  box.Checked := checkedf;
  box.OnClick := ev;
end;

procedure TSystemInfoForm.SaveData;
var i: Integer;
    b: TSystemBody;
begin
  if not FDataChanged then Exit;
  FCurrentSystem.Comment := CommentEdit.Text;
  FCurrentSystem.CurrentGoals := GoalsEdit.Text;
  FCurrentSystem.Objectives := ObjectivesEdit.Text;
  FCurrentSystem.TaskGroup := TaskGroupEdit.Text;
  FCurrentSystem.AlterName := AlterNameEdit.Text;
  FCurrentSystem.Ignored := IgnoredCheck.Checked;

  for i := 0 to FCurrentSystem.Bodies.Count - 1 do
    with TSystemBody(FCurrentSystem.Bodies.Objects[i]) do
    begin
      LabelPos.X := 0;
      LabelPos.Y := 0;
    end;

  for i := 0 to FBodyLabels.Count - 1 do
  begin
    b := FCurrentSystem.BodyByName(TLabel(FBodyLabels[i]).Hint);
    if b <> nil then
    begin
      b.LabelPos.X := Scrollbox.HorzScrollBar.Position + TLabel(FBodyLabels[i]).Left;
      b.LabelPos.Y := Scrollbox.VertScrollBar.Position + TLabel(FBodyLabels[i]).Top;
    end;
  end;

  FCurrentSystem.Save;
  FDataChanged := False;
end;

procedure TSystemInfoForm.SaveDataButtonClick(Sender: TObject);
begin
  DataSrc.BeginUpdate;
  try
    SaveData;
    SavePicture;

    if FLabelMode then
      AddLabelsMenuItemClick(nil);
  finally
    DataSrc.EndUpdate;
  end;
end;

procedure TSystemInfoForm.SavePicture;
var png: TPngImage;
begin
  if FCurrentSystem = nil then Exit;
  if SysImage.Picture = nil then Exit;
  if SysImage.Picture.Width = 0 then Exit;
  if not FImageChanged then Exit;

  png := TPngImage.Create;
  png.Assign(SysImage.Picture.Bitmap);
  png.SaveToFile(FCurrentSystem.ImagePath);
  FImageChanged := False;
end;


procedure TSystemInfoForm.EDSMScanLabelClick(Sender: TObject);
begin
  FCurrentSystem.SystemScan_EDSM := '';
  FCurrentSystem.Save;
  UpdateView;
end;

procedure TSystemInfoForm.EDSMScanButtonClick(Sender: TObject);
begin
  if FCurrentSystem.NavBeaconScan then
    if Vcl.Dialogs.MessageDlg('This system already has Nav Beacon/FSS scan. Fetch data from EDSM?',
      mtConfirmation, [mbYes, mbNo], 0, mbNo) = mrNo then Exit;

  FCurrentSystem.UpdateBodies_EDSM;
  FCurrentSystem.Save;
  UpdateView;
end;

procedure TSystemInfoForm.FactionsLabelDblClick(Sender: TObject);
var s: string;
begin
  s := FCurrentSystem.Factions_full;
  if s <> '' then
    ShowMessage(s);
end;

procedure TSystemInfoForm.FilterEditChange(Sender: TObject);
begin
  UpdateView(false);
end;

procedure TSystemInfoForm.FormClose(Sender: TObject; var Action: TCloseAction);
begin
  if self <> SystemInfoForm then
  begin
    Action := caFree;
    DataSrc.RemoveListener(self);
  end;


  SaveWindowOpts(self,'System');
end;


procedure TSystemInfoForm.FormCreate(Sender: TObject);
begin
  Panel1.Color := clBlack;
  FStartPos.X := -1;
//  InfoPanel2.Height := 48;
  DataSrc.AddListener(self);
  ApplySettings;

  ApplyWindowOpts(self,'System');

  if Opts['Markets.AlphaBlend'] <> '' then
  begin
    AlphaBlendValue := StrToIntDef(Opts['Markets.AlphaBlend'],255);
    AlphaBlend := True;
  end;

  FBodyLabels := TList.Create;


  FSysActions := TSysActions.Create(self);
  FSysActions.OnSystemModified := SystemModified;
  ListView.PopupMenu := FSysActions.PopupMenu2;
  FSysActions.CopyAllMenuItem.Enabled := True;
  FSysActions.CopyAllMenuItem.OnClick := CopyAllMenuItemClick;

  FSystemMapDonor := TSystemMapForm.Create(self); //this could also be made into TFrame...
  FSystemMapDonor.OnLayoutChanged := SystemMapChange;
  FSystemMapDonor.PaintBox.Align := alNone;
  FSystemMapDonor.MoveControls(MapPanel);
  FSystemMapDonor.MenuPanel.BringToFront;
  FSystemMapDonor.PaintBox.OnClick := MapPaintBoxClick;
  FSystemMapDonor.PaintBox.OnDblClick := MapPaintBoxDblClick;

  MapScrollBox.Height := Height div 2;
  ScrollBox.Height := Height div 2;

  SetViewMode;
end;


procedure TSystemInfoForm.FormShow(Sender: TObject);
begin
  ReApplyWindowStyles(self);
  ApplyWindowOpts(self,'System',true);
end;

procedure TSystemInfoForm.Label12Click(Sender: TObject);
begin
  EconomiesCheck.Checked := not EconomiesCheck.Checked;
end;

procedure TSystemInfoForm.Label14Click(Sender: TObject);
begin
  ShowUpLinksCheck.Checked := not ShowUpLinksCheck.Checked;
end;

procedure TSystemInfoForm.Label16Click(Sender: TObject);
var b: TSystemBody;
begin
  if FSelectedObj = nil then Exit;
  if not (FSelectedObj is TSystemBody) then Exit;

  b := TSystemBody(FSelectedObj);
  b.OrbSlots := StrToInt(TLabel(Sender).Caption);
  OrbSlotsLabel.Caption := b.OrbSlots.toString;
  UpdateView;
  RestoreSelection;
  FDataChanged := True;
end;

procedure TSystemInfoForm.Label20Click(Sender: TObject);
begin
  FreeSlotsCheck.Checked := not FreeSlotsCheck.Checked;
end;

procedure TSystemInfoForm.Label22Click(Sender: TObject);
begin
  AlteredStatsCheck.Checked := not AlteredStatsCheck.Checked;
end;

procedure TSystemInfoForm.Label37Click(Sender: TObject);
var b: TSystemBody;
begin
  if FSelectedObj = nil then Exit;
  if not (FSelectedObj is TSystemBody) then Exit;

  b := TSystemBody(FSelectedObj);
  b.SurfSlots := StrToInt(TLabel(Sender).Caption);
  SurfSlotsLabel.Caption := b.SurfSlots.toString;
  UpdateView;
  RestoreSelection;
  FDataChanged := True;
end;

procedure TSystemInfoForm.ListViewClick(Sender: TObject);
var data: TObject;
begin
  if ListView.Selected = nil then Exit;
  if not StationInfoForm.Visible then Exit;

  data := TObject(ListView.Selected.Data);
  if data is TConstructionDepot then
  begin
    if TConstructionDepot(data).Simulated then Exit;
    StationInfoForm.SetStation(TBaseMarket(data));
  end;
end;

procedure TSystemInfoForm.ListViewCompare(Sender: TObject; Item1, Item2: TListItem;
  Data: Integer; var Compare: Integer);
var s1,s2,b1,b2: string;
    sItem1, sItem2: TListItem;

  function getBody(item: TListItem): string;
  begin
    if TObject(item.Data) is TSystemBody then
      Result := TSystemBody(item.Data).BodyName
    else
      Result := TBaseMarket(item.Data).Body;
  end;
begin
{
  Compare := 0;

  sItem1 := Item1;
  sItem2 := Item2;

  if BodiesCheck.Checked then
  begin
    if Item1.SubItems.Objects[0] <> nil then
      sItem1 := TListItem(Item1.SubItems.Objects[0]);
    if Item2.SubItems.Objects[0] <> nil then
      sItem2 := TListItem(Item2.SubItems.Objects[0]);
  end;

  b1 := getBody(sItem1);
  b2 := getBody(sItem2);
  if FSortColumn <= 0 then
  begin
    s1 := b1;
    s2 := b2;
  end
  else
  if FSortColumn <= 8 then
  begin
    s1 := sItem1.SubItems[FSortColumn-1] + b1;
    s2 := sItem2.SubItems[FSortColumn-1] + b2;
  end
  else
  begin
    s1 := sItem1.SubItems[FSortColumn-1].PadLeft(20) + b1;
    s2 := sItem2.SubItems[FSortColumn-1].PadLeft(20) + b2;
  end;

  Compare := CompareText(s1,s2);
  if not FSortAscending then Compare := -Compare;
  }
end;

procedure TSystemInfoForm.ListViewCustomDrawItem(Sender: TCustomListView;
  Item: TListItem; State: TCustomDrawState; var DefaultDraw: Boolean);
var r: TRect;
    i,x: Integer;
begin
  if (cdsSelected in State) or (cdsFocused in State) then
  begin
    Sender.Canvas.Brush.Color := clHighLight;
  end
  else
  begin
    Sender.Canvas.Brush.Color := ListView.Color;
    if Item.Index mod 2 = 0 then
      Sender.Canvas.Brush.Color := Sender.Canvas.Brush.Color - $202020;
  end;

  if (cdsSelected in State) or (cdsFocused in State) then
    Sender.Canvas.Font.Color := clWhite
  else
  if (TObject(Item.Data) is TBaseMarket) then
  begin
    if ListView.Font.Color = clBlack then
      Sender.Canvas.Font.Color := clNavy
    else
      Sender.Canvas.Font.Color := clSilver;
  end
  else
  if Item.SubItems[0].StartsWith('  ◌')  then
  begin
    if Pos('-',Item.SubItems[0]) > 0 then
      Sender.Canvas.Font.Color := $4040C0
    else
    if ListView.Font.Color = clBlack then
      Sender.Canvas.Font.Color := $404040
    else
      Sender.Canvas.Font.Color := clGray; //$40A040
  end
  else
  begin
    Sender.Canvas.Font.Color := ListView.Font.Color;
  end;

{
  r := Item.DisplayRect(drBounds);
  Sender.Canvas.FillRect(r);
  Sender.Canvas.TextOut(r.Left + 2, r.Top + 2, Item.Caption);

  for i := 0 to Item.SubItems.Count - 1 do
  begin
    ListView_GetSubItemRect(ListView.Handle,Item.Index,i+1,LVIR_BOUNDS,@r);
    case ListView.Columns[i+1].Alignment of
      taLeftJustify: x := r.Left + 4;
      taRightJustify: x := r.Right - Sender.Canvas.TextWidth(Item.SubItems[i]) - 2;
      taCenter: x := r.Left + (r.Width - Sender.Canvas.TextWidth(Item.SubItems[i])) div 2;
    end;
    Sender.Canvas.TextRect(r,x, r.Top + 2, Item.SubItems[i]);
  end;

  DefaultDraw := False;
}
end;

procedure TSystemInfoForm.ListViewDblClick(Sender: TObject);
var data: TObject;
begin
  if ListView.Selected = nil then Exit;
  data := TObject(ListView.Selected.Data);

  if FClickedColumn = 3 then
    if TryOpenMarket then Exit;

  if data is TConstructionDepot then
  begin
    if TConstructionDepot(data).Simulated then Exit;
    StationInfoForm.SetStation(TBaseMarket(data));
    StationInfoForm.RestoreAndShow;
  end;

  if data is TSystemBody then
  begin
    //if FClickedColumn = 4 then
    //  BodyCommentMenuItemClick(nil)
    //else
    begin
      BodyInfoForm.SetBody(TSystemBody(data));
      BodyInfoForm.RestoreAndShow;
    end;
  end;


  if data is TMarket then
    ShowMessage('Link this market to its construction, or choose Add Construction command to create one.');
  FClickedColumn := -1;
end;

procedure TSystemInfoForm.ListViewMouseDown(Sender: TObject;
  Button: TMouseButton; Shift: TShiftState; X, Y: Integer);
var
  l: TListItem;
  i: integer;
  w,xm: integer;
begin
  FClickedColumn := -1;
  w := 0;
  xm := x;
  xm := x + GetScrollPos(ListView.Handle,SB_HORZ);
  for i := 0 to ListView.Columns.Count -1  do
  begin
    w := w + ListView.Column[i].Width;
    if w >= xm then
    begin
      FClickedColumn := i;
      break;
    end;
  end;
end;

procedure TSystemInfoForm.ListViewSelectItem(Sender: TObject; Item: TListItem;
  Selected: Boolean);
begin
  if Selected then
    FSysActions.SelectedObj := TObject(Item.Data)
  else
    FSysActions.SelectedObj := nil;
end;

procedure TSystemInfoForm.SetViewMode;
begin
  if FShowPicture then
  begin
    ScrollBox.Visible := True;
    MapScrollBox.Visible := False;
    Splitter1.Top := ScrollBox.Top + 1;
//    InfoPanel2.Top := Splitter1.Top + 1;
  end else begin
    MapScrollBox.Visible := True;
    ScrollBox.Visible := False;
    Splitter1.Top := MapScrollBox.Top + 1;
//    InfoPanel2.Top := Splitter1.Top + 1;
  end;
end;

procedure TSystemInfoForm.ToggleViewButtonClick(Sender: TObject);
begin
  FShowPicture := not FShowPicture;
  if FShowPicture then
    ToggleViewButton.Caption := 'Map >'
  else
    ToggleViewButton.Caption := 'Picture >';
  SetViewMode;
  //changing Visible modifies z-order, so manipulate Top property to force z-order for alTop aligned controls
end;

function TSystemInfoForm.TryOpenMarket: Boolean;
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

function TSystemInfoForm.SelectedMarket: TMarket;
begin
  Result := nil;
  if ListView.Selected = nil then Exit;
  if TObject(ListView.Selected.Data) is TMarket then
    Result := TMarket(ListView.Selected.Data);
  if TObject(ListView.Selected.Data) is TConstructionDepot then
  if TConstructionDepot(ListView.Selected.Data).LinkedMarketID <> '' then
    Result := DataSrc.MarketFromID(TConstructionDepot(ListView.Selected.Data).LinkedMarketID);
end;

procedure TSystemInfoForm.HideSlotEditLabelClick(Sender: TObject);
begin
  BodySlotsPanel.Width := Label16.Left;
end;

procedure TSystemInfoForm.IgnoredCheckClick(Sender: TObject);
begin
  if not (GetKeyState(VK_SHIFT) < 0) then
  begin
    ShowMessage('Hold Shift to toggle this option.');
    SetChecked(TCheckBox(Sender),not TCheckBox(Sender).Checked);
    Exit;
  end;
  FDataChanged := True;
end;

procedure TSystemInfoForm.IgnoredLabelClick(Sender: TObject);
begin
  IgnoredCheck.Checked := not IgnoredCheck.Checked;
end;

procedure TSystemInfoForm.MapPaintBoxClick(Sender: TObject);
begin
  if FSystemMapDonor <> nil then
  begin
    FSelectedObj := FSystemMapDonor.SelectedObj;
    RestoreSelection;
  end;
end;

procedure TSystemInfoForm.SystemModified(Sender: TObject);
begin
  UpdateView;
end;

procedure TSystemInfoForm.MapPaintBoxDblClick(Sender: TObject);
var obj: TObject;
begin
  if FSystemMapDonor = nil then Exit;
  obj := FSystemMapDonor.SelectedObj;
  if obj = nil then Exit;
  if obj is TConstructionDepot then
  begin
    if TConstructionDepot(obj).Simulated then Exit;
    StationInfoForm.SetStation(TBaseMarket(obj));
    StationInfoForm.RestoreAndShow;
  end;

  if obj is TSystemBody then
  begin
    BodyInfoForm.SetBody(TSystemBody(obj));
    BodyInfoForm.RestoreAndShow;
  end;

  if obj is TConstrSlot then
  begin
    StationInfoForm.NewConstruction(FCurrentSystem,TConstrSlot(obj).Body.BodyName);
    StationInfoForm.Show;
  end;

end;

procedure TSystemInfoForm.MiliLinksLabel1DblClick(Sender: TObject);
begin
  ResetFilters;
  BeginFilterChange;
  try
    EconomiesCheck.Checked := True;
    FilterEdit.Text := '🔗' + LeftStr(TLabel(Sender).Caption,4);
  finally
    EndFilterChange;
    UpdateView;
  end;
end;

procedure TSystemInfoForm.OnEDDataUpdate;
begin
  if Visible then UpdateView;
end;

procedure TSystemInfoForm.OrbSlotsLabelClick(Sender: TObject);
begin
  BodySlotsPanel.Width := HideSlotEditLabel.Left + HideSlotEditLabel.Width + 2;
end;

procedure TSystemInfoForm.AddPictureLabels;
var i: Integer;
begin
  FBodyLabelNr := 0;
  for i := 0 to FCurrentSystem.Bodies.Count - 1 do
    with TSystemBody(FCurrentSystem.Bodies.Objects[i]) do
    if LabelPos.X > 0 then
    begin
      AddBodyLabel(LabelPos.X,LabelPos.Y,i);
      FBodyLabelNr := i + 1;
    end;
end;

procedure TSystemInfoForm.UpdateSystemMap;
begin
  if FSystemMapDonor <> nil then
    FSystemMapDonor.UpdateMap;
end;

procedure TSystemInfoForm.SystemMapChange(Sender: TObject);
begin
  if FSystemMapDonor <> nil then
  begin
    MapPanel.Width := FSystemMapDonor.PaintBox.Width;
    MapPanel.Height := FSystemMapDonor.PaintBox.Height;
  end;
end;

procedure TSystemInfoForm.ShowSystem(s: TStarSystem);
begin
  SetSystem(s);
  RestoreAndShow;
end;

procedure TSystemInfoForm.SetSystem(s: TStarSystem; const selObj: TObject = nil;
  const stationsOnly: Boolean = false);
var png: TPngImage;
    i: Integer;
begin
  if Visible and (FCurrentSystem <> nil) then
    SystemSaveQuery;


  FCurrentSystem := s;

  ListView.Items.Clear;
  ResetFilters;
  SysImage.Picture := nil;
  NoPictureLabel.Visible := s.Architect <> '';
  NoLabelsLabel.Visible := False;
  Scrollbox.HorzScrollBar.Position := 0;
  Scrollbox.VertScrollBar.Position := 0;
  MapScrollbox.HorzScrollBar.Position := 0;
  MapScrollbox.VertScrollBar.Position := 0;

  ListView.Scroll(0,0);
  FSelectedObj := nil;

  ClearBodyLabels;
  png := TPngImage.Create;
  try
    png.LoadFromFile(FCurrentSystem.ImagePath);
    SysImage.Picture.Assign(png);
    AddPictureLabels;
    NoPictureLabel.Visible := False;
    NoLabelsLabel.Visible := FBodyLabelNr = 0;
  except
  end;
  png.Free;

  FLabelMode := False;
  NextPictLabel.Visible := False;
  BodyInfoPanel.Visible := False;
  BodySlotsPanel.Width := Label16.Left;


  CommentEdit.Text := FCurrentSystem.Comment;
  GoalsEdit.Text := FCurrentSystem.CurrentGoals;
  ObjectivesEdit.Text := FCurrentSystem.Objectives;
  TaskGroupEdit.Text := FCurrentSystem.TaskGroup;
  AlterNameEdit.Text := FCurrentSystem.AlterName;
  SetChecked(IgnoredCheck,FCurrentSystem.Ignored);

  FDataChanged := False;
  FImageChanged := False;

  if stationsOnly then
  begin
    BeginFilterChange;
    try
      BodiesCheck.Checked := False;
    finally
      EndFilterChange;
    end;
  end;

  if FSystemMapDonor <> nil then
    FSystemMapDonor.SetSystem(FCurrentSystem);

  FSysActions.SetSystem(FCurrentSystem);

  UpdateView;
  if selObj <> nil then
  begin
    FSelectedObj := selObj;
    RestoreSelection;
  end;
end;

procedure TSystemInfoForm.ShowUpLinksCheckClick(Sender: TObject);
begin
  UpdateView;
end;

procedure TSystemInfoForm.SlotsLabelClick(Sender: TObject);
var sarr: TStringDynArray;
    s,orgs: string;
    i,orbTaken,surfTaken: Integer;
    ct: TConstructionType;
begin
  orbTaken := 0;
  surfTaken := 0;
  for i := 0 to DataSrc.Constructions.Count - 1 do
    with TConstructionDepot(DataSrc.Constructions.Objects[i]) do
      if not Cancelled and not Tentative then
      if not Planned and (StarSystem = FCurrentSystem.StarSystem) then
      begin
        ct := GetConstrType;
        if ct <> nil then
          if ct.IsOrbital then
            Inc(orbTaken)
          else
            Inc(surfTaken);
      end;


  orgs := IntToStr(Max(FCurrentSystem.OrbitalSlots - orbTaken,0)) + '/' +
    IntToStr(Max(FCurrentSystem.SurfaceSlots - surfTaken,0));
  s := Vcl.Dialogs.InputBox(FCurrentSystem.StarSystem, 'CURRENT FREE Orbital / Surface Slots', orgs);
  if s <> orgs then
  begin
    if s = '' then
    begin
      FCurrentSystem.OrbitalSlots := 0;
      FCurrentSystem.SurfaceSlots := 0;
    end
    else
    begin
      sarr := SplitString(s,'/');
      if High(sarr) <> 1 then
      begin
        ShowMessage('Invalid slots');
        Exit;
      end;
      FCurrentSystem.OrbitalSlots := StrToIntDef(sarr[0],0) + orbTaken;
      FCurrentSystem.SurfaceSlots := StrToIntDef(sarr[1],0) + surfTaken;
    end;
    FCurrentSystem.Save;
    UpdateView;
  end;
end;

procedure TSystemInfoForm.SolverMenuItemClick(Sender: TObject);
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

procedure TSystemInfoForm.StatsCheckClick(Sender: TObject);
begin
  FShowStats := not FShowStats;
  UpdateView;
end;

procedure TSystemInfoForm.BodyLabelClick(Sender: TObject);
var b: TSystemBody;
    s,bodyInfo: string;
    i,orbSlots,surfSlots: Integer;

    procedure addData(title,txt: string; const newLinef: Boolean = false);
    var s: string;
    begin
      if txt = '' then Exit;
      if txt = 'x' then
        s := title
      else
      begin
        if title <> '' then s := s + title + ': ';
        s := s + txt;
      end;
      bodyInfo := bodyInfo + s + '  ';
      if newLinef then
        bodyInfo := bodyInfo + Chr(13);
    end;

    procedure newLine;
    begin
      bodyInfo := bodyInfo + Chr(13);
    end;

begin
  if Sender = FSelBodyLabel then
  begin
    UnselectBodyLabel;
    Exit;
  end;

  if FSelBodyLabel <> nil then
  begin
    FSelBodyLabel.Color := clBlack;
    FSelBodyLabel.Font.Color := clSilver;
  end;

  FSelBodyLabel := TLabel(Sender);
  FSelBodyLabel.Color := clSilver;
  FSelBodyLabel.Font.Color := clBlack;

  if FLabelMode then Exit;

  b := FCurrentSystem.BodyByName(TLabel(Sender).Hint);
  if b <> nil then
  begin
    FSelectedObj := b;
    RestoreSelection;
  end;

  bodyInfo := '';
  addData('',b.BodyType,true);
  addData('',b.Comment,true);
  addData('Econ.',b.Economies_nice,true);
  if b.BiologicalSignals > 0 then s := s + 'Bio: ' + IntToStr(b.BiologicalSignals) + '; ';
  if b.GeologicalSignals > 0 then s := s + 'Geo: ' + IntToStr(b.GeologicalSignals) + '; ';
  if b.HumanSignals > 0 then s := s + 'Hum: ' + IntToStr(b.HumanSignals) + '; ';
  if b.OtherSignals > 0 then s := s + 'Oth: ' + IntToStr(b.OtherSignals) + '; ';
  addData('Signals',s,true);

  addData('Dist.',FloatToStrF(b.DistanceFromArrivalLS,ffFixed,7,1));
  if b.SurfaceGravity > 0 then
    addData('Gravity',FloatToStrF(b.SurfaceGravity,ffFixed,7,2));
  if b.IsMoon and (Abs(b.OrbitalInclination) > 0.1) then
    addData('Orb. Incl.',FloatToStrF(b.OrbitalInclination,ffFixed,7,1));
  newLine;

  addData('Volcanism',IfThen(b.Volcanism <> '','x',''));
  addData('Tidal Lock',IfThen(b.TidalLock,'x',''));
  addData('Terraform.',IfThen(b.Terraformable,'x',''));
  newLine;

  if FLabelMode then
    bodyInfo := bodyInfo + '(Click at new position to move this label)';
  bodyInfo := Trim(bodyInfo);
  BodyInfoLabel.Caption := bodyInfo;

  OrbSlotsLabel.Caption := b.OrbSlots.toString;
  SurfSlotsLabel.Caption := b.SurfSlots.toString;

  BodySlotsPanel.Top := BodyInfoLabel.Height + 2;

  orbSlots := b.OrbSlots;
  surfSlots := b.SurfSlots;

  if not b.IsRing then
  begin
    s := '';
    if b.OrbSlots + b.SurfSlots = 0  then
      s := '⯇click to edit slots' + Chr(13); //←
    for i := 0 to b.Constructions.Count - 1 do
    begin
      if TObject(b.Constructions[i]) is TConstructionDepot then
        with TConstructionDepot(b.Constructions[i]) do
        if not Cancelled then
        begin
          s := s + IfThen(Planned,'✏',
                   IfThen(Finished,'🚩',
                   IfThen(Tentative,'💭','🚧')));
          s := s + IfThen(IsOrbital,'⚪•','🏭');
          s := s + ' ' + CurStationName;
          if GetConstrType <> nil then
            s := s + ' (' + GetConstrType.StationType_abbrev + ')';
          s := s + Chr(13);

          if IsOrbital then
            Dec(orbSlots)
          else
            Dec(surfSlots);
        end;
    end;

    if (b.OrbSlots + b.SurfSlots) > 0  then
    if (orbSlots <> 0) or (surfSlots <> 0) then
      s := s + '( free: ' +
                    IfThen(orbSlots<>0,' ⚪• ' + orbSlots.toString + '  ','') +
                    IfThen(surfSlots<>0,' 🏭 ' + surfSlots.toString,'') + ' )';
    BodyStationsLabel.Caption := s;

    BodyStationsLabel.Top := BodyInfoLabel.Top + BodyInfoLabel.Height;
    BodySlotsPanel.Visible := True;
    BodySlotsPanel.Height := Max(
      BodyStationsLabel.Height,
      SurfSlotsLabel.Top + SurfSlotsLabel.Height);
  end
  else
  begin
    BodyStationsLabel.Caption := '(ring - check parent body)';
    BodyStationsLabel.Top := BodyInfoLabel.Top + BodyInfoLabel.Height;
    BodySlotsPanel.Visible := False;
    BodySlotsPanel.Height := 0;
  end;



  BodyInfoPanel.Left := TLabel(Sender).Left;
  BodyInfoPanel.Top := TLabel(Sender).Top + TLabel(Sender).Height + 2;
  BodyInfoPanel.Width := Max(
    BodyInfoLabel.Left + BodyInfoLabel.Width + 2, Max(
    BodyStationsLabel.Left + BodyStationsLabel.Width + 4,
    HideSlotEditLabel.Left + HideSlotEditLabel.Width + 2));
  BodyInfoPanel.Height := BodyInfoLabel.Height +
    Max(BodySlotsPanel.Height + 4,BodyStationsLabel.Height + 4);
  BodyInfoPanel.Visible := True;

  BodyInfoPanel.BringToFront;

end;

procedure TSystemInfoForm.SelectNearestBody;
var b: TSystemBody;
    lbl: TLabel;
    pt: TPoint;
    d,mind: Extended;
    i: Integer;
begin
  lbl := nil;
  pt := Mouse.CursorPos;
  pt := SysImage.ScreenToClient(pt);
  mind := 1000000;

  for i := 0 to FBodyLabels.Count - 1 do
  with TLabel(FBodyLabels[i]) do
  begin
    d := Sqrt(Sqr(Left-pt.X) + Sqr(Top-pt.Y));
    if d < mind then
    begin
      lbl := TLabel(FBodyLabels[i]);
      mind := d;
    end;
  end;
  if lbl = nil then Exit;


  b := FCurrentSystem.BodyByName(lbl.Hint);
  if b <> nil then
  begin
    FSelectedObj := b;
    RestoreSelection;
  end;
end;

procedure TSystemInfoForm.AddBodyLabel(x,y: Integer; bodyNr: Integer);
var lbl: TLabel;
    b: TSystemBody;
    s: string;
begin
  b := TSystemBody(FCurrentSystem.Bodies.Objects[bodyNr]);

  lbl := TLabel.Create(ScrollBox);
  lbl.Parent := ScrollBox;
  lbl.ParentFont := True;
  lbl.Font.Color := clSilver;
  lbl.Font.Size := Opts.Int['FontSize2'] - 1;
  lbl.Transparent := False;
  lbl.Color := $202020; //clBlack;
  lbl.Left := x;
  lbl.Top := y;
  lbl.Visible := True;
  lbl.Hint := b.BodyName;
  if lbl.Hint = '' then
    lbl.Caption := '( Primary )'
  else
    lbl.Caption := ' ' + lbl.Hint + ' ';

//test
{
  lbl.Caption := lbl.Caption + ' ' +
              IfThen(b.OrbSlots<>0,'⚪• ','') +
              IfThen(b.SurfSlots<>0,'🏭','');
}
  lbl.OnClick := BodyLabelClick;
  lbl.BringToFront;
  FBodyLabels.Add(lbl);
end;

procedure TSystemInfoForm.SysImageClick(Sender: TObject);
var pt: TPoint;
    lbl: TLabel;
begin

  if not FLabelMode then
  begin
    UnselectBodyLabel;
    Exit;
  end;

  pt := Mouse.CursorPos;
  pt := ScrollBox.ScreenToClient(pt);
  pt.X := (pt.X div 10) * 10;
  pt.Y := (pt.Y div 10) * 10;

  if GetKeyState(VK_SHIFT) < 0 then
  begin
    UndoBodyLabelMenuItemClick(nil);
    Exit;
  end;


  if FSelBodyLabel <> nil then
  begin
    FSelBodyLabel.Left := pt.X;
    FSelBodyLabel.Top := pt.Y;
    UnselectBodyLabel;
    FDataChanged := True;
    Exit;
  end;

  if FBodyLabelNr >= FCurrentSystem.Bodies.Count then Exit;

  AddBodyLabel(pt.X,pt.Y,FBodyLabelNr);
  FDataChanged := True;

  Inc(FBodyLabelNr);
  UpdateNextBodyLabel;

end;

procedure TSystemInfoForm.SysImageDblClick(Sender: TObject);
begin
  if FLabelMode then Exit;

  SystemPictForm.SetSystem(FCurrentSystem.StarSystem);
  SystemPictForm.Show;
end;

procedure TSystemInfoForm.SysImageMouseDown(Sender: TObject;
  Button: TMouseButton; Shift: TShiftState; X, Y: Integer);
begin
  FStartPos := Mouse.CursorPos;
  FScrollPos := TPoint.Create(Scrollbox.HorzScrollBar.Position,Scrollbox.VertScrollBar.Position);
  FMouseScroll := False;
end;

procedure TSystemInfoForm.SysImageMouseMove(Sender: TObject; Shift: TShiftState;
  X, Y: Integer);
var pt: TPoint;
begin
  if (ssLeft in Shift) and (FStartPos.X <> -1) then
  begin
    pt := Mouse.CursorPos;
    if (Abs(pt.X-FStartPos.X) > 5) or (Abs(pt.Y-FStartPos.Y) > 5) then
    begin
      Scrollbox.HorzScrollBar.Position := FScrollPos.X - (pt.X - FStartPos.X);
      Scrollbox.VertScrollBar.Position := FScrollPos.Y - (pt.Y - FStartPos.Y);
      FMouseScroll := True;
    end;
  end;
end;

procedure TSystemInfoForm.SysImageMouseUp(Sender: TObject; Button: TMouseButton;
  Shift: TShiftState; X, Y: Integer);
begin
  FStartPos.X := -1;
  if not FMouseScroll then
    SelectNearestBody;
  FMouseScroll := False;
end;

procedure TSystemInfoForm.SystemAddrLabelDblClick(Sender: TObject);
begin
  Clipboard.AsText := Copy(SystemAddrLabel.Caption,2,200);
end;

procedure TSystemInfoForm.SystemNameLabelClick(Sender: TObject);
begin
  Clipboard.AsText := SystemNameLabel.Caption;
  SplashForm.ShowInfo('System name copied...',1000);
end;

procedure TSystemInfoForm.UpdateView(const keepSel: Boolean = true);
var  i,i2: Integer;
     s,s2,comment: string;
     row: TStringList;
     cl: TList;
     b: TSystemBody;
     bm: TBaseMarket;
     cd: TConstructionDepot;
     m: TMarket;
     ct: TConstructionType;
     colMaxLen: array [0..100] of Integer;
     colMaxTxt: array [0..100] of string;
     filters,altstatsf: Boolean;
     fs: string;
     fsarr: TStringDynArray;

     orbFree,surfFree: Integer;
     curEco,calcEco: string;
     ei: TEconomy;
     eb: TSystemBody;
     orbSlots,surfSlots: Integer;

  procedure addRow(data: TObject);
  var i,ln,idx: Integer;
     item: TListItem;
  begin
    for i := 0 to row.Count - 1 do
    begin
      idx := Pos('|',row[i]);
      if idx > 0 then
        row[i] := Copy(row[i],1,idx-1);
      ln := Length(row[i]);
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

  procedure addSubItem(s: string; const addColCapf: Boolean = false);
  var curCol: Integer;
  begin
    if addColCapf and (s <> '') then
    begin
      curCol := row.Count;
      row.Add(s + '|' + ListView.Columns[curCol].Caption);
    end
    else
      row.Add(s);
  end;

   procedure dispStat(v0, v1, v2: Integer; lab: TLabel);
   var s: string;
   begin
     s := IntToStr(v0);
     if (v1 <> 0) or (v2 <> 0) then
     begin
       s := s + '  ' + '(';
       if v1 <> 0 then
       begin
         s := s + '' + IntToStr(v0+v1); //🚧
         if v2 <> 0 then s := s + '/';
       end;
       if v2 <> 0 then
         s := s + '' + IntToStr(v0+v1+v2); //✏
       s := s + ')';
     end;
     lab.Caption := s;
   end;

   procedure dispStat2(v0, v1, v2: Double; lab: TLabel);
   var s: string;
   begin
     s := FloatToStrF(v0,ffNumber,7,Ord(altstatsf),JSONFrmt);
     if (v1 <> 0) or (v2 <> 0) then
     begin
       s := s + '  ' + '(';
       if v1 <> 0 then
       begin
         s := s + '' + FloatToStrF(v0+v1,ffNumber,7,Ord(altstatsf),JSONFrmt); //🚧
         if v2 <> 0 then s := s + '/';
       end;
       if v2 <> 0 then
         s := s + '' + FloatToStrF(v0+v1+v2,ffNumber,7,Ord(altstatsf),JSONFrmt); //✏
       s := s + ')';
     end;
     lab.Caption := s;
   end;


   procedure dispLinks(ei: TEconomy);
   var lab: TLabel;
       s: string;
       i: Integer;
       wl: array [0..2] of Extended;
       etyp: string;
   begin
     etyp := LeftStr(cEconomyNames[ei],4);
     lab := TLabel(FindComponent(etyp + 'LinksLabel1'));
     if lab = nil then Exit;
     if lab.Tag = 0 then lab.Tag := lab.Color;
     lab.Color := lab.Tag;
     lab.Font.Color := clSilver;
     for i := 0 to 2 do
       wl[i] := FCurrentSystem.WeakLinks[i][ei];
     if wl[0]+wl[1]+wl[2] = 0 then
       lab.Font.Color := clDkGray;
     if wl[0] = 0 then
       s := '--'
     else
       s := FloatToStrF(wl[0],ffFixed,7,2,JSONFrmt);

     if (wl[1] <> 0) or (wl[2] <> 0) then
     begin
       if wl[0]+wl[1] = 0 then
         s := s + ' (--'
       else
         s := s + ' (' + FloatToStrF(wl[0]+wl[1],ffFixed,7,2,JSONFrmt);
       if wl[2] <> 0 then
         s := s + '/' + FloatToStrF(wl[0]+wl[1]+wl[2],ffFixed,7,2,JSONFrmt);
       s := s + ')';
     end;
     lab.Caption := etyp + ': ' + s;
   end;

  function CheckFilter(data: TObject): Boolean;
  var i,i2: Integer;
      negf: Boolean;
  begin
    Result := True;

    if not BodiesCheck.Checked then
      if TObject(data) is TSystemBody then Result := False;
    if not StationsCheck.Checked then
      if TObject(data) is TBaseMarket then Result := False;
    if Result then
      if TObject(data) is TConstructionDepot then
      with TConstructionDepot(data) do
      begin
        if Finished and not FinishedCheck.Checked then Result := False;
        if InProgress and not InProgressCheck.Checked then Result := False;
        if (Planned or Tentative) and not PlannedCheck.Checked then Result := False;
      end;

    if Result and (fs <> '') then
    begin
      for i2 := 0 to High(fsarr) do
        if fsarr[i2] <> '' then
        begin
          s := fsarr[i2];
          negf := false;
          if Copy(s,1,1) = '~' then
          begin
            negf := True;
            s := Copy(s,2,100);
          end;
          Result := negf;
          for i := 0 to row.Count - 1 do
          if Pos(s,LowerCase(row[i])) > 0 then
          begin
            Result := not negf;
            break;
          end;
          if not Result then break;
        end;
    end;
  end;

begin
  if FHoldUpdate then Exit;
  if FCurrentSystem = nil then Exit;

  if FSystemMapDonor <> nil then
    UpdateSystemMap;

  FCP2 := 0;
  FCP3 := 0;

  SaveSelection;

  for i := 0 to ListView.Columns.Count - 1 do
  begin
    colMaxLen[i] := Length(ListView.Columns[i].Caption);
    colMaxTxt[i] := ListView.Columns[i].Caption;
  end;

  fs := LowerCase(FilterEdit.Text);
  fsarr := SplitString(fs,'+');
  filters := (fs <> '') or not BodiesCheck.Checked;
  altstatsf := AlteredStatsCheck.Checked;

  ListView.Items.BeginUpdate;
  row := TStringList.Create;
  try
    FCurrentSystem.CalculateStats(altstatsf);
    cl := FCurrentSystem.Constructions;

    ListView.Items.Clear;

    SystemNameLabel.Caption := FCurrentSystem.StarSystem;
    s := FCurrentSystem.ArchitectName;
    if s = '' then
      s := '(click to assign)';
    ArchitectLabel.Caption := s;
    PopulationLabel.Caption := Format('%.0n', [double(FCurrentSystem.Population)]);
    FactionsLabel.Caption := FCurrentSystem.Factions;
    LastUpdateLabel.Caption :=
      Copy(FCurrentSystem.LastUpdate,1,10) + ' ' + Copy(FCurrentSystem.LastUpdate,12,8) + ' UTC';
    SystemAddrLabel.Caption := '#' + FCurrentSystem.SystemAddress;
    SecurityLabel.Caption := FCurrentSystem.SystemSecurity;
    EDSMScanLabel.Visible := FCurrentSystem.SystemScan_EDSM <> '';

    PrimaryLabel.Caption := '(select primary)';
    PrimaryLabel.Hint := FCurrentSystem.T23PortOrderHint;
    if FCurrentSystem.PrimaryPortId <> '' then
    begin
      PrimaryLabel.Caption := 'Next Port Cost: ' + '  ' +
        'T2: ' + FCurrentSystem.NextT2Cost.ToString + '   T3: ' + FCurrentSystem.NextT3Cost.ToString;
    end;

    dispStat(FCurrentSystem.Score[0], FCurrentSystem.Score[1], FCurrentSystem.Score[2], ScoreLabel);
    dispStat2(FCurrentSystem.SecLev[0], FCurrentSystem.SecLev[1], FCurrentSystem.SecLev[2], SecLabel);
    dispStat2(FCurrentSystem.DevLev[0], FCurrentSystem.DevLev[1], FCurrentSystem.DevLev[2], DevLabel);
    dispStat2(FCurrentSystem.TechLev[0], FCurrentSystem.TechLev[1], FCurrentSystem.TechLev[2], TechLabel);
    dispStat2(FCurrentSystem.WealthLev[0], FCurrentSystem.WealthLev[1], FCurrentSystem.WealthLev[2], WealthLabel);
    dispStat2(FCurrentSystem.LivLev[0], FCurrentSystem.LivLev[1], FCurrentSystem.LivLev[2], LivLabel);

    dispStat(FCurrentSystem.CP2[0], FCurrentSystem.CP2[1], FCurrentSystem.CP2[2], CP2Label);
    dispStat(FCurrentSystem.CP3[0], FCurrentSystem.CP3[1], FCurrentSystem.CP3[2], CP3Label);

    FCP2 := FCurrentSystem.CP2[0] + FCurrentSystem.CP2[1];
    FCP3 := FCurrentSystem.CP3[0] + FCurrentSystem.CP3[1];

    for ei := Low(ei) to High(ei) do
      dispLinks(ei);

    SlotsLabel.Caption := 'Slots •⚪-- 🏭--';
    if FCurrentSystem.OrbitalSlots + FCurrentSystem.SurfaceSlots > 0 then
    begin
      orbFree := FCurrentSystem.OrbitalSlots;
      surfFree := FCurrentSystem.SurfaceSlots;
      for i := 0 to 2 do
      begin
        orbFree := orbFree - FCurrentSystem.OrbSlotsTaken[i];
        surfFree := surfFree - FCurrentSystem.SurfSlotsTaken[i];
      end;
      SlotsLabel.Caption := 'Slots •⚪' + orbFree.ToString +  ' 🏭' + surfFree.ToString;
      SlotsLabel.Font.Color := clSilver;
      if (orbFree < 0) or (surfFree < 0) then
        SlotsLabel.Font.Color := clYellow;
    end;

    try
      ListView.Items.BeginUpdate;
      try
        for i := 0 to FCurrentSystem.Bodies.Count - 1 do
        begin
          b := TSystemBody(FCurrentSystem.Bodies.Objects[i]);

          s := b.BodyName;
          if b.IsMoon or b.IsRing then s := '  ' + s;
          if b.PrimaryLoc then s := s + ' ⚑';
          addCaption(s);
          addSubItem(b.BodyType);
          s := b.ReserveLevel;

          addSubItem(s);
          s := '';
          if FShowEconomies then
            s := b.Economies_nice;
          addSubItem(s);
          addSubItem(b.Comment); //features
          addSubItem(FloatToStrF(b.DistanceFromArrivalLS,ffFixed,7,1));
          addSubItem(IfThen(b.Landable,'Yes',''),true);
          addSubItem(b.Atmosphere,true);
          s := '';
          if b.BiologicalSignals > 0 then s := s + 'Bio: ' + IntToStr(b.BiologicalSignals) + '; ';
          if b.GeologicalSignals > 0 then s := s + 'Geo: ' + IntToStr(b.GeologicalSignals) + '; ';
          if b.HumanSignals > 0 then s := s + 'Hum: ' + IntToStr(b.HumanSignals) + '; ';
          if b.OtherSignals > 0 then s := s + 'Oth: ' + IntToStr(b.OtherSignals) + '; ';
          addSubItem(s,true);
          addSubItem(b.Volcanism,true);
          addSubItem(FloatToStrF(b.SurfaceGravity,ffFixed,7,2));
          addSubItem(IfThen(b.TidalLock,'Yes',''),true);
          addSubItem(IfThen(b.Terraformable,'Yes',''),true);

          s := '';
          if (b.OrbitalInclination > 0.1) or (b.OrbitalInclination < -0.1) then
            s := FloatToStrF(b.OrbitalInclination,ffFixed,7,1);
          addSubItem(s,true);

          addSubItem(FloatToStrF(b.Radius,ffFixed,7,1));
          addSubItem(FloatToStrF(b.RotationPeriod,ffFixed,7,2));
          addSubItem(FloatToStrF(b.OrbitalPeriod,ffFixed,7,2));
          addSubItem(FloatToStrF(b.AxialTilt,ffFixed,7,2));
          addSubItem(FloatToStrF(b.SemiMajorAxis,ffFixed,12,1));

          //not visible
          s := IfThen(b.HasRings,'Rings','') + ';' +
               IfThen(b.HasMoons,'Moons','') + ';' +
               IfThen(b.IsMoon,'Moon','') + ';';
          addSubItem(s);

          if CheckFilter(b) then
            addRow(b);

          if (b.orbSlots+b.SurfSlots>0) then
          begin
            orbSlots := b.OrbSlots;
            surfSlots := b.SurfSlots;
            for i2 := 0 to b.Constructions.Count - 1 do
            begin
              if TObject(b.Constructions[i2]) is TConstructionDepot then
                if TConstructionDepot(b.Constructions[i2]).IsOrbital then
                  Dec(orbSlots)
                else
                  Dec(surfSlots);
            end;
            if FreeSlotsCheck.Checked or (orbSlots < 0) or (surfSlots < 0) then
            if (orbSlots <> 0) or (surfSlots <> 0) then
            begin
              s := '';
              s := '  ' + b.BodyName;
              addCaption(s);
              addSubItem('  ◌ free:' +
                IfThen(orbSlots<>0,' ⚪• ' + orbSlots.toString + '  ','') +
                IfThen(surfSlots<>0,' 🏭 ' + surfSlots.toString,''));
              if not BodiesCheck.Checked then
              begin
                addSubItem(b.BodyType);
                s := '';
                if FShowEconomies then
                  s := b.Economies_nice;
                addSubItem(s);
              end;
              addRow(b);
            end;
          end;

          for i2 := 0 to b.Constructions.Count - 1 do
          begin
            bm := TBaseMarket(b.Constructions[i2]);

            //skip bodies from rings (not main star - it collects orphans)
            if (bm.Body <> b.BodyName) and not bm.IsOrphan then continue;

            ct := DataSrc.ConstructionTypes.TypeById[bm.ConstructionType];
            s := '';
            if filters then
              s := '  ' + bm.Body
            else
              if (bm.Body <> b.BodyName) and bm.IsOrphan then
                s := '? '+ bm.Body;
            if s <> '' then
              if b.IsMoon or b.IsRing then s := '  ' + s;
            addCaption(s);

            m := nil;
            cd := nil;
            if bm is TMarket then m := TMarket(bm);
            if bm is TConstructionDepot then
            begin
              cd := TConstructionDepot(bm);
              s := '  ';
              s := s + IfThen(cd.Planned,'✏',
                       IfThen(cd.Finished,'🚩',
                       IfThen(cd.Tentative,'💭','🚧')));
              s := s + IfThen(cd.IsOrbital,'⚪•','🏭');
              if bm.LinkedMarketId <> '' then
              begin
                m := DataSrc.MarketFromID(bm.LinkedMarketId);
                if m <> nil then
                begin
                  s := s + '🛒 ';
                  if bm.NameModified then
                    s := s + bm.StationName
                  else
                    s := s + m.StationName;
                end
                else
                  s := s + ' ' + bm.StationName;
              end
              else
                s := s + ' ' + bm.StationName;
              addSubItem(s);
            end
            else
            begin
              addSubItem('  🛒 '+ bm.StationName);
            end;
            s := '';
            comment := bm.GetComment;
            if ct <> nil then
              s := ct.StationType_full;
            if s = '' then
            begin
              s := comment;
              comment := '';
            end;
            addSubItem(s);

            curEco := '';
            calcEco := '';
            if m <> nil then curEco := m.Economies;

            s := curEco;
            if FShowEconomies then
            if (bm is TConstructionDepot) and (ct <> nil) then
            begin

              calcEco := bm.CalculatedEconomies;

              if curEco = '' then
              begin
                s := calcEco;
                calcEco := '';
              end;

              eb := b;
              if b.IsRing then eb := b.ParentBody;

              if (eb = nil) or (bm <> eb.OrbLinkHub) then
              begin
                s2 := DataSrc.EconomySets.GetLinkEconomies_nice(cd,b);
                if s2 <> '' then s := s + '(🔗' + s2 + ') ';

                if ShowUpLinksCheck.Checked then
                if not cd.LinkHub or ((eb <> nil) and (bm = eb.SurfLinkHub) and (eb.OrbLinkHub <> nil)) then
                begin
                  s2 := FormatEconomies(DataSrc.EconomySets.GetUpLinkEconomies(cd,b));
                  if s2 <> '' then s := s + '( ⬆ ' + s2 + ') ';
                end;
              end;
            end;
            addSubItem('  ' + s);

            s := '';
            s2 := '';
            if cd <> nil then s2 := cd.Faction_short;
            if m <> nil then s2 := m.Faction_short;
            if s2 <> '' then s := s + '👥' + s2 + ' ';

            s2 := '';
            if m <> nil then
              s2 := m.Services_short;
            if s2 <> '' then s := s + s2;
            if comment <> '' then s := s + comment + ' ' ;
            addSubItem(s);
            s := '';
            if bm.BuildOrder <> 0 then
              s := '#' + bm.BuildOrder.ToString;
            addSubItem(s);

            addSubItem('');
            if FShowStats then
            begin
              s := '';
              if ct <> nil then
                s := ct.RawStats_nice;
              addSubItem(s);
            end;


            if CheckFilter(bm) then
            begin
              addRow(bm);
              if (calcEco <> '') and not EconomiesMatch(calcEco,curEco) then
              begin
                addCaption('');
                addSubItem('');
                addSubItem('    --- calculated / planned economy:');
                addSubItem('  ' + calcEco);
                addRow(bm);
                calcEco := '';
              end;
              if cd <> nil then
                if not cd.CheckDependencies(cl) then
                begin
                  addCaption('');
                  addSubItem('');
                  addSubItem('    --- missing: ' + cd.GetConstrType.Requirements);
                  addRow(bm);
                end;
            end;
          end;
        end;
      finally
        ListView.Items.EndUpdate;
      end;
    except
    end;

    for i := 0 to ListView.Columns.Count - 1 do
      ListView.Column[i].Width := ListView.Canvas.TextWidth(colMaxTxt[i]) +
        15 + ListView.Font.Size div 6; //margins

  finally
    ListView.Items.EndUpdate;
     row.Free;
    if keepSel then
      RestoreSelection;
  end;
end;

procedure TSystemInfoForm.WealthLabelDblClick(Sender: TObject);
begin
  ResetFilters;
  BeginFilterChange;
  try
    StatsCheck.Checked := True;
    FilterEdit.Text := cStatNames[TSystemStat(TLabel(Sender).Tag)] + ' ';
  finally
    EndFilterChange;
    UpdateView;
  end;

end;

procedure TSystemInfoForm.AddLabelsMenuItemClick(Sender: TObject);
begin
  FLabelMode := not FLabelMode;
  NextPictLabel.Visible := FLabelMode;
  NoLabelsLabel.Visible := not FLabelMode and (FBodyLabelNr = 0);
  if FLabelMode then
    UpdateNextBodyLabel;
end;

procedure TSystemInfoForm.ApplySettings;
var clr: TColor;
begin
  ShowInTaskBar := Opts.Flags['ShowInTaskbar'];
  with Panel1 do
  begin
    clr := EDCDForm.TextColLabel.Font.Color;
    Font.Color := clr;
    SystemNameLabel.Font.Color := clr;
  end;

  with ListView do
  begin
    Font.Name := Opts['FontName2'];
    Font.Size := Opts.Int['FontSize2'];
    if not Opts.Flags['DarkMode'] then
    begin
      Color := clSilver;
      Font.Color := clBlack;
    end
    else
    begin
      clr := EDCDForm.TextColLabel.Font.Color;
      Color := $6B5E4F;
      Font.Color := clr;
    end;
  end;

  BodyInfoLabel.Font.Size := Opts.Int['FontSize2'] - 1;
  BodyStationsLabel.Font.Size := Opts.Int['FontSize2'] - 1;

  if Visible then UpdateView;
end;

procedure TSystemInfoForm.SaveSelection;
var r: TRect;
begin
  FListViewVScrollPos := 0;
  if ListView.TopItem <> nil then
  begin
    FListViewVScrollPos := GetScrollPos(ListView.Handle,SB_VERT);
    r := ListView.TopItem.DisplayRect(drBounds);
    FListViewVScrollPos := FListViewVScrollPos * r.Height;
  end;
  FSelectedObj := nil;
  if ListView.Selected <> nil then
  begin
    FSelectedObj := TObject(ListView.Selected.Data);
  end;
end;

procedure TSystemInfoForm.ReloadPictureMenuItemClick(Sender: TObject);
var png: TPngImage;
begin
  if SysImage.Picture.Width = 0 then Exit;
  png := TPngImage.Create;
  try
    png.LoadFromFile(FCurrentSystem.ImagePath);
    SysImage.Picture.Assign(png);
    FImageChanged := False;
  except
  end;
end;

procedure TSystemInfoForm.RestoreSelection;
var i: Integer;
begin
  ListView.Scroll(0,FListViewVScrollPos);
  for i := 0 to ListView.Items.Count - 1 do
  begin
    if TObject(ListView.Items[i].Data) = FSelectedObj  then
    begin
      ListView.Items[i].Selected := True;
      ListView.Items[i].Focused := True;
      ListView.ItemIndex := i;
      ListView.Items[i].MakeVisible(false);
      ListView.Items[Min(i+7,ListView.Items.Count - 1)].MakeVisible(false);
      break;
    end;
  end;
end;

end.

