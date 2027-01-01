unit uq_main;

{$mode objfpc}{$H+}

interface

uses
  Classes, SysUtils, Variants, DB, Math, StrUtils, LCLIntf, LCLType, Messages,
  Graphics, Controls, Forms, Dialogs, ExtCtrls, ComCtrls, StdCtrls, Buttons,
  Menus, DBGrids, HtmlView, IdThreadComponent, ZConnection, ZDataset,
  uWVBrowser, uWVWindowParent, uWVLoader, uWVBrowserBase, uWVTypes, uWVEvents,
  uWVTypeLibrary, TplColorPanelUnit, cyPageControl, ColorSpeedButton,
  DTAnalogGauge, JvNavigationPane, RxDBGrid, UnitAbout, uq_disclaimer,
  // Modular Quranify units
  uq_types, uq_dm, uq_prompt_builder, uq_gemini_client, uq_ai_worker, uq_html_renderer,
  // Child forms
  uq_tema, udr_waiting, uq_surat, ui_quiz, uq_kata, uabout, uq_splash;

type

  { TMainForm }

  TMainForm = class(TForm)
    btStart: TColorSpeedButton;
    cbGaya: TComboBox;
    cbLanguage: TComboBox;
    cbNomorAyat: TComboBox;
    cbQori: TComboBox;
    cbNomorHadist: TComboBox;
    DSDaftarKitabHadistTsaq: TDataSource;
    DSDaftarKitab: TDataSource;
    dtAnalog: TDTAnalogGauge;
    DTDaftarKitabHadistTsaq: TZTable;
    DTDaftarKitab: TZTable;
    EDHadist: TWVBrowser;
    EdtCariSurat: TEdit;
    GroupBox1: TGroupBox;
    GroupBox2: TGroupBox;
    GroupBox3: TGroupBox;
    gKitab: TRxDBGrid;
    Image5: TImage;
    Koneksitsaqalayn: TZConnection;
    Label3: TLabel;
    Label4: TLabel;
    Label7: TLabel;
    Label8: TLabel;
    lbAyat2Bedah: TLabel;
    lbBenar: TLabel;
    lbNamaSurat: TLabel;
    lbSalah: TLabel;
    lbSkor: TLabel;
    MainMenu1: TMainMenu;
    MenuItem1: TMenuItem;
    MenuItem2: TMenuItem;
    MenuItem3: TMenuItem;
    mnAbout: TMenuItem;
    mnTerminate: TMenuItem;
    mTambahan: TMemo;
    pnJudulTafsir6: TJvNavPanelHeader;
    pnlDasboardQuiz: TPanel;
    Panel13: TPanel;
    Panel14: TPanel;
    Panel15: TPanel;
    Panel16: TPanel;
    pgHadist: TcyPageControl;
    DTDaftarKataBybasic: TZQuery;
    ECariKitab: TEdit;
    ECariKitab1: TEdit;
    GDaftarKitabHadist: TRxDBGrid;
    GDaftarKitabHadistTsaq: TRxDBGrid;
    HTInformasiSurat: THtmlViewer;
    Image3: TImage;
    Image4: TImage;
    Panel12: TPanel;
    Panel7: TPanel;
    pgRight: TcyPageControl;
    pnGenerateAi: TPanel;
    pnJudulTafsir3: TJvNavPanelHeader;
    pnJudulTafsir4: TJvNavPanelHeader;
    pnJudulTafsir5: TJvNavPanelHeader;
    pnKata: TPanel;
    QDataInformasiSurat: TZQuery;
    QShowTsaqalaynByKitab: TZQuery;
    rbInsight: TRadioGroup;
    rbDoa: TRadioGroup;
    rgPersona: TRadioGroup;
    Sanadset: TTabSheet;
    ScAyat: TScrollBar;
    Separator1: TMenuItem;
    spBack: TSpeedButton;
    spBackAyat4: TSpeedButton;
    spBuatArtikel: TSpeedButton;
    spWriteBedahAyat: TSpeedButton;
    spWriteDoa: TSpeedButton;
    spFTsaq: TSpeedButton;
    spAyatNext: TSpeedButton;
    spAyatPrior: TSpeedButton;
    spQuiz1: TSpeedButton;
    spTranslate: TSpeedButton;
    tbsInsight: TTabSheet;
    tbsQuiz: TTabSheet;
    Tsaqalayn: TTabSheet;
    tbsDaftarKata: TTabSheet;
    tbsGenerateAI: TTabSheet;
    tbsSurahInfo: TTabSheet;
    TrdAI: TIdThreadComponent; // Legacy stub agar uq_main.lfm lama tetap valid
    pgLeft: TcyPageControl;
    DSDaftarKitabHadist: TDataSource;
    DTDaftarKitabHadist: TZTable;
    Koneksihadist: TZConnection;
    Label1: TLabel;
    Label2: TLabel;
    Panel10: TPanel;
    Panel11: TPanel;
    plColorPanel5: TplColorPanel;
    pnDaftarSurat: TPanel;
    pnDaftarTema: TPanel;
    pnQuiz: TPanel;
    Panel3: TPanel;
    Panel4: TPanel;
    Panel8: TPanel;
    plColorPanel3: TplColorPanel;
    plColorPanel4: TplColorPanel;
    pnJudulTafsir2: TJvNavPanelHeader;
    QShowHadistByKitab: TZQuery;
    QTDaftarSuratAyatByID: TZQuery;
    ScHadist: TScrollBar;
    spBackAyat3: TSpeedButton;
    spQuiz: TSpeedButton;
    spTranslateHadith: TSpeedButton;
    spHadistNext: TSpeedButton;
    spHadistPrior: TSpeedButton;
    spFQuran: TSpeedButton;
    spFHadist: TSpeedButton;
    tabHadist: TTabSheet;
    pgMain: TcyPageControl;
    DSDaftarSurat: TDataSource;
    DSDaftarTema: TDataSource;
    DTDaftarTema: TZTable;
    edCariKata: TEdit;
    Image1: TImage;
    Image2: TImage;
    pnJudulTafsir1: TJvNavPanelHeader;
    koneksitafsir1: TZConnection;
    Label5: TLabel;
    Label6: TLabel;
    mnTafsirArabic1: TJvNavPanelButton;
    mnTafsirIndonesia1: TJvNavPanelButton;
    pnUtama: TPanel;
    Panel2: TPanel;
    pnTafsir1: TPanel;
    Panel5: TPanel;
    Panel6: TPanel;
    Panel9: TPanel;
    QTTafsirByAyah1: TZQuery;
    QTTafsirByAyah2: TZQuery;
    tabMain: TTabSheet;
    tabQuiz: TTabSheet;
    tbsTema: TTabSheet;
    tbsSurat: TTabSheet;
    tabTafsirLuas: TTabSheet;
    Timer1: TTimer;
    EdgeBrowser: TWVBrowser;
    AddressPnl: TPanel;
    Koneksi: TZConnection;
    DTDaftarSurat: TZTable;
    QTDaftarAyatBySurat: TZQuery;
    Timer2: TTimer;
    EDTafsir: TWVBrowser;
    WVWindowParent1: TWVWindowParent;
    DTGetData: TZQuery;
    WVWindowParent2: TWVWindowParent;
    WVWindowParent3: TWVWindowParent;

    // Form Lifecycle
    procedure FormCreate(Sender: TObject);
    procedure FormShow(Sender: TObject);

    // WebView2 Events
    procedure EdgeBrowserAfterCreated(Sender: TObject);
    procedure EdgeBrowserContextMenuRequested(Sender: TObject;
      const aWebView: ICoreWebView2;
      const aArgs: ICoreWebView2ContextMenuRequestedEventArgs);
    procedure EdgeBrowserDocumentTitleChanged(Sender: TObject);
    procedure EdgeBrowserInitializationError(Sender: TObject;
      aErrorCode: HRESULT; const aErrorMessage: wvstring);
    procedure EdgeBrowserNavigationStarting(Sender: TObject;
      const aWebView: ICoreWebView2;
      const aArgs: ICoreWebView2NavigationStartingEventArgs);
    procedure EDHadistAfterCreated(Sender: TObject);
    procedure EDHadistContextMenuRequested(Sender: TObject;
      const aWebView: ICoreWebView2;
      const aArgs: ICoreWebView2ContextMenuRequestedEventArgs);
    procedure EDTafsirAfterCreated(Sender: TObject);
    procedure EDTafsirContextMenuRequested(Sender: TObject;
      const aWebView: ICoreWebView2;
      const aArgs: ICoreWebView2ContextMenuRequestedEventArgs);

    // Navigation & Filter Events
    procedure cbNomorAyatChange(Sender: TObject);
    procedure cbNomorHadistChange(Sender: TObject);
    procedure cbQoriChange(Sender: TObject);
    procedure ECariKitabChange(Sender: TObject);
    procedure edCariKataKeyPress(Sender: TObject; var Key: Char);
    procedure EdtCariSuratChange(Sender: TObject);
    procedure GDaftarKitabHadistDblClick(Sender: TObject);
    procedure GDaftarKitabHadistTsaqCellClick(Column: TColumn);
    procedure GDaftarKitabHadistTsaqDblClick(Sender: TObject);
    procedure gKitabCellClick(Column: TColumn);
    procedure gKitabDblClick(Sender: TObject);
    procedure GroupBox2Click(Sender: TObject);
    procedure KoneksiAfterConnect(Sender: TObject);
    procedure KoneksihadistAfterConnect(Sender: TObject);
    procedure KoneksitsaqalaynAfterConnect(Sender: TObject);
    procedure MenuItem3Click( Sender: TObject) ;
    procedure mnAboutClick( Sender: TObject) ;
    procedure mnTafsirArabic1Click(Sender: TObject);
    procedure mnTafsirIndonesia1Click(Sender: TObject);
    procedure mnTerminateClick( Sender: TObject) ;
    procedure Panel7Click(Sender: TObject);
    procedure pgMainChange(Sender: TObject);
    procedure rbInsightClick(Sender: TObject);
    procedure ScAyatChange(Sender: TObject);
    procedure ScHadistChange(Sender: TObject);
    procedure spAyatNextClick(Sender: TObject);
    procedure spAyatPriorClick(Sender: TObject);
    procedure spBackAyat2Click(Sender: TObject);
    procedure spBackClick(Sender: TObject);
    procedure spBuatArtikelClick(Sender: TObject);
    procedure spFHadistClick(Sender: TObject);
    procedure spFQuranClick(Sender: TObject);
    procedure spFTsaqClick(Sender: TObject);
    procedure spHadistNextClick(Sender: TObject);
    procedure spHadistPriorClick(Sender: TObject);
    procedure spQuiz1Click(Sender: TObject);
    procedure spQuizClick(Sender: TObject);
    procedure spTranslateClick(Sender: TObject);
    procedure spTranslateHadithClick(Sender: TObject);
    procedure spWriteBedahAyatClick(Sender: TObject);
    procedure spWriteDoaClick(Sender: TObject);
    procedure tabHadistShow(Sender: TObject);
    procedure tabMainShow(Sender: TObject);
    procedure tabTafsirLuasShow(Sender: TObject);
    procedure Timer1Timer(Sender: TObject);
    procedure Timer2Timer(Sender: TObject);
    procedure TrdAIRun(Sender: TIdThreadComponent);
    procedure TrdAITerminate(Sender: TIdThreadComponent);

  strict private
    // Services
    FGeminiClient: TGeminiClient;
    FHtmlRenderer: TQuranHtmlRenderer;

    // Embedded Child Forms
    FFrmSurat: TFormSurat;
    FFrmTema: TFormTema;
    FFrmWaiting: TfrmWait;
    FFrmSplash: TFormSplash;
    FFrmQuiz: TfrmQuiz;
    FFrmKata: TFrmKata;
    FFrmAbout: TFAbout;

    // Encapsulated Application State
    FSupportDir: string;
    FCurrentSurahId: string;
    FCurrentAyahId: string;
    FCurrentAyahMeta: TAyahMeta;
    FCurrentTafsirKitab: string;
    FCurrentTafsirArabic: UTF8String;
    FCurrentTafsirTranslate: UTF8String;
    FCurrentHadithKitab: string;
    FCurrentHadithIndex: Integer;
    FCurrentHadithCount: Integer;
    FCurrentHadith: THadithRecord;
    FActiveSource: TContentSource;
    FActiveRequestId: Int64;
    FInitialized: Boolean;
    FIsSyncingNav: Boolean;
    FMainBrowserCreated: Boolean;
    FTafsirBrowserCreated: Boolean;
    FHadithBrowserCreated: Boolean;

    // Initialization & Bindings
    procedure InitDataModule;
    procedure InitEmbeddedForms;

    // Child Form & Modal Callbacks
    procedure HandleSwitchLeftTab(ATarget: TLeftTabTarget);
    procedure HandleHtmlPreview(const AHtml: UTF8String);
    procedure HandleQuizStatsChanged(const AStats: TQuizStats);
    procedure HandleStartQuizClick(Sender: TObject);
    procedure HandleAiCancelRequested(Sender: TObject);

    // Internal Helpers
    function GetActiveHadithCollection: THadithCollection;
    function GetAudioBaseUrl(const AImam: string): string;
    procedure PopulateNumberSelector(ACombo: TComboBox; AScroll: TScrollBar; ACount: Integer);
    procedure SaveHtmlAndOpen(const AFileName: string; const AContent: UTF8String);
    procedure SyncHadithSelector(AIndex: Integer);
    procedure EnsureCurrentAyahMetaLoaded;

    // AI Pipeline (Thread-Safe + Cancelable)
    procedure StartAiTask(const ARequest: TAiTaskRequest);
    procedure HandleAiCompleted(const AResult: TAiTaskResult);

    // Data Loaders (delegated ke DMQuranify)
    procedure LoadTafsirArabic(const AAyahId: string);
    procedure LoadTafsirIndonesia(const AAyahId: string);
    procedure OpenCorpus(const AAyahId: string);
    procedure LoadAyatByID(const AAyahId: string);
    procedure LoadAyatByCariKata(const AKata: string);
    procedure LoadHadistKitab(const ACollection: THadithCollection);
    procedure LoadHadistByNomor(ANomor: Integer; const ACollection: THadithCollection);
    procedure OpenInformasiSurat(const ASurahNumber: string);
    procedure StartHadithTranslation(const ALanguage: string; const ACollection: THadithCollection);
    procedure StartTafsirTranslation(const ALanguage: string);

  protected
    procedure WMMove(var AMessage: TWMMove); message WM_MOVE;
    procedure WMMoving(var AMessage: TMessage); message WM_MOVING;

  public
    destructor Destroy; override;

    // Public API (kompatibel penuh dengan seluruh form anak)
    procedure LoadAyatByNomorSurat(const AIdSurah: string);
    procedure LoadAyatByNomorTema(const AIdList, ATema: string);
    procedure LoadAyatByKata(const AKata: UTF8String);
    procedure BahasKata(const AKata: UTF8String; const AIdAyat: string);
    procedure CreateDakwahFromQuran(const APersona, AGaya, ATambahan, ABahasa: string);
    procedure CreateDakwahFromHadist(const APersona, AGaya, ATambahan, ABahasa: string);
    procedure CreateDakwahFromTafsir(const APersona, AGaya, ATambahan, ABahasa: string);
    procedure PrepareHadistForTranslate(const ALanguage, ATipe: string);
    procedure terjemahkanTafsir1(const ALanguage: string);
  end;

