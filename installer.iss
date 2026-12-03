; AwayScrcpy installer script (Inno Setup 6)
; Run build.sh first (creates dist\), then: ISCC.exe installer.iss
; Output: installer\AwayScrcpy-Setup-<version>.exe

#define AppName "AwayScrcpy"
#ifndef AppVersion
  #define AppVersion "1.0.0"
#endif

[Setup]
AppId={{6E0B5C0E-6C0B-4B0F-9D57-A3A7C1D2E4F1}
AppName={#AppName}
AppVersion={#AppVersion}
AppVerName={#AppName} {#AppVersion}
AppPublisher=Awaysu
AppPublisherURL=https://www.awaysu.cc/software/awayscrcpy
AppSupportURL=https://github.com/awaysu/AwayScrcpy
VersionInfoVersion={#AppVersion}
DefaultDirName={autopf}\{#AppName}
DefaultGroupName={#AppName}
DisableProgramGroupPage=yes
; Per-user install by default (no admin needed); "all users" can be chosen in the dialog
PrivilegesRequired=lowest
PrivilegesRequiredOverridesAllowed=dialog
ArchitecturesAllowed=x64compatible
ArchitecturesInstallIn64BitMode=x64compatible
LicenseFile=LICENSE
OutputDir=installer
OutputBaseFilename=AwayScrcpy-Setup-{#AppVersion}
SetupIconFile=scrcpy\app\data\icon.ico
UninstallDisplayIcon={app}\scrcpy.exe
Compression=lzma2/max
SolidCompression=yes
WizardStyle=modern

[Tasks]
Name: "desktopicon"; Description: "{cm:CreateDesktopIcon}"; GroupDescription: "{cm:AdditionalIcons}"

[Files]
Source: "dist\*"; DestDir: "{app}"; Flags: ignoreversion recursesubdirs

[Icons]
; Started through scrcpy-noconsole.vbs so that no console window is shown
Name: "{group}\{#AppName}"; Filename: "{sys}\wscript.exe"; Parameters: """{app}\scrcpy-noconsole.vbs"""; WorkingDir: "{app}"; IconFilename: "{app}\scrcpy.exe"
Name: "{group}\{#AppName} (with console)"; Filename: "{app}\scrcpy.exe"; WorkingDir: "{app}"
Name: "{group}\{cm:UninstallProgram,{#AppName}}"; Filename: "{uninstallexe}"
Name: "{autodesktop}\{#AppName}"; Filename: "{sys}\wscript.exe"; Parameters: """{app}\scrcpy-noconsole.vbs"""; WorkingDir: "{app}"; IconFilename: "{app}\scrcpy.exe"; Tasks: desktopicon

[Run]
Filename: "{sys}\wscript.exe"; Parameters: """{app}\scrcpy-noconsole.vbs"""; WorkingDir: "{app}"; Description: "{cm:LaunchProgram,{#AppName}}"; Flags: nowait postinstall skipifsilent unchecked

[UninstallRun]
; Stop the adb server so that adb.exe is not locked during uninstall
Filename: "{app}\adb.exe"; Parameters: "kill-server"; Flags: runhidden; RunOnceId: "KillAdb"
