unit ui_quiz;

{$mode ObjFPC}{$H+}

interface

uses
  Classes, SysUtils, DB, Math, StrUtils, LazUTF8,
  Forms, Controls, Graphics, Dialogs, ExtCtrls, StdCtrls, Buttons,
  ColorSpeedButton, ZDataset,
  uq_types;

type

  { TfrmQuiz }

  TfrmQuiz = class(TForm)
    btA: TColorSpeedButton;
    btB: TColorSpeedButton;
    btC: TColorSpeedButton;
    btD: TColorSpeedButton;
    btE: TColorSpeedButton;
    btF: TColorSpeedButton;
    DGetAcak: TZQuery;
    DGetAyat: TZQuery;
    DGetPeriksa: TZQuery;
    DGetItem: TZQuery;
    DSGetPeriksa: TDataSource;
    DSGetKata: TDataSource;
    DSGetAyat: TDataSource;
    DGetKata: TZQuery;
    Image1: TImage;
    lbJudul: TLabel;
    lbJawaban: TLabel;
    mmShowAyat: TMemo;
    pnl_Bawah: TPanel;
    Panel6: TPanel;
    spbBenar: TSpeedButton;
    spbSalah: TSpeedButton;
    procedure btAClick(Sender: TObject);
    procedure btStartClick(Sender: TObject);
    procedure DBMemo1Click(Sender: TObject);
    procedure DBText1Click(Sender: TObject);
    procedure FormShow(Sender: TObject);
    procedure Image1Click(Sender: TObject);
    procedure spbNextClick(Sender: TObject);
  strict private
    const
      CHOICE_COUNT = 6;
      MAX_PROGRESS = 100;
    var
      FCurrentWord: UTF8String;
      FCurrentAyah: UTF8String;
      FCorrectAnswer: UTF8String;
      FStats: TQuizStats;
      FCanAskNext: Boolean;
      FOnStatsChanged: TOnQuizStatsChangedEvent;

    function GetChoiceButtons: specialize TArray<TColorSpeedButton>;
    procedure EmitStatsChanged;
    procedure HideFeedback;
    procedure ApplyShuffledChoices(const ACorrect: UTF8String; ADistractors: TStrings);
    procedure CollectDistinctValues(AQuery: TZQuery; const AFieldName: string;
      const AExclude: UTF8String; ATarget: TStrings; AMaxNeeded: Integer);

    procedure LoadWordQuestion;
    procedure LoadAyahQuestion;
    procedure LoadSpotErrorQuestion;
  public
    property Stats: TQuizStats read FStats;
    property OnStatsChanged: TOnQuizStatsChangedEvent read FOnStatsChanged write FOnStatsChanged;

    procedure ResetQuiz;
    procedure AskNextQuestion;
  end;

var
  frmQuiz: TfrmQuiz;

implementation

{$R *.lfm}

{ TfrmQuiz }

function TfrmQuiz.GetChoiceButtons: specialize TArray<TColorSpeedButton>;
begin
  Result := [btA, btB, btC, btD, btE, btF];
end;

procedure TfrmQuiz.EmitStatsChanged;
begin
  FStats.Score := FStats.CorrectCount - FStats.WrongCount;
  if Assigned(FOnStatsChanged) then
    FOnStatsChanged(FStats);
end;

procedure TfrmQuiz.HideFeedback;
begin
  spbSalah.Visible := False;
  spbBenar.Visible := False;
  lbJawaban.Visible := False;
end;

procedure TfrmQuiz.ResetQuiz;
begin
  FStats := Default(TQuizStats);
  FCanAskNext := True;
  EmitStatsChanged;
  AskNextQuestion;
end;

procedure TfrmQuiz.FormShow(Sender: TObject);
begin
  ResetQuiz;
end;

procedure TfrmQuiz.ApplyShuffledChoices(const ACorrect: UTF8String;
  ADistractors: TStrings);
