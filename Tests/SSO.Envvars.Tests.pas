unit SSO.Envvars.Tests;

interface

uses
  DUnitX.TestFramework;

type
  [TestFixture]
  TSSOEnvvarsQueryTests = class
  private
    FOriginalUsername: string;
    FOriginalDnsDomain: string;
    FOriginalDomain: string;

    procedure SetVariable(const Name: string; const Value: string);

  public
    [Setup]
    procedure Setup;

    [TearDown]
    procedure TearDown;

    [Test]
    procedure TryGetUsername_NameAndDomainSet_ReturnsBoth;

    [Test]
    procedure TryGetUsername_DnsDomainSet_ReturnsDnsDomain;

    [Test]
    [TestCase('NoUserName', ',CONTOSO')]
    [TestCase('NoDomain', 'alice,')]
    [TestCase('NoUserNameAndNoDomain', ',')]
    procedure TryGetUsername_NameOrDomainMissing_ReturnsFalse(const EnvironmentUsername: string; const EnvironmentDomain: string);
  end;

implementation

uses
  System.SysUtils,
  Winapi.Windows,
  SSO.Interfaces,
  SSO.Envvars;

const
  UsernameVariable  = 'USERNAME';
  DnsDomainVariable = 'USERDNSDOMAIN';
  DomainVariable    = 'USERDOMAIN';

  SampleUsername  = 'alice';
  SampleDnsDomain = 'contoso.example';
  SampleDomain    = 'CONTOSO';

{ TSSOEnvvarsQueryTests }

procedure TSSOEnvvarsQueryTests.Setup;
begin
  FOriginalUsername  := GetEnvironmentVariable(UsernameVariable);
  FOriginalDnsDomain := GetEnvironmentVariable(DnsDomainVariable);
  FOriginalDomain    := GetEnvironmentVariable(DomainVariable);
end;

procedure TSSOEnvvarsQueryTests.TearDown;
begin
  SetVariable(UsernameVariable, FOriginalUsername);
  SetVariable(DnsDomainVariable, FOriginalDnsDomain);
  SetVariable(DomainVariable, FOriginalDomain);
end;

// Changes the variable of this process only; an empty value removes it.
procedure TSSOEnvvarsQueryTests.SetVariable(const Name: string; const Value: string);
begin
  if Value.IsEmpty then
    SetEnvironmentVariable(PChar(Name), nil)
  else
    SetEnvironmentVariable(PChar(Name), PChar(Value));
end;

procedure TSSOEnvvarsQueryTests.TryGetUsername_NameAndDomainSet_ReturnsBoth;
begin
  SetVariable(UsernameVariable, SampleUsername);
  SetVariable(DnsDomainVariable, '');
  SetVariable(DomainVariable, SampleDomain);

  const Query: ISSOQuery = TSSOEnvvarsQuery.Create;
  var Username, Domain: string;
  const Found = Query.TryGetUsername(Username, Domain);

  Assert.IsTrue(Found, Query.LastError);
  Assert.AreEqual(SampleUsername, Username);
  Assert.AreEqual(SampleDomain, Domain);
end;

procedure TSSOEnvvarsQueryTests.TryGetUsername_DnsDomainSet_ReturnsDnsDomain;
begin
  SetVariable(UsernameVariable, SampleUsername);
  SetVariable(DnsDomainVariable, SampleDnsDomain);
  SetVariable(DomainVariable, SampleDomain);

  const Query: ISSOQuery = TSSOEnvvarsQuery.Create;
  var Username, Domain: string;
  const Found = Query.TryGetUsername(Username, Domain);

  Assert.IsTrue(Found, Query.LastError);
  Assert.AreEqual(SampleDnsDomain, Domain);
end;

procedure TSSOEnvvarsQueryTests.TryGetUsername_NameOrDomainMissing_ReturnsFalse(const EnvironmentUsername: string; const EnvironmentDomain: string);
begin
  SetVariable(UsernameVariable, EnvironmentUsername);
  SetVariable(DnsDomainVariable, '');
  SetVariable(DomainVariable, EnvironmentDomain);

  const Query: ISSOQuery = TSSOEnvvarsQuery.Create;
  var Username, Domain: string;
  const Found = Query.TryGetUsername(Username, Domain);

  Assert.IsFalse(Found, 'A missing user name or domain was read as a found user');
  Assert.IsEmpty(Username);
  Assert.IsEmpty(Domain);
end;

end.
