; Taktloom per-user Windows installer (NSIS 3). Built by scripts/make-installer.sh; no admin rights needed.
; Installs to %LOCALAPPDATA%\Programs\Taktloom, adds Start-menu (and optional desktop) shortcuts, registers .lynx
; projects and offers Taktloom in Explorer's "Open with" for .flp without taking over FL Studio's default.
; The uninstaller removes only what this installer added (settings in %APPDATA%\Taktloom stay).
;
; Defines passed by the script / release workflow: VERSION (e.g. 0.1.3), STAGE (folder with Taktloom.exe, LICENSE,
; THIRD_PARTY.md, optional PRIVACY.md and Demo.lynx), OUTFILE, ICON.

Unicode true
SetCompressor /SOLID lzma
RequestExecutionLevel user
ManifestDPIAware true

!include "MUI2.nsh"
!include "LogicLib.nsh"
!include "Sections.nsh"
!include "TextFunc.nsh"

!define APP "Taktloom" ; the product name shown (v0.1.20 rename); folders, keys and Taktloom.exe keep "Taktloom"
!define PROGID "Taktloom.Project"
!define FLP_PROGID "Taktloom.FLProject"
!define UNINST_KEY "Software\Microsoft\Windows\CurrentVersion\Uninstall\Taktloom"

Name "${APP} ${VERSION}"
OutFile "${OUTFILE}"
InstallDir "$LOCALAPPDATA\Programs\Taktloom"
InstallDirRegKey HKCU "Software\Taktloom" "InstallDir"
BrandingText "Taktloom ${VERSION}"
; a hotfix's version has four numbers already (0.1.31.1): the callers pass VIVERSION, four numbers either way
!ifdef VIVERSION
VIProductVersion "${VIVERSION}"
!else
VIProductVersion "${VERSION}.0"
!endif
VIAddVersionKey "ProductName" "Taktloom"
VIAddVersionKey "FileDescription" "Taktloom installer"
VIAddVersionKey "ProductVersion" "${VERSION}"
VIAddVersionKey "FileVersion" "${VERSION}"
VIAddVersionKey "LegalCopyright" "AGPL-3.0"

!define MUI_ICON "${ICON}"
!define MUI_UNICON "${ICON}"
!define MUI_ABORTWARNING
!define MUI_FINISHPAGE_RUN "$INSTDIR\Taktloom.exe"
!define MUI_FINISHPAGE_RUN_TEXT "$(RunLynx)"

!insertmacro MUI_PAGE_WELCOME
!insertmacro MUI_PAGE_LICENSE "${STAGE}\LICENSE"
!insertmacro MUI_PAGE_COMPONENTS
!insertmacro MUI_PAGE_DIRECTORY
!insertmacro MUI_PAGE_INSTFILES
!insertmacro MUI_PAGE_FINISH
!insertmacro MUI_UNPAGE_CONFIRM
!insertmacro MUI_UNPAGE_INSTFILES

!insertmacro MUI_LANGUAGE "English"
!insertmacro MUI_LANGUAGE "PortugueseBR"

LangString RunLynx ${LANG_ENGLISH} "Start Taktloom"
LangString RunLynx ${LANG_PORTUGUESEBR} "Abrir o Taktloom"
LangString SecApp ${LANG_ENGLISH} "Taktloom (required)"
LangString SecApp ${LANG_PORTUGUESEBR} "Taktloom (obrigatório)"
LangString SecDesktop ${LANG_ENGLISH} "Desktop shortcut"
LangString SecDesktop ${LANG_PORTUGUESEBR} "Atalho na área de trabalho"
LangString SecFlp ${LANG_ENGLISH} "Offer Taktloom in $\"Open with$\" for FL Studio projects (.flp)"
LangString SecFlp ${LANG_PORTUGUESEBR} "Oferecer o Taktloom em $\"Abrir com$\" para projetos do FL Studio (.flp)"
LangString FlpType ${LANG_ENGLISH} "FL Studio project (Taktloom)"
LangString FlpType ${LANG_PORTUGUESEBR} "Projeto do FL Studio (Taktloom)"
LangString StillRunning ${LANG_ENGLISH} "Taktloom is running. Close it and click Retry."
LangString StillRunning ${LANG_PORTUGUESEBR} "O Taktloom está aberto. Feche-o e clique em Repetir."

Function .onInit
    ; the installer's language follows Windows
    System::Call 'kernel32::GetUserDefaultUILanguage() i .r0'
    ${If} $0 == 1046
        StrCpy $LANGUAGE ${LANG_PORTUGUESEBR}
    ${EndIf}
    Call SilentKeepsChoices
FunctionEnd

!macro CheckNotRunning
    ; overwriting a running exe fails: ask to close it first
    retry:
    ClearErrors
    ${If} ${FileExists} "$INSTDIR\Taktloom.exe"
        FileOpen $0 "$INSTDIR\Taktloom.exe" a
        ${If} ${Errors}
            MessageBox MB_RETRYCANCEL|MB_ICONEXCLAMATION "$(StillRunning)" IDRETRY retry
            Abort
        ${EndIf}
        FileClose $0
    ${EndIf}
