unit uq_dm;

{$mode objfpc}{$H+}

interface

uses
  Classes, SysUtils, DB, ZConnection, ZDataset,
  uq_types;

type
  TAyahMeta = record
    AyahId: string;
    SurahNumber: string;
    SurahName: string;
    AyahNumber: string;
    AyahText: UTF8String;
    Translation: UTF8String;
    Tahlili: UTF8String;
  end;

  THadithRecord = record
    Found: Boolean;
    RecordId: string;
    KitabTitle: UTF8String;
    HadithNumber: string;
    Sanad: UTF8String;
    Matn: UTF8String;
    Translation: UTF8String;
  end;

  { TDMQuranify }

  TDMQuranify = class(TDataModule)
    procedure DataModuleCreate(Sender: TObject);
    procedure DataModuleDestroy(Sender: TObject);
  strict private
    FSupportDir: string;

    // 4 Koneksi SQLite terkelola + caching path aktif
    FConnMain: TZConnection;
    FConnTafsir: TZConnection;
    FConnSanadset: TZConnection;
    FConnTsaqalayn: TZConnection;

    // Lookup Grids (Read-Only, hemat RAM)
    FQrySurat: TZReadOnlyQuery;
    FQryTema: TZReadOnlyQuery;
    FQryKitabTafsir: TZReadOnlyQuery;
    FQryKitabSanadset: TZReadOnlyQuery;
    FQryKitabTsaqalayn: TZReadOnlyQuery;

    // DataSources untuk binding ke TRxDBGrid di Form UI
    FDSSurat: TDataSource;
    FDSTema: TDataSource;
    FDSKitabTafsir: TDataSource;
    FDSKitabSanadset: TDataSource;
    FDSKitabTsaqalayn: TDataSource;

    // Query konten utama (Read-Only)
    FQryAyatList: TZReadOnlyQuery;
    FQryAyatDetail: TZReadOnlyQuery;
    FQryTafsir: TZReadOnlyQuery;
    FQryHadithItem: TZReadOnlyQuery;

    // Helper internal
    function CreateSqliteConnection(const AName: string): TZConnection;
    function CreateROQuery(AConn: TZConnection; const AName: string): TZReadOnlyQuery;
    function CreateDS(ADataSet: TDataSet; const AName: string): TDataSource;
    procedure ApplySqlitePragmas(AConn: TZConnection; AReadOnly: Boolean = False);
    procedure ConnectSqliteCached(AConn: TZConnection; const ARelativeDbPath: string;
      AReadOnly: Boolean = False);
    procedure ExecParamSql(AConn: TZConnection; const ASql: string;
      const AParams: array of string);
    procedure ApplyClientFilter(ADataSet: TDataSet; const AFieldName, ATerm: string);

  public
    // Inisialisasi & manajemen koneksi
    procedure Initialize(const ASupportDir: string);
    procedure EnsureMainConnected;
    procedure EnsureTafsirConnected(const AKitabFile: string);
    procedure EnsureHadithConnected(const ACollection: THadithCollection);
    procedure EnsureRecommendedIndexes;

    // Filter ringan untuk grid lookup (< 1.000 baris)
    procedure FilterSurat(const ATerm: string);
    procedure FilterTema(const ATerm: string);
    procedure FilterKitabTafsir(const ATerm: string);
    procedure FilterKitabHadith(const ACollection: THadithCollection; const ATerm: string);

    // Quran Readers
    function LoadAyatBySurah(const ASurahId: string; out ATotalAyat: Integer;
      out ASurahName, AFirstAyahId: string): TDataSet;
    function LoadAyatByDetailId(const AAyahId: string; out AMeta: TAyahMeta): TDataSet;
    function LoadAyatByIdListSql(const AQuotedIdCsv: string;
      out AFirstAyahId: string): TDataSet;
    function LoadAyatByArabicWord(const AWord: UTF8String;
      out AFirstAyahId: string): TDataSet;
    function SearchAyatByTranslation(const AKeyword: string;
      out AFirstAyahId: string; ALimit: Integer = 100): TDataSet;
    function GetSurahInfoHtml(const ASurahNumber: string): UTF8String;
    function GetCorpusHtml(const AAyahId: string): UTF8String;
    function GetJalalainRawHtml(const AAyahId: string): UTF8String;
    function GetAyahMeta(const AAyahId: string; out AMeta: TAyahMeta): Boolean;

    // Tafsir Readers
    function LoadTafsirForAyah(const AKitabFile, AAyahId: string;
      out AArabicText, ATranslateText: UTF8String): Boolean;

    // Hadith Readers (Lazy-Load: 1 baris per permintaan via LIMIT 1 OFFSET)
    function GetHadithCount(const ACollection: THadithCollection;
      const AKitabName: string): Integer;
    function FetchHadithByIndex(const ACollection: THadithCollection;
      const AKitabName: string; AOneBasedIndex: Integer): THadithRecord;

    // Analisis & Cache Readers
    function TryGetAyahAnalysis(const AColName, AAyahId: string;
      out AHtml: UTF8String): Boolean;
    function TryGetWordAnalysis(const AWord: UTF8String;
      out AHtml: UTF8String): Boolean;

    // Transactional Writers (1 fsync per operasi)
    procedure SaveWordAnalysis(const AWord, AHtml: UTF8String);
    procedure SaveAyahAnalysis(const AAyahId, AColName: string;
      const AHtml: UTF8String);
    procedure SaveTafsirTranslation(const AAyahId: string;
      const ATranslateHtml: UTF8String);
    procedure SaveHadithTranslation(const ACollection: THadithCollection;
      const ARecordId: string; const ATranslateHtml: UTF8String);

    // Properti akses untuk binding UI
    property SupportDir: string read FSupportDir;
    property ConnMain: TZConnection read FConnMain;
    property DSSurat: TDataSource read FDSSurat;
    property DSTema: TDataSource read FDSTema;
    property DSKitabTafsir: TDataSource read FDSKitabTafsir;
    property DSKitabSanadset: TDataSource read FDSKitabSanadset;
    property DSKitabTsaqalayn: TDataSource read FDSKitabTsaqalayn;

    property QrySurat: TZReadOnlyQuery read FQrySurat;
    property QryTema: TZReadOnlyQuery read FQryTema;
    property QryKitabTafsir: TZReadOnlyQuery read FQryKitabTafsir;
    property QryKitabSanadset: TZReadOnlyQuery read FQryKitabSanadset;
    property QryKitabTsaqalayn: TZReadOnlyQuery read FQryKitabTsaqalayn;
    property QryAyatList: TZReadOnlyQuery read FQryAyatList;
    property QryAyatDetail: TZReadOnlyQuery read FQryAyatDetail;
    property QryTafsir: TZReadOnlyQuery read FQryTafsir;
  end;

