unit uq_kata;

{$mode ObjFPC}{$H+}

interface

uses
  Classes, SysUtils, DB, Forms, Controls, Graphics, Dialogs, ExtCtrls,
  Buttons, StdCtrls, DBGrids, ZDataset, RxDBGrid, JvNavigationPane,
  uq_types;

type

  { TFrmKata }

  TFrmKata = class(TForm)
    DSDaftarAyatByBasic: TDataSource;
    DSDaftarKataByID: TDataSource;
    DSAyatByBasic: TDataSource;
    DTDaftarAyatByBasic: TZQuery;
    Label1: TLabel;
    Panel1: TPanel;
    Panel2: TPanel;
    GDaftarKataByID: TRxDBGrid;
    GDaftarKataBybasic: TRxDBGrid;
    DTDaftarKataByID: TZQuery;
    pnJudulTafsir5: TJvNavPanelHeader;
    spGoAnalis: TSpeedButton;
    DTAyatByBasic: TZQuery;
    procedure DTDaftarKataByIDAfterOpen(DataSet: TDataSet);
    procedure FormShow(Sender: TObject);
    procedure GDaftarKataBybasicDblClick(Sender: TObject);
    procedure GDaftarKataByIDCellClick(Column: TColumn);
    procedure spBackAyat3Click(Sender: TObject);
    procedure spGoAkarKataClick(Sender: TObject);
    procedure spGoAnalisClick(Sender: TObject);
    procedure spGoVisualClick(Sender: TObject);
  strict private
    FAyahId: string;
    FOnWordSelected: TOnWordSelectedEvent;
    FOnWordAnalyze: TOnWordAnalyzeEvent;
    FOnHtmlPreview: TOnHtmlPreviewEvent;
    procedure LoadDerivedWordsByBasic;
    function TryGetCachedWordAnalysis(const AWord: UTF8String; out AHtml: UTF8String): Boolean;
  public
    // Properti ida tetap disediakan untuk kompatibilitas mundur
    property ida: string read FAyahId write FAyahId;
    property OnWordSelected: TOnWordSelectedEvent read FOnWordSelected write FOnWordSelected;
    property OnWordAnalyze: TOnWordAnalyzeEvent read FOnWordAnalyze write FOnWordAnalyze;
    property OnHtmlPreview: TOnHtmlPreviewEvent read FOnHtmlPreview write FOnHtmlPreview;

    procedure LoadDaftarKata; overload;
    procedure LoadDaftarKata(const AAyahId: string); overload;
  end;

var
  FrmKata: TFrmKata;

implementation

{$R *.lfm}

{ TFrmKata }

procedure TFrmKata.LoadDaftarKata(const AAyahId: string);
begin
  FAyahId := AAyahId;
  LoadDaftarKata;
end;

procedure TFrmKata.LoadDaftarKata;
begin
  DTDaftarKataByID.Close;
  DTDaftarKataByID.ParamByName('ids').AsString := FAyahId;
  DTDaftarKataByID.Open;
end;

procedure TFrmKata.LoadDerivedWordsByBasic;
begin
  DTAyatByBasic.Close;
  if (not DTDaftarKataByID.Active) or DTDaftarKataByID.IsEmpty then
    Exit;

  DTAyatByBasic.ParamByName('basic').AsUTF8String :=
    DTDaftarKataByID.FieldByName('basic').AsUTF8String;
  DTAyatByBasic.Open;
end;

function TFrmKata.TryGetCachedWordAnalysis(const AWord: UTF8String;
  out AHtml: UTF8String): Boolean;
var
  Q: TZQuery;
begin
  Result := False;
  AHtml := '';
  if DTDaftarKataByID.Connection = nil then
    Exit;

  Q := TZQuery.Create(nil);
  try
    Q.Connection := DTDaftarKataByID.Connection;
    Q.SQL.Text := 'SELECT penjelasan FROM analisis_kata WHERE kata = :kata LIMIT 1';
    Q.ParamByName('kata').AsUTF8String := AWord;
    Q.Open;
    if not Q.IsEmpty then
    begin
      AHtml := Trim(Q.FieldByName('penjelasan').AsUTF8String);
      Result := AHtml <> '';
    end;
  finally
    Q.Free;
  end;
end;

procedure TFrmKata.FormShow(Sender: TObject);
begin
  // Pemuatan dipicu eksplisit lewat LoadDaftarKata
end;

procedure TFrmKata.DTDaftarKataByIDAfterOpen(DataSet: TDataSet);
begin
  LoadDerivedWordsByBasic;
end;

procedure TFrmKata.GDaftarKataByIDCellClick(Column: TColumn);
begin
  LoadDerivedWordsByBasic;
end;

procedure TFrmKata.GDaftarKataBybasicDblClick(Sender: TObject);
begin
  if (not DTAyatByBasic.Active) or DTAyatByBasic.IsEmpty then
    Exit;

  if Assigned(FOnWordSelected) then
    FOnWordSelected(DTAyatByBasic.FieldByName('arab_harokat').AsUTF8String);
end;

procedure TFrmKata.spGoAnalisClick(Sender: TObject);
var
  SelectedWord, CachedHtml: UTF8String;
begin
  if (not DTDaftarKataByID.Active) or DTDaftarKataByID.IsEmpty then
    Exit;

  SelectedWord := DTDaftarKataByID.FieldByName('arab_harokat').AsUTF8String;

  if TryGetCachedWordAnalysis(SelectedWord, CachedHtml) then
  begin
    if MessageDlg(
      'Kata ini telah dianalisis sebelumnya. Apakah Anda ingin menganalisis ulang?',
      mtConfirmation, [mbYes, mbNo], 0
    ) = mrYes then
    begin
      if Assigned(FOnWordAnalyze) then
        FOnWordAnalyze(SelectedWord, FAyahId);
    end
    else if Assigned(FOnHtmlPreview) then
      FOnHtmlPreview(CachedHtml);
  end
  else
  begin
    if MessageDlg(
      'Apakah Anda akan membedah linguistik dari kata "' + SelectedWord + '"?',
      mtConfirmation, [mbYes, mbNo], 0
    ) = mrYes then
    begin
      if Assigned(FOnWordAnalyze) then
        FOnWordAnalyze(SelectedWord, FAyahId);
    end;
  end;
end;

procedure TFrmKata.spBackAyat3Click(Sender: TObject);
begin
  Close;
end;

procedure TFrmKata.spGoAkarKataClick(Sender: TObject);
begin
  // Reserved
end;

procedure TFrmKata.spGoVisualClick(Sender: TObject);
begin
  // Reserved
end;

end.

