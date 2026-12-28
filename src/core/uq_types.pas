unit uq_types;

{$mode objfpc}{$H+}

interface

uses
  SysUtils;

type
  TContentSource = (
    csNone,
    csQuran,
    csHadith,
    csTafsir
  );

  THadithCollection = (
    hcSanadset,
    hcTsaqalayn
  );

  TLeftTabTarget = (
    lttTema,
    lttSurat
  );

  TAiTaskKind = (
    atkCreateArticle,
    atkTranslateHadith,
    atkTranslateTsaqalayn,
    atkTranslateTafsir,
    atkWordAnalysis,
    atkAyahInsight,
    atkMunajat
  );

  TInsightKind = (
    ikTajwid,
    ikLinguistik,
    ikBalaghah,
    ikEtimologi,
    ikTafsir,
    ikIntertekstual,
    ikSintesis,
    ikIsyari
  );

  TMunajatStyle = (
    msImamAli,
    msImamSajjad,
    msIbnuAthaillah
  );

  TQuizStats = record
    CorrectCount: Integer;
    WrongCount: Integer;
    Score: Integer;
    Progress: Integer;
  end;

  TAiTaskRequest = record
    RequestId: Int64;
    TaskKind: TAiTaskKind;
    Prompt: UTF8String;
    TargetAyahId: string;
    TargetRecordId: string;
    TargetHadithNo: string;
    TargetWord: UTF8String;
    TargetColumn: string;
    HadithCollection: THadithCollection;
    OutputHtmlFile: string;
  end;

  TAiTaskResult = record
    Request: TAiTaskRequest;
    Success: Boolean;
    Content: UTF8String;
    ErrorMessage: string;
  end;

  { Callback Events - AI Worker }
  TAiCompletedEvent = procedure(const AResult: TAiTaskResult) of object;

  { Callback Events - Child Forms }
  TOnSurahSelectedEvent = procedure(const ASurahId: string) of object;
  TOnTemaSelectedEvent = procedure(const AAyahIdListSql, ATema: string) of object;
  TOnSwitchLeftTabEvent = procedure(ATarget: TLeftTabTarget) of object;
  TOnWordSelectedEvent = procedure(const AWord: UTF8String) of object;
  TOnWordAnalyzeEvent = procedure(const AWord: UTF8String; const AAyahId: string) of object;
  TOnHtmlPreviewEvent = procedure(const AHtml: UTF8String) of object;
  TOnQuizStatsChangedEvent = procedure(const AStats: TQuizStats) of object;

function TryParseInsightKind(const ACaption: string; out AKind: TInsightKind): Boolean;
function InsightKindToColumn(const AKind: TInsightKind): string;
function TryParseMunajatStyle(const ACaption: string; out AStyle: TMunajatStyle): Boolean;
function MunajatStyleToColumn(const AStyle: TMunajatStyle): string;
function IsValidAnalysisColumn(const ACol: string): Boolean;
function StripMarkdownCodeFences(const AHtml: UTF8String): UTF8String;

implementation

uses
  StrUtils;

function TryParseInsightKind(const ACaption: string; out AKind: TInsightKind): Boolean;
var
  Key: string;
begin
  Result := True;
  Key := Trim(ACaption);
  if SameText(Key, 'Identifikasi Hukum Tajwid') then AKind := ikTajwid
  else if SameText(Key, 'Analisis Linguistik') then AKind := ikLinguistik
  else if SameText(Key, 'Analisis Balaghah') then AKind := ikBalaghah
  else if SameText(Key, 'Analisis Etimologi') then AKind := ikEtimologi
  else if SameText(Key, 'Penelusuran Tafsir') then AKind := ikTafsir
  else if SameText(Key, 'Korelasi Intertekstual') then AKind := ikIntertekstual
  else if SameText(Key, 'Sintesis Makna') then AKind := ikSintesis
  else if SameText(Key, 'Isyari dan Sufistik') then AKind := ikIsyari
  else
    Result := False;
end;

function InsightKindToColumn(const AKind: TInsightKind): string;
const
  COL_MAP: array[TInsightKind] of string = (
    'tajwid',
    'linguistik',
    'balaghah',
    'etimologi',
    'tafsir',
    'intertekstual',
    'sintesis',
    'isyari'
  );
begin
  Result := COL_MAP[AKind];
end;

function TryParseMunajatStyle(const ACaption: string; out AStyle: TMunajatStyle): Boolean;
var
  Key: string;
begin
  Result := True;
  Key := Trim(ACaption);
  if SameText(Key, 'Imam Ali Bin Abi Thalib') then AStyle := msImamAli
  else if SameText(Key, 'Imam Ali Zainal Abidin') then AStyle := msImamSajjad
  else if SameText(Key, 'Ibnu Athaillah') then AStyle := msIbnuAthaillah
  else
    Result := False;
end;

function MunajatStyleToColumn(const AStyle: TMunajatStyle): string;
const
  COL_MAP: array[TMunajatStyle] of string = (
    'ali',
    'sajjad',
    'athaillah'
  );
begin
  Result := COL_MAP[AStyle];
end;

function IsValidAnalysisColumn(const ACol: string): Boolean;
const
  VALID_COLS: array[0..10] of string = (
    'tajwid', 'linguistik', 'balaghah', 'etimologi', 'tafsir',
    'intertekstual', 'sintesis', 'isyari', 'ali', 'sajjad', 'athaillah'
  );
var
  S: string;
begin
  Result := False;
  for S in VALID_COLS do
    if SameText(S, ACol) then
      Exit(True);
end;

function StripMarkdownCodeFences(const AHtml: UTF8String): UTF8String;
begin
  Result := Trim(AHtml);
  if AnsiStartsText('```html', Result) then
    Delete(Result, 1, 7)
  else if AnsiStartsText('```', Result) then
    Delete(Result, 1, 3);

  Result := Trim(Result);
  if AnsiEndsText('```', Result) then
    Delete(Result, Length(Result) - 2, 3);

  Result := Trim(Result);
end;

end.
