; HermesAgent-Setup.nsi — graphical offline installer for
; NousResearch Hermes Agent v1.0.8 on Windows 10/11 x64.
; Built with NSIS 3.13 (Unicode). No BAT/CMD/PowerShell is used anywhere:
; every install step runs inside the installer itself (NSIS + nsExec).

Unicode true
!include "MUI2.nsh"
!include "LogicLib.nsh"
!include "FileFunc.nsh"

Name "Hermes Agent 1.0.8 (Windows Offline)"
OutFile "HermesAgent-Setup.exe"
RequestExecutionLevel user
InstallDir "$LOCALAPPDATA\Programs\HermesAgent"
InstallDirRegKey HKCU "Software\HermesAgent" "InstallDir"
SetCompressor /SOLID lzma

!define UNINST_KEY "Software\Microsoft\Windows\CurrentVersion\Uninstall\HermesAgent"
!define MUI_ICON "payload\hermes.ico"
!define MUI_UNICON "payload\hermes.ico"

!insertmacro MUI_PAGE_WELCOME
!insertmacro MUI_PAGE_LICENSE "..\hermes-agent\LICENSE"
!insertmacro MUI_PAGE_COMPONENTS
!insertmacro MUI_PAGE_DIRECTORY
!insertmacro MUI_PAGE_INSTFILES
!insertmacro MUI_PAGE_FINISH
!insertmacro MUI_UNPAGE_CONFIRM
!insertmacro MUI_UNPAGE_INSTFILES

!insertmacro MUI_LANGUAGE "Farsi"
!insertmacro MUI_LANGUAGE "English"

; ---------------- Components ----------------
InstType "Full (recommended)"
InstType "Minimal (no VC++ runtime)"

Section "Hermes Agent (core)" SEC_CORE
  SectionIn RO 1 2
  SetOutPath "$INSTDIR"
  DetailPrint "در حال کپی فایل‌ها (کاملاً آفلاین)…"
  File /r "payload\*.*"

  SetOutPath "$INSTDIR"
  DetailPrint "نصب آفلاین pip و وابستگی‌ها (بدون هیچ دانلودی)…"
  nsExec::ExecToLog '"$INSTDIR\runtime\python\python.exe" "$INSTDIR\bootstrap\get-pip.py" --no-index --find-links "$INSTDIR\wheels" --no-warn-script-location'
  Pop $0
  ${If} $0 != 0
    DetailPrint "خطر: نصب pip با کد $0 شکست خورد. برای جزییات به این پنجره نگاه کنید."
  ${EndIf}

  nsExec::ExecToLog '"$INSTDIR\runtime\python\python.exe" -m pip install --no-index --find-links "$INSTDIR\wheels" -r "$INSTDIR\wheels\requirements-win.txt" --no-warn-script-location'
  Pop $0
  ${If} $0 != 0
    DetailPrint "خطر: نصب وابستگی‌ها با کد $0 شکست خورد."
  ${EndIf}

  DetailPrint "ساخت پیکربندی پیش‌فرض LM Studio (اگر موجود نباشد)…"
  nsExec::ExecToLog '"$INSTDIR\runtime\python\python.exe" "$INSTDIR\launcher\run_setup_lmcfg.py"'
  Pop $0

  DetailPrint "ایجاد میان‌برها…"
  CreateDirectory "$SMPROGRAMS\Hermes Agent"
  CreateShortcut "$SMPROGRAMS\Hermes Agent\Hermes Agent.lnk" "$INSTDIR\runtime\python\python.exe" '"$INSTDIR\launcher\run_hermes.py"' "$INSTDIR\hermes.ico"
  CreateShortcut "$SMPROGRAMS\Hermes Agent\Hermes Agent Gateway (Background).lnk" "$INSTDIR\runtime\python\pythonw.exe" '"$INSTDIR\launcher\run_gateway.pyw"' "$INSTDIR\hermes.ico"
  CreateShortcut "$SMPROGRAMS\Hermes Agent\راهنمای فارسی.lnk" "$INSTDIR\HERMES-README.txt"
  CreateShortcut "$SMPROGRAMS\Hermes Agent\Uninstall Hermes Agent.lnk" "$INSTDIR\Uninstall.exe"

  ; Registry (per-user)
  WriteRegStr HKCU "Software\HermesAgent" "InstallDir" "$INSTDIR"
  WriteRegStr HKCU "${UNINST_KEY}" "DisplayName" "Hermes Agent 1.0.8 (Windows Offline)"
  WriteRegStr HKCU "${UNINST_KEY}" "DisplayVersion" "1.0.8.0"
  WriteRegStr HKCU "${UNINST_KEY}" "Publisher" "Nous Research (offline packaging)"
  WriteRegStr HKCU "${UNINST_KEY}" "DisplayIcon" "$INSTDIR\hermes.ico"
  WriteRegStr HKCU "${UNINST_KEY}" "UninstallString" '"$INSTDIR\Uninstall.exe"'
  WriteRegStr HKCU "${UNINST_KEY}" "QuietUninstallString" '"$INSTDIR\Uninstall.exe" /S'
  WriteRegDWORD HKCU "${UNINST_KEY}" "NoModify" 1
  WriteRegDWORD HKCU "${UNINST_KEY}" "NoRepair" 1
  ${GetSize} "$INSTDIR" "/S=0K" $0 $1 $2
  IntFmt $0 "0x%08X" $0
  WriteRegDWORD HKCU "${UNINST_KEY}" "EstimatedSize" "$0"

  WriteUninstaller "$INSTDIR\Uninstall.exe"
  DetailPrint "نصب کامل شد."
