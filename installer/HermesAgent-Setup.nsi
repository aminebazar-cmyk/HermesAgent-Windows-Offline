; ============================================================
; Hermes Agent - Offline Windows Installer (GUI / webapp edition)
; Upstream: NousResearch/hermes-agent v1.0.8 (MIT)
;   commit a6a705983d77be85fa50121eb5f7768f4f6c321d
; Zero-code-change packaging. Zero network access during install.
;
; Uninstaller: AGGRESSIVE COMPLETE CLEANUP (primary mode)
;   - detects all Hermes-associated components, including system-wide
;     Python, Node.js, Git, package managers, VC++ redistributables,
;     LM Studio + model weights, and other detected AI tools
;   - NO shared-dependency protection: components are removed even when
;     other applications may rely on them, after explicit final
;     confirmation
;   - full removal list -> review -> typed confirmation -> removal
;     -> second verification scan -> report (removed vs remaining)
;   - no automatic backups; backup only on explicit request
; ============================================================

Unicode true
SetCompressor zlib
!define HERMES_VER "1.0.8"
!define HERMES_BUILD "win.2"
!define HERMES_NAME "Hermes Agent"
!define HERMES_UNINSTKEY "HermesAgent"
!define PAYLOAD "..\..\payload"

!include "MUI2.nsh"
!include "LogicLib.nsh"
!include "StrFunc.nsh"
!include "FileFunc.nsh"
!include "nsDialogs.nsh"
!include "WinVer.nsh"

; StrFunc declarations: installer and uninstaller variants
${StrLoc}
${UnStrLoc}

; runtime globals shared with uninstall include
Var LogH            ; uninstall log file handle
Var LogPath
Var RepPath         ; verification report path
Var BackUpWanted    ; explicit backup flag

; uninstaller page macros (must be defined before page inserts)
!include "uninstall.nsh"

Name "${HERMES_NAME} ${HERMES_VER}"
OutFile "..\..\build\HermesAgent-Setup.exe"
InstallDir "$PROGRAMFILES64\${HERMES_NAME}"
InstallDirRegKey HKCU "Software\${HERMES_UNINSTKEY}" "InstallPath"
RequestExecutionLevel admin
ShowInstDetails show
ShowUnInstDetails show
BrandingText "Hermes Agent ${HERMES_VER}-${HERMES_BUILD} | upstream: NousResearch/hermes-agent (MIT)"

!define MUI_ICON "..\..\payload\hermes.ico"
!define MUI_UNICON "..\..\payload\hermes.ico"
!define MUI_ABORTWARNING

Function LaunchGUIAfterInstall
  Exec '"$INSTDIR\runtime\python\pythonw.exe" "$INSTDIR\run_webapp.pyw"'
FunctionEnd

!define MUI_FINISHPAGE_RUN "$INSTDIR\runtime\python\pythonw.exe"
!define MUI_FINISHPAGE_RUN_FUNCTION LaunchGUIAfterInstall

; --- language: Farsi default, English secondary ---
!insertmacro MUI_PAGE_WELCOME
!insertmacro MUI_PAGE_LICENSE "..\..\payload\repo\LICENSE"
!insertmacro MUI_PAGE_DIRECTORY
!insertmacro MUI_PAGE_INSTFILES
!insertmacro MUI_PAGE_FINISH

; uninstaller pages: Welcome -> Components(custom) -> Confirm(custom)
;                   -> InstFiles -> Report(custom) -> Finish
!insertmacro MUI_UNPAGE_WELCOME
!insertmacro UNPAGE_COMPONENTS
!insertmacro UNPAGE_CONFIRM
!insertmacro MUI_UNPAGE_INSTFILES
!insertmacro UNPAGE_REPORT
!insertmacro MUI_UNPAGE_FINISH

!insertmacro MUI_LANGUAGE "Farsi"
!insertmacro MUI_LANGUAGE "English"

LangString LaunchGuiText ${LANG_ENGLISH} "Launch Hermes Agent (GUI)"
LangString LaunchGuiText ${LANG_FARSI} "اجرای هرمس ایجنت (رابط گرافیکی)"


; uninstaller UI strings (must come after the language inserts)
!include "uninstall-strings.nsh"

; uninstaller functions, pages and removal section
!include "uninstall-pages.nsh"

