
unit SSO.Windows;

interface

uses
  SSO.Interfaces;

type
  TSSOWindows = class(TInterfacedObject, ISSOComposite)
  private
    FFallbackMode: TFallbackMode;
    FSecurityQuery: ISSOQuery;
    FNetworkQuery: ISSOQuery;
    FEnvironmentQuery: ISSOQuery;
  public
    constructor Create; overload;
    constructor Create(const FallbackMode: TFallbackMode); overload;
    constructor Create(const FallbackMode: TFallbackMode; const SecurityQuery: ISSOQuery; const NetworkQuery: ISSOQuery; const EnvironmentQuery: ISSOQuery); overload;

    procedure SetFallbackMode(const Mode: TFallbackMode);

    function GetUPN: string;
    function GetUserInfo: IWindowsUserInfo;
  end;

implementation

uses
  SSO.NetAPI32,
  SSO.Secur32,
  SSO.Envvars,
  SSO.WindowsUserInfo;

{ TSSOWindows }

constructor TSSOWindows.Create;
begin
  Create(TFallbackMode.Minimal);
end;

constructor TSSOWindows.Create(const FallbackMode: TFallbackMode);
var
  SecurityQuery: ISSOQuery;
  NetworkQuery: ISSOQuery;
  EnvironmentQuery: ISSOQuery;
begin
  SecurityQuery    := TSSOSecur32Query.Create;
  NetworkQuery     := TSSONetAPI32Query.Create;
  EnvironmentQuery := TSSOEnvvarsQuery.Create;

  Create(FallbackMode, SecurityQuery, NetworkQuery, EnvironmentQuery);
end;

constructor TSSOWindows.Create(const FallbackMode: TFallbackMode; const SecurityQuery: ISSOQuery; const NetworkQuery: ISSOQuery; const EnvironmentQuery: ISSOQuery);
begin
  inherited Create;

  FFallbackMode     := FallbackMode;
  FSecurityQuery    := SecurityQuery;
  FNetworkQuery     := NetworkQuery;
  FEnvironmentQuery := EnvironmentQuery;
end;

procedure TSSOWindows.SetFallbackMode(const Mode: TFallbackMode);
begin
  FFallbackMode := Mode;
end;

function TSSOWindows.GetUPN: string;
var
  UserInfo: IWindowsUserInfo;
begin
  UserInfo := GetUserInfo;

  if UserInfo.UserFound then
    Result := UserInfo.FullQualifiedUserName
  else
    raise ESSOException.Create('Could not determine the current Windows user.');
end;

function TSSOWindows.GetUserInfo: IWindowsUserInfo;
var
  Username: string;
  Domain: string;
  Source: TUserNameSource;
  EnvironmentAllowed: Boolean;
begin
  EnvironmentAllowed := (FFallbackMode = TFallbackMode.AlwaysReturnSomething);

  if FSecurityQuery.TryGetUsername(Username, Domain) then
    Source := TUserNameSource.SecurityAPI
  else if FNetworkQuery.TryGetUsername(Username, Domain) then
    Source := TUserNameSource.NetworkAPI
  else if EnvironmentAllowed and FEnvironmentQuery.TryGetUsername(Username, Domain) then
    Source := TUserNameSource.EnvironmentVariables
  else
    Source := TUserNameSource.None;

  Result := TWindowsUserInfo.Create(Username, Domain, Source);
end;

end.
