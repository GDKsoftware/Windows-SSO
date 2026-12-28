# Delphi Windows Single Sign-On (SSO) Library

A lightweight Delphi library that looks up the name of the Windows user who runs your application, without asking for credentials. It asks Windows in the application's own process and has a fallback when the first lookup fails.

The library identifies the user; it does not authenticate. Read [What the name proves](#what-the-name-proves) before you use the name to decide what someone may see or do.

## Features

- **Multiple Lookup Methods**: Uses Windows Security API with automatic fallback to Network API
- **Zero User Interaction**: Retrieves user information without prompting for credentials
- **Flexible Fallback Modes**: Accept names from Windows only (default), or also from environment variables
- **Reported Source**: Every result says which lookup method the name comes from
- **Clean Interface Design**: Simple, intuitive API with proper interface-based architecture
- **Cross-Platform Support**: Works with both Win32 and Win64 applications
- **No External Dependencies**: Uses only Windows system DLLs (secur32.dll, netapi32.dll)

## Installation

1. Clone this repository or download the source files
2. Add the SSO units to your Delphi project
3. Ensure your project targets Windows (Win32 or Win64)

## Quick Start

### Simple Usage

The easiest way to get the current Windows user:

```pascal
uses
  SSO.Interfaces,
  SSO.SingleSignOn;

procedure GetCurrentUser;
begin
  TSimpleSingleSignOn.CheckUser(
    procedure(UserInfo: IWindowsUserInfo)
    begin
      if UserInfo.UserFound then
        ShowMessage('Hello, ' + UserInfo.FullQualifiedUserName)
      else
        ShowMessage('Could not determine Windows user');
    end);
end;
```

`CheckUser` accepts a name from the Windows APIs only. Pass a fallback mode as the first argument to also accept a name from environment variables:

```pascal
TSimpleSingleSignOn.CheckUser(TFallbackMode.AlwaysReturnSomething,
  procedure(UserInfo: IWindowsUserInfo)
  begin
    if UserInfo.Source = TUserNameSource.EnvironmentVariables then
      ShowMessage('Name from environment variables: ' + UserInfo.FullQualifiedUserName);
  end);
```

`TSingleSignOn.Create` takes the same optional fallback mode.

### Advanced Usage

For more control over the lookup:

```pascal
uses
  SSO.Interfaces,
  SSO.Windows;

procedure GetUserWithFallback;
var
  SSO: ISSOComposite;
  UserInfo: IWindowsUserInfo;
begin
  SSO := TSSOWindows.Create;
  
  // Choose fallback mode
  SSO.SetFallbackMode(TFallbackMode.AlwaysReturnSomething);
  
  // Get user info
  UserInfo := SSO.GetUserInfo;
  
  if UserInfo.UserFound then
  begin
    WriteLn('Username: ', UserInfo.Username);
    WriteLn('Domain: ', UserInfo.Domain);
    WriteLn('UPN: ', UserInfo.FullQualifiedUserName);
  end;
end;
```

## API Reference

### Main Interfaces

#### `IWindowsUserInfo`
Contains the information of the user who runs the application:
- `Username: string` - The user's login name
- `Domain: string` - The Windows domain name
- `FullQualifiedUserName: string` - Full UPN (user@domain or domain\user format)
- `UserFound: Boolean` - Indicates if user information was successfully retrieved
- `Source: TUserNameSource` - The lookup method the name comes from: `SecurityAPI`, `NetworkAPI`, `EnvironmentVariables`, or `None` when no user was found

#### `ISSOComposite`
Main interface for the lookup:
- `SetFallbackMode(Mode: TFallbackMode)` - Configure fallback behavior
- `GetUPN: string` - Get user principal name (raises exception if not found)
- `GetUserInfo: IWindowsUserInfo` - Get complete user information

### Fallback Modes

- `TFallbackMode.Minimal` - Uses the Windows APIs only (default). When both fail, `UserFound` is `False`, `Source` is `None` and `GetUPN` raises `ESSOException`
- `TFallbackMode.AlwaysReturnSomething` - Falls back to environment variables when both Windows APIs fail. A result needs a user name and a domain; when either is missing, `UserFound` is `False`

`Minimal` is the default of `TSSOWindows`, `TSingleSignOn` and `TSimpleSingleSignOn.CheckUser`.

Whoever starts the application sets its environment variables. Check `Source` and treat a name from `EnvironmentVariables` as a display value, never as proof of who the user is.

## Lookup Methods

The library tries the lookup methods in the following order:

1. **Windows Security API (Secur32.dll)**
   - Primary method using `GetUserNameEx`
   - Most reliable for domain-joined computers

2. **Windows Network API (NetAPI32.dll)**
   - Fallback method using `NetWkstaUserGetInfo`
   - Works when Security API is unavailable

3. **Environment Variables** (optional)
   - Only used when `AlwaysReturnSomething` mode is enabled
   - Reads from the `USERNAME` environment variable, and `USERDNSDOMAIN` or else `USERDOMAIN`

## What the name proves

All lookup methods run inside your application's process, on the user's machine. The result is the name of the Windows account that runs the application, as that machine reports it. No domain controller or server confirms it to your application.

That is enough to:

- Preselect or look up the application user on a machine and in a network you manage
- Skip a login screen where Windows permissions or database permissions of that same Windows account already protect the data

It is not enough to:

- Authenticate a user to a server or a shared database. The client sends a name, and a client can send any name. A server has to establish the identity itself, for example with Windows integrated authentication (SSPI/Negotiate, or a trusted database connection) on the server side
- Tell apart two accounts with the same name on different machines or domains. A local account reports the computer name as its domain, and a computer or domain can carry any name

The lookup methods report the domain in different forms: the Security API gives the UPN suffix (`contoso.com`), the Network API the logon domain (`CONTOSO`), the environment variables the DNS or NetBIOS name. Store and compare the exact value of the method you rely on; a comparison that ignores the domain or accepts any form matches more accounts than the one you mean.

## Example Application

A complete example application is included in the `Examples` folder. To run it:

1. Open `Examples/SingleSignOnExample.dproj` in Delphi
2. Compile and run the application
3. Click "Get User Info" to see the current user's details

## Requirements

- Delphi/RAD Studio (tested with recent versions)
- Windows operating system (Windows 7 or later)
- Target platform: Win32 or Win64

## License

This project is licensed under the MIT License - see the [LICENSE](LICENSE) file for details.

## Contributing

Contributions are welcome! Please feel free to submit a Pull Request.

## Support

For issues, questions, or contributions, please use the GitHub issue tracker.

## Commercial Support

This library is MIT licensed and free to use. For companies that depend on it commercially we offer support and maintenance agreements with guaranteed response times, and sponsored development of features you need. Contact us at [gdksoftware.com/contact-us](https://gdksoftware.com/contact-us) or open an issue to get in touch.
