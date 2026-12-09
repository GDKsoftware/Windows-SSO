unit SSO.NetAPI32.Test;

interface

uses
  DUnitX.TestFramework;

type
  [TestFixture]
  TSSONetAPI32QueryTest = class
  public
    [Test]
    procedure TryGetUsername_LoggedOnUser_ReturnsNameAndLogonDomain;
  end;

implementation

uses
  System.SysUtils,
  Winapi.Windows,
  SSO.Interfaces,
  SSO.NetAPI32,
  SSO.Tests.WindowsNames;

procedure TSSONetAPI32QueryTest.TryGetUsername_LoggedOnUser_ReturnsNameAndLogonDomain;
begin
  var SamCompatibleName: string;
  const WindowsHasSamCompatibleName = TWindowsNames.TryGet(NameSamCompatible, SamCompatibleName);
  Assert.IsTrue(WindowsHasSamCompatibleName, 'Windows did not report the logged-on user');

  const Query: ISSOQuery = TSSONetAPI32Query.Create;
  var Username, Domain: string;
  const Found = Query.TryGetUsername(Username, Domain);

  const FoundSamCompatibleName = Format('%s\%s', [Domain, Username]);
  Assert.IsTrue(Found, Query.LastError);
  Assert.AreEqual(SamCompatibleName, FoundSamCompatibleName, True);
end;

end.
