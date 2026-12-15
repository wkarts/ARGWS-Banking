Unicode true
!include "MUI2.nsh"
!ifndef VERSION
!define VERSION "0.3.0"
!endif
Name "ARGWS Banking para Delphi ${VERSION}"
OutFile "../dist/ARGWS-Banking-Delphi-Setup-${VERSION}.exe"
RequestExecutionLevel user
SetCompressor /SOLID lzma
InstallDir "$LOCALAPPDATA\ARGWS\Banking"
VIProductVersion "${VERSION}.0"
VIAddVersionKey "ProductName" "ARGWS Banking"
VIAddVersionKey "CompanyName" "ARGWS"
VIAddVersionKey "LegalCopyright" "Wallace Kleiton"
VIAddVersionKey "FileDescription" "Instalador de componentes Delphi"
VIAddVersionKey "FileVersion" "${VERSION}"
!insertmacro MUI_PAGE_WELCOME
!insertmacro MUI_PAGE_INSTFILES
!insertmacro MUI_PAGE_FINISH
!insertmacro MUI_UNPAGE_CONFIRM
!insertmacro MUI_UNPAGE_INSTFILES
!insertmacro MUI_LANGUAGE "PortugueseBR"
Section "Componente Delphi"
  SetShellVarContext current
  SetOutPath "$INSTDIR\delphi"
  File "../delphi/*.dpr"
  File "../delphi/*.dpk"
  File "../delphi/*.pas"
  File "../delphi/*.inc"
  SetOutPath "$INSTDIR"
  File "Delphi.ps1"
  File "../docs/INSTALACAO.md"
  File "../docs/CONFIGURACAO.md"
  File "../examples/profile.example.json"
  WriteUninstaller "$INSTDIR\Uninstall.exe"
  WriteRegStr HKCU "Software\Microsoft\Windows\CurrentVersion\Uninstall\ARGWSBanking" "DisplayName" "ARGWS Banking Delphi"
  WriteRegStr HKCU "Software\Microsoft\Windows\CurrentVersion\Uninstall\ARGWSBanking" "DisplayVersion" "${VERSION}"
  WriteRegStr HKCU "Software\Microsoft\Windows\CurrentVersion\Uninstall\ARGWSBanking" "UninstallString" '$\"$INSTDIR\Uninstall.exe$\"'
  nsExec::ExecToLog '"$SYSDIR\WindowsPowerShell\v1.0\powershell.exe" -NoProfile -NonInteractive -ExecutionPolicy RemoteSigned -File "$INSTDIR\Delphi.ps1" -Action Install'
  Pop $0
  StrCmp $0 "0" done
  StrCmp $0 "2" sourceonly
  MessageBox MB_ICONEXCLAMATION|MB_OK "Falha ao compilar ou registrar algum pacote. Confira os detalhes e feche a IDE antes de tentar novamente." /SD IDOK
  SetErrorLevel 1
  Goto done
sourceonly:
  MessageBox MB_ICONINFORMATION|MB_OK "Delphi não detectado. Os fontes foram instalados em $INSTDIR\delphi." /SD IDOK
done:
SectionEnd
Section "Uninstall"
  nsExec::ExecToLog '"$SYSDIR\WindowsPowerShell\v1.0\powershell.exe" -NoProfile -NonInteractive -ExecutionPolicy RemoteSigned -File "$INSTDIR\Delphi.ps1" -Action Remove'
  Pop $0
  StrCmp $0 "0" clean
  MessageBox MB_ICONEXCLAMATION|MB_OK "Falha ao remover o registro da IDE. Os arquivos foram preservados." /SD IDOK
  Abort
clean:
  DeleteRegKey HKCU "Software\Microsoft\Windows\CurrentVersion\Uninstall\ARGWSBanking"
  Delete "$INSTDIR\registered.json"
  Delete "$INSTDIR\Delphi.ps1"
  Delete "$INSTDIR\INSTALACAO.md"
  Delete "$INSTDIR\CONFIGURACAO.md"
  Delete "$INSTDIR\profile.example.json"
  Delete "$INSTDIR\Uninstall.exe"
  RMDir /r "$INSTDIR\compiled"
  RMDir /r "$INSTDIR\delphi"
  RMDir "$INSTDIR"
SectionEnd
