unit SSO.Tests.WindowsNames;

interface

uses
  Winapi.Windows;

type
  TWindowsNames = class
  public
    class function TryGet(const NameFormat: EXTENDED_NAME_FORMAT; out Name: string): Boolean; static;
  end;

implementation

const
  NameBufferLength = 1024;

class function TWindowsNames.TryGet(const NameFormat: EXTENDED_NAME_FORMAT; out Name: string): Boolean;
begin
  SetLength(Name, NameBufferLength);
  var NameLength: ULONG := NameBufferLength;

  Result := GetUserNameExW(NameFormat, PChar(Name), NameLength);

  if Result then
    SetLength(Name, NameLength)
  else
    Name := '';
end;

end.