var
  MainForm: TMainForm;

implementation

{$R *.lfm}

{ TMainForm Lifecycle }

procedure TMainForm.FormCreate(Sender: TObject);
begin
  FSupportDir := IncludeTrailingPathDelimiter(ExtractFilePath(Application.ExeName)) +
    'support' + PathDelim;
  FActiveSource := csQuran;
  FActiveRequestId := 0;
  FCurrentHadithIndex := 0;
  FCurrentHadithCount := 0;
  FInitialized := False;
  FIsSyncingNav := False;
  FMainBrowserCreated := False;
  FTafsirBrowserCreated := False;
  FHadithBrowserCreated := False;

  FGeminiClient := TGeminiClient.Create(FSupportDir + 'key.inf');
  FHtmlRenderer := TQuranHtmlRenderer.Create(FSupportDir);
end;

destructor TMainForm.Destroy;
begin
  if FGeminiClient <> nil then
    FGeminiClient.CancelCurrent(0);
  FreeAndNil(FHtmlRenderer);
  FreeAndNil(FGeminiClient);
  inherited Destroy;
end;

procedure TMainForm.InitDataModule;
begin
  // Safeguard bila DMQuranify belum di-auto-create di Quranify.lpr
  if DMQuranify = nil then
    Application.CreateForm(TDMQuranify, DMQuranify);

  DMQuranify.Initialize(FSupportDir);
  DMQuranify.EnsureRecommendedIndexes;

  // Bind seluruh grid pada MainForm ke DataSource milik DMQuranify
  gKitab.DataSource := DMQuranify.DSKitabTafsir;
  GDaftarKitabHadist.DataSource := DMQuranify.DSKitabSanadset;
  GDaftarKitabHadistTsaq.DataSource := DMQuranify.DSKitabTsaqalayn;