var
  DMQuranify: TDMQuranify;

implementation

uses
  ZCompatibility, ZDatasetUtils;

{$R *.lfm}

{ TDMQuranify Lifecycle }

function TDMQuranify.CreateSqliteConnection(const AName: string): TZConnection;
begin
  Result := TZConnection.Create(Self);
  Result.Name := AName;
  Result.Protocol := 'sqlite';
  Result.ControlsCodePage := cCP_UTF8;
  Result.AutoCommit := True;
  Result.Properties.Values['RawStringEncoding'] := 'DB_CP';
end;

function TDMQuranify.CreateROQuery(AConn: TZConnection;
  const AName: string): TZReadOnlyQuery;
begin
  Result := TZReadOnlyQuery.Create(Self);
  Result.Name := AName;
  Result.Connection := AConn;
end;

function TDMQuranify.CreateDS(ADataSet: TDataSet;
  const AName: string): TDataSource;
begin
  Result := TDataSource.Create(Self);
  Result.Name := AName;
  Result.DataSet := ADataSet;
end;

procedure TDMQuranify.DataModuleCreate(Sender: TObject);
begin
  FConnMain := CreateSqliteConnection('ConnMain');
  FConnTafsir := CreateSqliteConnection('ConnTafsir');
  FConnSanadset := CreateSqliteConnection('ConnSanadset');
  FConnTsaqalayn := CreateSqliteConnection('ConnTsaqalayn');

  FQrySurat := CreateROQuery(FConnMain, 'QrySurat');
  FQryTema := CreateROQuery(FConnMain, 'QryTema');
  FQryKitabTafsir := CreateROQuery(FConnMain, 'QryKitabTafsir');
  FQryKitabSanadset := CreateROQuery(FConnSanadset, 'QryKitabSanadset');
  FQryKitabTsaqalayn := CreateROQuery(FConnTsaqalayn, 'QryKitabTsaqalayn');

  FDSSurat := CreateDS(FQrySurat, 'DSSurat');
  FDSTema := CreateDS(FQryTema, 'DSTema');
  FDSKitabTafsir := CreateDS(FQryKitabTafsir, 'DSKitabTafsir');
  FDSKitabSanadset := CreateDS(FQryKitabSanadset, 'DSKitabSanadset');
  FDSKitabTsaqalayn := CreateDS(FQryKitabTsaqalayn, 'DSKitabTsaqalayn');

  FQryAyatList := CreateROQuery(FConnMain, 'QryAyatList');
  FQryAyatDetail := CreateROQuery(FConnMain, 'QryAyatDetail');
  FQryTafsir := CreateROQuery(FConnTafsir, 'QryTafsir');
  FQryHadithItem := CreateROQuery(FConnSanadset, 'QryHadithItem');
