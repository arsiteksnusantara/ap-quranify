unit uq_surat;

{$mode ObjFPC}{$H+}

interface

uses
  Classes, SysUtils, DB, Forms, Controls, Graphics, Dialogs, ExtCtrls,
  StdCtrls, Buttons, DBGrids, JvNavigationPane, RxDBGrid,
  uq_types;

type

  { TFormSurat }

  TFormSurat = class(TForm)
    EdtCariSurat: TEdit;
    gSurat: TRxDBGrid;
    Image1: TImage;
    Panel1: TPanel;
    Panel2: TPanel;
    pnJudulTafsir5: TJvNavPanelHeader;
    spGoTema: TSpeedButton;
    procedure EdtCariSuratChange(Sender: TObject);
    procedure gSuratCellClick(Column: TColumn);
    procedure gSuratDblClick(Sender: TObject);
    procedure spGoTemaClick(Sender: TObject);
  strict private
    FOnSurahSelected: TOnSurahSelectedEvent;
    FOnSwitchLeftTab: TOnSwitchLeftTabEvent;
    function GetActiveDataSet: TDataSet;
  public
    property OnSurahSelected: TOnSurahSelectedEvent read FOnSurahSelected write FOnSurahSelected;
    property OnSwitchLeftTab: TOnSwitchLeftTabEvent read FOnSwitchLeftTab write FOnSwitchLeftTab;
  end;

var
  FormSurat: TFormSurat;

implementation

{$R *.lfm}

{ TFormSurat }

function TFormSurat.GetActiveDataSet: TDataSet;
begin
  if gSurat.DataSource <> nil then
    Result := gSurat.DataSource.DataSet
  else
    Result := nil;
end;

procedure TFormSurat.EdtCariSuratChange(Sender: TObject);
var
  DS: TDataSet;
  Term: string;
begin
  DS := GetActiveDataSet;
  if (DS = nil) or (not DS.Active) then
    Exit;

  Term := Trim(EdtCariSurat.Text);
  DS.Filtered := False;
  if Term <> '' then
  begin
    DS.Filter := 'name_Simple LIKE ' + QuotedStr('*' + Term + '*');
    DS.Filtered := True;
  end;
end;

procedure TFormSurat.gSuratCellClick(Column: TColumn);
var
  DS: TDataSet;
begin
  DS := GetActiveDataSet;
  if (DS = nil) or (not DS.Active) or DS.IsEmpty then
    Exit;

  if Assigned(FOnSurahSelected) then
    FOnSurahSelected(DS.FieldByName('id').AsString);
end;

procedure TFormSurat.gSuratDblClick(Sender: TObject);
begin
  gSuratCellClick(nil);
end;

procedure TFormSurat.spGoTemaClick(Sender: TObject);
begin
  if Assigned(FOnSwitchLeftTab) then
    FOnSwitchLeftTab(lttTema);
end;

end.
