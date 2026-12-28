unit uq_tema;

{$mode ObjFPC}{$H+}

interface

uses
  Classes, SysUtils, DB, Forms, Controls, Graphics, Dialogs, ExtCtrls,
  StdCtrls, Buttons, DBGrids, JvNavigationPane, RxDBGrid,
  uq_types;

type

  { TFormTema }

  TFormTema = class(TForm)
    EdtCariTema: TEdit;
    gTema: TRxDBGrid;
    Image1: TImage;
    Panel1: TPanel;
    Panel2: TPanel;
    pnJudulTafsir5: TJvNavPanelHeader;
    spGoSurat: TSpeedButton;
    procedure EdtCariTemaChange(Sender: TObject);
    procedure FormShow(Sender: TObject);
    procedure gTemaCellClick(Column: TColumn);
    procedure gTemaDblClick(Sender: TObject);
    procedure spGoSuratClick(Sender: TObject);
  strict private
    FOnTemaSelected: TOnTemaSelectedEvent;
    FOnSwitchLeftTab: TOnSwitchLeftTabEvent;
    function GetActiveDataSet: TDataSet;
    class function BuildQuotedAyahCsv(const ARawCsv: string): string;
  public
    property OnTemaSelected: TOnTemaSelectedEvent read FOnTemaSelected write FOnTemaSelected;
    property OnSwitchLeftTab: TOnSwitchLeftTabEvent read FOnSwitchLeftTab write FOnSwitchLeftTab;
  end;

var
  FormTema: TFormTema;

implementation

{$R *.lfm}

{ TFormTema }

function TFormTema.GetActiveDataSet: TDataSet;
begin
  if (gTema.DataSource <> nil) then
    Result := gTema.DataSource.DataSet
  else
    Result := nil;
end;

class function TFormTema.BuildQuotedAyahCsv(const ARawCsv: string): string;
var
  Tokens: TStringList;
  SB: TStringBuilder;
  I: Integer;
  Item: string;
begin
  Result := '';
  if Trim(ARawCsv) = '' then
    Exit;

  Tokens := TStringList.Create;
  SB := TStringBuilder.Create;
  try
    Tokens.StrictDelimiter := True;
    Tokens.Delimiter := ',';
    Tokens.DelimitedText := ARawCsv;

    for I := 0 to Tokens.Count - 1 do
    begin
      Item := Trim(Tokens[I]);
      if Item = '' then
        Continue;
      if SB.Length > 0 then
        SB.Append(',');
      SB.Append(QuotedStr(Item));
    end;
    Result := SB.ToString;
  finally
    SB.Free;
    Tokens.Free;
  end;
end;

procedure TFormTema.FormShow(Sender: TObject);
var
  DS: TDataSet;
begin
  DS := GetActiveDataSet;
  if (DS <> nil) and (not DS.Active) then
    DS.Open;
end;

procedure TFormTema.EdtCariTemaChange(Sender: TObject);
var
  DS: TDataSet;
  Term: string;
begin
  DS := GetActiveDataSet;
  if (DS = nil) or (not DS.Active) then
    Exit;

  Term := Trim(EdtCariTema.Text);
  DS.Filtered := False;
  if Term <> '' then
  begin
    DS.Filter := 'tema LIKE ' + QuotedStr('*' + Term + '*');
    DS.Filtered := True;
  end;
end;

procedure TFormTema.gTemaCellClick(Column: TColumn);
var
  DS: TDataSet;
  AyahListSql, Tema: string;
begin
  DS := GetActiveDataSet;
  if (DS = nil) or (not DS.Active) or DS.IsEmpty then
    Exit;

  AyahListSql := BuildQuotedAyahCsv(DS.FieldByName('ayat').AsString);
  if AyahListSql = '' then
    Exit;

  Tema := DS.FieldByName('tema').AsString;
  if Assigned(FOnTemaSelected) then
    FOnTemaSelected(AyahListSql, Tema);
end;

procedure TFormTema.gTemaDblClick(Sender: TObject);
begin
  gTemaCellClick(nil);
end;

procedure TFormTema.spGoSuratClick(Sender: TObject);
begin
  if Assigned(FOnSwitchLeftTab) then
    FOnSwitchLeftTab(lttSurat);
end;

end.
