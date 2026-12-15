Unicode true
!include "MUI2.nsh"
!include "nsDialogs.nsh"
!include "FileFunc.nsh"
!include "LogicLib.nsh"
!ifndef VERSION
!define VERSION "0.6.2"
!endif
Name "ARGWS Banking para Delphi ${VERSION}"
!ifdef BINDIR
OutFile "../dist/ARGWS-Banking-${TARGET}-${VERSION}.exe"
!else
OutFile "../dist/ARGWS-Banking-Delphi-Setup-${VERSION}.exe"
!endif
RequestExecutionLevel user
SetCompressor /SOLID lzma
InstallDir "$LOCALAPPDATA\ARGWS\Banking"
VIProductVersion "${VERSION}.0"
VIAddVersionKey "ProductName" "ARGWS Banking"
VIAddVersionKey "CompanyName" "ARGWS"
VIAddVersionKey "LegalCopyright" "Wallace Kleiton"
VIAddVersionKey "FileDescription" "Componente Delphi e demonstrativo VCL"
VIAddVersionKey "FileVersion" "${VERSION}"
ShowInstDetails show
!ifndef BINDIR
Var List
Var Manual
Var AutoMode
Var ManualMode
Var SourcesMode
Var Folder
Var Browse
Var Library
Var KeepSources
Var KeepDemo
!endif
Var WithSources
Var SourceDir
Var Choice
Var More
!ifndef BINDIR
Var Count
!endif
Var TextResult
!define PS '"$SYSDIR\WindowsPowerShell\v1.0\powershell.exe" -NoProfile -NonInteractive -ExecutionPolicy RemoteSigned -File'
!define MUI_WELCOMEPAGE_TITLE "ARGWS Banking para Delphi"
!ifdef BINDIR
!define MUI_WELCOMEPAGE_TEXT "Pacotes pré-compilados para a IDE ${TARGET}. A instalação confere a versão do compilador antes de registrar o componente."
!else
!define MUI_WELCOMEPAGE_TEXT "Instale o componente na paleta ARGWS e explore as operações no formulário VCL.$\r$\n$\r$\nEscolha as IDEs na próxima tela. Feche apenas as versões que serão atualizadas.$\r$\n$\r$\nOs exemplos usam dados simulados."
!endif
!insertmacro MUI_PAGE_WELCOME
!ifndef BINDIR
Page custom SelectPage LeavePage
!endif
!insertmacro MUI_PAGE_INSTFILES
!define MUI_FINISHPAGE_TEXT "$TextResult"
!define MUI_FINISHPAGE_RUN
!define MUI_FINISHPAGE_RUN_TEXT "Abrir pasta da instalação"
!define MUI_FINISHPAGE_RUN_FUNCTION OpenFolder
!define MUI_FINISHPAGE_RUN_NOTCHECKED
!insertmacro MUI_PAGE_FINISH
!insertmacro MUI_UNPAGE_CONFIRM
!insertmacro MUI_UNPAGE_INSTFILES
!insertmacro MUI_LANGUAGE "PortugueseBR"

Function OpenFolder
  ExecShell "open" "$INSTDIR"
FunctionEnd
Function .onInit
!ifdef BINDIR
  StrCpy $WithSources 0
  StrCpy $Choice "${TARGET}"
  StrCpy $More '-LibraryPath -Prebuilt "$PLUGINSDIR\delphi"'
!else
  StrCpy $WithSources 1
  StrCpy $Choice "sources"
  ${GetParameters} $0
  ${GetOptions} $0 "/IDE=" $1
  ${If} $1 != ""
    StrCpy $Choice "$1"
    StrCpy $WithSources 0
    StrCpy $More "-LibraryPath"
  ${ElseIf} ${Silent}
    SetErrorLevel 2
    Abort
  ${EndIf}
!endif
FunctionEnd
!ifndef BINDIR
Function EnableMode
  ${NSD_GetState} $AutoMode $0
  EnableWindow $List $0
  ${NSD_GetState} $ManualMode $0
  EnableWindow $Manual $0
  EnableWindow $Folder $0
  EnableWindow $Browse $0
  ${NSD_GetState} $SourcesMode $0
  IntOp $0 $0 ^ 1
  EnableWindow $Library $0
  EnableWindow $KeepSources $0
  EnableWindow $KeepDemo $0
FunctionEnd
Function Toggle
  Pop $0
  Call EnableMode
