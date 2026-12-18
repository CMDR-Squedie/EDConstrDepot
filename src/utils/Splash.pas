unit Splash;

interface

uses
  Winapi.Windows, Winapi.Messages, System.SysUtils, System.Variants, System.Classes, Vcl.Graphics,
  Vcl.Controls, Vcl.Forms, Vcl.Dialogs, Vcl.StdCtrls, Vcl.ExtCtrls;

type
  TSplashForm = class(TForm)
    InfoLabel: TLabel;
    HideTimer: TTimer;
    procedure FormCreate(Sender: TObject);
    procedure HideTimerTimer(Sender: TObject);
  private
    { Private declarations }
  public
    { Public declarations }
    InfoTag: string;
    procedure ShowInfo(s: string; timer: Integer);
    procedure UpdateDisplay;
  end;

var
  SplashForm: TSplashForm;

implementation

{$R *.dfm}

uses Main;


procedure TSplashForm.UpdateDisplay;
begin
  Update;
  Application.ProcessMessages;
end;

procedure TSplashForm.FormCreate(Sender: TObject);
begin
  InfoLabel.Font := EDCDForm.TextColLabel.Font;   //it's already changed from settings here
  self.Font := InfoLabel.Font;
end;

procedure TSplashForm.ShowInfo(s: string; timer: Integer);
begin
  InfoLabel.Caption := s;
  InfoLabel.Height := self.Canvas.TextHeight('Wq');
  InfoLabel.Width := self.Canvas.TextWidth(InfoLabel.Caption);
  self.Height := InfoLabel.Height + 4;
  self.Width := InfoLabel.Width + 12; //(InfoLabel.Width div 20) * 20 + 30;

  Show;
//  ShowWindow(self.Handle, SW_SHOWNOACTIVATE);
//  self.Visible := True;

  Update;
  HideTimer.Interval := timer;
  HideTimer.Enabled := timer <> 0;
end;

procedure TSplashForm.HideTimerTimer(Sender: TObject);
begin
  Hide;
  HideTimer.Enabled := False;
end;

end.
