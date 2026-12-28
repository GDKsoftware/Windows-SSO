unit SSO.Windows.Tests;

interface

uses
  DUnitX.TestFramework,
  SSO.Interfaces;

type
  [TestFixture]
  TSSOWindowsTests = class
  private
    FFoundBySecurityAPI: ISSOQuery;
    FFoundByNetworkAPI: ISSOQuery;
    FFoundInEnvironment: ISSOQuery;
    FNotFound: ISSOQuery;

  public
    [Setup]
    procedure Setup;

    [Test]
    procedure GetUserInfo_SecurityQueryFindsUser_ReportsSecurityAPI;

    [Test]
    procedure GetUserInfo_OnlyNetworkQueryFindsUser_ReportsNetworkAPI;

    [Test]
    procedure GetUserInfo_MinimalModeWindowsQueriesFail_FindsNoUser;

    [Test]
    procedure GetUserInfo_FallbackModeWindowsQueriesFail_ReportsEnvironmentVariables;

    [Test]
    procedure GetUserInfo_FallbackModeAllQueriesFail_FindsNoUser;

    [Test]
    procedure GetUPN_NoUserFound_RaisesSSOException;
  end;

implementation

uses
  SSO.Windows,
  SSO.Tests.FixedQuery;

{ TSSOWindowsTests }

procedure TSSOWindowsTests.Setup;
begin
  FFoundBySecurityAPI := TFixedQuery.CreateFound('alice', 'contoso.example');
  FFoundByNetworkAPI  := TFixedQuery.CreateFound('bob', 'CONTOSO');
  FFoundInEnvironment := TFixedQuery.CreateFound('carol', 'WORKGROUP');
  FNotFound           := TFixedQuery.CreateNotFound;
end;

procedure TSSOWindowsTests.GetUserInfo_SecurityQueryFindsUser_ReportsSecurityAPI;
begin
  const Windows: ISSOComposite = TSSOWindows.Create(TFallbackMode.AlwaysReturnSomething, FFoundBySecurityAPI, FFoundByNetworkAPI, FFoundInEnvironment);

  const UserInfo = Windows.GetUserInfo;

  Assert.IsTrue(UserInfo.UserFound);
  Assert.AreEqual<TUserNameSource>(TUserNameSource.SecurityAPI, UserInfo.Source);
  Assert.AreEqual('alice@contoso.example', UserInfo.FullQualifiedUserName);
end;

procedure TSSOWindowsTests.GetUserInfo_OnlyNetworkQueryFindsUser_ReportsNetworkAPI;
begin
  const Windows: ISSOComposite = TSSOWindows.Create(TFallbackMode.AlwaysReturnSomething, FNotFound, FFoundByNetworkAPI, FFoundInEnvironment);

  const UserInfo = Windows.GetUserInfo;

  Assert.IsTrue(UserInfo.UserFound);
  Assert.AreEqual<TUserNameSource>(TUserNameSource.NetworkAPI, UserInfo.Source);
  Assert.AreEqual('bob@CONTOSO', UserInfo.FullQualifiedUserName);
end;

procedure TSSOWindowsTests.GetUserInfo_MinimalModeWindowsQueriesFail_FindsNoUser;
begin
  const Windows: ISSOComposite = TSSOWindows.Create(TFallbackMode.Minimal, FNotFound, FNotFound, FFoundInEnvironment);

  const UserInfo = Windows.GetUserInfo;

  Assert.IsFalse(UserInfo.UserFound);
  Assert.AreEqual<TUserNameSource>(TUserNameSource.None, UserInfo.Source);
  Assert.IsEmpty(UserInfo.Username);
  Assert.IsEmpty(UserInfo.Domain);
end;

procedure TSSOWindowsTests.GetUserInfo_FallbackModeWindowsQueriesFail_ReportsEnvironmentVariables;
begin
  const Windows: ISSOComposite = TSSOWindows.Create(TFallbackMode.AlwaysReturnSomething, FNotFound, FNotFound, FFoundInEnvironment);

  const UserInfo = Windows.GetUserInfo;

  Assert.IsTrue(UserInfo.UserFound);
  Assert.AreEqual<TUserNameSource>(TUserNameSource.EnvironmentVariables, UserInfo.Source);
  Assert.AreEqual('carol@WORKGROUP', UserInfo.FullQualifiedUserName);
end;

procedure TSSOWindowsTests.GetUserInfo_FallbackModeAllQueriesFail_FindsNoUser;
begin
  const Windows: ISSOComposite = TSSOWindows.Create(TFallbackMode.AlwaysReturnSomething, FNotFound, FNotFound, FNotFound);

  const UserInfo = Windows.GetUserInfo;

  Assert.IsFalse(UserInfo.UserFound);
  Assert.AreEqual<TUserNameSource>(TUserNameSource.None, UserInfo.Source);
end;

procedure TSSOWindowsTests.GetUPN_NoUserFound_RaisesSSOException;
begin
  const Windows: ISSOComposite = TSSOWindows.Create(TFallbackMode.Minimal, FNotFound, FNotFound, FFoundInEnvironment);

  Assert.WillRaise(
    procedure
    begin
      Windows.GetUPN;
    end,
    ESSOException);
end;

end.