FunctionEnd
Function BrowseRoot
  Pop $0
  nsDialogs::SelectFolderDialog "Escolha a pasta do Delphi que contém bin e lib" "$PROGRAMFILES"
  Pop $0
  ${If} $0 != "error"
    ${NSD_SetText} $Folder "$0"
  ${EndIf}
FunctionEnd
Function SelectPage
  !insertmacro MUI_HEADER_TEXT "Selecione as IDEs" "Escolha a arquitetura da IDE, que pode ser diferente da aplicação."
  InitPluginsDir
  SetOutPath "$PLUGINSDIR"
  File "Delphi.ps1"
  nsExec::ExecToStack '${PS} "$PLUGINSDIR\Delphi.ps1" -Action Detect -Inventory "$PLUGINSDIR\ides.ini"'
  Pop $0
  Pop $1
  ${If} $0 != 0
    MessageBox MB_ICONEXCLAMATION "Não foi possível consultar o Delphi. Instale os fontes ou verifique o PowerShell.$\r$\n$1"
  ${EndIf}
  nsDialogs::Create 1018
  Pop $0
  ${NSD_CreateRadioButton} 0 0 100% 12u "IDEs detectadas  -  Clique para marcar ou desmarcar uma ou mais"
  Pop $AutoMode
  nsDialogs::CreateControl LISTBOX ${__NSD_ListBox_STYLE}|${LBS_MULTIPLESEL}|${WS_HSCROLL} ${__NSD_ListBox_EXSTYLE} 10u 14u 96% 46u ""
  Pop $List
  SendMessage $List ${LB_SETHORIZONTALEXTENT} 1200 0
  ReadINIStr $Count "$PLUGINSDIR\ides.ini" Detected Count
  StrCpy $0 0
  ${While} $0 < $Count
    ReadINIStr $1 "$PLUGINSDIR\ides.ini" Detected "Title$0"
    SendMessage $List ${LB_ADDSTRING} 0 "STR:$1"
    IntOp $0 $0 + 1
  ${EndWhile}
  ${NSD_CreateRadioButton} 0 65u 100% 11u "Indicar a versão e a pasta do Delphi manualmente"
  Pop $ManualMode
  ${NSD_CreateDropList} 10u 79u 96% 95u ""
  Pop $Manual
  ReadINIStr $2 "$PLUGINSDIR\ides.ini" Manual Count
  StrCpy $0 0
  ${While} $0 < $2
    ReadINIStr $1 "$PLUGINSDIR\ides.ini" Manual "Title$0"
    ${NSD_CB_AddString} $Manual "$1"
    IntOp $0 $0 + 1
  ${EndWhile}
  ${NSD_CB_SetSelectionIndex} $Manual 0
  ${NSD_CreateDirRequest} 10u 98u 73% 13u ""
  Pop $Folder
  ${NSD_CreateBrowseButton} 78% 97u 22% 15u "Procurar..."
  Pop $Browse
  ${NSD_OnClick} $Browse BrowseRoot
  ${NSD_CreateRadioButton} 0 114u 100% 11u "Somente fontes e exemplos, sem alterar as IDEs"
  Pop $SourcesMode
  ${NSD_CreateCheckbox} 0 140u 100% 10u "Adicionar DCUs ao Library Path da IDE selecionada"
  Pop $Library
  ${NSD_Check} $Library
  ${NSD_CreateCheckbox} 0 128u 52% 11u "Instalar também os fontes"
  Pop $KeepSources
  ${NSD_CreateCheckbox} 53% 128u 47% 11u "Manter DemoVCL.exe"
  Pop $KeepDemo
  ${NSD_OnClick} $AutoMode Toggle
  ${NSD_OnClick} $ManualMode Toggle
  ${NSD_OnClick} $SourcesMode Toggle
  ${If} $Count > 0
    ${NSD_Check} $AutoMode
    ${If} $Count = 1
      SendMessage $List ${LB_SETSEL} 1 0
    ${EndIf}
  ${Else}
    EnableWindow $AutoMode 0
    SendMessage $List ${LB_ADDSTRING} 0 "STR:Nenhuma IDE detectada. Indique a pasta abaixo."
    ${If} $2 > 0
      ${NSD_Check} $ManualMode
    ${Else}
      EnableWindow $ManualMode 0
      ${NSD_Check} $SourcesMode
    ${EndIf}
  ${EndIf}
  Call EnableMode
  nsDialogs::Show
