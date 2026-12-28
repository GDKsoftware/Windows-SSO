program SSO.Tests;

{$APPTYPE CONSOLE}
{$STRONGLINKTYPES ON}

{$R *.res}

uses
  System.SysUtils,
  DUnitX.TestFramework,
  DUnitX.Loggers.Console,
  DUnitX.Loggers.Xml.NUnit,
  SSO.Interfaces in '..\SSO.Interfaces.pas',
  SSO.Secur32 in '..\SSO.Secur32.pas',
  SSO.NetAPI32 in '..\SSO.NetAPI32.pas',
  SSO.Envvars in '..\SSO.Envvars.pas',
  SSO.WindowsUserInfo in '..\SSO.WindowsUserInfo.pas',
  SSO.Windows in '..\SSO.Windows.pas',
  SSO.SingleSignOn in '..\SSO.SingleSignOn.pas',
  SSO.Tests.WindowsNames in 'SSO.Tests.WindowsNames.pas',
  SSO.Tests.FixedQuery in 'SSO.Tests.FixedQuery.pas',
  SSO.Secur32.Test in 'SSO.Secur32.Test.pas',
  SSO.NetAPI32.Test in 'SSO.NetAPI32.Test.pas',
  SSO.Envvars.Tests in 'SSO.Envvars.Tests.pas',
  SSO.Windows.Tests in 'SSO.Windows.Tests.pas',
  SSO.SingleSignOn.Tests in 'SSO.SingleSignOn.Tests.pas';

begin
  try
    TDUnitX.CheckCommandLine;

    const Runner = TDUnitX.CreateRunner;
    Runner.UseRTTI          := True;
    Runner.FailsOnNoAsserts := True;

    const QuietConsole               = (TDUnitX.Options.ConsoleMode = TDunitXConsoleMode.Quiet);
    const ConsoleLogger: ITestLogger = TDUnitXConsoleLogger.Create(QuietConsole);
    const XmlLogger: ITestLogger     = TDUnitXXMLNUnitFileLogger.Create(TDUnitX.Options.XMLOutputFile);
    Runner.AddLogger(ConsoleLogger);
    Runner.AddLogger(XmlLogger);

    const Results = Runner.Execute;
    System.ExitCode := Ord(not Results.AllPassed);
  except
    on Error: Exception do
    begin
      System.Writeln(Format('%s: %s', [Error.ClassName, Error.Message]));
      System.ExitCode := 2;
    end;
  end;
end.