end;

procedure TMainForm.InitEmbeddedForms;

  procedure EmbedForm(AForm: TForm; AParent: TWinControl);
  begin
    AForm.Parent := AParent;
    AForm.BorderStyle := bsNone;
    AForm.Align := alClient;
    AForm.Show;
  end;

begin
  // Pasang DataSource / Connection SEBELUM EmbedForm(.Show) agar FormShow child form aman
  FFrmSurat := TFormSurat.Create(Self);
  FFrmSurat.gSurat.DataSource := DMQuranify.DSSurat;
  FFrmSurat.OnSurahSelected := @LoadAyatByNomorSurat;
  FFrmSurat.OnSwitchLeftTab := @HandleSwitchLeftTab;
  EmbedForm(FFrmSurat, pnDaftarSurat);

  FFrmTema := TFormTema.Create(Self);
  FFrmTema.gTema.DataSource := DMQuranify.DSTema;
  FFrmTema.OnTemaSelected := @LoadAyatByNomorTema;
  FFrmTema.OnSwitchLeftTab := @HandleSwitchLeftTab;
  EmbedForm(FFrmTema, pnDaftarTema);

  FFrmQuiz := TfrmQuiz.Create(Self);
  FFrmQuiz.DGetKata.Connection := DMQuranify.ConnMain;
  FFrmQuiz.DGetAyat.Connection := DMQuranify.ConnMain;
  FFrmQuiz.DGetAcak.Connection := DMQuranify.ConnMain;
  FFrmQuiz.DGetPeriksa.Connection := DMQuranify.ConnMain;
  FFrmQuiz.DGetItem.Connection := DMQuranify.ConnMain;
  FFrmQuiz.OnStatsChanged := @HandleQuizStatsChanged;
  btStart.OnClick := @HandleStartQuizClick;
  EmbedForm(FFrmQuiz, pnQuiz);

  FFrmKata := TFrmKata.Create(Self);
  FFrmKata.DTDaftarKataByID.Connection := DMQuranify.ConnMain;
  FFrmKata.DTAyatByBasic.Connection := DMQuranify.ConnMain;
  FFrmKata.DTDaftarAyatByBasic.Connection := DMQuranify.ConnMain;
  FFrmKata.OnWordSelected := @LoadAyatByKata;
  FFrmKata.OnWordAnalyze := @BahasKata;
  FFrmKata.OnHtmlPreview := @HandleHtmlPreview;
  EmbedForm(FFrmKata, pnKata);

  FFrmWaiting := TfrmWait.Create(Self);
  FFrmWaiting.OnCancelRequested := @HandleAiCancelRequested;

  FFrmAbout := TFAbout.Create(Self);

  FFrmSplash := TFormSplash.Create(Self);
  try
    FFrmSplash.ShowModal;
  finally
    FreeAndNil(FFrmSplash);
  end;
end;

procedure TMainForm.FormShow(Sender: TObject);
begin
  if FInitialized then
    Exit;
  FInitialized := True;

  if GlobalWebView2Loader.InitializationError then
    ShowMessage(UTF8Encode(GlobalWebView2Loader.ErrorMessage))
  else if GlobalWebView2Loader.Initialized then
  begin
    EdgeBrowser.CreateBrowser(WVWindowParent1.Handle);
    FMainBrowserCreated := True;
  end
  else
    Timer1.Enabled := True;

  WindowState := wsMaximized;
  InitDataModule;
  InitEmbeddedForms;

 // if not TFormDisclaimer.ExecuteDisclaimer(Self) then begin Application.Terminate; Exit; end;

  tabMain.Show;
  LoadAyatByNomorSurat('1');
end;

procedure TMainForm.WMMove(var AMessage: TWMMove);
begin
  inherited;
  if EdgeBrowser <> nil then EdgeBrowser.NotifyParentWindowPositionChanged;
  if EDTafsir <> nil then EDTafsir.NotifyParentWindowPositionChanged;
  if EDHadist <> nil then EDHadist.NotifyParentWindowPositionChanged;
end;

procedure TMainForm.WMMoving(var AMessage: TMessage);
begin
  inherited;
  if EdgeBrowser <> nil then EdgeBrowser.NotifyParentWindowPositionChanged;
  if EDTafsir <> nil then EDTafsir.NotifyParentWindowPositionChanged;
  if EDHadist <> nil then EDHadist.NotifyParentWindowPositionChanged;
end;

{ Child Form & Modal Callbacks }

procedure TMainForm.HandleSwitchLeftTab(ATarget: TLeftTabTarget);
begin
  case ATarget of
    lttTema:  tbsTema.Show;
    lttSurat: tbsSurat.Show;
  end;
end;

procedure TMainForm.HandleHtmlPreview(const AHtml: UTF8String);
begin
  EdgeBrowser.NavigateToString(AHtml);
end;

procedure TMainForm.HandleQuizStatsChanged(const AStats: TQuizStats);
begin
  lbBenar.Caption := IntToStr(AStats.CorrectCount);
  lbSalah.Caption := IntToStr(AStats.WrongCount);
  lbSkor.Caption := IntToStr(AStats.Score);
  dtAnalog.Position := AStats.Progress;
end;

procedure TMainForm.HandleStartQuizClick(Sender: TObject);
begin
  if FFrmQuiz <> nil then
    FFrmQuiz.ResetQuiz;
end;

procedure TMainForm.HandleAiCancelRequested(Sender: TObject);
var
  CanceledId: Int64;
begin
  CanceledId := FActiveRequestId;
  // Naikkan RequestId agar respons lama yang tiba terlambat otomatis diabaikan
  Inc(FActiveRequestId);
  if FGeminiClient <> nil then
    FGeminiClient.CancelCurrent(CanceledId);
end;

{ Thread-Safe AI Orchestration }

procedure TMainForm.StartAiTask(const ARequest: TAiTaskRequest);
var
  Req: TAiTaskRequest;
  Worker: TAiWorkerThread;