FunctionEnd
Function LeavePage
  StrCpy $Choice ""
  StrCpy $More ""
  ${NSD_GetState} $SourcesMode $0
  ${If} $0 = ${BST_CHECKED}
    StrCpy $Choice "sources"
    StrCpy $WithSources 1
    Return
  ${EndIf}
  ${NSD_GetState} $ManualMode $0
  ${If} $0 = ${BST_CHECKED}
    ${NSD_CB_GetSelectionIndex} $Manual $0
    ReadINIStr $Choice "$PLUGINSDIR\ides.ini" Manual "Id$0"
    ${NSD_GetText} $Folder $1
    ${If} $1 == ""
      MessageBox MB_ICONEXCLAMATION "Informe a pasta da IDE."
      Abort
    ${EndIf}
    FileOpen $2 "$PLUGINSDIR\root.txt" w
    FileWriteUTF16LE $2 "$1"
    FileClose $2
    StrCpy $More '-FolderFile "$PLUGINSDIR\root.txt"'
  ${Else}
    StrCpy $0 0
    ${While} $0 < $Count
      SendMessage $List ${LB_GETSEL} $0 0 $1
      ${If} $1 = 1
        ReadINIStr $2 "$PLUGINSDIR\ides.ini" Detected "Id$0"
        ${If} $Choice != ""
          StrCpy $Choice "$Choice,"
        ${EndIf}
        StrCpy $Choice "$Choice$2"
      ${EndIf}
      IntOp $0 $0 + 1
    ${EndWhile}
  ${EndIf}
  ${If} $Choice == ""
    MessageBox MB_ICONEXCLAMATION "Selecione ao menos uma IDE ou escolha somente fontes."
    Abort
  ${EndIf}
  ${NSD_GetState} $KeepSources $WithSources
  ${NSD_GetState} $KeepDemo $0
  ${If} $0 = ${BST_CHECKED}
    StrCpy $More "$More -KeepDemo"
  ${EndIf}
  ${NSD_GetState} $Library $0
  ${If} $0 = ${BST_CHECKED}
    StrCpy $More "$More -LibraryPath"
  ${EndIf}
FunctionEnd

!endif
Section "Componente Delphi"
  SetShellVarContext current
  InitPluginsDir
!ifdef BINDIR
  StrCpy $More '-LibraryPath -Prebuilt "$PLUGINSDIR\delphi"'
!endif
  StrCpy $SourceDir "$PLUGINSDIR\delphi"
  ${If} $WithSources = 1
    StrCpy $SourceDir "$INSTDIR\delphi"
    StrCpy $More "$More -WithSources"
  ${EndIf}
  SetOutPath "$SourceDir"
!ifdef BINDIR
  File "${BINDIR}/ArgwsBankingD.bpl"
  File "${BINDIR}/ArgwsBankingR.bpl"
  File "${BINDIR}/ArgwsBankingR.dcp"
  File "${BINDIR}/ArgwsBanking.dcu"
  File "${BINDIR}/ArgwsJson.dcu"
  File "${BINDIR}/ArgwsAccountEditor.dcu"
  File "${BINDIR}/compiler.txt"
!else
  File "../delphi/*.dpr"
  File "../delphi/*.dpk"
  File "../delphi/*.pas"
  File "../delphi/*.dfm"
  File "../delphi/ArgwsPalette.dcr"
!endif
  SetOutPath "$INSTDIR"
  File "Delphi.ps1"
  ${If} $WithSources = 1
  File "../docs/INSTALACAO.md"
  File "../docs/CONFIGURACAO.md"
  File "../docs/MULTIBANCO.md"
  File "../examples/profile.example.json"
  ${EndIf}
  WriteUninstaller "$INSTDIR\Uninstall.exe"
  WriteRegStr HKCU "Software\Microsoft\Windows\CurrentVersion\Uninstall\ARGWSBanking" "DisplayName" "ARGWS Banking Delphi"
  WriteRegStr HKCU "Software\Microsoft\Windows\CurrentVersion\Uninstall\ARGWSBanking" "DisplayVersion" "${VERSION}"
  WriteRegStr HKCU "Software\Microsoft\Windows\CurrentVersion\Uninstall\ARGWSBanking" "UninstallString" '$\"$INSTDIR\Uninstall.exe$\"'
  StrCpy $TextResult "Fontes instalados em $INSTDIR\delphi.$\r$\nAbra DemoVCL.dpr para executar a demonstração."
  StrCmp $Choice "sources" done
  DetailPrint "IDEs selecionadas: $Choice"
  Delete "$INSTDIR\result.ini"
