unit uq_gemini_client;

{$mode objfpc}{$H+}

interface

uses
  Classes, SysUtils, fphttpclient, opensslsockets, fpjson, jsonparser;

type
  TGeminiClient = class
  private
    FLock: TRTLCriticalSection;
    FActiveClient: TFPHTTPClient;
    FActiveRequestId: Int64;
    FKeyFilePath: string;
    FModelName: string;
    FConnectTimeoutMs: Integer;
    FIOTimeoutMs: Integer;
    function PickApiKey: string;
    function BuildRequestPayload(const APrompt: UTF8String): UTF8String;
    function ExtractCandidateText(const AJsonResponse: UTF8String): UTF8String;
  public
    constructor Create(const AKeyFilePath: string;
      const AModelName: string = 'gemini-3.1-flash-lite');
    destructor Destroy; override;
    class function IsConnectedToInternet: Boolean;
    procedure CancelCurrent(const ARequestId: Int64 = 0);
    function GenerateContent(const APrompt: UTF8String; out AOutput: UTF8String;
      out AErrorMsg: string; const ARequestId: Int64 = 0): Boolean;
  end;

implementation

uses
  {$IFDEF MSWINDOWS}
  Windows, WinINet,
  {$ENDIF}
  uq_types;

constructor TGeminiClient.Create(const AKeyFilePath: string;
  const AModelName: string);
begin
  inherited Create;
  InitCriticalSection(FLock);
  FActiveClient := nil;
  FActiveRequestId := 0;
  FKeyFilePath := AKeyFilePath;
  FModelName := AModelName;
  FConnectTimeoutMs := 20000;
  FIOTimeoutMs := 90000;
end;

destructor TGeminiClient.Destroy;
begin
  DoneCriticalSection(FLock);
  inherited Destroy;
end;

procedure TGeminiClient.CancelCurrent(const ARequestId: Int64);
begin
  EnterCriticalSection(FLock);
  try
    if (FActiveClient <> nil) and
       ((ARequestId = 0) or (FActiveRequestId = ARequestId)) then
      FActiveClient.Terminate;
  finally
    LeaveCriticalSection(FLock);
  end;
end;

class function TGeminiClient.IsConnectedToInternet: Boolean;
{$IFDEF MSWINDOWS}
var
  Flags: DWORD;
begin
  Flags := 0;
  Result := InternetGetConnectedState(@Flags, 0);
end;
{$ELSE}
begin
  Result := True;
end;
{$ENDIF}

function TGeminiClient.PickApiKey: string;
var
  Keys: TStringList;
  Idx: Integer;
  Line: string;
begin
  Result := '';
  if not FileExists(FKeyFilePath) then
    raise Exception.CreateFmt('File API Key tidak ditemukan: %s', [FKeyFilePath]);

  Keys := TStringList.Create;
  try
    Keys.LoadFromFile(FKeyFilePath);
    for Idx := Keys.Count - 1 downto 0 do
    begin
      Line := Trim(Keys[Idx]);
      if (Line = '') or (Line[1] = '#') then
        Keys.Delete(Idx);
    end;

    if Keys.Count = 0 then
      raise Exception.Create('File key.inf kosong. Masukkan minimal 1 Gemini API Key.');

    EnterCriticalSection(FLock);
    try
      Idx := Random(Keys.Count);
    finally
      LeaveCriticalSection(FLock);
    end;

    Result := Trim(Keys[Idx]);
  finally
    Keys.Free;
  end;
end;

function TGeminiClient.BuildRequestPayload(const APrompt: UTF8String): UTF8String;
var
  RootObj, ContentObj, PartObj: TJSONObject;
  ContentsArr, PartsArr: TJSONArray;
