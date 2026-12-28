unit uq_disclaimer;

{$mode objfpc}{$H+}

interface

uses
  Classes, SysUtils, Forms, Controls, Graphics, Dialogs, ExtCtrls, StdCtrls,
  LCLIntf;

type

  { TFormDisclaimer }

  TFormDisclaimer = class(TForm)
    btKeluar: TButton;
    btLanjut: TButton;
    cbSetuju: TCheckBox;
    lbIntro: TLabel;
    lbIsi1: TLabel;
    lbIsi1Note: TLabel;
    lbIsi2: TLabel;
    lbIsi3: TLabel;
    lbJudul1: TLabel;
    lbJudul2: TLabel;
    lbJudul3: TLabel;
    lbLink1: TLabel;
    lbLink2: TLabel;
    lbLink3: TLabel;
    lbSubtitle: TLabel;
    lbTitle: TLabel;
    pnAccent: TPanel;
    pnBottom: TPanel;
    pnBottomLine: TPanel;
    pnCard: TPanel;
    pnCardBorder: TPanel;
    pnHeader: TPanel;
    pnLinks: TPanel;
    pnWarn: TPanel;
    pnWarnBorder: TPanel;
    sbContent: TScrollBox;
    procedure cbSetujuChange(Sender: TObject);
    procedure FormCreate(Sender: TObject);
    procedure lbLink1Click(Sender: TObject);
    procedure lbLink2Click(Sender: TObject);
    procedure lbLink3Click( Sender: TObject) ;
  public
    class function ExecuteDisclaimer(AOwner: TComponent): Boolean;
  end;

var
  FormDisclaimer: TFormDisclaimer;

implementation

{$R *.lfm}

const
  URL_QURAN_API   = 'https://github.com/fawazahmed0/quran-api';
  URL_QUL_TARTEEL = 'https://qul.tarteel.ai/';
  URL_THAQALAYN   = 'https://github.com/MohammedArab1/ThaqalaynAPI';

{ TFormDisclaimer }

procedure TFormDisclaimer.FormCreate(Sender: TObject);
begin
  lbLink1.Caption := '• ' + URL_QURAN_API;
  lbLink2.Caption := '• ' + URL_QUL_TARTEEL;
  lbLink1.Hint := 'Buka ' + URL_QURAN_API + ' di browser';
  lbLink2.Hint := 'Buka ' + URL_QUL_TARTEEL + ' di browser';
  cbSetuju.Checked := False;
  btLanjut.Enabled := False;
end;

procedure TFormDisclaimer.cbSetujuChange(Sender: TObject);
begin
  btLanjut.Enabled := cbSetuju.Checked;
end;

procedure TFormDisclaimer.lbLink1Click(Sender: TObject);
begin
  OpenURL(URL_QURAN_API);
end;

procedure TFormDisclaimer.lbLink2Click(Sender: TObject);
begin
  OpenURL(URL_QUL_TARTEEL);
end;

procedure TFormDisclaimer.lbLink3Click( Sender: TObject) ;
begin
  OpenURL(URL_THAQALAYN);
end;

class function TFormDisclaimer.ExecuteDisclaimer(AOwner: TComponent): Boolean;
var
  Dlg: TFormDisclaimer;
begin
  Dlg := TFormDisclaimer.Create(AOwner);
  try
    Result := (Dlg.ShowModal = mrOK);
  finally
    Dlg.Free;
  end;
end;

end.