retry:
  nsExec::ExecToLog '${PS} "$INSTDIR\Delphi.ps1" -Action Install -Source "$SourceDir" -Selection "$Choice" $More'
  Pop $0
  ReadINIStr $1 "$INSTDIR\result.ini" Result Message
  ${If} $0 != 0
    ${If} $1 == ""
      StrCpy $1 "O PowerShell não concluiu o processo (código $0). Consulte os detalhes desta janela."
    ${EndIf}
    IfFileExists "$INSTDIR\installation.log" 0 +3
    IfSilent +2
    ExecShell "open" "$INSTDIR\installation.log"
    MessageBox MB_RETRYCANCEL|MB_ICONSTOP "$1$\r$\n$\r$\nLog em $INSTDIR\installation.log$\r$\nA instalação não foi concluída em todas as IDEs." /SD IDCANCEL IDRETRY retry
    SetErrorLevel 1
    Abort "Registro incompleto. Veja os detalhes acima."
  ${EndIf}
  StrCpy $TextResult "Componente registrado na paleta ARGWS.$\r$\n$1$\r$\n$\r$\nDê dois cliques em TArgwsBankingManager para configurar as contas."
done:
SectionEnd
Section "Uninstall"
  IfFileExists "$INSTDIR\Delphi.ps1" 0 clean
  nsExec::ExecToLog '${PS} "$INSTDIR\Delphi.ps1" -Action Remove'
  Pop $0
  StrCmp $0 "0" clean
  MessageBox MB_ICONEXCLAMATION|MB_OK "Falha ao remover o registro da IDE. Os arquivos foram preservados." /SD IDOK
  Abort
clean:
  DeleteRegKey HKCU "Software\Microsoft\Windows\CurrentVersion\Uninstall\ARGWSBanking"
  Delete "$INSTDIR\registered.json"
  Delete "$INSTDIR\result.ini"
  Delete "$INSTDIR\installation.log"
  Delete "$INSTDIR\Delphi.ps1"
  Delete "$INSTDIR\INSTALACAO.md"
  Delete "$INSTDIR\CONFIGURACAO.md"
  Delete "$INSTDIR\MULTIBANCO.md"
  Delete "$INSTDIR\profile.example.json"
  Delete "$INSTDIR\Uninstall.exe"
  RMDir "$INSTDIR\compiled"
  Delete "$INSTDIR\delphi\Argws.Banking.pas"
  Delete "$INSTDIR\delphi\Argws.Catalog.inc"
  Delete "$INSTDIR\delphi\Argws.Examples.inc"
  Delete "$INSTDIR\delphi\ArgwsExamples.pas"
  Delete "$INSTDIR\delphi\Argws.Methods.inc"
  Delete "$INSTDIR\delphi\Argws.Operations.inc"
  Delete "$INSTDIR\delphi\ArgwsBanking.pas"
  Delete "$INSTDIR\delphi\ArgwsBankingD.dpk"
  Delete "$INSTDIR\delphi\ArgwsBankingR.dpk"
  Delete "$INSTDIR\delphi\ArgwsDemoForm.dfm"
  Delete "$INSTDIR\delphi\ArgwsDemoForm.pas"
  Delete "$INSTDIR\delphi\ArgwsJson.pas"
  Delete "$INSTDIR\delphi\ArgwsRegister.pas"
  Delete "$INSTDIR\delphi\ArgwsPalette.dcr"
  Delete "$INSTDIR\delphi\DemoBanking.dpr"
  Delete "$INSTDIR\delphi\DemoVCL.dpr"
  Delete "$INSTDIR\delphi\TestBanking.dpr"
  Delete "$INSTDIR\delphi\TestComponent.dpr"
  Delete "$INSTDIR\delphi\ArgwsAccountsForm.pas"
  Delete "$INSTDIR\delphi\ArgwsAccountsForm.dfm"
  Delete "$INSTDIR\delphi\TestManager.dpr"
  Delete "$INSTDIR\delphi\Argws.Manager.inc"
  Delete "$INSTDIR\delphi\Argws.PixLocal.inc"
  Delete "$INSTDIR\delphi\Argws.AccountStore.inc"
  Delete "$INSTDIR\delphi\ArgwsAccountEditor.pas"
  Delete "$INSTDIR\delphi\TestAccounts.dpr"
  RMDir "$INSTDIR\delphi"
  RMDir "$INSTDIR"
SectionEnd