begin
  if not TGeminiClient.IsConnectedToInternet then
  begin
    ShowMessage('Tidak ada koneksi internet.');
    Exit;
  end;

  Inc(FActiveRequestId);
  Req := ARequest;
  Req.RequestId := FActiveRequestId;

  Worker := TAiWorkerThread.Create(FGeminiClient, Req, @HandleAiCompleted);
  Worker.Start;

  FFrmWaiting.ShowModal;
end;

procedure TMainForm.SaveHtmlAndOpen(const AFileName: string; const AContent: UTF8String);
var
  SL: TStringList;
  FullPath: string;
begin
  FullPath := FSupportDir + AFileName;
  SL := TStringList.Create;
  try
    SL.Text := AContent;
    SL.SaveToFile(FullPath);
  finally
    SL.Free;
  end;
  OpenDocument(FullPath);
end;

procedure TMainForm.HandleAiCompleted(const AResult: TAiTaskResult);
var
  HadithNo: Integer;
begin
  // Abaikan respons dari permintaan yang sudah dibatalkan pengguna
  if AResult.Request.RequestId <> FActiveRequestId then
    Exit;

  FFrmWaiting.FinishAndClose;

  if not AResult.Success then
  begin
    ShowMessage(AResult.ErrorMessage);
    Exit;
  end;

  case AResult.Request.TaskKind of
    atkCreateArticle:
      SaveHtmlAndOpen(AResult.Request.OutputHtmlFile, AResult.Content);

    atkTranslateHadith, atkTranslateTsaqalayn:
      begin
        DMQuranify.SaveHadithTranslation(
          AResult.Request.HadithCollection,
          AResult.Request.TargetRecordId,
          AResult.Content
        );
        if TryStrToInt(AResult.Request.TargetHadithNo, HadithNo) then
          LoadHadistByNomor(HadithNo, AResult.Request.HadithCollection);
      end;

    atkTranslateTafsir:
      begin
        DMQuranify.SaveTafsirTranslation(AResult.Request.TargetAyahId, AResult.Content);
        LoadTafsirIndonesia(AResult.Request.TargetAyahId);
      end;

    atkWordAnalysis:
      begin
        DMQuranify.SaveWordAnalysis(AResult.Request.TargetWord, AResult.Content);
        SaveHtmlAndOpen('resume.html', AResult.Content);
      end;

    atkAyahInsight, atkMunajat:
      begin
        DMQuranify.SaveAyahAnalysis(
          AResult.Request.TargetAyahId,
          AResult.Request.TargetColumn,
          AResult.Content
        );
        SaveHtmlAndOpen(AResult.Request.OutputHtmlFile, AResult.Content);
      end;
  end;
end;

{ UI & Data Helpers }

function TMainForm.GetActiveHadithCollection: THadithCollection;
begin
  if Sanadset.Showing then
    Result := hcSanadset
  else
    Result := hcTsaqalayn;
end;

function TMainForm.GetAudioBaseUrl(const AImam: string): string;
begin
  if SameText(AImam, 'Abdullah Bashfar') then
    Result := 'https://everyayah.com/data/Abdullah_Basfar_192kbps/'
  else if SameText(AImam, 'Abu Bakar Shatiri') then
    Result := 'https://everyayah.com/data/Abu_Bakr_Ash-Shaatree_128kbps/'
  else if SameText(AImam, 'Ayman Suwaid') then
    Result := 'https://everyayah.com/data/Ayman_Sowaid_64kbps/'
  else if SameText(AImam, 'Akram Al Aqimi') then
    Result := 'https://everyayah.com/data/Akram_AlAlaqimy_128kbps/'
  else if SameText(AImam, 'Karim Manshuri') then
    Result := 'https://everyayah.com/data/Karim_Mansoori_40kbps/'
  else
    Result := 'https://everyayah.com/data/Abdullah_Basfar_192kbps/';
end;

procedure TMainForm.PopulateNumberSelector(ACombo: TComboBox;
  AScroll: TScrollBar; ACount: Integer);
var
  I: Integer;
begin
  FIsSyncingNav := True;
  try
    ACombo.Items.BeginUpdate;
    try
      ACombo.Clear;
      for I := 1 to ACount do
        ACombo.Items.Add(IntToStr(I));
    finally
      ACombo.Items.EndUpdate;
    end;

    if ACount > 0 then
    begin
      ACombo.ItemIndex := 0;
      AScroll.Min := 1;
      AScroll.Max := ACount;
      AScroll.Position := 1;
    end;
  finally
    FIsSyncingNav := False;
  end;
end;

procedure TMainForm.SyncHadithSelector(AIndex: Integer);
begin
  FIsSyncingNav := True;
  try
    if (AIndex >= 1) and (AIndex <= cbNomorHadist.Items.Count) then
      cbNomorHadist.ItemIndex := AIndex - 1;
    if (AIndex >= ScHadist.Min) and (AIndex <= ScHadist.Max) then
      ScHadist.Position := AIndex;
  finally
    FIsSyncingNav := False;
  end;
end;

procedure TMainForm.EnsureCurrentAyahMetaLoaded;
begin
  if (FCurrentAyahId <> '') and (not SameText(FCurrentAyahMeta.AyahId, FCurrentAyahId)) then
    DMQuranify.GetAyahMeta(FCurrentAyahId, FCurrentAyahMeta);
end;

{ Quran Loaders }

procedure TMainForm.LoadAyatByNomorSurat(const AIdSurah: string);
var
  DS: TDataSet;
  TotalAyat: Integer;
  SurahName, FirstAyahId: string;
begin
  spBack.Hide;
  edCariKata.Clear;
  FCurrentSurahId := AIdSurah;
  FActiveSource := csQuran;

  DS := DMQuranify.LoadAyatBySurah(AIdSurah, TotalAyat, SurahName, FirstAyahId);
  if DS.IsEmpty then
    Exit;

  PopulateNumberSelector(cbNomorAyat, ScAyat, TotalAyat);
  FCurrentAyahId := FirstAyahId;
  lbNamaSurat.Caption := SurahName;

  EdgeBrowser.NavigateToString(FHtmlRenderer.RenderAyahList(DS));
  OpenInformasiSurat(AIdSurah);
  tbsSurahInfo.Show;
end;

procedure TMainForm.LoadAyatByID(const AAyahId: string);
var
  DS: TDataSet;
  Html, JalalainHtml: UTF8String;
begin
  spBack.Show;
  FCurrentAyahId := AAyahId;
  FActiveSource := csQuran;

  DS := DMQuranify.LoadAyatByDetailId(AAyahId, FCurrentAyahMeta);
  if DS.IsEmpty then
    Exit;

  FCurrentSurahId := FCurrentAyahMeta.SurahNumber;
  lbNamaSurat.Caption := Format('Surat %s (%s)', [
    FCurrentAyahMeta.SurahName,
    FCurrentAyahId
  ]);

  JalalainHtml := FHtmlRenderer.WrapJalalainStyle(
    DMQuranify.GetJalalainRawHtml(FCurrentAyahId)
  );
  Html := FHtmlRenderer.RenderAyahDetail(
    DS,
    GetAudioBaseUrl(cbQori.Text),
    JalalainHtml
  );
  EdgeBrowser.NavigateToString(Html);
  tbsGenerateAI.Show;
end;

procedure TMainForm.LoadAyatByNomorTema(const AIdList, ATema: string);
var
  DS: TDataSet;
  FirstAyahId: string;
begin
  spBack.Hide;
  edCariKata.Clear;
  FActiveSource := csQuran;

  DS := DMQuranify.LoadAyatByIdListSql(AIdList, FirstAyahId);
  if FirstAyahId <> '' then
    FCurrentAyahId := FirstAyahId;

  lbNamaSurat.Caption := ATema;
  EdgeBrowser.NavigateToString(FHtmlRenderer.RenderAyahList(DS));
