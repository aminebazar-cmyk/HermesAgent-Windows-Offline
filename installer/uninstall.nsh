; ============================================================
; uninstall.nsh - AGGRESSIVE COMPLETE CLEANUP uninstaller core
; Primary mode: remove every detected Hermes-associated component,
; INCLUDING system-wide runtimes and shared dependencies, with no
; shared-dependency protection, after an explicit typed confirmation.
; Scope boundary: only detected cleanup targets and their components
; are touched - never random personal files or Windows system files.
; ============================================================

; ---- component slots ----
; C1  program files            C9  native libs (leftovers)
; C2  hermes data              C10 package caches
; C3  python packages          C11 env vars + registry + shortcuts
; C4  python runtimes  [W]     C12 services/tasks/processes
; C5  node.js + npm    [W]     C13 temp files & leftovers
; C6  pnpm + uv        [W]     C14 LM Studio + weights [W]
; C7  git              [W]     C15 other AI tools    [W]
; C8  VC++ redist      [W]

Var F_C1
Var F_C2
Var F_C3
Var F_C4
Var F_C5
Var F_C6
Var F_C7
Var F_C8
Var F_C9
Var F_C10
Var F_C11
Var F_C12
Var F_C13
Var F_C14
Var F_C15

Var S_C1
Var S_C2
Var S_C3
Var S_C4
Var S_C5
Var S_C6
Var S_C7
Var S_C8
Var S_C9
Var S_C10
Var S_C11
Var S_C12
Var S_C13
Var S_C14
Var S_C15

Var H_C1
Var H_C2
Var H_C3
Var H_C4
Var H_C5
Var H_C6
Var H_C7
Var H_C8
Var H_C9
Var H_C10
Var H_C11
Var H_C12
Var H_C13
Var H_C14
Var H_C15

Var PyList       ; detected python install roots: a|b|c
Var VCList       ; detected VC++ uninstall key names: a|b|c
Var AiList       ; detected other AI tool uninstall key names
Var AiDirs       ; detected other AI tool data dirs
Var LMSKey       ; LM Studio uninstall key name
Var PathKill     ; pipe-separated PATH entries to drop
Var DelEnvList   ; env var names to delete
Var ScanIdx
Var ScanKey
Var ScanVal
Var ScanDisp
Var ScanQ
Var ScanDir
Var RemCount
Var LeftCount
Var RepFile
Var CompDialog
Var ConfirmEdit
Var ReportList
Var BkDir

; ---- uninstall UI strings: moved to uninstall-strings.nsh (loaded after MUI_LANGUAGE) ----

; ---- logging macro: DetailPrint + file (English file text for codepage safety) ----

; ---- uninstaller page macro inserts (used before MUI_LANGUAGE) ----
!macro UNPAGE_COMPONENTS
  UninstPage custom un.CompShow un.CompLeave
!macroend
!define UNPAGE_COMPONENTS "!insertmacro UNPAGE_COMPONENTS"

!macro UNPAGE_CONFIRM
  UninstPage custom un.ConfirmShow un.ConfirmLeave
!macroend
!define UNPAGE_CONFIRM "!insertmacro UNPAGE_CONFIRM"

!macro UNPAGE_REPORT
  UninstPage custom un.ReportShow un.ReportLeave
!macroend
!define UNPAGE_REPORT "!insertmacro UNPAGE_REPORT"

!macro UNLOG T
  DetailPrint "${T}"
  ${If} $LogH != ""
    FileWrite $LogH "${T}$\r$\n"
  ${EndIf}
!macroend
!define UNLOG "!insertmacro UNLOG"

!macro UNLOG2 T
  ${If} $LogH != ""
    FileWrite $LogH "${T}$\r$\n"
  ${EndIf}
!macroend
!define UNLOG2 "!insertmacro UNLOG2"

