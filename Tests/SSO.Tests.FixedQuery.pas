unit SSO.Tests.FixedQuery;

interface

uses
  SSO.Interfaces;

type
  TFixedQuery = class(TInterfacedObject, ISSOQuery)
  private
    FFound: Boolean;
    FUsername: string;
    FDomain: string;

  public
    constructor CreateFound(const Username: string; const Domain: string);
    constructor CreateNotFound;

    function TryGetUsername(var Username: string; var Domain: string): Boolean;
    function LastError: string;
  end;

implementation

{ TFixedQuery }

constructor TFixedQuery.CreateFound(const Username: string; const Domain: string);
begin
  inherited Create;

  FFound    := True;
  FUsername := Username;
  FDomain   := Domain;
end;

constructor TFixedQuery.CreateNotFound;
begin
  inherited Create;

  FFound := False;
end;

function TFixedQuery.TryGetUsername(var Username: string; var Domain: string): Boolean;
begin
  Result := FFound;

  if FFound then
  begin
    Username := FUsername;
    Domain   := FDomain;
  end;
end;

function TFixedQuery.LastError: string;
begin
  Result := '';
end;

end.