var
  Choices: TStringList;
  Buttons: specialize TArray<TColorSpeedButton>;
  I, J: Integer;
  Temp: string;
begin
  Choices := TStringList.Create;
  try
    Choices.Add(ACorrect);
    for I := 0 to ADistractors.Count - 1 do
    begin
      if Choices.Count >= CHOICE_COUNT then
        Break;
      if (Trim(ADistractors[I]) <> '') and (Choices.IndexOf(ADistractors[I]) < 0) then
        Choices.Add(ADistractors[I]);
    end;

    // Fisher-Yates shuffle — semua posisi 0..5 (btA..btF) berpeluang sama
    for I := Choices.Count - 1 downto 1 do
    begin
      J := Random(I + 1);
      Temp := Choices[I];
      Choices[I] := Choices[J];
      Choices[J] := Temp;
    end;

    Buttons := GetChoiceButtons;
    for I := 0 to High(Buttons) do
    begin
      if I < Choices.Count then
      begin
        Buttons[I].Caption := Choices[I];
        Buttons[I].Visible := True;
      end
      else
      begin
        Buttons[I].Caption := '';
        Buttons[I].Visible := False;
      end;
    end;
  finally
    Choices.Free;
  end;
end;

procedure TfrmQuiz.CollectDistinctValues(AQuery: TZQuery;
  const AFieldName: string; const AExclude: UTF8String; ATarget: TStrings;
  AMaxNeeded: Integer);
var
  Val: UTF8String;
begin
  AQuery.First;
  while (not AQuery.EOF) and (ATarget.Count < AMaxNeeded) do
  begin
    Val := Trim(AQuery.FieldByName(AFieldName).AsUTF8String);
    if (Val <> '') and (not SameText(Val, AExclude)) and (ATarget.IndexOf(Val) < 0) then
      ATarget.Add(Val);
    AQuery.Next;
  end;
end;

procedure TfrmQuiz.AskNextQuestion;
begin
  if not FCanAskNext then
    Exit;

  if FStats.Progress >= MAX_PROGRESS then
  begin
    FStats.Progress := 0;
    EmitStatsChanged;
  end;

  pnl_Bawah.Enabled := True;
  HideFeedback;

  // Ubah Random(2) menjadi Random(3) jika ingin mengaktifkan mode Spot-the-Error (LoadSpotErrorQuestion)
  case Random(2) of
    0: LoadWordQuestion;
    1: LoadAyahQuestion;
    2: LoadSpotErrorQuestion;
  end;

  FCanAskNext := False;
end;

procedure TfrmQuiz.LoadWordQuestion;
var
  PrefixAr: UTF8String;
  Distractors: TStringList;
begin
  Inc(FStats.Progress);
  DGetAyat.Close;

  mmShowAyat.Font.Size := 40;
  lbJudul.Caption := 'Terjemah dari kata berikut ini adalah?';

  DGetKata.Close;
  DGetKata.SQL.Text := 'SELECT arab, kata FROM quiz_kata ORDER BY RANDOM() LIMIT 1';
  DGetKata.Open;
  if DGetKata.IsEmpty then
    Exit;

  FCurrentWord := DGetKata.FieldByName('arab').AsUTF8String;
  FCorrectAnswer := Trim(DGetKata.FieldByName('kata').AsUTF8String);
  mmShowAyat.Text := FCurrentWord;

  Distractors := TStringList.Create;
  try
    // Tahap 1: Cari pengecoh dengan awalan huruf Arab serupa (UTF-8 safe)
    PrefixAr := UTF8LeftStr(FCurrentWord, 2);
    DGetAcak.Close;
    DGetAcak.SQL.Text :=
      'SELECT DISTINCT kata FROM quiz_kata ' +
      'WHERE arab LIKE :pref AND kata <> :ans ORDER BY RANDOM() LIMIT 10';
    DGetAcak.ParamByName('pref').AsUTF8String := PrefixAr + '%';
    DGetAcak.ParamByName('ans').AsUTF8String := FCorrectAnswer;
    DGetAcak.Open;
    CollectDistinctValues(DGetAcak, 'kata', FCorrectAnswer, Distractors, CHOICE_COUNT - 1);

    // Tahap 2: Fallback jika pengecoh kurang dari 5
    if Distractors.Count < CHOICE_COUNT - 1 then
    begin
      DGetAcak.Close;
      DGetAcak.SQL.Text :=
        'SELECT DISTINCT kata FROM quiz_kata ' +
        'WHERE kata <> :ans ORDER BY RANDOM() LIMIT 10';
      DGetAcak.ParamByName('ans').AsUTF8String := FCorrectAnswer;
      DGetAcak.Open;
      CollectDistinctValues(DGetAcak, 'kata', FCorrectAnswer, Distractors, CHOICE_COUNT - 1);
    end;

    ApplyShuffledChoices(FCorrectAnswer, Distractors);
  finally
    Distractors.Free;
  end;