end;

procedure TMainForm.LoadAyatByKata(const AKata: UTF8String);
var
  DS: TDataSet;
  FirstAyahId: string;
begin
  spBack.Hide;
  edCariKata.Clear;
  FActiveSource := csQuran;

  DS := DMQuranify.LoadAyatByArabicWord(AKata, FirstAyahId);
  if FirstAyahId <> '' then
    FCurrentAyahId := FirstAyahId;

  lbNamaSurat.Caption := 'Daftar Ayat mengandung kata "' + AKata + '"';
  EdgeBrowser.NavigateToString(FHtmlRenderer.RenderAyahList(DS, AKata, False));
end;

procedure TMainForm.LoadAyatByCariKata(const AKata: string);
var
  DS: TDataSet;
  FirstAyahId: string;
begin
  spBack.Hide;
  FActiveSource := csQuran;

  DS := DMQuranify.SearchAyatByTranslation(AKata, FirstAyahId, 100);
  if FirstAyahId <> '' then
    FCurrentAyahId := FirstAyahId;

  lbNamaSurat.Caption := 'Daftar Ayat dengan terjemah mengandung "' + AKata + '"';
  EdgeBrowser.NavigateToString(FHtmlRenderer.RenderAyahList(DS, AKata, True));
end;

procedure TMainForm.OpenInformasiSurat(const ASurahNumber: string);
begin
  HTInformasiSurat.LoadFromString(DMQuranify.GetSurahInfoHtml(ASurahNumber));
end;

procedure TMainForm.OpenCorpus(const AAyahId: string);
var
  CorpusHtml: UTF8String;
begin
  CorpusHtml := DMQuranify.GetCorpusHtml(AAyahId);
  if Trim(CorpusHtml) = '' then
    ShowMessage('Corpus untuk ayat ini belum tersedia.')
  else
    EdgeBrowser.NavigateToString(CorpusHtml);
end;

{ Tafsir Loaders }

procedure TMainForm.LoadTafsirArabic(const AAyahId: string);
var
  Meta: TAyahMeta;
begin
  if DMQuranify.QryKitabTafsir.IsEmpty then
    Exit;

  FCurrentTafsirKitab := DMQuranify.QryKitabTafsir.FieldByName('FileDB').AsString;
  if DMQuranify.GetAyahMeta(AAyahId, Meta) then
    pnJudulTafsir1.Caption := Format('Kitab Tafsir: %s - Surat %s ayat %s', [
      FCurrentTafsirKitab, Meta.SurahName, Meta.AyahNumber
    ]);

  DMQuranify.LoadTafsirForAyah(
    FCurrentTafsirKitab,
    AAyahId,
    FCurrentTafsirArabic,
    FCurrentTafsirTranslate
  );
  EDTafsir.NavigateToString(FHtmlRenderer.RenderTafsirArabic(FCurrentTafsirArabic));
end;

procedure TMainForm.LoadTafsirIndonesia(const AAyahId: string);
begin
  if DMQuranify.QryKitabTafsir.IsEmpty then
    Exit;

  FCurrentTafsirKitab := DMQuranify.QryKitabTafsir.FieldByName('FileDB').AsString;
  DMQuranify.LoadTafsirForAyah(
    FCurrentTafsirKitab,
    AAyahId,
    FCurrentTafsirArabic,
    FCurrentTafsirTranslate
  );
  EDTafsir.NavigateToString(FHtmlRenderer.RenderTafsirTranslation(FCurrentTafsirTranslate));
end;

{ Hadith Loaders (Lazy-Load via DMQuranify) }

procedure TMainForm.LoadHadistKitab(const ACollection: THadithCollection);
var
  KitabName: string;
begin
  DMQuranify.EnsureHadithConnected(ACollection);

  if ACollection = hcSanadset then
  begin
    if DMQuranify.QryKitabSanadset.IsEmpty then Exit;
    KitabName := DMQuranify.QryKitabSanadset.FieldByName('indonesia').AsString;
  end
  else
  begin
    if DMQuranify.QryKitabTsaqalayn.IsEmpty then Exit;
    KitabName := DMQuranify.QryKitabTsaqalayn.FieldByName('nama_kitab').AsString;
  end;

  FCurrentHadithKitab := KitabName;
  FCurrentHadithCount := DMQuranify.GetHadithCount(ACollection, KitabName);
  PopulateNumberSelector(cbNomorHadist, ScHadist, FCurrentHadithCount);

  if FCurrentHadithCount > 0 then
    LoadHadistByNomor(1, ACollection)
  else
  begin
    FCurrentHadithIndex := 0;
    FCurrentHadith := Default(THadithRecord);
  end;
end;

procedure TMainForm.LoadHadistByNomor(ANomor: Integer;
  const ACollection: THadithCollection);
var
  Rec: THadithRecord;
begin
  if (ANomor < 1) or (FCurrentHadithKitab = '') then
    Exit;

  Rec := DMQuranify.FetchHadithByIndex(ACollection, FCurrentHadithKitab, ANomor);
  if not Rec.Found then
    Exit;

  FCurrentHadithIndex := ANomor;
  FCurrentHadith := Rec;
  SyncHadithSelector(ANomor);

  EDHadist.NavigateToString(FHtmlRenderer.RenderHadith(
    Rec.KitabTitle,
    Rec.HadithNumber,
    Rec.Sanad,
    Rec.Matn,
    Rec.Translation
  ));
end;

{ AI Feature Entry Points }

procedure TMainForm.StartTafsirTranslation(const ALanguage: string);
var
  Req: TAiTaskRequest;
begin
  if Trim(FCurrentTafsirArabic) = '' then
  begin
    ShowMessage('Teks tafsir Arab belum dimuat.');
    Exit;
  end;

  Req := Default(TAiTaskRequest);
  Req.TaskKind := atkTranslateTafsir;
  Req.TargetAyahId := FCurrentAyahId;
  Req.Prompt := TPromptBuilder.BuildTafsirTranslatePrompt(
    FCurrentTafsirArabic,
    ALanguage
  );
  StartAiTask(Req);
end;

procedure TMainForm.terjemahkanTafsir1(const ALanguage: string);
begin
  if Trim(FCurrentTafsirTranslate) <> '' then
    if MessageDlg('Tafsir sudah pernah diterjemahkan. Terjemahkan ulang?',
      mtConfirmation, [mbYes, mbNo], 0) <> mrYes then
      Exit;

  StartTafsirTranslation(ALanguage);
end;

procedure TMainForm.StartHadithTranslation(const ALanguage: string;
  const ACollection: THadithCollection);
var
  Req: TAiTaskRequest;
begin
  if not FCurrentHadith.Found then
  begin
    ShowMessage('Pilih hadits terlebih dahulu.');
    Exit;
  end;

  Req := Default(TAiTaskRequest);
  Req.HadithCollection := ACollection;
  Req.TargetHadithNo := IntToStr(FCurrentHadithIndex);
  Req.TargetRecordId := FCurrentHadith.RecordId;

  if ACollection = hcSanadset then
    Req.TaskKind := atkTranslateHadith
  else
    Req.TaskKind := atkTranslateTsaqalayn;

  Req.Prompt := TPromptBuilder.BuildHadithTranslatePrompt(
    FCurrentHadith.Matn,
    ALanguage
  );
  StartAiTask(Req);
end;

procedure TMainForm.PrepareHadistForTranslate(const ALanguage, ATipe: string);
var
  Col: THadithCollection;
