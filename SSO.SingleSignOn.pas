unit SSO.SingleSignOn;

interface

uses
  System.SysUtils,
  SSO.Interfaces;

type
  TSimpleSingleSignOn = class
  public
    class procedure CheckUser(const Action: TProc<IWindowsUserInfo>); overload;
    class procedure CheckUser(const FallbackMode: TFallbackMode; const Action: TProc<IWindowsUserInfo>); overload;
  end;

  TSingleSignOn = class(TInterfacedObject, ISingleSignOn)
  private
    FFallbackMode: TFallbackMode;
  public
    constructor Create; overload;
    constructor Create(const FallbackMode: TFallbackMode); overload;

    procedure CheckUser(const Action: TProc<IWindowsUserInfo>);

    property FallbackMode: TFallbackMode read FFallbackMode;
  end;

implementation

{ TSimpleSingleSignOn }

uses SSO.Windows
{$ifdef TRIAL}
, Vcl.Dialogs
{$endif}
;

class procedure TSimpleSingleSignOn.CheckUser(const Action: TProc<IWindowsUserInfo>);
var
  SingleSignOn: ISingleSignOn;
begin
  SingleSignOn := TSingleSignOn.Create;
  SingleSignOn.CheckUser(Action);
end;

class procedure TSimpleSingleSignOn.CheckUser(const FallbackMode: TFallbackMode; const Action: TProc<IWindowsUserInfo>);
var
  SingleSignOn: ISingleSignOn;
begin
  SingleSignOn := TSingleSignOn.Create(FallbackMode);
  SingleSignOn.CheckUser(Action);
end;

{ TSingleSignOn }

constructor TSingleSignOn.Create;
begin
  Create(TFallbackMode.Minimal);
end;

constructor TSingleSignOn.Create(const FallbackMode: TFallbackMode);
begin
  inherited Create;

  FFallbackMode := FallbackMode;
end;

procedure TSingleSignOn.CheckUser(const Action: TProc<IWindowsUserInfo>);
var
  SSOWindows: ISSOComposite;
  UserInfo: IWindowsUserInfo;
begin
  if not Assigned(Action) then
    raise ESSOException.Create('No action given for user authentication');

  SSOWindows := TSSOWindows.Create(FFallbackMode);
  UserInfo := SSOWindows.GetUserInfo;

  Action(UserInfo);
end;

end.
