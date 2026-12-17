#ifndef Payload
  #error Pass /DPayload=<absolute staging directory>
#endif
#define Addin "Software\Microsoft\Office\Outlook\Addins\OutlookAI"
#define Webview "Software\Microsoft\EdgeUpdate\Clients\{F3017226-FE2A-4295-8BDF-00C3A9A7E4C5}"
[Setup]
AppId=Lyric71.OutlookAI.Personal
AppName=OutlookAI Personal
AppVersion=1.0.0-beta.1
AppPublisher=Lyric71
AppPublisherURL=https://github.com/Lyric71/OutlookAI
AppUpdatesURL=https://github.com/Lyric71/OutlookAI/releases
DefaultDirName={localappdata}\Programs\OutlookAI-Personal
DisableDirPage=yes
DisableProgramGroupPage=yes
DisableWelcomePage=no
PrivilegesRequired=lowest
UsePreviousAppDir=no
OutputBaseFilename=OutlookAI-Personal-Setup
MinVersion=10.0
Compression=lzma2
SolidCompression=yes
WizardStyle=modern
CloseApplications=no
RestartApplications=no
UninstallDisplayName=OutlookAI Personal
SetupLogging=no
[Languages]
Name: "en"; MessagesFile: "compiler:Default.isl"
Name: "fr"; MessagesFile: "compiler:Languages\French.isl"
[Messages]
en.WelcomeLabel2=Install the independent OutlookAI Personal beta for classic Outlook on Windows. Only your Windows account is affected.%n%nClose classic Outlook first. After installation you can sign in to ChatGPT using your browser. Email context and dictated audio are sent to OpenAI when you use these features.
fr.WelcomeLabel2=Installez la bêta indépendante OutlookAI Personal dans Outlook classique sous Windows. Seul votre profil Windows est concerné.%n%nFermez Outlook classique avant de continuer. Vous pourrez ensuite connecter ChatGPT dans votre navigateur. Le contexte des messages et la dictée sont transmis à OpenAI lorsque vous utilisez ces fonctions.
[CustomMessages]
en.Connect=Connect ChatGPT
fr.Connect=Connecter ChatGPT
en.CloseOutlook=Save your work and close classic Outlook, then try again.
fr.CloseOutlook=Enregistrez vos brouillons et fermez Outlook classique, puis réessayez.
en.Conflict=An existing OutlookAI installation was found. Setup will not replace it.
fr.Conflict=Une installation OutlookAI existe déjà. Elle sera conservée. Installation annulée.
en.Need=Required component missing
fr.Need=Composant requis manquant
[Files]
Source: "{#Payload}\*"; DestDir: "{app}"; Flags: ignoreversion recursesubdirs
[Icons]
Name: "{userprograms}\OutlookAI Personal\{cm:Connect}"; Filename: "{app}\Connect.exe"
Name: "{userprograms}\OutlookAI Personal\OutlookAI on GitHub"; Filename: "https://github.com/Lyric71/OutlookAI/releases"
[Registry]
Root: HKCU; Subkey: "{#Addin}"; ValueType: string; ValueName: "Description"; ValueData: "OutlookAI Personal"; Flags: uninsdeletevalue uninsdeletekeyifempty
Root: HKCU; Subkey: "{#Addin}"; ValueType: string; ValueName: "FriendlyName"; ValueData: "OutlookAI Personal"; Flags: uninsdeletevalue
Root: HKCU; Subkey: "{#Addin}"; ValueType: string; ValueName: "Manifest"; ValueData: "{code:ManifestPath}"; Flags: uninsdeletevalue
Root: HKCU; Subkey: "{#Addin}"; ValueType: dword; ValueName: "LoadBehavior"; ValueData: "3"; Flags: uninsdeletevalue
[Run]
Filename: "{app}\Connect.exe"; Description: "{cm:Connect}"; Flags: postinstall nowait skipifsilent
[UninstallDelete]
Type: files; Name: "{localappdata}\OutlookAI\Personal\auth.json"
Type: files; Name: "{localappdata}\OutlookAI\Personal\auth.json.tmp"
Type: files; Name: "{localappdata}\OutlookAI\Personal\auth.json.refresh.lock"
Type: files; Name: "{localappdata}\OutlookAI\Personal\config.xml"
Type: files; Name: "{localappdata}\OutlookAI\Personal\config.xml.lock"
Type: files; Name: "{localappdata}\OutlookAI\Personal\models.json"
Type: files; Name: "{localappdata}\OutlookAI\Personal\models.json.lock"
Type: files; Name: "{localappdata}\OutlookAI\Personal\backup\models.json"
Type: files; Name: "{localappdata}\OutlookAI\Personal\backup\models.json.lock"
Type: dirifempty; Name: "{localappdata}\OutlookAI\Personal\backup"
Type: dirifempty; Name: "{localappdata}\OutlookAI\Personal"
[Code]
function ManifestPath(Param: String): String;
begin
  Result := ExpandConstant('{app}\OutlookAI.vsto');
  StringChangeEx(Result, '\', '/', True);
  Result := 'file:///' + Result + '|vstolocal';
end;

function Requirements(): String;
var Existing: String; Release: Cardinal;
begin
  Result := '';
  if not RegKeyExists(HKCR, 'Outlook.Application\CLSID') then
    Result := 'Classic Outlook for Windows'
  else if not RegQueryDWordValue(HKLM32, 'SOFTWARE\Microsoft\NET Framework Setup\NDP\v4\Full', 'Release', Release) or (Release < 461808) then
    Result := '.NET Framework 4.7.2'
  else if not RegKeyExists(HKLM32, 'SOFTWARE\Microsoft\VSTO Runtime Setup\v4R') and not RegKeyExists(HKLM32, 'SOFTWARE\Microsoft\VSTO Runtime Setup\v4') then
    Result := 'Visual Studio Tools for Office Runtime (VSTO)'
  else if not RegValueExists(HKLM32, '{#Webview}', 'pv') and not RegValueExists(HKCU, '{#Webview}', 'pv') then
    Result := 'Microsoft Edge WebView2 Runtime';
  if Result <> '' then Result := CustomMessage('Need') + ' - ' + Result
  else if RegKeyExists(HKLM32, '{#Addin}') or (IsWin64 and RegKeyExists(HKLM64, '{#Addin}')) or
    (RegKeyExists(HKCU, '{#Addin}') and
      (not RegQueryStringValue(HKCU, '{#Addin}', 'Manifest', Existing) or (CompareText(Existing, ManifestPath('')) <> 0))) then
    Result := CustomMessage('Conflict')
  else if FindWindowByClassName('rctrl_renwnd32') <> 0 then Result := CustomMessage('CloseOutlook');
end;

function PrepareToInstall(var NeedsRestart: Boolean): String;
begin
  Result := Requirements();
end;

function InitializeUninstall(): Boolean;
var Existing: String;
begin
  Result := False;
  if FindWindowByClassName('rctrl_renwnd32') <> 0 then begin
    MsgBox(CustomMessage('CloseOutlook'), mbInformation, MB_OK);
    exit;
  end;
  if RegQueryStringValue(HKCU, '{#Addin}', 'Manifest', Existing) and (CompareText(Existing, ManifestPath('')) <> 0) then begin
    MsgBox(CustomMessage('Conflict'), mbInformation, MB_OK);
    exit;
  end;
  Result := True;
end;