!macroend

!include "InstalledFiles.nsh" ; round 190nr: installed-files.txt, removing a newer version's leftovers

Section "!$(SecApp)" SecMain
    SectionIn RO
    SetShellVarContext current
    !insertmacro CheckNotRunning
    SetOutPath "$INSTDIR"
    Call RemoveNewerLeftovers
    File "${STAGE}\Taktloom.exe"
    File /nonfatal "${STAGE}\onnxruntime.dll" ; Extract stems from sample
    File "${STAGE}\LICENSE"
    File "${STAGE}\THIRD_PARTY.md"
    File /nonfatal "${STAGE}\PRIVACY.md"
    SetOutPath "$INSTDIR\licenses" ; third-party licence texts (scripts/collect-licenses.sh, round 190nk)
    File /nonfatal /r "${STAGE}\licenses\*"
    SetOutPath "$INSTDIR"
    File /nonfatal "${STAGE}\Demo.lynx"
    File /nonfatal "${STAGE}\Taktloom-bridge32.exe" ; 32-bit plugins run in it (round 176a)
    ; Taktloom ASIO (REA round 97): Taktloom loads it directly; the .bat files register it for other programs (administrator)
    File /nonfatal "${STAGE}\taktloom-asio.dll"
    File /nonfatal "${STAGE}\taktloom-asio32.dll" ; for 32-bit programs (REA round 106)
    File /nonfatal "${STAGE}\Register Taktloom ASIO.bat"
    File /nonfatal "${STAGE}\Unregister Taktloom ASIO.bat"
    WriteUninstaller "$INSTDIR\Uninstall.exe"
    Call WriteInstalledFiles

    CreateShortCut "$SMPROGRAMS\Taktloom.lnk" "$INSTDIR\Taktloom.exe" "" "$INSTDIR\Taktloom.exe" 0

    ; .lynx projects (Taktloom itself keeps this up to date at every start, too)
    WriteRegStr HKCU "Software\Classes\.lynx" "" "${PROGID}"
    WriteRegStr HKCU "Software\Classes\.lynx" "Content Type" "application/x-lynx-project"
    WriteRegStr HKCU "Software\Classes\${PROGID}" "" "Taktloom Project"
    WriteRegStr HKCU "Software\Classes\${PROGID}\DefaultIcon" "" '"$INSTDIR\Taktloom.exe",-2'
    WriteRegStr HKCU "Software\Classes\${PROGID}\shell\open\command" "" '"$INSTDIR\Taktloom.exe" "%1"'
    ; "Open with" list entry for the app
    WriteRegStr HKCU "Software\Classes\Applications\Taktloom.exe" "FriendlyAppName" "Taktloom"
    WriteRegStr HKCU "Software\Classes\Applications\Taktloom.exe\shell\open\command" "" '"$INSTDIR\Taktloom.exe" "%1"'
    WriteRegStr HKCU "Software\Classes\Applications\Taktloom.exe\SupportedTypes" ".lynx" ""

    WriteRegStr HKCU "Software\Taktloom" "InstallDir" "$INSTDIR"
    WriteRegStr HKCU "${UNINST_KEY}" "DisplayName" "Taktloom"
    WriteRegStr HKCU "${UNINST_KEY}" "DisplayVersion" "${VERSION}"
    WriteRegStr HKCU "${UNINST_KEY}" "Publisher" "Taktloom"
    WriteRegStr HKCU "${UNINST_KEY}" "URLInfoAbout" "https://github.com/nofears00/Taktloom"
    WriteRegStr HKCU "${UNINST_KEY}" "DisplayIcon" '"$INSTDIR\Taktloom.exe",0'
    WriteRegStr HKCU "${UNINST_KEY}" "InstallLocation" "$INSTDIR"
    WriteRegStr HKCU "${UNINST_KEY}" "UninstallString" '"$INSTDIR\Uninstall.exe"'
    WriteRegStr HKCU "${UNINST_KEY}" "QuietUninstallString" '"$INSTDIR\Uninstall.exe" /S'
    WriteRegDWORD HKCU "${UNINST_KEY}" "NoModify" 1
    WriteRegDWORD HKCU "${UNINST_KEY}" "NoRepair" 1
    SectionGetSize ${SecMain} $0
    WriteRegDWORD HKCU "${UNINST_KEY}" "EstimatedSize" $0
SectionEnd

Section "$(SecDesktop)" SecDesktop
    SetShellVarContext current
    Delete "$DESKTOP\Taktloom.lnk"
    CreateShortCut "$DESKTOP\Taktloom.lnk" "$INSTDIR\Taktloom.exe" "" "$INSTDIR\Taktloom.exe" 0
SectionEnd