end;

procedure TDMQuranify.DataModuleDestroy(Sender: TObject);
begin
  if FConnTsaqalayn.Connected then FConnTsaqalayn.Disconnect;
  if FConnSanadset.Connected then FConnSanadset.Disconnect;
  if FConnTafsir.Connected then FConnTafsir.Disconnect;
  if FConnMain.Connected then FConnMain.Disconnect;
end;

{ SQLite Connection & PRAGMA Tuning }

procedure TDMQuranify.ApplySqlitePragmas(AConn: TZConnection; AReadOnly: Boolean);
begin
  // 64 MB page cache di RAM (nilai negatif = KB)
  AConn.ExecuteDirect('PRAGMA cache_size = -64000;');
  // Temporary tables & sorting di RAM
  AConn.ExecuteDirect('PRAGMA temp_store = MEMORY;');
  // Memory-Mapped I/O 256 MB untuk kecepatan baca setara RAM
  AConn.ExecuteDirect('PRAGMA mmap_size = 268435456;');

  if AReadOnly then
    AConn.ExecuteDirect('PRAGMA query_only = ON;')
  else
  begin
    // WAL: baca & tulis tidak saling blokir + synchronous NORMAL aman & cepat
    AConn.ExecuteDirect('PRAGMA journal_mode = WAL;');
    AConn.ExecuteDirect('PRAGMA synchronous = NORMAL;');
  end;
end;

procedure TDMQuranify.ConnectSqliteCached(AConn: TZConnection;
  const ARelativeDbPath: string; AReadOnly: Boolean);
var
  FullDbPath: string;
begin
  FullDbPath := FSupportDir + ARelativeDbPath;
  if not FileExists(FullDbPath) then
    raise Exception.CreateFmt('Database tidak ditemukan: %s', [FullDbPath]);

  // Connection cache: jangan reconnect bila DB yang sama sudah aktif
  if AConn.Connected and SameFileName(AConn.Database, FullDbPath) then
    Exit;

  if AConn.Connected then
    AConn.Disconnect;

  AConn.LibraryLocation := FSupportDir + 'SQLite3.dll';
  AConn.Database := FullDbPath;
  AConn.Connect;
  ApplySqlitePragmas(AConn, AReadOnly);
end;

procedure TDMQuranify.Initialize(const ASupportDir: string);
begin
  FSupportDir := IncludeTrailingPathDelimiter(ASupportDir);
  EnsureMainConnected;
end;

procedure TDMQuranify.EnsureMainConnected;
begin
  ConnectSqliteCached(FConnMain, 'data' + PathDelim + 'utsmani.db', False);

  if not FQrySurat.Active then
  begin
    FQrySurat.SQL.Text := 'SELECT * FROM v_surat';
    FQrySurat.Open;
  end;

  if not FQryTema.Active then
  begin
    FQryTema.SQL.Text := 'SELECT * FROM tema';
    FQryTema.Open;
  end;

  if not FQryKitabTafsir.Active then
  begin
    FQryKitabTafsir.SQL.Text := 'SELECT * FROM tafsir';
    FQryKitabTafsir.Open;
  end;
end;

