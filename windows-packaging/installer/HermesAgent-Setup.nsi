; HermesAgent-Setup.nsi — graphical offline installer for the GUI edition
; (Hermes Desktop, bundled variant) of NousResearch Hermes Agent v1.0.8
; on Windows 10/11 x64. Built with NSIS 3.13 (Unicode). No BAT/CMD/PowerShell
; anywhere: every install step runs inside the installer itself.

Unicode true
!include "MUI2.nsh"
!include "LogicLib.nsh"
!include "FileFunc.nsh"

Name "Hermes Agent 1.0.8 (Desktop GUI, Windows Offline)"
OutFile "HermesAgent-Setup.exe"
RequestExecutionLevel user
InstallDir "$LOCALAPPDATA\Programs\HermesAgent"
InstallDirRegKey HKCU "Software\HermesAgent" "InstallDir"
SetCompressor lzma

!define UNINST_KEY "Software\Microsoft\Windows\CurrentVersion\Uninstall\HermesAgent"
!define MUI_ICON "gui-install\resources\icon.ico"
!define MUI_UNICON "gui-install\resources\icon.ico"

!insertmacro MUI_PAGE_WELCOME
!insertmacro MUI_PAGE_LICENSE "gui-install\resources\agent-payload\hermes-agent\LICENSE"
!insertmacro MUI_PAGE_COMPONENTS
!insertmacro MUI_PAGE_DIRECTORY
!insertmacro MUI_PAGE_INSTFILES
!insertmacro MUI_PAGE_FINISH
!insertmacro MUI_UNPAGE_CONFIRM
!insertmacro MUI_UNPAGE_INSTFILES

!insertmacro MUI_LANGUAGE "Farsi"
!insertmacro MUI_LANGUAGE "English"

InstType "Full (recommended)"
InstType "Minimal (no VC++ runtime)"

Section "Hermes Agent Desktop (GUI, offline)" SEC_CORE
  SectionIn RO 1 2
  SetOutPath "$INSTDIR"
  DetailPrint "کپی فایل‌ها (اپ دسکتاپ + payload آفلاین)…"
  File /r "gui-install\*"

  DetailPrint "نصب بی‌صده VC++ Redistributable (برای کتابخانه‌های بومی)…"
  nsExec::ExecToLog '"$INSTDIR\resources\agent-payload\tools\vc_redist.x64.exe" /install /quiet /norestart'
  Pop $0
  DetailPrint "vc_redist exit code: $0 (0 یا 1638 یعنی موفق/از قبل نصب است)"

  DetailPrint "ایجاد میان‌برها…"
  CreateDirectory "$SMPROGRAMS\Hermes Agent"
  CreateShortcut "$SMPROGRAMS\Hermes Agent\Hermes Agent.lnk" "$INSTDIR\Hermes Agent.exe" "" "$INSTDIR\resources\icon.ico"
  CreateShortcut "$SMPROGRAMS\Hermes Agent\Hermes Agent CLI.lnk" "$INSTDIR\resources\agent-payload\bin\hermes.exe" "" "$INSTDIR\resources\icon.ico"
  CreateShortcut "$SMPROGRAMS\Hermes Agent\راهنمای فارسی.lnk" "$INSTDIR\HERMES-README.txt"
  CreateShortcut "$SMPROGRAMS\Hermes Agent\Uninstall Hermes Agent.lnk" "$INSTDIR\Uninstall.exe"

  WriteRegStr HKCU "Software\HermesAgent" "InstallDir" "$INSTDIR"
  WriteRegStr HKCU "${UNINST_KEY}" "DisplayName" "Hermes Agent 1.0.8 (Desktop GUI, Windows Offline)"
  WriteRegStr HKCU "${UNINST_KEY}" "DisplayVersion" "1.0.8.0"
  WriteRegStr HKCU "${UNINST_KEY}" "Publisher" "Nous Research (offline packaging)"
  WriteRegStr HKCU "${UNINST_KEY}" "DisplayIcon" "$INSTDIR\resources\icon.ico"
  WriteRegStr HKCU "${UNINST_KEY}" "UninstallString" '"$INSTDIR\Uninstall.exe"'
  WriteRegStr HKCU "${UNINST_KEY}" "QuietUninstallString" '"$INSTDIR\Uninstall.exe" /S'
  WriteRegDWORD HKCU "${UNINST_KEY}" "NoModify" 1
  WriteRegDWORD HKCU "${UNINST_KEY}" "NoRepair" 1
  ${GetSize} "$INSTDIR" "/S=0K" $0 $1 $2
  IntFmt $0 "0x%08X" $0
  WriteRegDWORD HKCU "${UNINST_KEY}" "EstimatedSize" "$0"

  WriteUninstaller "$INSTDIR\Uninstall.exe"
  DetailPrint "نصب کامل شد — از میان‌بر «Hermes Agent» اجرا کنید."
SectionEnd

Section "Desktop shortcut" SEC_DESKTOP
  SectionIn 1
  CreateShortcut "$DESKTOP\Hermes Agent.lnk" "$INSTDIR\Hermes Agent.exe" "" "$INSTDIR\resources\icon.ico"
SectionEnd

LangString DESC_SEC_CORE ${LANG_FARSI} "اپ دسکتاپ GUI رسمی + runtime پایتون آفلاین + وابستگی‌ها + Git قابل‌حمل"
LangString DESC_SEC_CORE ${LANG_ENGLISH} "Official desktop GUI app + offline Python runtime, wheels and portable Git"
LangString DESC_SEC_DESKTOP ${LANG_FARSI} "میان‌بر دسکتاپ برای اجرای سریع"
LangString DESC_SEC_DESKTOP ${LANG_ENGLISH} "Desktop shortcut for quick launch"

!insertmacro MUI_FUNCTION_DESCRIPTION_BEGIN
  !insertmacro MUI_DESCRIPTION_TEXT ${SEC_CORE} $(DESC_SEC_CORE)
  !insertmacro MUI_DESCRIPTION_TEXT ${SEC_DESKTOP} $(DESC_SEC_DESKTOP)
!insertmacro MUI_FUNCTION_DESCRIPTION_END

Section "Uninstall"
  DetailPrint "حذف میان‌برها…"
  Delete "$DESKTOP\Hermes Agent.lnk"
  Delete "$SMPROGRAMS\Hermes Agent\Hermes Agent.lnk"
  Delete "$SMPROGRAMS\Hermes Agent\Hermes Agent CLI.lnk"
  Delete "$SMPROGRAMS\Hermes Agent\راهنمای فارسی.lnk"
  Delete "$SMPROGRAMS\Hermes Agent\Uninstall Hermes Agent.lnk"
  RMDir "$SMPROGRAMS\Hermes Agent"

  DetailPrint "حذف فایل‌های نصب…"
  RMDir /r "$INSTDIR"
  DeleteRegKey HKCU "${UNINST_KEY}"
  DeleteRegKey /ifempty HKCU "Software\HermesAgent"

  MessageBox MB_YESNO|MB_ICONQUESTION "پیکربندی و داده‌های کاربر (%USERPROFILE%\.hermes) حفظ شود؟" IDYES keep_cfg IDNO rm_cfg
  rm_cfg:
    DetailPrint "حذف پیکربندی کاربر…"
    RMDir /r "$PROFILE\.hermes"
    Goto done
  keep_cfg:
    DetailPrint "پیکربندی کاربر حفظ شد."
  done:
SectionEnd