end;

procedure TfrmQuiz.LoadAyahQuestion;
var
  SnippetAr: UTF8String;
  Distractors: TStringList;
begin
  Inc(FStats.Progress);
  DGetKata.Close;

  mmShowAyat.Font.Size := 20;
  lbJudul.Caption := 'Apakah nama surat dan nomor ayat dari ayat berikut ini?';

  DGetAyat.Close;
  DGetAyat.SQL.Text := 'SELECT ayat, jawaban FROM v_quiz_ayat ORDER BY RANDOM() LIMIT 1';
  DGetAyat.Open;
  if DGetAyat.IsEmpty then
    Exit;

  FCurrentAyah := DGetAyat.FieldByName('ayat').AsUTF8String;
  FCorrectAnswer := Trim(DGetAyat.FieldByName('jawaban').AsUTF8String);
  mmShowAyat.Text := FCurrentAyah;

  Distractors := TStringList.Create;
  try
    // Diperbaiki: memakai FCurrentAyah (sebelumnya keliru mengirim KATA) dan UTF8Copy
    SnippetAr := Trim(UTF8Copy(FCurrentAyah, 7, 4));
    if SnippetAr <> '' then
    begin
      DGetAcak.Close;
      DGetAcak.SQL.Text :=
        'SELECT DISTINCT jawaban FROM v_quiz_ayat ' +
        'WHERE ayat LIKE :snip AND jawaban <> :ans ORDER BY RANDOM() LIMIT 10';
      DGetAcak.ParamByName('snip').AsUTF8String := '%' + SnippetAr + '%';
      DGetAcak.ParamByName('ans').AsUTF8String := FCorrectAnswer;
      DGetAcak.Open;
      CollectDistinctValues(DGetAcak, 'jawaban', FCorrectAnswer, Distractors, CHOICE_COUNT - 1);
    end;

    if Distractors.Count < CHOICE_COUNT - 1 then
    begin
      DGetAcak.Close;
      DGetAcak.SQL.Text :=
        'SELECT DISTINCT jawaban FROM v_quiz_ayat ' +
        'WHERE jawaban <> :ans ORDER BY RANDOM() LIMIT 10';
      DGetAcak.ParamByName('ans').AsUTF8String := FCorrectAnswer;
      DGetAcak.Open;
      CollectDistinctValues(DGetAcak, 'jawaban', FCorrectAnswer, Distractors, CHOICE_COUNT - 1);
    end;

    ApplyShuffledChoices(FCorrectAnswer, Distractors);
  finally
    Distractors.Free;
  end;
end;

procedure TfrmQuiz.LoadSpotErrorQuestion;
var
  AyahId, AyahText, WordToReplace, FakeWord: UTF8String;
  WordsInAyah, Distractors: TStringList;