; ============================================
; Installer sections
; ============================================
Section "Hermes Agent (required)" SecMain
  SectionIn RO
  SetOutPath "$INSTDIR"

  ; payload: repo, runtime, webapp renderer, launchers, docs, icon
  File "/oname=$INSTDIR\hermes.ico" "${PAYLOAD}\hermes.ico"
  File /r "${PAYLOAD}\repo"
  File /r "${PAYLOAD}\runtime"
  File /r "${PAYLOAD}\webapp"
  File /r "${PAYLOAD}\docs"
  File "${PAYLOAD}\run_hermes.py"
  File "${PAYLOAD}\run_webapp.pyw"
  File "${PAYLOAD}\run_setup_lmcfg.py"
  File "${PAYLOAD}\VERSION.txt"

  ; Microsoft VC++ 2015-2022 redistributable (needed by bundled runtime wheels)
  DetailPrint "Installing Microsoft Visual C++ Redistributable (silent)..."
  ExecWait '"$INSTDIR\runtime\vc_redist.x64.exe" /install /quiet /norestart'
  DetailPrint "VC++ redistributable done."

  ; registry: product + uninstall entries
  WriteRegStr HKCU "Software\${HERMES_UNINSTKEY}" "InstallPath" "$INSTDIR"
  WriteRegStr HKCU "Software\${HERMES_UNINSTKEY}" "Version" "${HERMES_VER}-${HERMES_BUILD}"
  WriteRegStr HKCU "Software\Microsoft\Windows\CurrentVersion\Uninstall\${HERMES_UNINSTKEY}" "DisplayName" "${HERMES_NAME} ${HERMES_VER} (Windows, offline)"
  WriteRegStr HKCU "Software\Microsoft\Windows\CurrentVersion\Uninstall\${HERMES_UNINSTKEY}" "DisplayVersion" "${HERMES_VER}-${HERMES_BUILD}"
  WriteRegStr HKCU "Software\Microsoft\Windows\CurrentVersion\Uninstall\${HERMES_UNINSTKEY}" "Publisher" "Nous Research (upstream, MIT)"
  WriteRegStr HKCU "Software\Microsoft\Windows\CurrentVersion\Uninstall\${HERMES_UNINSTKEY}" "URLInfoAbout" "https://github.com/NousResearch/hermes-agent"
  WriteRegStr HKCU "Software\Microsoft\Windows\CurrentVersion\Uninstall\${HERMES_UNINSTKEY}" "DisplayIcon" "$INSTDIR\hermes.ico"
  WriteRegStr HKCU "Software\Microsoft\Windows\CurrentVersion\Uninstall\${HERMES_UNINSTKEY}" "InstallLocation" "$INSTDIR"
  WriteRegStr HKCU "Software\Microsoft\Windows\CurrentVersion\Uninstall\${HERMES_UNINSTKEY}" "UninstallString" '"$INSTDIR\Uninstall.exe"'
  WriteRegStr HKCU "Software\Microsoft\Windows\CurrentVersion\Uninstall\${HERMES_UNINSTKEY}" "QuietUninstallString" '"$INSTDIR\Uninstall.exe" /S'
  ${GetSize} "$INSTDIR" "/S=0K" $0 $1 $2
  IntFmt $0 "0x%08X" $0
  WriteRegDWORD HKCU "Software\Microsoft\Windows\CurrentVersion\Uninstall\${HERMES_UNINSTKEY}" "EstimatedSize" $0

  ; shortcuts (Start Menu + Desktop) - GUI is the primary surface
  CreateDirectory "$SMPROGRAMS\${HERMES_NAME}"
  CreateShortCut "$SMPROGRAMS\${HERMES_NAME}\Hermes Agent (GUI).lnk" \
    "$INSTDIR\runtime\python\pythonw.exe" '"$INSTDIR\run_webapp.pyw"' \
    "$INSTDIR\hermes.ico" 0 SW_SHOWNORMAL "" "Open the Hermes Agent GUI in your browser"
  CreateShortCut "$SMPROGRAMS\${HERMES_NAME}\Hermes Agent (Terminal).lnk" \
    "$INSTDIR\runtime\python\python.exe" '"$INSTDIR\run_hermes.py"' \
    "$INSTDIR\hermes.ico" 0 SW_SHOWNORMAL "" "Run the Hermes Agent CLI"
  CreateShortCut "$SMPROGRAMS\${HERMES_NAME}\LM Studio Setup.lnk" \
    "$INSTDIR\runtime\python\python.exe" '"$INSTDIR\run_setup_lmcfg.py"' \
    "$INSTDIR\hermes.ico" 0 SW_SHOWNORMAL "" "Configure Hermes for local LM Studio"
  CreateShortCut "$SMPROGRAMS\${HERMES_NAME}\Uninstall Hermes Agent.lnk" \
    "$INSTDIR\Uninstall.exe" "" "$INSTDIR\hermes.ico" 0 SW_SHOWNORMAL "" "" "Complete Cleanup uninstaller"
  CreateShortCut "$DESKTOP\Hermes Agent (GUI).lnk" \
    "$INSTDIR\runtime\python\pythonw.exe" '"$INSTDIR\run_webapp.pyw"' \
    "$INSTDIR\hermes.ico" 0 SW_SHOWNORMAL "" "Open the Hermes Agent GUI in your browser"

  WriteUninstaller "$INSTDIR\Uninstall.exe"
SectionEnd