procedure TDMQuranify.EnsureTafsirConnected(const AKitabFile: string);
begin
  ConnectSqliteCached(
    FConnTafsir,
    'data' + PathDelim + 'Tafsirs' + PathDelim + AKitabFile,
    False
  );
end;

procedure TDMQuranify.EnsureHadithConnected(const ACollection: THadithCollection);
begin
  if ACollection = hcSanadset then
  begin
    ConnectSqliteCached(
      FConnSanadset,
      'data' + PathDelim + 'hadists' + PathDelim + 'sanadset.db',
      False
    );
    if not FQryKitabSanadset.Active then
    begin
      FQryKitabSanadset.SQL.Text :=
        'SELECT indonesia FROM v_kitab_hadist ORDER BY indonesia ASC';
      FQryKitabSanadset.Open;
    end;
  end
  else
  begin
    ConnectSqliteCached(
      FConnTsaqalayn,
      'data' + PathDelim + 'hadists' + PathDelim + 'imamiyah.db',
      False
    );
    if not FQryKitabTsaqalayn.Active then
    begin
      FQryKitabTsaqalayn.SQL.Text :=
        'SELECT nama_kitab FROM kitab ORDER BY nama_kitab ASC';
      FQryKitabTsaqalayn.Open;
    end;
  end;
end;

procedure TDMQuranify.EnsureRecommendedIndexes;

  procedure TryExec(AConn: TZConnection; const ASql: string);
  begin
    if not AConn.Connected then Exit;
    try
      AConn.ExecuteDirect(ASql);
    except
      // Abaikan bila tabel fisik berbeda atau tidak ada
    end;
  end;

begin
  TryExec(FConnMain, 'CREATE INDEX IF NOT EXISTS idx_kata_idayat ON terjemah_kata(id_ayat);');
  TryExec(FConnMain, 'CREATE INDEX IF NOT EXISTS idx_kata_arab ON terjemah_kata(arab_harokat);');
  TryExec(FConnMain, 'CREATE INDEX IF NOT EXISTS idx_kata_basic ON terjemah_kata(basic);');
  TryExec(FConnMain, 'CREATE UNIQUE INDEX IF NOT EXISTS idx_analisis_ayat_id ON analisis_ayat(id_ayat);');
  TryExec(FConnMain, 'CREATE UNIQUE INDEX IF NOT EXISTS idx_analisis_kata ON analisis_kata(kata);');
  TryExec(FConnMain, 'CREATE INDEX IF NOT EXISTS idx_corpus_key ON corpus(ayah_key);');
  TryExec(FConnMain, 'CREATE INDEX IF NOT EXISTS idx_surah_info ON surah_infos(surah_number);');

  TryExec(FConnTsaqalayn, 'CREATE INDEX IF NOT EXISTS idx_tsaq_title ON thaqalayn(title, id);');
end;

{ Helper Filter & Parameterized Exec }

procedure TDMQuranify.ApplyClientFilter(ADataSet: TDataSet;
  const AFieldName, ATerm: string);
var
  Clean: string;
begin
  if not ADataSet.Active then
    Exit;

  Clean := Trim(ATerm);
  ADataSet.Filtered := False;
  if Clean <> '' then
  begin
    ADataSet.Filter := AFieldName + ' LIKE ' + QuotedStr('*' + Clean + '*');
    ADataSet.Filtered := True;
  end;
end;

procedure TDMQuranify.FilterSurat(const ATerm: string);
begin
  ApplyClientFilter(FQrySurat, 'nama_surat', ATerm);
end;

procedure TDMQuranify.FilterTema(const ATerm: string);
begin
  ApplyClientFilter(FQryTema, 'tema', ATerm);
end;

procedure TDMQuranify.FilterKitabTafsir(const ATerm: string);
begin
  ApplyClientFilter(FQryKitabTafsir, 'kitab', ATerm);
end;

procedure TDMQuranify.FilterKitabHadith(const ACollection: THadithCollection;
  const ATerm: string);
begin
  if ACollection = hcSanadset then
    ApplyClientFilter(FQryKitabSanadset, 'indonesia', ATerm)
  else
    ApplyClientFilter(FQryKitabTsaqalayn, 'nama_kitab', ATerm);
end;

