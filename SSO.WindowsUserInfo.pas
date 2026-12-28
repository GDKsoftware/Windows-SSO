unit SSO.WindowsUserInfo;

interface

uses SSO.Interfaces;

type
  TWindowsUserInfo = class(TInterfacedObject, IWindowsUserInfo)
  private
    FUsername: string;
    FDomain: string;
    FSource: TUserNameSource;
  public
    constructor Create(const Username: string; const Domain: string; const Source: TUserNameSource);

    function FullQualifiedUserName: string;
    function Username: string;
    function Domain: string;
    function UserFound: Boolean;
    function Source: TUserNameSource;
  end;

implementation


{ TWindowsUserInfo }

constructor TWindowsUserInfo.Create(const Username: string; const Domain: string; const Source: TUserNameSource);
begin
  inherited Create;

  FUsername := Username;
  FDomain   := Domain;
  FSource   := Source;
end;

function TWindowsUserInfo.Domain: string;
begin
  Result := FDomain;
end;

function TWindowsUserInfo.FullQualifiedUserName: string;
begin
  Result := TUPN.Format(FUsername, FDomain);
end;

function TWindowsUserInfo.Source: TUserNameSource;
begin
  Result := FSource;
end;

function TWindowsUserInfo.UserFound: Boolean;
begin
  Result := (FSource <> TUserNameSource.None);
end;

function TWindowsUserInfo.Username: string;
begin
  Result := FUsername;
end;

end.