begin
  if SameText(ATipe, 'sanadset') then
    Col := hcSanadset
  else
    Col := hcTsaqalayn;

  if not FCurrentHadith.Found then
  begin
    ShowMessage('Pilih hadits terlebih dahulu.');
    Exit;
  end;

  if Trim(FCurrentHadith.Translation) <> '' then
    if MessageDlg('Hadits sudah pernah diterjemahkan. Terjemahkan ulang?',
      mtConfirmation, [mbYes, mbNo], 0) <> mrYes then
      Exit;

  StartHadithTranslation(ALanguage, Col);
end;

procedure TMainForm.BahasKata(const AKata: UTF8String; const AIdAyat: string);
var
  Meta: TAyahMeta;
  SurahAyah: string;
  Req: TAiTaskRequest;
begin
  if DMQuranify.GetAyahMeta(AIdAyat, Meta) then
    SurahAyah := Format('Surat %s ayat ke-%s', [Meta.SurahName, Meta.AyahNumber])
  else
    SurahAyah := AIdAyat;

  Req := Default(TAiTaskRequest);
  Req.TaskKind := atkWordAnalysis;
  Req.TargetWord := AKata;
  Req.TargetAyahId := AIdAyat;
  Req.OutputHtmlFile := 'resume.html';
  Req.Prompt := TPromptBuilder.BuildWordAnalysisPrompt(AKata, SurahAyah);
  StartAiTask(Req);
end;

procedure TMainForm.CreateDakwahFromQuran(const APersona, AGaya, ATambahan, ABahasa: string);
var
  Req: TAiTaskRequest;
begin
  EnsureCurrentAyahMetaLoaded;
  if Trim(FCurrentAyahMeta.Translation) = '' then
  begin
    ShowMessage('Terjemahan ayat belum tersedia.');
    Exit;
  end;

  if MessageDlg(Format('Buat artikel dari ayat ini dengan persona "%s" untuk "%s"?',
    [APersona, AGaya]), mtConfirmation, [mbYes, mbNo], 0) <> mrYes then
    Exit;

  Req := Default(TAiTaskRequest);
  Req.TaskKind := atkCreateArticle;
  Req.OutputHtmlFile := 'materi.html';
  Req.Prompt := TPromptBuilder.BuildArticlePrompt(
    Format('Ayat Al-Quran Surat "%s" ayat ke-%s.', [
      FCurrentAyahMeta.SurahName, FCurrentAyahMeta.AyahNumber
    ]),
    APersona, AGaya, ABahasa,
    FCurrentAyahMeta.Translation + LineEnding + 'Penjelasan: ' + FCurrentAyahMeta.Tahlili,
    ATambahan
  );
  StartAiTask(Req);
end;

procedure TMainForm.CreateDakwahFromHadist(const APersona, AGaya, ATambahan, ABahasa: string);
var
  Req: TAiTaskRequest;
begin
  if (not FCurrentHadith.Found) or (Trim(FCurrentHadith.Translation) = '') then
  begin
    ShowMessage('Hadits belum diterjemahkan.');
    Exit;
  end;

  if MessageDlg(Format('Buat artikel dari hadits ini dengan persona "%s" untuk "%s"?',
    [APersona, AGaya]), mtConfirmation, [mbYes, mbNo], 0) <> mrYes then
    Exit;

  Req := Default(TAiTaskRequest);
  Req.TaskKind := atkCreateArticle;
  Req.OutputHtmlFile := 'materi.html';
  Req.Prompt := TPromptBuilder.BuildArticlePrompt(
    Format('Hadits dari kitab "%s" nomor ke-%s.', [
      FCurrentHadith.KitabTitle, FCurrentHadith.HadithNumber
    ]),
    APersona, AGaya, ABahasa, FCurrentHadith.Translation, ATambahan
  );
  StartAiTask(Req);
end;

procedure TMainForm.CreateDakwahFromTafsir(const APersona, AGaya, ATambahan, ABahasa: string);
var
  Meta: TAyahMeta;
  Req: TAiTaskRequest;
begin
  if Trim(FCurrentTafsirTranslate) = '' then
  begin
    ShowMessage('Tafsir belum diterjemahkan.');
    Exit;
  end;

  if MessageDlg(Format('Buat artikel dari tafsir ini dengan persona "%s" untuk "%s"?',
    [APersona, AGaya]), mtConfirmation, [mbYes, mbNo], 0) <> mrYes then
    Exit;

  DMQuranify.GetAyahMeta(FCurrentAyahId, Meta);

  Req := Default(TAiTaskRequest);
  Req.TaskKind := atkCreateArticle;
  Req.OutputHtmlFile := 'materi.html';
  Req.Prompt := TPromptBuilder.BuildArticlePrompt(
    Format('Tafsir kitab "%s" untuk Surat "%s" ayat ke-%s.', [
      FCurrentTafsirKitab, Meta.SurahName, Meta.AyahNumber
    ]),
    APersona, AGaya, ABahasa, FCurrentTafsirTranslate, ATambahan
  );
  StartAiTask(Req);
end;

{ Event Handlers }

procedure TMainForm.Timer1Timer(Sender: TObject);
begin
  if GlobalWebView2Loader.Initialized then
  begin
    Timer1.Enabled := False;
    if not FMainBrowserCreated then
    begin
      EdgeBrowser.CreateBrowser(WVWindowParent1.Handle);
      FMainBrowserCreated := True;
    end;
  end;
end;

procedure TMainForm.Timer2Timer(Sender: TObject);
begin
  Timer2.Enabled := False;
end;

procedure TMainForm.EdgeBrowserAfterCreated(Sender: TObject);
begin
  WVWindowParent1.UpdateSize;
end;

procedure TMainForm.EdgeBrowserDocumentTitleChanged(Sender: TObject);
begin
  // Reserved
end;

procedure TMainForm.EdgeBrowserInitializationError(Sender: TObject;
  aErrorCode: HRESULT; const aErrorMessage: wvstring);
begin
  ShowMessage(UTF8Encode(aErrorMessage));
end;

procedure TMainForm.EdgeBrowserContextMenuRequested(Sender: TObject;
  const aWebView: ICoreWebView2;
  const aArgs: ICoreWebView2ContextMenuRequestedEventArgs);
begin
  if aArgs <> nil then aArgs.Set_Handled(1);
end;

procedure TMainForm.EDTafsirAfterCreated(Sender: TObject);
begin
  WVWindowParent2.UpdateSize;
end;

procedure TMainForm.EDTafsirContextMenuRequested(Sender: TObject;
  const aWebView: ICoreWebView2;
  const aArgs: ICoreWebView2ContextMenuRequestedEventArgs);
begin
  if aArgs <> nil then aArgs.Set_Handled(1);
end;

procedure TMainForm.EDHadistAfterCreated(Sender: TObject);
begin
  WVWindowParent3.UpdateSize;
end;

procedure TMainForm.EDHadistContextMenuRequested(Sender: TObject;
  const aWebView: ICoreWebView2;
  const aArgs: ICoreWebView2ContextMenuRequestedEventArgs);
begin
  if aArgs <> nil then aArgs.Set_Handled(1);
end;

procedure TMainForm.EdgeBrowserNavigationStarting(Sender: TObject;
  const aWebView: ICoreWebView2;
  const aArgs: ICoreWebView2NavigationStartingEventArgs);
var
  RawUri: PWideChar;
  Url, IdAyat: string;

  function ExtractAyahId(const AUrl, ASuffix: string): string;
  begin
    Result := StringReplace(AUrl, 'https://ayat/', '', [rfIgnoreCase]);
    Result := StringReplace(Result, ASuffix, '', [rfIgnoreCase]);
  end;