procedure TDMQuranify.ExecParamSql(AConn: TZConnection; const ASql: string;
  const AParams: array of string);
var
  Q: TZQuery;
  I: Integer;
begin
  Q := TZQuery.Create(nil);
  try
    Q.Connection := AConn;
    Q.SQL.Text := ASql;
    for I := 0 to High(AParams) do
      Q.Params[I].AsString := AParams[I];
    Q.ExecSQL;
  finally
    Q.Free;
  end;
end;

{ Quran Readers }

function TDMQuranify.LoadAyatBySurah(const ASurahId: string;
  out ATotalAyat: Integer; out ASurahName, AFirstAyahId: string): TDataSet;
begin
  ATotalAyat := 0;
  ASurahName := '';
  AFirstAyahId := '';

  FQryAyatList.Close;
  FQryAyatList.SQL.Text :=
    'SELECT id_ayat, surah, ayah, name_simple, ja, text, terjemah ' +
    'FROM v_show_ayat WHERE surah = :surah';
  FQryAyatList.ParamByName('surah').AsString := ASurahId;
  FQryAyatList.Open;

  if not FQryAyatList.IsEmpty then
  begin
    ATotalAyat := FQryAyatList.FieldByName('ja').AsInteger;
    ASurahName := FQryAyatList.FieldByName('name_simple').AsString;
    AFirstAyahId := FQryAyatList.FieldByName('id_ayat').AsString;
  end;

  Result := FQryAyatList;
end;

function TDMQuranify.LoadAyatByDetailId(const AAyahId: string;
  out AMeta: TAyahMeta): TDataSet;
begin
  AMeta := Default(TAyahMeta);

  FQryAyatDetail.Close;
  FQryAyatDetail.SQL.Text :=
    'SELECT id_ayat, surah, ayah, name_simple, text, terjemah, everyayat, isi ' +
    'FROM v_show_ayat_detil WHERE id_ayat = :id';
  FQryAyatDetail.ParamByName('id').AsString := AAyahId;
  FQryAyatDetail.Open;

  if not FQryAyatDetail.IsEmpty then
  begin
    AMeta.AyahId := FQryAyatDetail.FieldByName('id_ayat').AsString;
    AMeta.SurahNumber := FQryAyatDetail.FieldByName('surah').AsString;
    AMeta.SurahName := FQryAyatDetail.FieldByName('name_simple').AsString;
    AMeta.AyahNumber := FQryAyatDetail.FieldByName('ayah').AsString;
    AMeta.AyahText := FQryAyatDetail.FieldByName('text').AsUTF8String;
    AMeta.Translation := FQryAyatDetail.FieldByName('terjemah').AsUTF8String;
    AMeta.Tahlili := FQryAyatDetail.FieldByName('isi').AsUTF8String;
  end;

  Result := FQryAyatDetail;
end;

function TDMQuranify.LoadAyatByIdListSql(const AQuotedIdCsv: string;
  out AFirstAyahId: string): TDataSet;
begin
  AFirstAyahId := '';
  FQryAyatList.Close;
  FQryAyatList.SQL.Text :=
    'SELECT id_ayat, surah, ayah, name_simple, ja, text, terjemah ' +
    'FROM v_show_ayat WHERE id_ayat IN (' + AQuotedIdCsv + ')';
  FQryAyatList.Open;

  if not FQryAyatList.IsEmpty then
    AFirstAyahId := FQryAyatList.FieldByName('id_ayat').AsString;

  Result := FQryAyatList;
end;

function TDMQuranify.LoadAyatByArabicWord(const AWord: UTF8String;
  out AFirstAyahId: string): TDataSet;
begin
  AFirstAyahId := '';
  FQryAyatList.Close;
  FQryAyatList.SQL.Text :=
    'SELECT id_ayat, surah, ayah, name_simple, ja, text, terjemah ' +
    'FROM v_show_ayat WHERE id_ayat IN ' +
    '(SELECT id_ayat FROM terjemah_kata WHERE arab_harokat = :kata)';
  FQryAyatList.ParamByName('kata').AsString := AWord;
  FQryAyatList.Open;

  if not FQryAyatList.IsEmpty then
    AFirstAyahId := FQryAyatList.FieldByName('id_ayat').AsString;

  Result := FQryAyatList;
