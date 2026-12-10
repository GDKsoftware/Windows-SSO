unit SSO.NetAPI32;

interface

uses
  SSO.Interfaces;

type
  TSSONetAPI32Query = class(TInterfacedObject, ISSOQuery)
  private
    FLastError: string;

    function TryGetLogonUser(out Username: string; out Domain: string): Boolean;
  public
    function TryGetUsername(var Username: string; var Domain: string): Boolean;

    function LastError: string;
  end;

implementation

uses
  WinAPI.Windows,
  System.SysUtils;

function NetApiBufferFree(Buffer: pointer): DWORD; stdcall; external 'netapi32.dll' name 'NetApiBufferFree';
function NetWkstaUserGetInfo(ServerName: PWideChar; Level: DWORD; var Buffer: Pointer): Longint; stdcall; external 'netapi32.dll' name 'NetWkstaUserGetInfo';

type
  TUserInfo = record
    UserName: PWideChar;
    DomainName: PWideChar;
    OtherDomainNames: PWideChar;
    ServerName: PWideChar;
  end;

  PUserInfo = ^TUserInfo;

function TSSONetAPI32Query.TryGetLogonUser(out Username: string; out Domain: string): Boolean;
var
  Userinfo: PUserInfo;
begin
  Result := False;

  if NetWkstaUserGetInfo(nil, 1, Pointer(Userinfo)) = 0 then
  begin
    try
      Username := WideCharToString(Userinfo^.UserName);
      Domain := WideCharToString(Userinfo^.DomainName);

      Result := True;
    finally
      NetApiBufferFree(Userinfo);
    end;
  end;
end;

function TSSONetAPI32Query.LastError: string;
begin
  Result := FLastError;
end;

function TSSONetAPI32Query.TryGetUsername(var Username, Domain: string): Boolean;
var
  LogonUsername: string;
  LogonDomain: string;
begin
  Result := False;

  if TryGetLogonUser(LogonUsername, LogonDomain) then
  begin
    Result := (LogonUsername <> '') and (LogonDomain <> '');
    if Result then
    begin
      Username := LogonUsername;
      Domain := LogonDomain;
    end
    else
    begin
      FLastError := 'NetWkstaUserGetInfo returned no user name or logon domain';
    end;
  end
  else
  begin
    FLastError := 'Call to NetWkstaUserGetInfo failed';
  end;
end;

end.