begin
  aArgs.Get_Uri(RawUri);
  Url := UTF8Encode(WideString(RawUri));

  if not AnsiStartsText('https://ayat/', Url) then
    Exit;

  aArgs.Set_Cancel(1);

  if AnsiContainsText(Url, '/tafsir-luas') then
  begin
    FCurrentAyahId := ExtractAyahId(Url, '/tafsir-luas');
    FActiveSource := csTafsir;
    tabTafsirLuas.Show;
    tbsGenerateAI.Show;
    LoadTafsirArabic(FCurrentAyahId);
  end
  else if AnsiContainsText(Url, '/corpus') then
  begin
    FCurrentAyahId := ExtractAyahId(Url, '/corpus');
    spBack.Show;
    OpenCorpus(FCurrentAyahId);
  end
  else if AnsiContainsText(Url, '/Detil') then
  begin
    IdAyat := ExtractAyahId(Url, '/Detil');
    spTranslate.Enabled := True;
    spBuatArtikel.Enabled := True;
    LoadAyatByID(IdAyat);
  end
  else if AnsiContainsText(Url, '/Kata') then
  begin
    FCurrentAyahId := ExtractAyahId(Url, '/Kata');
    FFrmKata.LoadDaftarKata(FCurrentAyahId);
    FFrmKata.Show;
    tbsDaftarKata.Show;
  end
  else if AnsiContainsText(Url, '/Insight') then
  begin
    FCurrentAyahId := ExtractAyahId(Url, '/Insight');
    EnsureCurrentAyahMetaLoaded;
    tbsInsight.Show;
    lbAyat2Bedah.Caption :=
      'Surat ' + LineEnding +
      FCurrentAyahMeta.SurahName + LineEnding +
      'Ayat ke - ' + FCurrentAyahMeta.AyahNumber;
  end;
end;

procedure TMainForm.spWriteBedahAyatClick(Sender: TObject);
var
  Kind: TInsightKind;
  ColName: string;
  ExistingHtml: UTF8String;
  Req: TAiTaskRequest;
begin
  if rbInsight.ItemIndex < 0 then Exit;
  if not TryParseInsightKind(rbInsight.Items[rbInsight.ItemIndex], Kind) then
  begin
    ShowMessage('Jenis bedah ayat tidak dikenali.');
    Exit;
  end;

  ColName := InsightKindToColumn(Kind);
  if DMQuranify.TryGetAyahAnalysis(ColName, FCurrentAyahId, ExistingHtml) then
  begin
    if MessageDlg('Sudah pernah dianalisis. Buat analisis ulang?',
      mtConfirmation, [mbYes, mbNo], 0) = mrNo then
    begin
      EdgeBrowser.NavigateToString(ExistingHtml);
      Exit;
    end;
  end;

  EnsureCurrentAyahMetaLoaded;
  Req := Default(TAiTaskRequest);
  Req.TaskKind := atkAyahInsight;
  Req.TargetAyahId := FCurrentAyahId;
  Req.TargetColumn := ColName;
  Req.OutputHtmlFile := 'analisis.html';
  Req.Prompt := TPromptBuilder.BuildInsightPrompt(
    Kind,
    FCurrentAyahMeta.AyahText,
    lbAyat2Bedah.Caption
  );
  StartAiTask(Req);
end;

procedure TMainForm.spWriteDoaClick(Sender: TObject);
var
  Style: TMunajatStyle;
  ColName: string;
  ExistingHtml: UTF8String;
  Req: TAiTaskRequest;
begin
  if rbDoa.ItemIndex < 0 then Exit;
  if not TryParseMunajatStyle(rbDoa.Items[rbDoa.ItemIndex], Style) then
  begin
    ShowMessage('Gaya munajat tidak dikenali.');
    Exit;
  end;

  ColName := MunajatStyleToColumn(Style);
  if DMQuranify.TryGetAyahAnalysis(ColName, FCurrentAyahId, ExistingHtml) then
  begin
    if MessageDlg('Munajat sudah pernah disusun. Susun ulang?',
      mtConfirmation, [mbYes, mbNo], 0) = mrNo then
    begin
      EdgeBrowser.NavigateToString(ExistingHtml);
      Exit;
    end;
  end;

  EnsureCurrentAyahMetaLoaded;
  Req := Default(TAiTaskRequest);
  Req.TaskKind := atkMunajat;
  Req.TargetAyahId := FCurrentAyahId;
  Req.TargetColumn := ColName;
  Req.OutputHtmlFile := 'doa.html';
  Req.Prompt := TPromptBuilder.BuildMunajatPrompt(
    Style,
    FCurrentAyahMeta.AyahText,
    lbAyat2Bedah.Caption
  );
  StartAiTask(Req);
end;

procedure TMainForm.spBuatArtikelClick(Sender: TObject);
var
  Persona: string;
begin
  Persona := '';
  if rgPersona.ItemIndex >= 0 then
    Persona := rgPersona.Items[rgPersona.ItemIndex];

  case FActiveSource of
    csQuran:  CreateDakwahFromQuran(Persona, cbGaya.Text, mTambahan.Text, cbLanguage.Text);
    csHadith: CreateDakwahFromHadist(Persona, cbGaya.Text, mTambahan.Text, cbLanguage.Text);
    csTafsir: CreateDakwahFromTafsir(Persona, cbGaya.Text, mTambahan.Text, cbLanguage.Text);
  else
    ShowMessage('Pilih sumber Quran, Tafsir, atau Hadits terlebih dahulu.');
  end;
end;

procedure TMainForm.spTranslateClick(Sender: TObject);
var
  Tipe: string;
begin
  if GetActiveHadithCollection = hcSanadset then
    Tipe := 'sanadset'
  else
    Tipe := 'tsaqalayn';

  case FActiveSource of
    csTafsir: terjemahkanTafsir1(cbLanguage.Text);
    csHadith: PrepareHadistForTranslate(cbLanguage.Text, Tipe);
  else
    ShowMessage('Penerjemahan hanya berlaku untuk Tafsir atau Hadits.');
  end;
end;

procedure TMainForm.spTranslateHadithClick(Sender: TObject);
begin
  FActiveSource := csHadith;
  spTranslateClick(Sender);
end;

procedure TMainForm.spAyatNextClick(Sender: TObject);
var
  Nomor: Integer;
begin
  if (FCurrentSurahId = '') or (not TryStrToInt(cbNomorAyat.Text, Nomor)) then Exit;
  if Nomor >= cbNomorAyat.Items.Count then Exit;

  Inc(Nomor);
  FIsSyncingNav := True;
  try
    cbNomorAyat.ItemIndex := Nomor - 1;
    ScAyat.Position := Nomor;
  finally
    FIsSyncingNav := False;
  end;

  LoadAyatByID(FCurrentSurahId + ':' + IntToStr(Nomor));
end;

procedure TMainForm.spAyatPriorClick(Sender: TObject);
var
  Nomor: Integer;
begin
  if (FCurrentSurahId = '') or (not TryStrToInt(cbNomorAyat.Text, Nomor)) then Exit;
  if Nomor <= 1 then Exit;

  Dec(Nomor);
  FIsSyncingNav := True;
  try
    cbNomorAyat.ItemIndex := Nomor - 1;
    ScAyat.Position := Nomor;
  finally
    FIsSyncingNav := False;
  end;

  LoadAyatByID(FCurrentSurahId + ':' + IntToStr(Nomor));
end;

procedure TMainForm.cbNomorAyatChange(Sender: TObject);
var
  Nomor: Integer;
begin
  if FIsSyncingNav or (FCurrentSurahId = '') or (not TryStrToInt(cbNomorAyat.Text, Nomor)) then
    Exit;
  FIsSyncingNav := True;
  try
    ScAyat.Position := Nomor;
  finally
    FIsSyncingNav := False;
  end;
  LoadAyatByID(FCurrentSurahId + ':' + IntToStr(Nomor));
end;