end;

function TDMQuranify.SearchAyatByTranslation(const AKeyword: string;
  out AFirstAyahId: string; ALimit: Integer): TDataSet;
begin
  AFirstAyahId := '';
  FQryAyatList.Close;
  // Memakai v_show_ayat (lebih ringan daripada v_show_ayat_detil yang ikut menarik tahlili)
  FQryAyatList.SQL.Text :=
    'SELECT id_ayat, surah, ayah, name_simple, ja, text, terjemah ' +
    'FROM v_show_ayat WHERE terjemah LIKE :pattern LIMIT :lim';
  FQryAyatList.ParamByName('pattern').AsString := '%' + AKeyword + '%';
  FQryAyatList.ParamByName('lim').AsInteger := ALimit;
  FQryAyatList.Open;

  if not FQryAyatList.IsEmpty then
    AFirstAyahId := FQryAyatList.FieldByName('id_ayat').AsString;

  Result := FQryAyatList;
end;

function TDMQuranify.GetSurahInfoHtml(const ASurahNumber: string): UTF8String;
var
  Q: TZReadOnlyQuery;
begin
  Result := '';
  Q := TZReadOnlyQuery.Create(nil);
  try
    Q.Connection := FConnMain;
    Q.SQL.Text := 'SELECT informasi FROM surah_infos WHERE surah_number = :num LIMIT 1';
    Q.ParamByName('num').AsString := ASurahNumber;
    Q.Open;
    if not Q.IsEmpty then
      Result := Q.Fields[0].AsUTF8String;
  finally
    Q.Free;
  end;
end;

function TDMQuranify.GetCorpusHtml(const AAyahId: string): UTF8String;
var
  Q: TZReadOnlyQuery;
begin
  Result := '';
  Q := TZReadOnlyQuery.Create(nil);
  try
    Q.Connection := FConnMain;
    Q.SQL.Text := 'SELECT text FROM corpus WHERE ayah_key = :key LIMIT 1';
    Q.ParamByName('key').AsString := AAyahId;
    Q.Open;
    if not Q.IsEmpty then
      Result := Q.Fields[0].AsUTF8String;
  finally
    Q.Free;
  end;
end;

function TDMQuranify.GetJalalainRawHtml(const AAyahId: string): UTF8String;
var
  Q: TZReadOnlyQuery;
begin
  Result := '';
  Q := TZReadOnlyQuery.Create(nil);
  try
    Q.Connection := FConnMain;
    Q.SQL.Text := 'SELECT text FROM id_jalalain WHERE ayah_keys2 LIKE :key LIMIT 1';
    Q.ParamByName('key').AsString := '%-' + AAyahId + '-%';
    Q.Open;
    if not Q.IsEmpty then
      Result := Q.Fields[0].AsUTF8String;
  finally
    Q.Free;
  end;
end;

function TDMQuranify.GetAyahMeta(const AAyahId: string;
  out AMeta: TAyahMeta): Boolean;
var
  Q: TZReadOnlyQuery;
begin
  Result := False;
  AMeta := Default(TAyahMeta);
  Q := TZReadOnlyQuery.Create(nil);
  try
    Q.Connection := FConnMain;
    Q.SQL.Text :=
      'SELECT id_ayat, surah, ayah, name_simple, text, terjemah ' +
      'FROM v_show_ayat WHERE id_ayat = :id LIMIT 1';
    Q.ParamByName('id').AsString := AAyahId;
    Q.Open;
    if not Q.IsEmpty then
    begin
      AMeta.AyahId := Q.FieldByName('id_ayat').AsString;
      AMeta.SurahNumber := Q.FieldByName('surah').AsString;
      AMeta.SurahName := Q.FieldByName('name_simple').AsString;
      AMeta.AyahNumber := Q.FieldByName('ayah').AsString;
      AMeta.AyahText := Q.FieldByName('text').AsUTF8String;
      AMeta.Translation := Q.FieldByName('terjemah').AsUTF8String;
      Result := True;
    end;
  finally
    Q.Free;
  end;
end;

{ Tafsir Readers }

function TDMQuranify.LoadTafsirForAyah(const AKitabFile, AAyahId: string;
  out AArabicText, ATranslateText: UTF8String): Boolean;
