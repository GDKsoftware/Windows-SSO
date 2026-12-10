unit SSO.Secur32.Test;

interface

uses
  DUnitX.TestFramework;

type
  [TestFixture]
  TSSOSecur32QueryTest = class
  public
    [Test]
    procedure TryGetUsername_ComparedWithWindows_AgreesOnUserPrincipalName;
  end;

implementation

uses
  Winapi.Windows,
  SSO.Interfaces,
  SSO.Secur32,
  SSO.Tests.WindowsNames;

const
  FailedCallMessage = 'Call to GetUserNameEx failed';

procedure TSSOSecur32QueryTest.TryGetUsername_ComparedWithWindows_AgreesOnUserPrincipalName;
begin
  var UserPrincipalName: string;
  const WindowsHasUserPrincipalName = TWindowsNames.TryGet(NameUserPrincipal, UserPrincipalName);

  const Query: ISSOQuery = TSSOSecur32Query.Create;
  var Username, Domain: string;
  const Found = Query.TryGetUsername(Username, Domain);

  if WindowsHasUserPrincipalName then
  begin
    const FoundUserPrincipalName = TUPN.Format(Username, Domain);
    Assert.IsTrue(Found, Query.LastError);
    Assert.AreEqual(UserPrincipalName, FoundUserPrincipalName, False);
  end
  else
  begin
    Assert.IsFalse(Found, 'A failed GetUserNameEx call was read as succeeded');
    Assert.StartsWith(FailedCallMessage, Query.LastError, False);
  end;
end;

end.