procedure TMainForm.ScAyatChange(Sender: TObject);
begin
  if FIsSyncingNav or (FCurrentSurahId = '') then Exit;
  FIsSyncingNav := True;
  try
    if (ScAyat.Position >= 1) and (ScAyat.Position <= cbNomorAyat.Items.Count) then
      cbNomorAyat.ItemIndex := ScAyat.Position - 1;
  finally
    FIsSyncingNav := False;
  end;
  LoadAyatByID(FCurrentSurahId + ':' + IntToStr(ScAyat.Position));
end;

procedure TMainForm.cbQoriChange(Sender: TObject);
begin
  if FCurrentAyahId <> '' then
    LoadAyatByID(FCurrentAyahId);
end;

procedure TMainForm.spHadistNextClick(Sender: TObject);
begin
  if FCurrentHadithIndex < FCurrentHadithCount then
    LoadHadistByNomor(FCurrentHadithIndex + 1, GetActiveHadithCollection);
end;

procedure TMainForm.spHadistPriorClick(Sender: TObject);
begin
  if FCurrentHadithIndex > 1 then
    LoadHadistByNomor(FCurrentHadithIndex - 1, GetActiveHadithCollection);
end;

procedure TMainForm.cbNomorHadistChange(Sender: TObject);
var
  Nomor: Integer;
begin
  if FIsSyncingNav or (not TryStrToInt(cbNomorHadist.Text, Nomor)) then Exit;
  LoadHadistByNomor(Nomor, GetActiveHadithCollection);
end;

procedure TMainForm.ScHadistChange(Sender: TObject);
begin
  if FIsSyncingNav then Exit;
  LoadHadistByNomor(ScHadist.Position, GetActiveHadithCollection);
end;

procedure TMainForm.spFQuranClick(Sender: TObject);
begin
  FActiveSource := csQuran;
  tabMain.Show;
  tbsSurahInfo.Show;
end;

procedure TMainForm.spFHadistClick(Sender: TObject);
begin
  FActiveSource := csHadith;
  tabHadist.Show;
  Sanadset.Show;
  tbsGenerateAI.Show;
  LoadHadistKitab(hcSanadset);
end;

procedure TMainForm.spFTsaqClick(Sender: TObject);
begin
  FActiveSource := csHadith;
  tabHadist.Show;
  Tsaqalayn.Show;
  tbsGenerateAI.Show;
  LoadHadistKitab(hcTsaqalayn);
end;

procedure TMainForm.spQuizClick(Sender: TObject);
begin
  tabQuiz.Show;
  tbsQuiz.Show;
end;

procedure TMainForm.spQuiz1Click(Sender: TObject);
begin
  FormAbout.ShowModal;
end;

procedure TMainForm.spBackClick(Sender: TObject);
begin
  EdgeBrowser.GoBack;
  spBack.Hide;
  spTranslate.Enabled := False;
  spBuatArtikel.Enabled := False;
  tbsSurahInfo.Show;
end;

procedure TMainForm.spBackAyat2Click(Sender: TObject);
begin
  tabMain.Show;
end;

procedure TMainForm.tabTafsirLuasShow(Sender: TObject);
begin
  pnTafsir1.Width := pgMain.Width div 2;
  spTranslate.Enabled := True;
  spBuatArtikel.Enabled := True;

  if not FTafsirBrowserCreated then
  begin
    EDTafsir.CreateBrowser(WVWindowParent2.Handle);
    FTafsirBrowserCreated := True;
  end
  else
    WVWindowParent2.UpdateSize;
end;

procedure TMainForm.tabHadistShow(Sender: TObject);
begin
  spTranslate.Enabled := True;
  spBuatArtikel.Enabled := True;

  if not FHadithBrowserCreated then
  begin
    EDHadist.CreateBrowser(WVWindowParent3.Handle);
    FHadithBrowserCreated := True;
  end
  else
    WVWindowParent3.UpdateSize;
end;

procedure TMainForm.tabMainShow(Sender: TObject);
begin
  // Reserved
end;

procedure TMainForm.edCariKataKeyPress(Sender: TObject; var Key: Char);
begin
  if (Key = #13) and (Length(Trim(edCariKata.Text)) > 3) then
  begin
    Key := #0;
    LoadAyatByCariKata(Trim(edCariKata.Text));
    tabMain.Show;
  end;
end;

procedure TMainForm.EdtCariSuratChange(Sender: TObject);
begin
  DMQuranify.FilterKitabTafsir(EdtCariSurat.Text);
end;

procedure TMainForm.ECariKitabChange(Sender: TObject);
begin
  if Sender = ECariKitab then
    DMQuranify.FilterKitabHadith(hcSanadset, ECariKitab.Text)
  else if Sender = ECariKitab1 then
    DMQuranify.FilterKitabHadith(hcTsaqalayn, ECariKitab1.Text);
end;

procedure TMainForm.gKitabCellClick(Column: TColumn);
begin
  if DMQuranify.QryKitabTafsir.IsEmpty then Exit;
  try
    LoadTafsirArabic(FCurrentAyahId);
  except
    on E: Exception do
      OpenDocument(FSupportDir + 'data' + PathDelim + 'tafsirs' + PathDelim +
        DMQuranify.QryKitabTafsir.FieldByName('FileDB').AsString);
  end;
end;

procedure TMainForm.gKitabDblClick(Sender: TObject);
begin
  gKitabCellClick(nil);
end;

procedure TMainForm.GDaftarKitabHadistDblClick(Sender: TObject);
begin
  LoadHadistKitab(hcSanadset);
end;

procedure TMainForm.GDaftarKitabHadistTsaqCellClick(Column: TColumn);
begin
  LoadHadistKitab(hcTsaqalayn);
end;

procedure TMainForm.GDaftarKitabHadistTsaqDblClick(Sender: TObject);
begin
  LoadHadistKitab(hcTsaqalayn);
end;

procedure TMainForm.mnTafsirArabic1Click(Sender: TObject);
begin
  LoadTafsirArabic(FCurrentAyahId);
end;

procedure TMainForm.mnTafsirIndonesia1Click(Sender: TObject);
begin
  LoadTafsirIndonesia(FCurrentAyahId);
end;

procedure TMainForm.mnTerminateClick( Sender: TObject) ;
begin
  Application.Terminate;
end;

{ Legacy Stubs (dipertahankan selama komponen lama masih berada di uq_main.lfm) }

procedure TMainForm.KoneksiAfterConnect(Sender: TObject); begin end;
procedure TMainForm.KoneksihadistAfterConnect(Sender: TObject); begin end;
procedure TMainForm.KoneksitsaqalaynAfterConnect(Sender: TObject); begin end;

procedure TMainForm.MenuItem3Click( Sender: TObject) ;
begin
  OpenDocument(ExtractFilePath(Application.ExeName ) + 'support\help\Quranify_TutorialID.pdf's);
end;

procedure TMainForm.mnAboutClick( Sender: TObject) ;
begin
    FormAbout.ShowModal;
end;

procedure TMainForm.GroupBox2Click(Sender: TObject); begin end;
procedure TMainForm.Panel7Click(Sender: TObject); begin end;
procedure TMainForm.pgMainChange(Sender: TObject); begin end;
procedure TMainForm.rbInsightClick(Sender: TObject); begin end;
procedure TMainForm.TrdAIRun(Sender: TIdThreadComponent); begin end;
procedure TMainForm.TrdAITerminate(Sender: TIdThreadComponent); begin end;

initialization
  GlobalWebView2Loader := TWVLoader.Create(nil);
  GlobalWebView2Loader.UserDataFolder := UTF8Decode(
    IncludeTrailingPathDelimiter(ExtractFileDir(Application.ExeName)) + 'CustomCache'
  );
  GlobalWebView2Loader.StartWebView2;

end.
