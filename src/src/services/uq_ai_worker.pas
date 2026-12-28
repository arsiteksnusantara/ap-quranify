unit uq_ai_worker;

{$mode objfpc}{$H+}

interface

uses
  Classes, SysUtils, uq_types, uq_gemini_client;

type
  TAiWorkerThread = class(TThread)
  private
    FClient: TGeminiClient;
    FRequest: TAiTaskRequest;
    FResult: TAiTaskResult;
    FOnCompleted: TAiCompletedEvent;
    procedure NotifyCompleted;
  protected
    procedure Execute; override;
  public
    constructor Create(AClient: TGeminiClient; const ARequest: TAiTaskRequest;
      AOnCompleted: TAiCompletedEvent);
  end;

implementation

constructor TAiWorkerThread.Create(AClient: TGeminiClient;
  const ARequest: TAiTaskRequest; AOnCompleted: TAiCompletedEvent);
begin
  inherited Create(True);
  FreeOnTerminate := True;
  FClient := AClient;
  FRequest := ARequest;
  FOnCompleted := AOnCompleted;
end;

procedure TAiWorkerThread.NotifyCompleted;
begin
  if Assigned(FOnCompleted) then
    FOnCompleted(FResult);
end;

procedure TAiWorkerThread.Execute;
var
  OutputText: UTF8String;
  ErrMsg: string;
begin
  FResult.Request := FRequest;
  FResult.Success := FClient.GenerateContent(FRequest.Prompt, OutputText, ErrMsg);
  FResult.Content := OutputText;
  FResult.ErrorMessage := ErrMsg;

  if not Terminated then
    Synchronize(@NotifyCompleted);
end;

end.

