unit Settings;

interface

uses Winapi.Windows, Winapi.Dwmapi, Winapi.UxTheme, System.SysUtils, System.Classes, System.IniFiles, Vcl.Forms;

type TSettings = class (THashedStringList)
  private
    FDefaults: THashedStringList;
    FFileName: string;
    procedure SetInt(const Name: string; v: Integer);
    function GetInt(const Name: string): Integer;
    procedure SetFlag(const Name: string; v: Boolean);
    function GetFlag(const Name: string): Boolean;
    procedure SetVal(const Name: string; v: string);
    function GetVal(const Name: string): string;
    procedure SetDefaults(const Name: string; v: string);
    function GetDefaults(const Name: string): string;
  public
    MaxIdleDockTime: Integer;
    DockToUndockTime: Integer;
    MaxColonyDist: Integer;
    property Int[const Name: string]: Integer read GetInt write SetInt;
    property Flags[const Name: string]: Boolean read GetFlag write SetFlag;
    property Val[const Name: string]: string read GetVal write SetVal; default;
//    property Defaults[const Name: string]: string read GetDefaults write SetDefaults;
    procedure Load;
    procedure Save;
    procedure GetUserSettings(sl: TStringList);
    constructor Create(fn: string);
end;

var Opts: TSettings;

procedure ApplyWindowOpts(form: TForm; tag: string; const erronlyf: Boolean = false);
procedure ReApplyWindowStyles(form: TForm);
procedure SaveWindowOpts(form: TForm; tag: string);

implementation

//these are app startup/cleanup only

procedure ApplyWindowOpts(form: TForm; tag: string; const erronlyf: Boolean = false);
begin
  if erronlyf then
    if form.Left <> -32000 then Exit;

  form.Width := StrToIntDef(Opts[tag + '.Width'],form.Width);
  form.Height := StrToIntDef(Opts[tag + '.Height'],form.Height);
  form.Left := StrToIntDef(Opts[tag + '.Left'],(Screen.Width - form.Width) div 2);
  form.Top := StrToIntDef(Opts[tag+ '.Top'],(Screen.Height - form.Height) div 2);
  if -form.Left > form.Width then form.Left := 0;
  if -form.Top > form.Height then form.Top := 0;

end;

//VCL recreates window handles often, this is volatile and needs to be repeated in OnShow
procedure ReApplyWindowStyles(form: TForm);
var
  UseDarkMode: BOOL;
begin
  if Opts.Flags['DarkMode'] then
  begin
//    SetWindowTheme(form.Handle, 'DarkMode_Explorer', nil);
    UseDarkMode := True;
    DwmSetWindowAttribute(form.Handle, DWMWA_USE_IMMERSIVE_DARK_MODE, @UseDarkMode, SizeOf(UseDarkMode));
  end;
end;

procedure SaveWindowOpts(form: TForm; tag: string);
begin
  if (form.WindowState = wsNormal) and (form.Left <> -32000) then
  begin
    Opts[tag + '.Left'] := IntToStr(form.Left);
    Opts[tag + '.Top'] := IntToStr(form.Top);
    Opts[tag + '.Height'] := IntToStr(form.Height);
    Opts[tag + '.Width'] := IntToStr(form.Width);
    Opts.Save;
  end;
end;

function TSettings.GetDefaults(const Name: string): string;
begin
  Result := FDefaults.Values[Name];
end;

procedure TSettings.SetDefaults(const Name: string; v: string);
begin
  FDefaults.Values[Name] := v;
end;

function TSettings.GetVal(const Name: string): string;
begin
  Result := Values[Name];
  if Result = '' then
    Result := FDefaults.Values[Name];
end;

procedure TSettings.SetVal(const Name: string; v: string);
begin
  Values[Name] := v;
end;

function TSettings.GetFlag(const Name: string): Boolean;
begin
  Result := GetVal(Name) > '0';
end;

procedure TSettings.SetFlag(const Name: string; v: Boolean);
begin
  Values[Name] := IntToStr(Ord(v));
end;

procedure TSettings.SetInt(const Name: string; v: Integer);
begin
  Values[Name] := IntToStr(v);
end;

function TSettings.GetInt(const Name: string): Integer;
begin
  Result := StrToIntDef(GetVal(Name),0);
end;

procedure TSettings.Load;
begin
  try LoadFromFile(FFileName, TEncoding.UTF8); except end;
  MaxIdleDockTime := Int['MaxIdleDockTime'];
  DockToUndockTime := Int['DockToUndockTime'];
  MaxColonyDist := Int['MaxColonyDist'];
  if Values['MarketsDarkMode'] <> '' then
  begin
    Values['DarkMode'] := Values['MarketsDarkMode'];
    Values['MarketsDarkMode'] := '';
  end;
end;