Section "$(SecFlp)" SecFlp
    ; adds Taktloom to .flp's "Open with" list only: FL Studio stays the default program for .flp
    WriteRegStr HKCU "Software\Classes\${FLP_PROGID}" "" "$(FlpType)"
    WriteRegStr HKCU "Software\Classes\${FLP_PROGID}\DefaultIcon" "" '"$INSTDIR\Taktloom.exe",0'
    WriteRegStr HKCU "Software\Classes\${FLP_PROGID}\shell\open\command" "" '"$INSTDIR\Taktloom.exe" "%1"'
    WriteRegStr HKCU "Software\Classes\.flp\OpenWithProgids" "${FLP_PROGID}" ""
    WriteRegStr HKCU "Software\Classes\Applications\Taktloom.exe\SupportedTypes" ".flp" ""
SectionEnd

Section "-notify"
    System::Call 'shell32::SHChangeNotify(i 0x08000000, i 0, p 0, p 0)'
SectionEnd

Section "Uninstall"
    SetShellVarContext current
    Delete "$INSTDIR\Taktloom.exe"
    Delete "$INSTDIR\Taktloom.pdb"
    Delete "$INSTDIR\LICENSE"
    Delete "$INSTDIR\THIRD_PARTY.md"
    Delete "$INSTDIR\PRIVACY.md"
    RMDir /r "$INSTDIR\licenses"
    Delete "$INSTDIR\Demo.lynx"
    ; Taktloom ASIO registered for other programs: unregister it first (Windows asks for administrator rights).
    ; The 64-bit registration lives in the 64-bit registry view (this uninstaller is a 32-bit program).
    SetRegView 64
    ReadRegStr $0 HKLM "SOFTWARE\ASIO\Taktloom ASIO" "CLSID"
    SetRegView 32
    ${If} $0 != ""
    ${AndIf} ${FileExists} "$INSTDIR\taktloom-asio.dll"
        ExecShellWait "runas" "$WINDIR\Sysnative\regsvr32.exe" '/u /s "$INSTDIR\taktloom-asio.dll"'
    ${EndIf}
    ; the 32-bit registration lives in the 32-bit registry view
    ReadRegStr $0 HKLM "SOFTWARE\ASIO\Taktloom ASIO" "CLSID"
    ${If} $0 != ""
    ${AndIf} ${FileExists} "$INSTDIR\taktloom-asio32.dll"
        ExecShellWait "runas" "$WINDIR\SysWOW64\regsvr32.exe" '/u /s "$INSTDIR\taktloom-asio32.dll"'
    ${EndIf}
    Delete "$INSTDIR\onnxruntime.dll"
    Delete "$INSTDIR\Taktloom-bridge32.exe"
    Delete "$INSTDIR\taktloom-asio.dll"
    Delete "$INSTDIR\taktloom-asio32.dll"
    Delete "$INSTDIR\Register Taktloom ASIO.bat"
    Delete "$INSTDIR\Unregister Taktloom ASIO.bat"
    Delete "$INSTDIR\installed-files.txt"
    Delete "$INSTDIR\Uninstall.exe"
    RMDir "$INSTDIR"
    Delete "$SMPROGRAMS\Taktloom.lnk"
    Delete "$DESKTOP\Taktloom.lnk"
    Delete "$SMPROGRAMS\Taktloom.lnk"
    Delete "$DESKTOP\Taktloom.lnk"

    ; only our own keys and values; .lynx is removed only while it still points at Taktloom
    ReadRegStr $0 HKCU "Software\Classes\.lynx" ""
    ${If} $0 == "${PROGID}"
        DeleteRegKey HKCU "Software\Classes\.lynx"
    ${EndIf}
    DeleteRegKey HKCU "Software\Classes\${PROGID}"
    DeleteRegKey HKCU "Software\Classes\${FLP_PROGID}"
    DeleteRegValue HKCU "Software\Classes\.flp\OpenWithProgids" "${FLP_PROGID}"
    ; (the .flp key itself is FL Studio's: left alone)
    DeleteRegKey HKCU "Software\Classes\Applications\Taktloom.exe"
    DeleteRegKey HKCU "Software\Taktloom"
    DeleteRegKey HKCU "${UNINST_KEY}"
    System::Call 'shell32::SHChangeNotify(i 0x08000000, i 0, p 0, p 0)'
SectionEnd

; A silent install (/S) is Taktloom's in-app update (ui/Updater.h, round 166b): it keeps the choices of the install it
; updates instead of the defaults, so an update never adds a desktop shortcut or the .flp "Open with" entry the user
; left out. (Defined after the sections: it names their indices.)
Function SilentKeepsChoices
    ${If} ${Silent}
        SetShellVarContext current
        ${IfNot} ${FileExists} "$DESKTOP\Taktloom.lnk"
            !insertmacro UnselectSection ${SecDesktop}
        ${EndIf}
        ReadRegStr $0 HKCU "Software\Classes\${FLP_PROGID}" ""
        ${If} $0 == ""
            !insertmacro UnselectSection ${SecFlp}
        ${EndIf}
    ${EndIf}
FunctionEnd
