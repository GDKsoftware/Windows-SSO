unit SSO.Envvars;

interface

uses
  SSO.Interfaces;

type
  TSSOEnvvarsQuery = class(TInterfacedObject, ISSOQuery)
  public
    function TryGetUsername(var Username: string; var Domain: string): Boolean;

    function LastError: string;
  end;

implementation

uses
  System.SysUtils;

{ TSSOEnvvarsQuery }

function TSSOEnvvarsQuery.LastError: string;
begin
  Result := '';
end;

function TSSOEnvvarsQuery.TryGetUsername(var Username: string; var Domain: string): Boolean;
var
  EnvironmentUsername: string;
  EnvironmentDomain: string;
begin
  EnvironmentUsername := GetEnvironmentVariable('USERNAME');

  EnvironmentDomain := GetEnvironmentVariable('USERDNSDOMAIN');
  if EnvironmentDomain.Trim.IsEmpty then
    EnvironmentDomain := GetEnvironmentVariable('USERDOMAIN');

  Result := not EnvironmentUsername.Trim.IsEmpty and not EnvironmentDomain.Trim.IsEmpty;
  if Result then
  begin
    Username := EnvironmentUsername;
    Domain   := EnvironmentDomain;
  end;
end;

end.