; ============================================================
; un.ScanAll - detection pass (also reused for verification scan)
; Sets F_Cx found-flags, PyList, VCList, AiList, AiDirs, LMSKey.
; ============================================================
Function un.ScanAll
  StrCpy $F_C1 0
  StrCpy $F_C2 0
  StrCpy $F_C3 0
  StrCpy $F_C4 0
  StrCpy $F_C5 0
  StrCpy $F_C6 0
  StrCpy $F_C7 0
  StrCpy $F_C8 0
  StrCpy $F_C9 0
  StrCpy $F_C10 0
  StrCpy $F_C11 0
  StrCpy $F_C12 0
  StrCpy $F_C13 0
  StrCpy $F_C14 0
  StrCpy $F_C15 0
  StrCpy $PyList ""
  StrCpy $VCList ""
  StrCpy $AiList ""
  StrCpy $AiDirs ""
  StrCpy $LMSKey ""

  ; C1: our install directory
  ${If} ${FileExists} "$INSTDIR\repo"
    StrCpy $F_C1 1
  ${EndIf}

  ; C2: Hermes data (%USERPROFILE%\.hermes, HERMES_HOME override)
  ${If} ${FileExists} "$PROFILE\.hermes"
    StrCpy $F_C2 1
  ${EndIf}

  ; C11: registry keys we own
  ClearErrors
  ReadRegStr $ScanVal HKCU "Software\HermesAgent" "InstallPath"
  ${IfNot} ${Errors}
    StrCpy $F_C11 1
  ${EndIf}
  ClearErrors
  ${If} $ScanVal != ""
    StrCpy $F_C11 1
  ${EndIf}

  ; ---- system-wide Python runtimes (C4) + their roots for C3/PATH ----
  StrCpy $ScanIdx 0
  ${Do}
    EnumRegKey $ScanKey HKLM "SOFTWARE\Python\PythonCore" $ScanIdx
    ${If} $ScanKey == ""
      ${Break}
    ${EndIf}
    IntOp $ScanIdx $ScanIdx + 1
    ReadRegStr $ScanDir HKLM "SOFTWARE\Python\PythonCore\$ScanKey\InstallPath" ""
    ${If} $ScanDir != ""
    ${AndIf} ${FileExists} "$ScanDir\python.exe"
      StrCpy $F_C4 1
      StrCpy $F_C3 1
      StrCpy $PyList "$PyList|$ScanDir"
    ${EndIf}
  ${Loop}
  StrCpy $ScanIdx 0
  ${Do}
    EnumRegKey $ScanKey HKCU "SOFTWARE\Python\PythonCore" $ScanIdx
    ${If} $ScanKey == ""
      ${Break}
    ${EndIf}
    IntOp $ScanIdx $ScanIdx + 1
    ReadRegStr $ScanDir HKCU "SOFTWARE\Python\PythonCore\$ScanKey\InstallPath" ""
    ${If} $ScanDir != ""
    ${AndIf} ${FileExists} "$ScanDir\python.exe"
      StrCpy $F_C4 1
      StrCpy $F_C3 1
      StrCpy $PyList "$PyList|$ScanDir"
    ${EndIf}
  ${Loop}
  ${If} ${FileExists} "$WINDIR\py.exe"
    StrCpy $F_C4 1
  ${EndIf}
  ; trim leading pipe
  StrCpy $ScanVal $PyList 1 0
  ${If} $ScanVal == "|"
    StrCpy $PyList $PyList "" 1
  ${EndIf}

  ; C5: Node.js + npm
  ReadRegStr $ScanDir HKLM "Software\Node.js" "InstallPath"
  ${If} $ScanDir != ""
    StrCpy $F_C5 1
  ${EndIf}
  ${If} ${FileExists} "$PROGRAMFILES64\nodejs\node.exe"
    StrCpy $F_C5 1
  ${EndIf}
  ${If} ${FileExists} "$APPDATA\npm"
    StrCpy $F_C5 1
  ${EndIf}

  ; C6: pnpm / uv
  ${If} ${FileExists} "$LOCALAPPDATA\pnpm"
    StrCpy $F_C6 1
  ${EndIf}
  ${If} ${FileExists} "$LOCALAPPDATA\uv"
    StrCpy $F_C6 1
  ${EndIf}
  ${If} ${FileExists} "$PROFILE\.local\bin\uv.exe"
    StrCpy $F_C6 1
  ${EndIf}

  ; C7: Git
  ReadRegStr $ScanDir HKLM "Software\GitForWindows" "InstallPath"
  ${If} $ScanDir != ""
    StrCpy $F_C7 1
  ${EndIf}
  ${If} ${FileExists} "$PROGRAMFILES64\Git\cmd\git.exe"
    StrCpy $F_C7 1
  ${EndIf}

  ; C10: package caches
  ${If} ${FileExists} "$LOCALAPPDATA\pip\Cache"
    StrCpy $F_C10 1
  ${EndIf}
  ${If} ${FileExists} "$LOCALAPPDATA\npm-cache"
    StrCpy $F_C10 1
  ${EndIf}
  ${If} ${FileExists} "$LOCALAPPDATA\pnpm\store"
    StrCpy $F_C10 1
  ${EndIf}

  ; C13: temp and leftover files
  ${If} ${FileExists} "$TEMP\hermes-agent-*"
    StrCpy $F_C13 1
  ${EndIf}
  ${If} ${FileExists} "$LOCALAPPDATA\HermesAgent"
    StrCpy $F_C13 1
  ${EndIf}

  ; ---- shared uninstall-registry scan: VC++ (C8), LM Studio (C14), other AI tools (C15) ----
  StrCpy $ScanIdx 0
  ${Do}
    EnumRegKey $ScanKey HKLM "SOFTWARE\Microsoft\Windows\CurrentVersion\Uninstall" $ScanIdx
    ${If} $ScanKey == ""
      ${Break}
    ${EndIf}
    IntOp $ScanIdx $ScanIdx + 1
    ReadRegStr $ScanDisp HKLM "SOFTWARE\Microsoft\Windows\CurrentVersion\Uninstall\$ScanKey" "DisplayName"
    Call un.ClassifyUninstallEntry
  ${Loop}
  StrCpy $ScanIdx 0
  ${Do}
    EnumRegKey $ScanKey HKLM "SOFTWARE\WOW6432Node\Microsoft\Windows\CurrentVersion\Uninstall" $ScanIdx
    ${If} $ScanKey == ""
      ${Break}
    ${EndIf}
    IntOp $ScanIdx $ScanIdx + 1
    ReadRegStr $ScanDisp HKLM "SOFTWARE\WOW6432Node\Microsoft\Windows\CurrentVersion\Uninstall\$ScanKey" "DisplayName"
    Call un.ClassifyUninstallEntry
  ${Loop}
  StrCpy $ScanIdx 0
  ${Do}
    EnumRegKey $ScanKey HKCU "SOFTWARE\Microsoft\Windows\CurrentVersion\Uninstall" $ScanIdx
    ${If} $ScanKey == ""
      ${Break}
    ${EndIf}
    IntOp $ScanIdx $ScanIdx + 1
    ReadRegStr $ScanDisp HKCU "SOFTWARE\Microsoft\Windows\CurrentVersion\Uninstall\$ScanKey" "DisplayName"
    Call un.ClassifyUninstallEntry
  ${Loop}

  ; LM Studio directories
  ${If} ${FileExists} "$PROFILE\.lmstudio"
    StrCpy $F_C14 1
  ${EndIf}
  ${If} ${FileExists} "$PROFILE\.cache\lm-studio"
    StrCpy $F_C14 1
  ${EndIf}
  ${If} ${FileExists} "$LOCALAPPDATA\Programs\LM-Studio"
    StrCpy $F_C14 1
  ${EndIf}

  ; C12: Hermes services (ImagePath containing hermes)
  StrCpy $ScanIdx 0
  ${Do}
    EnumRegKey $ScanKey HKLM "SYSTEM\CurrentControlSet\Services" $ScanIdx
    ${If} $ScanKey == ""
      ${Break}
    ${EndIf}
    IntOp $ScanIdx $ScanIdx + 1
    ReadRegStr $ScanQ HKLM "SYSTEM\CurrentControlSet\Services\$ScanKey" "ImagePath"
    ${If} $ScanQ != ""
      ${UnStrLoc} $ScanVal $ScanQ "hermes" "<"
      ${If} $ScanVal != ""
        StrCpy $F_C12 1
      ${EndIf}
    ${EndIf}
  ${Loop}

  ; C9/C12 secondary: mark services slot found when our install dir python could be a process
  ${If} $F_C1 == 1
    StrCpy $F_C12 1
  ${EndIf}
