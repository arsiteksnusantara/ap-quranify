unit uq_html_renderer;

{$mode objfpc}{$H+}

interface

uses
  Classes, SysUtils, DB, StrUtils, Contnrs;

type
  TQuranHtmlRenderer = class
  private
    FSupportDir: string;
    FCssCache: TStringList;
    function LoadCss(const ARelativeCssPath: string): UTF8String;
  public
    constructor Create(const ASupportDir: string);
    destructor Destroy; override;

    function RenderAyahList(ADataSet: TDataSet;
      const AHighlightWord: UTF8String = '';
      AHighlightTranslationOnly: Boolean = False): UTF8String;
    function RenderAyahDetail(ADataSet: TDataSet; const AAudioBaseUrl: string;
      const AJalalainHtml: UTF8String): UTF8String;
    function RenderTafsirArabic(const AText: UTF8String): UTF8String;
    function RenderTafsirTranslation(const AText: UTF8String): UTF8String;
    function RenderHadith(const AKitabTitle, AHadithNumber, ASanad,
      AMatn, ATranslate: UTF8String): UTF8String;
    function WrapJalalainStyle(const AJalalainBody: UTF8String): UTF8String;
  end;

implementation

uses
  uq_types;

constructor TQuranHtmlRenderer.Create(const ASupportDir: string);
begin
  inherited Create;
  FSupportDir := IncludeTrailingPathDelimiter(ASupportDir);
  FCssCache := TStringList.Create;
  FCssCache.NameValueSeparator := '=';
end;

destructor TQuranHtmlRenderer.Destroy;
begin
  FCssCache.Free;
  inherited Destroy;
end;

function TQuranHtmlRenderer.LoadCss(const ARelativeCssPath: string): UTF8String;
var
  FullPath: string;
  Idx: Integer;
  SL: TStringList;
begin
  Idx := FCssCache.IndexOfName(ARelativeCssPath);
  if Idx >= 0 then
    Exit(FCssCache.ValueFromIndex[Idx]);

  FullPath := FSupportDir + ARelativeCssPath;
  Result := '';
  if FileExists(FullPath) then
  begin
    SL := TStringList.Create;
    try
      SL.LoadFromFile(FullPath);
      Result := SL.Text;
      FCssCache.Values[ARelativeCssPath] := Result;
    finally
      SL.Free;
    end;
  end;
end;

function TQuranHtmlRenderer.RenderAyahList(ADataSet: TDataSet;
  const AHighlightWord: UTF8String; AHighlightTranslationOnly: Boolean): UTF8String;
var
  SB: TStringBuilder;
  IdAyat, NamaSurat, ArabText, TransText: UTF8String;
begin
  SB := TStringBuilder.Create(32768);
  try
    SB.Append(LoadCss('style' + PathDelim + 'ayat.css'));

    ADataSet.First;
    while not ADataSet.EOF do
    begin
      IdAyat := ADataSet.FieldByName('id_ayat').AsString;
      NamaSurat := ADataSet.FieldByName('name_simple').AsString;
      ArabText := ADataSet.FieldByName('text').AsUTF8String;
      TransText := ADataSet.FieldByName('terjemah').AsUTF8String;

      if AHighlightWord <> '' then
      begin
        if AHighlightTranslationOnly then
          TransText := AnsiReplaceText(TransText, AHighlightWord,
            '<span style="color:red;font-weight:bold;">' + AHighlightWord + '</span>')
        else
          ArabText := AnsiReplaceText(ArabText, AHighlightWord,
            '<span style="background-color:#FAFC83;">' + AHighlightWord + '</span>');
      end;

      SB.Append('<a style="text-decoration:none" href="https://ayat/').Append(IdAyat).Append('/Detil">')
        .Append('<div class="quran-container">').AppendLine
        .Append('  <div class="ayah-number">').Append(NamaSurat).Append(' (').Append(IdAyat).Append(')</div>').AppendLine
        .Append('  <div class="ayah">').Append(ArabText).Append('</div>').AppendLine
        .Append('  <div class="translation">').Append(TransText).Append('</div>').AppendLine
        .Append('</div></a>').AppendLine;

      ADataSet.Next;
    end;

    Result := SB.ToString;
  finally
    SB.Free;
  end;
end;

function TQuranHtmlRenderer.RenderAyahDetail(ADataSet: TDataSet;
  const AAudioBaseUrl: string; const AJalalainHtml: UTF8String): UTF8String;
var
  SB: TStringBuilder;
  IdAyat, NamaSurat, EveryAyat: string;