begin
  Inc(FStats.Progress);
  DGetKata.Close;

  mmShowAyat.Font.Size := 20;
  lbJudul.Caption := 'Tentukan kata yang salah (bukan bagian dari ayat) dalam ayat ini?';

  DGetPeriksa.Close;
  DGetPeriksa.SQL.Text :=
    'SELECT ayat, id_ayat FROM v_quiz_ayat WHERE length(ayat) > 50 ORDER BY RANDOM() LIMIT 1';
  DGetPeriksa.Open;
  if DGetPeriksa.IsEmpty then
    Exit;

  AyahText := DGetPeriksa.Fields[0].AsUTF8String;
  AyahId := DGetPeriksa.Fields[1].AsUTF8String;

  WordsInAyah := TStringList.Create;
  Distractors := TStringList.Create;
  try
    DGetKata.Close;
    DGetKata.SQL.Text := 'SELECT utsmani FROM terjemah_kata WHERE id_ayat = :id';
    DGetKata.ParamByName('id').AsUTF8String := AyahId;
    DGetKata.Open;
    while not DGetKata.EOF do
    begin
      if Trim(DGetKata.FieldByName('utsmani').AsUTF8String) <> '' then
        WordsInAyah.Add(DGetKata.FieldByName('utsmani').AsUTF8String);
      DGetKata.Next;
    end;

    if WordsInAyah.Count = 0 then
    begin
      LoadAyahQuestion;
      Exit;
    end;

    WordToReplace := WordsInAyah[Random(WordsInAyah.Count)];

    DGetItem.Close;
    DGetItem.SQL.Text := 'SELECT arab FROM quiz_kata WHERE arab <> :orig ORDER BY RANDOM() LIMIT 1';
    DGetItem.ParamByName('orig').AsUTF8String := WordToReplace;
    DGetItem.Open;
    if DGetItem.IsEmpty then
      Exit;

    FakeWord := Trim(DGetItem.FieldByName('arab').AsUTF8String);
    FCorrectAnswer := FakeWord;
    mmShowAyat.Text := StringReplace(AyahText, WordToReplace, FakeWord, []);

    DGetAcak.Close;
    DGetAcak.SQL.Text :=
      'SELECT DISTINCT arab FROM quiz_kata WHERE arab <> :ans ORDER BY RANDOM() LIMIT 10';
    DGetAcak.ParamByName('ans').AsUTF8String := FCorrectAnswer;
    DGetAcak.Open;
    CollectDistinctValues(DGetAcak, 'arab', FCorrectAnswer, Distractors, CHOICE_COUNT - 1);

    ApplyShuffledChoices(FCorrectAnswer, Distractors);
  finally
    Distractors.Free;
    WordsInAyah.Free;
  end;
end;

procedure TfrmQuiz.btAClick(Sender: TObject);
var
  Chosen: UTF8String;
begin
  if not (Sender is TColorSpeedButton) then
    Exit;

  FCanAskNext := True;
  Chosen := Trim(TColorSpeedButton(Sender).Caption);

  if SameText(Chosen, FCorrectAnswer) then
  begin
    lbJawaban.Caption := '';
    lbJawaban.Visible := False;
    spbSalah.Visible := False;
    spbBenar.Visible := True;
    Inc(FStats.CorrectCount);
  end
  else
  begin
    spbSalah.Visible := True;
    spbBenar.Visible := False;
    lbJawaban.Caption := 'Jawaban yang benar => ' + FCorrectAnswer;
    lbJawaban.Visible := True;
    Inc(FStats.WrongCount);
  end;

  EmitStatsChanged;
  pnl_Bawah.Enabled := False;
end;

procedure TfrmQuiz.btStartClick(Sender: TObject);
begin
  AskNextQuestion;
end;

procedure TfrmQuiz.DBMemo1Click(Sender: TObject);
begin
  AskNextQuestion;
end;

procedure TfrmQuiz.DBText1Click(Sender: TObject);
begin
  AskNextQuestion;
end;

procedure TfrmQuiz.Image1Click(Sender: TObject);
begin
  AskNextQuestion;
end;

procedure TfrmQuiz.spbNextClick(Sender: TObject);
begin
  AskNextQuestion;
end;

initialization
  Randomize;

end.