SectionEnd

Section "Desktop shortcut" SEC_DESKTOP
  SectionIn 1
  CreateShortcut "$DESKTOP\Hermes Agent.lnk" "$INSTDIR\runtime\python\python.exe" '"$INSTDIR\launcher\run_hermes.py"' "$INSTDIR\hermes.ico"
SectionEnd

Section "Microsoft VC++ Redistributable (silent)" SEC_VCR
  SectionIn 1
  DetailPrint "نصب بی‌صدده VC++ Redistributable…"
  nsExec::ExecToLog '"$INSTDIR\tools\vc_redist.x64.exe" /install /quiet /norestart'
  Pop $0
  DetailPrint "vc_redist exit code: $0 (0 یا 1638 یعنی موفق/از قبل نصب است)"
SectionEnd

LangString DESC_SEC_CORE ${LANG_FARSI} "سورس، runtime پایتون، وابستگی‌ها، Git قابل‌حمل و میان‌برهای استارت‌منو"
LangString DESC_SEC_CORE ${LANG_ENGLISH} "Source, portable Python runtime, offline wheels, portable Git and Start Menu shortcuts"
LangString DESC_SEC_DESKTOP ${LANG_FARSI} "میان‌بر دسکتاپ برای اجرای سریع"
LangString DESC_SEC_DESKTOP ${LANG_ENGLISH} "Desktop shortcut for quick launch"
LangString DESC_SEC_VCR ${LANG_FARSI} "نصب بی‌صدده Microsoft VC++ Redistributable (برخی کتابخانه‌ها به آن نیاز دارند)"
LangString DESC_SEC_VCR ${LANG_ENGLISH} "Silent install of Microsoft VC++ Redistributable (needed by some wheels)"

!insertmacro MUI_FUNCTION_DESCRIPTION_BEGIN
  !insertmacro MUI_DESCRIPTION_TEXT ${SEC_CORE} $(DESC_SEC_CORE)
  !insertmacro MUI_DESCRIPTION_TEXT ${SEC_DESKTOP} $(DESC_SEC_DESKTOP)
  !insertmacro MUI_DESCRIPTION_TEXT ${SEC_VCR} $(DESC_SEC_VCR)
!insertmacro MUI_FUNCTION_DESCRIPTION_END

; ---------------- Uninstaller ----------------
Section "Uninstall"
  DetailPrint "حذف میان‌برها…"
  Delete "$DESKTOP\Hermes Agent.lnk"
  Delete "$SMPROGRAMS\Hermes Agent\Hermes Agent.lnk"
  Delete "$SMPROGRAMS\Hermes Agent\Hermes Agent Gateway (Background).lnk"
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
