unit udr_waiting;

{$mode ObjFPC}{$H+}

interface

uses
  Classes, SysUtils, Forms, Controls, Graphics, Dialogs, ExtCtrls, StdCtrls,
  Buttons, TplGaugeUnit;

type

  { TfrmWait }

  TfrmWait = class(TForm)
    AG: TplGauge;
    Image1: TImage;
    Label1: TLabel;
    Panel1: TPanel;
    spClose: TSpeedButton;
    Timer1: TTimer;
    procedure FormClose(Sender: TObject; var CloseAction: TCloseAction);
    procedure FormShow(Sender: TObject);
    procedure spCloseClick(Sender: TObject);
    procedure Timer1Timer(Sender: TObject);
  strict private
    FProgress: Integer;
    FElapsedTenths: Integer;
    FAllowClose: Boolean;
    FIsCancelling: Boolean;
    FOnCancelRequested: TNotifyEvent;
    procedure UpdateStatusCaption;
    procedure RequestCancel;
  public
    function CloseQuery: Boolean; override;
    procedure FinishAndClose;
    property OnCancelRequested: TNotifyEvent read FOnCancelRequested write FOnCancelRequested;
  end;

var
  frmWait: TfrmWait;

implementation

{$R *.lfm}

{ TfrmWait }

procedure TfrmWait.UpdateStatusCaption;
begin
  if FIsCancelling then
    Label1.Caption := 'Membatalkan proses...'
  else
    Label1.Caption := Format(
      'Mohon tunggu sebentar' + LineEnding +
      'Sedang memproses permintaan Anda... (%d dtk)',
      [FElapsedTenths div 10]
    );
end;

procedure TfrmWait.RequestCancel;
begin
  if FIsCancelling then
    Exit;

  FIsCancelling := True;
  FAllowClose := True;
  spClose.Enabled := False;
  Timer1.Enabled := False;
  UpdateStatusCaption;

  if Assigned(FOnCancelRequested) then
    FOnCancelRequested(Self);

  ModalResult := mrCancel;
end;

function TfrmWait.CloseQuery: Boolean;
begin
  Result := inherited CloseQuery;
  if Result and (not FAllowClose) then
    RequestCancel;
end;

procedure TfrmWait.FinishAndClose;
begin
  FAllowClose := True;
  Timer1.Enabled := False;
  if Visible then
    ModalResult := mrOk;
end;

procedure TfrmWait.FormShow(Sender: TObject);
begin
  FProgress := 0;
  FElapsedTenths := 0;
  FAllowClose := False;
  FIsCancelling := False;

  AG.Progress := 0;
  spClose.Enabled := True;
  UpdateStatusCaption;

  // Interval 100 ms agar animasi lebih halus dan counter detik akurat
  Timer1.Interval := 100;
  Timer1.Enabled := True;
end;

procedure TfrmWait.spCloseClick(Sender: TObject);
begin
  RequestCancel;
end;

procedure TfrmWait.Timer1Timer(Sender: TObject);
begin
  Inc(FElapsedTenths);
  FProgress := (FProgress + 2) mod 101;
  AG.Progress := FProgress;

  if (FElapsedTenths mod 10) = 0 then
    UpdateStatusCaption;
end;

procedure TfrmWait.FormClose(Sender: TObject; var CloseAction: TCloseAction);
begin
  Timer1.Enabled := False;
  AG.Progress := 0;
  FProgress := 0;
  FElapsedTenths := 0;
end;

end.