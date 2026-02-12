; instalador_windows.iss
[Setup]
AppName=Kardex SMP
AppVersion=1.0
DefaultDirName={pf}\KardexSMP
DefaultGroupName=Kardex SMP
UninstallDisplayIcon={app}\kardexsmp.exe
Compression=lzma2
SolidCompression=yes
OutputDir=installers
OutputBaseFilename=KardexSMP_Windows_1.0

[Files]
Source: "build\windows\x64\runner\Release\*"; DestDir: "{app}"; Flags: ignoreversion recursesubdirs
Source: "C:\Users\futbo\backend_kardex\*"; DestDir: "{app}\backend"; Flags: ignoreversion recursesubdirs

[Icons]
Name: "{group}\Kardex SMP"; Filename: "{app}\kardexsmp.exe"
Name: "{group}\Servidor Kardex"; Filename: "{app}\backend\main.py"; IconFilename: "{app}\backend\main.py"
Name: "{group}\Desinstalar"; Filename: "{uninstallexe}"

[Run]
Filename: "{app}\kardexsmp.exe"; Description: "Iniciar Kardex SMP"; Flags: postinstall nowait skipifsilent