procedure TSettings.Save;
begin
  CopyFile(PChar(FFileName + '.bkp'),PChar(FFileName + '.bkp.old'),false);
  CopyFile(PChar(FFileName),PChar(FFileName + '.bkp'),false);
  try SaveToFile(FFileName); except end;
end;

procedure TSettings.GetUserSettings(sl: TStringList);
var i: Integer;
    s: string;
begin
  sl.Clear;
  for i := 0 to FDefaults.Count - 1 do
  begin
    s := FDefaults.Names[i];
    sl.Values[s] := GetVal(s);
  end;
end;

constructor TSettings.Create(fn: string);
begin
  FDefaults := THashedStringList.Create;

  FDefaults.Values['FontName'] := 'Bahnschrift SemiCondensed';
  FDefaults.Values['FontSize'] := '10';
  FDefaults.Values['FontName2'] := 'Bahnschrift SemiCondensed';
  FDefaults.Values['FontSize2'] := '10';
  FDefaults.Values['Color'] := 'FFA000';
  FDefaults.Values['ShowUnderCapacity'] := '1';
  FDefaults.Values['ShowProgress'] := '2';
  FDefaults.Values['ShowFlightsLeft'] := '2';
  FDefaults.Values['ShowDelTime'] := '1';
  FDefaults.Values['ShowDistance'] := '1';
  FDefaults.Values['ShowRecentMarket'] := '1';
  FDefaults.Values['ShowBestMarket'] := '1';
  FDefaults.Values['ShowNearMarkets'] := '0';
  FDefaults.Values['MaxMarketHops'] := '99';
  FDefaults.Values['SelectedMarket'] := 'auto';
  FDefaults.Values['ShowDividers'] := '1';
  FDefaults.Values['ShowIndicators'] := '2';
  FDefaults.Values['ShowStarSystem'] := '1';
  FDefaults.Values['IncludeSupply'] := '1';
  FDefaults.Values['ShowCloseBox'] := '0';
  FDefaults.Values['TransparentTitle'] := '0';
  FDefaults.Values['ScanMenuKey'] := '0';
  FDefaults.Values['AlwaysOnTop'] := '2';
  FDefaults.Values['Backdrop'] := '2';
  FDefaults.Values['AlphaBlend'] := '64';
  FDefaults.Values['AutoAlphaBlend'] := '1';
  FDefaults.Values['ClickThrough'] := '1';
  FDefaults.Values['AutoHeight'] := '1';
  FDefaults.Values['AutoWidth'] := '1';
  FDefaults.Values['AutoSort'] := '2';
  FDefaults.Values['IncludeFinished'] := '1';
  FDefaults.Values['KeepSelected'] := '1';
  FDefaults.Values['TrackMarkets'] := '1';
  FDefaults.Values['AutoSnapshots'] := '0';
  FDefaults.Values['DarkMode'] := '1';
  FDefaults.Values['HighlightGoals'] := '0';
  FDefaults.Values['FontGlow'] := '48';
  FDefaults.Values['MapProjX'] := 'X';
  FDefaults.Values['MapProjY'] := 'Z';
  FDefaults.Values['MapLanes'] := 'A';
  FDefaults.Values['FullMapDepth'] := '0';
  FDefaults.Values['CrossHair'] := '0';
  FDefaults.Values['ShowAlterNames'] := '1';
  FDefaults.Values['ShowSysPreview'] := '1';
  FDefaults.Values['ShowSysNames'] := '1';
  FDefaults.Values['ShowInTaskbar'] := '0';
  FDefaults.Values['WeekStartDay'] := '0';
  FDefaults.Values['DashboardRows'] := '3';
  FDefaults.Values['DashboardCols'] := '3';
  FDefaults.Values['ShowMiniChart'] := '1';
  FDefaults.Values['QuotaMode'] := '0';
  FDefaults.Values['DailyQuota'] := '20000';

//.ini file only
  FDefaults.Values['IndicatorsPadding'] := '1';
  FDefaults.Values['BaseWidthText'] := '00000';
  FDefaults.Values['AnyMarketAsDepot'] := '0'; //this enables using any market type as FC, future use
  FDefaults.Values['JournalStart'] := '2025-04-14';    //trailblazers journals start
  FDefaults.Values['JournalCopy'] := '1';    //keep and use local copy of journals
  FDefaults.Values['AllowMoreWindows'] := '0';
  FDefaults.Values['MaxIdleDockTime'] := '60';  //to eliminate AFK time when docked to depot, seconds
  FDefaults.Values['DockToUndockTime'] := '15'; //
  FDefaults.Values['MaxColonyDist'] := '0';  //Ly in any direction from Sol (cube), 0 - off
  FDefaults.Values['MinHistHaul'] := '15000';

  FDefaults.Values['CrossHairSize'] := '10';
  FDefaults.Values['CrossHairSymbol'] := '1';
  FDefaults.Values['CrossHairColor'] := 'C0C0C0';

  FFileName := fn;
  inherited Create;
end;

end.