FunctionEnd

; ---- classify one uninstall registry entry (input: $ScanDisp = DisplayName) ----
Function un.ClassifyUninstallEntry
  ${If} $ScanDisp == ""
    Return
  ${EndIf}
  ; VC++ redistributables
  ${UnStrLoc} $ScanVal $ScanDisp "Microsoft Visual C++" "<"
  ${If} $ScanVal != ""
    StrCpy $F_C8 1
    StrCpy $VCList "$VCList|$ScanKey"
    Return
  ${EndIf}
  ; LM Studio
  ${UnStrLoc} $ScanVal $ScanDisp "LM Studio" "<"
  ${If} $ScanVal != ""
    StrCpy $F_C14 1
    StrCpy $LMSKey "$LMSKey|$ScanKey"
    Return
  ${EndIf}
  ; other AI tools: Ollama / Jan / GPT4All / AnythingLLM / ComfyUI / Open WebUI / llama.cpp
  ${UnStrLoc} $ScanVal $ScanDisp "Ollama" "<"
  ${If} $ScanVal == ""
    ${UnStrLoc} $ScanVal $ScanDisp "GPT4All" "<"
  ${EndIf}
  ${If} $ScanVal == ""
    ${UnStrLoc} $ScanVal $ScanDisp "AnythingLLM" "<"
  ${EndIf}
  ${If} $ScanVal == ""
    ${UnStrLoc} $ScanVal $ScanDisp "ComfyUI" "<"
  ${EndIf}
  ${If} $ScanVal == ""
    ${UnStrLoc} $ScanVal $ScanDisp "Open WebUI" "<"
  ${EndIf}
  ${If} $ScanVal == ""
    ${UnStrLoc} $ScanVal $ScanDisp "llama.cpp" "<"
  ${EndIf}
  ${If} $ScanVal == ""
    ${UnStrLoc} $ScanVal $ScanDisp "Jan" "<"
  ${EndIf}
  ${If} $ScanVal != ""
    StrCpy $F_C15 1
    StrCpy $AiList "$AiList|$ScanKey"
  ${EndIf}