begin
  RootObj := TJSONObject.Create;
  try
    ContentsArr := TJSONArray.Create;
    ContentObj := TJSONObject.Create;
    PartsArr := TJSONArray.Create;
    PartObj := TJSONObject.Create;

    PartObj.Add('text', APrompt);
    PartsArr.Add(PartObj);
    ContentObj.Add('parts', PartsArr);
    ContentsArr.Add(ContentObj);
    RootObj.Add('contents', ContentsArr);

    Result := RootObj.AsJSON;
  finally
    RootObj.Free;
  end;
end;

function TGeminiClient.ExtractCandidateText(
  const AJsonResponse: UTF8String): UTF8String;
var
  Data, Node: TJSONData;
begin
  Result := '';
  Data := GetJSON(AJsonResponse);
  if Data = nil then
    raise Exception.Create('Respons JSON dari Gemini kosong/tidak valid.');
  try
    Node := Data.FindPath('candidates[0].content.parts[0].text');
    if Node = nil then
      raise Exception.Create('Struktur respons Gemini tidak memiliki candidates[0].text.');
    Result := StripMarkdownCodeFences(Node.AsString);
  finally
    Data.Free;
  end;
end;

function TGeminiClient.GenerateContent(const APrompt: UTF8String;
  out AOutput: UTF8String; out AErrorMsg: string;
  const ARequestId: Int64): Boolean;
var
  Client: TFPHTTPClient;
  RequestStream: TStringStream;
  ResponseStream: TStringStream;
  EndpointUrl, ApiKey: string;
  Payload: UTF8String;
  WasTerminated: Boolean;
begin
  Result := False;
  AOutput := '';
  AErrorMsg := '';
  WasTerminated := False;

  if Trim(APrompt) = '' then
  begin
    AErrorMsg := 'Permintaan/Prompt kosong.';
    Exit;
  end;

  if not IsConnectedToInternet then
  begin
    AErrorMsg := 'Tidak ada koneksi internet.';
    Exit;
  end;

  Client := nil;
  RequestStream := nil;
  ResponseStream := nil;
  try
    ApiKey := PickApiKey;
    EndpointUrl := Format(
      'https://generativelanguage.googleapis.com/v1beta/models/%s:generateContent?key=%s',
      [FModelName, ApiKey]
    );
    Payload := BuildRequestPayload(APrompt);

    Client := TFPHTTPClient.Create(nil);
    RequestStream := TStringStream.Create(Payload);
    ResponseStream := TStringStream.Create('');
    try
      EnterCriticalSection(FLock);
      try
        FActiveClient := Client;
        FActiveRequestId := ARequestId;
      finally
        LeaveCriticalSection(FLock);
      end;

      Client.ConnectTimeout := FConnectTimeoutMs;
      Client.IOTimeout := FIOTimeoutMs;
      Client.AddHeader('Content-Type', 'application/json; charset=utf-8');
      Client.RequestBody := RequestStream;

      Client.Post(EndpointUrl, ResponseStream);

      if Client.Terminated then
      begin
        AErrorMsg := 'Permintaan dibatalkan oleh pengguna.';
        Exit;
      end;

      if Client.ResponseStatusCode <> 200 then
      begin
        AErrorMsg := Format('HTTP %d: %s',
          [Client.ResponseStatusCode, ResponseStream.DataString]);
        Exit;
      end;

      AOutput := ExtractCandidateText(ResponseStream.DataString);
      Result := True;
    finally
      if Client <> nil then
        WasTerminated := Client.Terminated;

      EnterCriticalSection(FLock);
      try
        if FActiveClient = Client then
        begin
          FActiveClient := nil;
          FActiveRequestId := 0;
        end;
      finally
        LeaveCriticalSection(FLock);
      end;

      ResponseStream.Free;
      RequestStream.Free;
      Client.Free;
    end;
  except
    on E: Exception do
    begin
      if WasTerminated then
        AErrorMsg := 'Permintaan dibatalkan oleh pengguna.'
      else
        AErrorMsg := 'Error koneksi AI: ' + E.Message;
      Result := False;
    end;
  end;
end;

initialization
  Randomize;

end.