begin
  Result := False;
  AArabicText := '';
  ATranslateText := '';

  EnsureTafsirConnected(AKitabFile);

  FQryTafsir.Close;
  FQryTafsir.SQL.Text :=
    'SELECT text, translate FROM tafsir WHERE ayah_keys2 LIKE :key LIMIT 1';
  FQryTafsir.ParamByName('key').AsString := '%-' + AAyahId + '-%';
  FQryTafsir.Open;

  if not FQryTafsir.IsEmpty then
  begin
    AArabicText := FQryTafsir.FieldByName('text').AsUTF8String;
    ATranslateText := FQryTafsir.FieldByName('translate').AsUTF8String;
    Result := True;
  end;
end;

{ Hadith Lazy-Load Readers (1 baris per request) }

function TDMQuranify.GetHadithCount(const ACollection: THadithCollection;
  const AKitabName: string): Integer;
var
  Q: TZReadOnlyQuery;
begin
  Result := 0;
  EnsureHadithConnected(ACollection);

  Q := TZReadOnlyQuery.Create(nil);
  try
    if ACollection = hcSanadset then
    begin
      Q.Connection := FConnSanadset;
      Q.SQL.Text := 'SELECT COUNT(*) FROM v_hadist WHERE indonesia = :kitab';
    end
    else
    begin
      Q.Connection := FConnTsaqalayn;
      Q.SQL.Text := 'SELECT COUNT(*) FROM thaqalayn WHERE title = :kitab';
    end;
    Q.ParamByName('kitab').AsString := AKitabName;
    Q.Open;
    if not Q.IsEmpty then
      Result := Q.Fields[0].AsInteger;
  finally
    Q.Free;
  end;
end;

function TDMQuranify.FetchHadithByIndex(const ACollection: THadithCollection;
  const AKitabName: string; AOneBasedIndex: Integer): THadithRecord;
begin
  Result := Default(THadithRecord);
  if AOneBasedIndex < 1 then
    Exit;

  EnsureHadithConnected(ACollection);

  FQryHadithItem.Close;
  if ACollection = hcSanadset then
  begin
    FQryHadithItem.Connection := FConnSanadset;
    FQryHadithItem.SQL.Text :=
      'SELECT id, indonesia, Num_hadith, Sanad, Matn, translate ' +
      'FROM v_hadist WHERE indonesia = :kitab ' +
      'ORDER BY CAST(Num_hadith AS INTEGER), id ' +
      'LIMIT 1 OFFSET :off';
  end
  else
  begin
    FQryHadithItem.Connection := FConnTsaqalayn;
    FQryHadithItem.SQL.Text :=
      'SELECT id, title, hadees_arabic AS Matn, translate ' +
      'FROM thaqalayn WHERE title = :kitab ' +
      'ORDER BY id ' +
      'LIMIT 1 OFFSET :off';
  end;

  FQryHadithItem.ParamByName('kitab').AsString := AKitabName;
  FQryHadithItem.ParamByName('off').AsInteger := AOneBasedIndex - 1;
  FQryHadithItem.Open;

  if not FQryHadithItem.IsEmpty then
  begin
    Result.Found := True;
    Result.RecordId := FQryHadithItem.FieldByName('id').AsString;
    Result.Matn := FQryHadithItem.FieldByName('Matn').AsUTF8String;
    Result.Translation := FQryHadithItem.FieldByName('translate').AsUTF8String;

    if ACollection = hcSanadset then
    begin
      Result.KitabTitle := FQryHadithItem.FieldByName('indonesia').AsUTF8String;
      Result.HadithNumber := FQryHadithItem.FieldByName('Num_hadith').AsString;
      Result.Sanad := FQryHadithItem.FieldByName('Sanad').AsUTF8String;
    end
    else
    begin
      Result.KitabTitle := FQryHadithItem.FieldByName('title').AsUTF8String;
      Result.HadithNumber := IntToStr(AOneBasedIndex);
      Result.Sanad := '';
    end;
  end;
end;

{ Analisis & Cache Readers }

function TDMQuranify.TryGetAyahAnalysis(const AColName, AAyahId: string;
  out AHtml: UTF8String): Boolean;
var
  Q: TZReadOnlyQuery;