FunctionEnd

; ---- common AI tool data directories (aggressive cleanup of weights/config) ----
Function un.AddAiDirs
  ${If} ${FileExists} "$PROFILE\.ollama"
    StrCpy $AiDirs "$AiDirs|$PROFILE\.ollama"
    StrCpy $F_C15 1
  ${EndIf}
  ${If} ${FileExists} "$LOCALAPPDATA\Ollama"
    StrCpy $AiDirs "$AiDirs|$LOCALAPPDATA\Ollama"
    StrCpy $F_C15 1
  ${EndIf}
  ${If} ${FileExists} "$PROFILE\jan"
    StrCpy $AiDirs "$AiDirs|$PROFILE\jan"
    StrCpy $F_C15 1
  ${EndIf}
  ${If} ${FileExists} "$LOCALAPPDATA\Programs\Jan"
    StrCpy $AiDirs "$AiDirs|$LOCALAPPDATA\Programs\Jan"
    StrCpy $F_C15 1
  ${EndIf}
  ${If} ${FileExists} "$LOCALAPPDATA\Programs\GPT4All"
    StrCpy $AiDirs "$AiDirs|$LOCALAPPDATA\Programs\GPT4All"
    StrCpy $F_C15 1
  ${EndIf}
  ${If} ${FileExists} "$PROFILE\ComfyUI"
    StrCpy $AiDirs "$AiDirs|$PROFILE\ComfyUI"
    StrCpy $F_C15 1
  ${EndIf}
FunctionEnd
