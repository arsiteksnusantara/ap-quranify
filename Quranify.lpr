program Quranify;

{$mode objfpc}{$H+}

uses
  {$IFDEF UNIX}
  cthreads,
  {$ENDIF}
  {$IFDEF HASAMIGA}
  athreads,
  {$ENDIF}
  Interfaces,
  Forms,
  uWVLoader, indylaz,
  uq_types,
  uq_prompt_builder,
  uq_gemini_client,
  uq_ai_worker,
  uq_html_renderer,
  uq_main,
  uq_surat,
  ui_quiz,
  udr_waiting,
  uq_splash,
  uq_dm, UnitAbout, uq_disclaimer;

{$R *.res}

begin
  RequireDerivedFormResource := True;
  Application.Scaled:=True;
  Application.Initialize;
  if not TFormDisclaimer.ExecuteDisclaimer(nil) then
  Exit;

  // Catatan: GlobalWebView2Loader diinisialisasi di blok initialization uq_main.pas.
  // Hanya MainForm yang di-auto-create; child forms dibuat oleh TMainForm.InitEmbeddedForms.
  Application.CreateForm(TDMQuranify, DMQuranify);
  Application.CreateForm(TMainForm, MainForm);
  Application.CreateForm( TFormAbout, FormAbout) ;
  Application.Run;
end.
