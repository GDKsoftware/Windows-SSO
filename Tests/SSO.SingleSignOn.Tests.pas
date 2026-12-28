unit SSO.SingleSignOn.Tests;

interface

uses
  DUnitX.TestFramework;

type
  [TestFixture]
  TSingleSignOnTests = class
  public
    [Test]
    procedure Create_WithoutFallbackMode_UsesMinimal;

    [Test]
    procedure Create_WithFallbackMode_UsesThatMode;

    [Test]
    procedure CheckUser_LoggedOnUser_ReportsNameFromWindows;
  end;

implementation

uses
  SSO.Interfaces,
  SSO.SingleSignOn;

{ TSingleSignOnTests }

procedure TSingleSignOnTests.Create_WithoutFallbackMode_UsesMinimal;
begin
  const SingleSignOn = TSingleSignOn.Create;
  try
    Assert.AreEqual<TFallbackMode>(TFallbackMode.Minimal, SingleSignOn.FallbackMode);
  finally
    SingleSignOn.Free;
  end;
end;

procedure TSingleSignOnTests.Create_WithFallbackMode_UsesThatMode;
begin
  const SingleSignOn = TSingleSignOn.Create(TFallbackMode.AlwaysReturnSomething);
  try
    Assert.AreEqual<TFallbackMode>(TFallbackMode.AlwaysReturnSomething, SingleSignOn.FallbackMode);
  finally
    SingleSignOn.Free;
  end;
end;

procedure TSingleSignOnTests.CheckUser_LoggedOnUser_ReportsNameFromWindows;
begin
  var ReportedUser: IWindowsUserInfo;

  TSimpleSingleSignOn.CheckUser(
    procedure(UserInfo: IWindowsUserInfo)
    begin
      ReportedUser := UserInfo;
    end);

  const NameComesFromWindows = (ReportedUser.Source in [TUserNameSource.SecurityAPI, TUserNameSource.NetworkAPI]);
  Assert.IsTrue(ReportedUser.UserFound, 'Windows did not report the logged-on user');
  Assert.IsTrue(NameComesFromWindows, 'The name of the logged-on user did not come from a Windows API');
end;

end.