begin
  Result := False;
  AHtml := '';
  if not IsValidAnalysisColumn(AColName) then
    Exit;

  Q := TZReadOnlyQuery.Create(nil);
  try
    Q.Connection := FConnMain;
    Q.SQL.Text := 'SELECT ' + AColName + ' FROM analisis_ayat WHERE id_ayat = :id LIMIT 1';
    Q.ParamByName('id').AsString := AAyahId;
    Q.Open;
    if not Q.IsEmpty then
    begin
      AHtml := Trim(Q.Fields[0].AsUTF8String);
      Result := AHtml <> '';
    end;
  finally
    Q.Free;
  end;
end;

function TDMQuranify.TryGetWordAnalysis(const AWord: UTF8String;
  out AHtml: UTF8String): Boolean;
var
  Q: TZReadOnlyQuery;
begin
  Result := False;
  AHtml := '';
  Q := TZReadOnlyQuery.Create(nil);
  try
    Q.Connection := FConnMain;
    Q.SQL.Text := 'SELECT penjelasan FROM analisis_kata WHERE kata = :kata LIMIT 1';
    Q.ParamByName('kata').AsString := AWord;
    Q.Open;
    if not Q.IsEmpty then
    begin
      AHtml := Trim(Q.Fields[0].AsUTF8String);
      Result := AHtml <> '';
    end;
  finally
    Q.Free;
  end;
end;

{ Transactional Writers }

procedure TDMQuranify.SaveWordAnalysis(const AWord, AHtml: UTF8String);
begin
  FConnMain.StartTransaction;
  try
    ExecParamSql(FConnMain, 'DELETE FROM ANALISIS_KATA WHERE kata = :p0', [AWord]);
    ExecParamSql(FConnMain, 'INSERT INTO ANALISIS_KATA (kata, penjelasan) VALUES (:p0, :p1)', [AWord, AHtml]);
    FConnMain.Commit;
  except
    if FConnMain.InTransaction then
      FConnMain.Rollback;
    raise;
  end;
end;

procedure TDMQuranify.SaveAyahAnalysis(const AAyahId, AColName: string;
  const AHtml: UTF8String);
begin
  if not IsValidAnalysisColumn(AColName) then
    raise Exception.CreateFmt('Nama kolom analisis tidak valid: %s', [AColName]);

  FConnMain.StartTransaction;
  try
    ExecParamSql(FConnMain, 'INSERT OR IGNORE INTO analisis_ayat (id_ayat) VALUES (:p0)', [AAyahId]);
    ExecParamSql(
      FConnMain,
      'UPDATE analisis_ayat SET ' + AColName + ' = :p0 WHERE id_ayat = :p1',
      [AHtml, AAyahId]
    );
    FConnMain.Commit;
  except
    if FConnMain.InTransaction then
      FConnMain.Rollback;
    raise;
  end;
end;

procedure TDMQuranify.SaveTafsirTranslation(const AAyahId: string;
  const ATranslateHtml: UTF8String);
begin
  FConnTafsir.StartTransaction;
  try
    ExecParamSql(
      FConnTafsir,
      'UPDATE tafsir SET translate = :p0 WHERE ayah_keys2 LIKE :p1',
      [ATranslateHtml, '%-' + AAyahId + '-%']
    );
    FConnTafsir.Commit;
  except
    if FConnTafsir.InTransaction then
      FConnTafsir.Rollback;
    raise;
  end;
end;

procedure TDMQuranify.SaveHadithTranslation(const ACollection: THadithCollection;
  const ARecordId: string; const ATranslateHtml: UTF8String);
var
  Conn: TZConnection;
  Sql: string;
begin
  if ACollection = hcSanadset then
  begin
    Conn := FConnSanadset;
    Sql := 'UPDATE kitab SET translate = :p0 WHERE id = :p1';
  end
  else
  begin
    Conn := FConnTsaqalayn;
    Sql := 'UPDATE thaqalayn SET translate = :p0 WHERE id = :p1';
  end;

  Conn.StartTransaction;
  try
    ExecParamSql(Conn, Sql, [ATranslateHtml, ARecordId]);
    Conn.Commit;
  except
    if Conn.InTransaction then
      Conn.Rollback;
    raise;
  end;
end;

end.