begin
  IdAyat := ADataSet.FieldByName('id_ayat').AsString;
  NamaSurat := ADataSet.FieldByName('name_simple').AsString;
  EveryAyat := ADataSet.FieldByName('everyayat').AsString;

  SB := TStringBuilder.Create(8192);
  try
    SB.Append(LoadCss('style' + PathDelim + 'ayat.css'))
      .Append('<div class="quran-container">').AppendLine
      .Append('  <div class="ayah-number">').Append(NamaSurat).Append(' (').Append(IdAyat).Append(')</div><br><br>').AppendLine
      .Append('  <div class="ayah">').Append(ADataSet.FieldByName('text').AsUTF8String).Append('</div>').AppendLine
      .Append('  <div class="translation">').Append(ADataSet.FieldByName('terjemah').AsUTF8String).Append('</div>').AppendLine
      .Append('  <div class="btn-group">').AppendLine
      .Append('    <a href="https://ayat/').Append(IdAyat).Append('/tafsir-luas"><span class="btn btn-tafsir-luas">Tafsir</span></a>')
      .Append('    <a href="https://ayat/').Append(IdAyat).Append('/audio"><span class="btn btn-audio" data-audio="')
      .Append(AAudioBaseUrl).Append(EveryAyat).Append('" style="cursor:pointer;color:blue;">Audio</span></a>')
      .Append('    <a href="https://ayat/').Append(IdAyat).Append('/Kata"><span class="btn btn-corpus">Kata</span></a>')
      .Append('    <a href="https://ayat/').Append(IdAyat).Append('/Insight"><span class="btn btn-morfologi">Insight</span></a>').AppendLine
      .Append('  </div><br></div>')
      .Append('<div class="tafsir-container"><b>Penjelasan (Metode Tahlili)</b><br><br>')
      .Append(ADataSet.FieldByName('isi').AsUTF8String).Append('</div>')
      .Append('<div class="tafsir-container"><b>Tafsir Jalalain</b><br><br>')
      .Append(AJalalainHtml).Append('</div>');

    Result := StripMarkdownCodeFences(SB.ToString);
  finally
    SB.Free;
  end;
end;

function TQuranHtmlRenderer.RenderTafsirArabic(const AText: UTF8String): UTF8String;
begin
  Result := LoadCss('style' + PathDelim + 'tafsir.css') +
    '<div style="text-align:right;font-size:20px">' + AText + '</div>';
end;

function TQuranHtmlRenderer.RenderTafsirTranslation(const AText: UTF8String): UTF8String;
begin
  Result := LoadCss('style' + PathDelim + 'tafsirindo.css') +
    '<div class="smooth-box">' + StripMarkdownCodeFences(AText) + '</div>';
end;

function TQuranHtmlRenderer.RenderHadith(const AKitabTitle, AHadithNumber,
  ASanad, AMatn, ATranslate: UTF8String): UTF8String;
var
  SB: TStringBuilder;
begin
  SB := TStringBuilder.Create(4096);
  try
    SB.Append(LoadCss('style' + PathDelim + 'hadist.css'))
      .Append('<div class="judul-arab">Kitab Hadits<br>').Append(AKitabTitle)
      .Append('<br>Hadits Nomor: ').Append(AHadithNumber).Append('</div>')
      .Append('<div class="teks-arab">');

    if Trim(ASanad) <> '' then
      SB.Append(ASanad).Append('<br>');

    SB.Append(AMatn).Append('</div>')
      .Append('<div class="judul-arab">Terjemahan Hadits</div>')
      .Append('<div class="teks-terjemahan">').Append(StripMarkdownCodeFences(ATranslate)).Append('</div>');

    Result := SB.ToString;
  finally
    SB.Free;
  end;
end;

function TQuranHtmlRenderer.WrapJalalainStyle(const AJalalainBody: UTF8String): UTF8String;
const
  JALALAIN_CSS =
    '<style>' +
    '.jalalain-wrap { line-height: 1.8; color: #333; }' +
    '.jalalain-wrap p.jv { text-align:center; font-weight:bold; font-style:italic; color:#7f8c8d; background:#eee; padding:5px; border-radius:4px; }' +
    '.jalalain-wrap .green { color:#2e7d32; font-weight:600; }' +
    '.jalalain-wrap .blue { color:#1565c0; font-weight:bold; }' +
    '.jalalain-wrap .brown { color:#795548; font-weight:bold; }' +
    '</style>';
begin
  Result := JALALAIN_CSS + '<div class="jalalain-wrap">' + AJalalainBody + '</div>';
end;

end.

