; ---- uninstaller init ----
Function un.onInit
  !insertmacro MUI_UNGETLANGUAGE
  StrCpy $LogH 0
  StrCpy $BackUpWanted 0
  ${GetTime} "" "L" $0 $1 $2 $3 $4 $5 $6
  StrCpy $LogPath "$TEMP\HermesCompleteCleanup-$2$1$0-$4$5$6.log"
  StrCpy $RepPath "$TEMP\HermesCleanupReport-$2$1$0-$4$5$6.txt"
  FileOpen $LogH "$LogPath" w
  ${If} $LogH != 0
    FileWrite $LogH "Hermes Agent Complete Cleanup uninstaller log$\r$\nStarted $2-$1-$0 $4:$5:$6$\r$\nNo shared-dependency protection is applied.$\r$\n----$\r$\n"
  ${EndIf}
  Call un.ScanAll
FunctionEnd

; ============================================================
; uninstall-pages.nsh - pages, removal section, verification report
; ============================================================

Var PathIn
Var PathOut
Var PathPos
Var PathSeg
Var PathRest

; ------------------------------------------------------------
; Component selection page (review + selection; default: all found)
; ------------------------------------------------------------
Function un.CompShow
  nsDialogs::Create 1018
  Pop $CompDialog
  ${NSD_CreateLabel} 0 0 100% 30u "$(UN_COMP_INTRO)"
  Pop $0
  ${NSD_CreateLabel} 0 32u 100% 10u "$(UN_COMP_WARNLINE)"
  Pop $0
  StrCpy $1 0      ; slot index counter
  StrCpy $2 0      ; x left column
  StrCpy $3 130u   ; x right column
  ; left column: C1..C8
  ${If} $F_C1 == 1
    ${NSD_CreateCheckbox} 0 46u 130u 22u "$(UN_C1)"
    Pop $H_C1
    ${NSD_SetState} $H_C1 ${BST_CHECKED}
  ${EndIf}
  ${If} $F_C2 == 1
    ${NSD_CreateCheckbox} 0 70u 130u 22u "$(UN_C2)"
    Pop $H_C2
    ${NSD_SetState} $H_C2 ${BST_CHECKED}
  ${EndIf}
  ${If} $F_C3 == 1
    ${NSD_CreateCheckbox} 0 94u 130u 22u "$(UN_C3)"
    Pop $H_C3
    ${NSD_SetState} $H_C3 ${BST_CHECKED}
  ${EndIf}
  ${If} $F_C4 == 1
    ${NSD_CreateCheckbox} 0 118u 130u 22u "$(UN_C4)"
    Pop $H_C4
    ${NSD_SetState} $H_C4 ${BST_CHECKED}
  ${EndIf}
  ${If} $F_C5 == 1
    ${NSD_CreateCheckbox} 0 142u 130u 22u "$(UN_C5)"
    Pop $H_C5
    ${NSD_SetState} $H_C5 ${BST_CHECKED}
  ${EndIf}
  ${If} $F_C6 == 1
    ${NSD_CreateCheckbox} 0 166u 130u 22u "$(UN_C6)"
    Pop $H_C6
    ${NSD_SetState} $H_C6 ${BST_CHECKED}
  ${EndIf}
  ${If} $F_C7 == 1
    ${NSD_CreateCheckbox} 0 190u 130u 22u "$(UN_C7)"
    Pop $H_C7
    ${NSD_SetState} $H_C7 ${BST_CHECKED}
  ${EndIf}
  ${If} $F_C8 == 1
    ${NSD_CreateCheckbox} 0 214u 130u 22u "$(UN_C8)"
    Pop $H_C8
    ${NSD_SetState} $H_C8 ${BST_CHECKED}
  ${EndIf}
  ; right column: C9..C15
  ${If} $F_C9 == 1
    ${NSD_CreateCheckbox} 132 46u 130u 22u "$(UN_C9)"
    Pop $H_C9
    ${NSD_SetState} $H_C9 ${BST_CHECKED}
  ${EndIf}
  ${If} $F_C10 == 1
    ${NSD_CreateCheckbox} 132 70u 130u 22u "$(UN_C10)"
    Pop $H_C10
    ${NSD_SetState} $H_C10 ${BST_CHECKED}
  ${EndIf}
  ${If} $F_C11 == 1
    ${NSD_CreateCheckbox} 132 94u 130u 22u "$(UN_C11)"
    Pop $H_C11
    ${NSD_SetState} $H_C11 ${BST_CHECKED}
  ${EndIf}
  ${If} $F_C12 == 1
    ${NSD_CreateCheckbox} 132 118u 130u 22u "$(UN_C12)"
    Pop $H_C12
    ${NSD_SetState} $H_C12 ${BST_CHECKED}
  ${EndIf}
  ${If} $F_C13 == 1
    ${NSD_CreateCheckbox} 132 142u 130u 22u "$(UN_C13)"
    Pop $H_C13
    ${NSD_SetState} $H_C13 ${BST_CHECKED}
  ${EndIf}
  ${If} $F_C14 == 1
    ${NSD_CreateCheckbox} 132 166u 130u 22u "$(UN_C14)"
    Pop $H_C14
    ${NSD_SetState} $H_C14 ${BST_CHECKED}
  ${EndIf}
  ${If} $F_C15 == 1
    ${NSD_CreateCheckbox} 132 190u 130u 22u "$(UN_C15)"
    Pop $H_C15
    ${NSD_SetState} $H_C15 ${BST_CHECKED}
  ${EndIf}
  ${NSD_CreateCheckbox} 0 240u 100% 12u "$(UN_BACKUP_CHK)"
  Pop $0
  nsDialogs::Show
FunctionEnd

Function un.CompLeave
  StrCpy $S_C1 0
  StrCpy $S_C2 0
  StrCpy $S_C3 0
  StrCpy $S_C4 0
  StrCpy $S_C5 0
  StrCpy $S_C6 0
  StrCpy $S_C7 0
  StrCpy $S_C8 0
  StrCpy $S_C9 0
  StrCpy $S_C10 0
  StrCpy $S_C11 0
  StrCpy $S_C12 0
  StrCpy $S_C13 0
  StrCpy $S_C14 0
  StrCpy $S_C15 0
  ${If} $H_C1 != 0
    ${NSD_GetState} $H_C1 $S_C1
  ${EndIf}
  ${If} $H_C2 != 0
    ${NSD_GetState} $H_C2 $S_C2
  ${EndIf}
  ${If} $H_C3 != 0
    ${NSD_GetState} $H_C3 $S_C3
  ${EndIf}
  ${If} $H_C4 != 0
    ${NSD_GetState} $H_C4 $S_C4
  ${EndIf}
  ${If} $H_C5 != 0
    ${NSD_GetState} $H_C5 $S_C5
  ${EndIf}
  ${If} $H_C6 != 0
    ${NSD_GetState} $H_C6 $S_C6
  ${EndIf}
  ${If} $H_C7 != 0
    ${NSD_GetState} $H_C7 $S_C7
  ${EndIf}
  ${If} $H_C8 != 0
    ${NSD_GetState} $H_C8 $S_C8
  ${EndIf}
  ${If} $H_C9 != 0
    ${NSD_GetState} $H_C9 $S_C9
  ${EndIf}
  ${If} $H_C10 != 0
    ${NSD_GetState} $H_C10 $S_C10
  ${EndIf}
  ${If} $H_C11 != 0
    ${NSD_GetState} $H_C11 $S_C11
  ${EndIf}
  ${If} $H_C12 != 0
    ${NSD_GetState} $H_C12 $S_C12
  ${EndIf}
  ${If} $H_C13 != 0
    ${NSD_GetState} $H_C13 $S_C13
  ${EndIf}
  ${If} $H_C14 != 0
    ${NSD_GetState} $H_C14 $S_C14
  ${EndIf}
  ${If} $H_C15 != 0
    ${NSD_GetState} $H_C15 $S_C15
  ${EndIf}
FunctionEnd

; ------------------------------------------------------------
; Explicit final confirmation page: type REMOVE
; ------------------------------------------------------------
Function un.ConfirmShow
  nsDialogs::Create 1018
  Pop $CompDialog
  ${NSD_CreateLabel} 0 0 100% 46u "$(UN_CONFIRM_INTRO)"
  Pop $0
  ${NSD_CreateLabel} 0 50u 100% 10u "$(UN_CONFIRM_ASK)"
  Pop $0
  ${NSD_CreateText} 0 64u 40% 12u ""
  Pop $ConfirmEdit
  nsDialogs::Show
FunctionEnd

Function un.ConfirmLeave
  ${NSD_GetText} $ConfirmEdit $0
  StrCmp $0 "REMOVE" +3 0
  MessageBox MB_ICONSTOP|MB_OK "$(UN_CONFIRM_WRONG)"
  Abort
FunctionEnd

; ------------------------------------------------------------
; PATH filter: drop $PathKill entries from one PATH value
; in: $PathIn, $PathKill ; out: $PathOut
; ------------------------------------------------------------
Function un.FilterPath
  StrCpy $PathOut ""
  StrCpy $PathPos 0
  ${Do}
    ${UnStrLoc} $PathPos $PathIn ";" "<"
    ${If} $PathPos == ""
      StrCpy $PathSeg $PathIn
      StrCpy $PathRest ""
    ${Else}
      StrCpy $PathSeg $PathIn $PathPos 0
      IntOp $PathPos $PathPos + 1
      StrCpy $PathRest $PathIn "" $PathPos
    ${EndIf}
    ${If} $PathSeg != ""
      StrCpy $0 "|$PathSeg|"
      ${UnStrLoc} $1 $PathKill $0 "<"
      ${If} $1 == ""
        ${If} $PathOut == ""
          StrCpy $PathOut "$PathSeg"
        ${Else}
          StrCpy $PathOut "$PathOut;$PathSeg"
        ${EndIf}
      ${EndIf}
    ${EndIf}
    StrCpy $PathIn $PathRest
  ${LoopUntil} $PathIn == ""
FunctionEnd

; clean PATH entries in HKCU + HKLM and broadcast change
Function un.CleanPathEnv
  ReadRegStr $PathIn HKCU "Environment" "PATH"
  ${If} $PathIn != ""
    Call un.FilterPath
    WriteRegExpandStr HKCU "Environment" "PATH" $PathOut
  ${EndIf}
  ReadRegStr $PathIn HKLM "SYSTEM\CurrentControlSet\Control\Session Manager\Environment" "Path"
  ${If} $PathIn != ""
    Call un.FilterPath
    WriteRegExpandStr HKLM "SYSTEM\CurrentControlSet\Control\Session Manager\Environment" "Path" $PathOut
  ${EndIf}
  System::Call 'user32::SendMessageTimeout(i 0xFFFF, i 0x1A, t "Environment", i 0, i 0, i 1000, *i i.r0)'
FunctionEnd

; enumerate Environment values and delete HERMES* ones
; $0 = root (HKCU literal), $1 = subkey  (called via macro below)
!macro DelHermesEnvVars ROOT SUBKEY
  StrCpy $ScanIdx 0
  ${Do}
    EnumRegValue $ScanKey ${ROOT} "${SUBKEY}" $ScanIdx
    ${If} $ScanKey == ""
      ${Break}
    ${EndIf}
    IntOp $ScanIdx $ScanIdx + 1
    ${UnStrLoc} $ScanVal $ScanKey "HERMES" "<"
    ${If} $ScanVal == ""
      ${UnStrLoc} $ScanVal $ScanKey "Hermes" "<"
    ${EndIf}
    ${If} $ScanVal != ""
      ${UNLOG} "Deleting environment variable $ScanKey"
      DeleteRegValue ${ROOT} "${SUBKEY}" $ScanKey
    ${EndIf}
  ${Loop}
!macroend

; run an uninstaller string (QuietUninstallString preferred) for $ScanKey under ROOTVIEW
; usage: !insertmacro RunUninstaller ROOT "subkey"  (e.g. RunUninstaller HKLM "SOFTWARE\Microsoft\Windows\CurrentVersion\Uninstall")
!macro RunUninstaller ROOT SUBKEY
  ReadRegStr $ScanQ "${ROOT}" "${SUBKEY}\$ScanKey" "QuietUninstallString"
  ${If} $ScanQ == ""
    ReadRegStr $ScanQ "${ROOT}" "${SUBKEY}\$ScanKey" "UninstallString"
    ${If} $ScanQ != ""
      StrCpy $ScanQ '$ScanQ /S'
    ${EndIf}
  ${EndIf}
  ${If} $ScanQ != ""
    ${UNLOG} "Running uninstaller: $ScanQ"
    ExecWait "$ScanQ"
  ${EndIf}
!macroend

; ------------------------------------------------------------
; Removal section (runs on the InstFiles page)
; ------------------------------------------------------------
Section "un.CompleteCleanup"
  ${UNLOG} "=== Complete Cleanup removal started (no shared-dependency protection) ==="

  ; ---- explicit optional backup ----
  ${If} $BackUpWanted == 1
  ${AndIf} ${FileExists} "$PROFILE\.hermes"
    ${GetTime} "" "L" $0 $1 $2 $3 $4 $5 $6
    StrCpy $BkDir "$PROFILE\Desktop\HermesBackup-$2$1$0"
    ${UNLOG} "Creating explicit backup of .hermes: $BkDir"
    CreateDirectory "$BkDir"
    CopyFiles /SILENT "$PROFILE\.hermes\*" "$BkDir"
  ${EndIf}

  ; ---- processes: terminate python/node/LM Studio depending on selection ----
  ${If} $S_C1 == 1
  ${OrIf} $S_C4 == 1
  ${OrIf} $S_C12 == 1
    ${UNLOG} "Terminating python.exe / pythonw.exe processes (authorized aggressive mode)"
    nsExec::Exec 'taskkill /F /IM python.exe /T'
    Pop $0
    nsExec::Exec 'taskkill /F /IM pythonw.exe /T'
    Pop $0
  ${EndIf}
  ${If} $S_C5 == 1
    ${UNLOG} "Terminating node.exe processes (authorized aggressive mode)"
    nsExec::Exec 'taskkill /F /IM node.exe /T'
    Pop $0
  ${EndIf}
  ${If} $S_C14 == 1
    ${UNLOG} "Terminating LM Studio processes"
    nsExec::Exec 'taskkill /F /IM "LM Studio.exe" /T'
    Pop $0
  ${EndIf}
  Call un.AddAiDirs
  ${If} $S_C15 == 1
    ${UNLOG} "Terminating ollama.exe processes (if present)"
    nsExec::Exec 'taskkill /F /IM ollama.exe /T'
    Pop $0
  ${EndIf}

  ; ---- C12: services + known task names ----
  ${If} $S_C12 == 1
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
          ${UNLOG} "Stopping and deleting service $ScanKey"
          nsExec::Exec 'sc.exe stop "$ScanKey"'
          Pop $0
          nsExec::Exec 'sc.exe delete "$ScanKey"'
          Pop $0
        ${EndIf}
      ${EndIf}
    ${Loop}
    nsExec::Exec 'schtasks /Delete /TN "HermesAgentMaintenance" /F'
    Pop $0
    nsExec::Exec 'schtasks /Delete /TN "Hermes Agent" /F'
    Pop $0
  ${EndIf}

  ; ---- build PATH kill list ----
  StrCpy $PathKill ""
  ${If} $S_C1 == 1
    StrCpy $PathKill "$PathKill|$INSTDIR"
  ${EndIf}
  ${If} $S_C4 == 1
    ; python roots + Scripts subdirs
    StrCpy $PathRest $PyList
    ${Do}
      ${UnStrLoc} $PathPos $PathRest "|" "<"
      ${If} $PathPos == ""
        StrCpy $PathSeg $PathRest
        StrCpy $PathIn ""
      ${Else}
        StrCpy $PathSeg $PathRest $PathPos 0
        IntOp $PathPos $PathPos + 1
        StrCpy $PathIn $PathRest "" $PathPos
      ${EndIf}
      ${If} $PathSeg != ""
        StrCpy $PathKill "$PathKill|$PathSeg"
        StrCpy $PathKill "$PathKill|$PathSeg\Scripts"
      ${EndIf}
      StrCpy $PathRest $PathIn
    ${LoopUntil} $PathRest == ""
  ${EndIf}
  ${If} $S_C5 == 1
    ReadRegStr $ScanDir HKLM "Software\Node.js" "InstallPath"
    StrCpy $PathKill "$PathKill|$ScanDir|$PROGRAMFILES64\nodejs|$APPDATA\npm|$APPDATA\nvm"
  ${EndIf}
  ${If} $S_C6 == 1
    StrCpy $PathKill "$PathKill|$LOCALAPPDATA\pnpm|$PROFILE\.local\bin"
  ${EndIf}
  ${If} $S_C7 == 1
    ReadRegStr $ScanDir HKLM "Software\GitForWindows" "InstallPath"
    StrCpy $PathKill "$PathKill|$ScanDir|$ScanDir\cmd|$ScanDir\bin|$PROGRAMFILES64\Git\cmd|$PROGRAMFILES64\Git\bin"
  ${EndIf}

  ; ---- C8: VC++ redistributables ----
  ${If} $S_C8 == 1
    StrCpy $PathRest $VCList
    ${Do}
      ${UnStrLoc} $PathPos $PathRest "|" "<"
      ${If} $PathPos == ""
        StrCpy $ScanKey $PathRest
        StrCpy $PathIn ""
      ${Else}
        StrCpy $ScanKey $PathRest $PathPos 0
        IntOp $PathPos $PathPos + 1
        StrCpy $PathIn $PathRest "" $PathPos
      ${EndIf}
      ${If} $ScanKey != ""
        ClearErrors
        ReadRegStr $ScanDisp HKLM "SOFTWARE\Microsoft\Windows\CurrentVersion\Uninstall\$ScanKey" "DisplayName"
        ${If} ${Errors}
          ClearErrors
          ReadRegStr $ScanDisp HKLM "SOFTWARE\WOW6432Node\Microsoft\Windows\CurrentVersion\Uninstall\$ScanKey" "DisplayName"
          ${IfNot} ${Errors}
            !insertmacro RunUninstaller HKLM "SOFTWARE\WOW6432Node\Microsoft\Windows\CurrentVersion\Uninstall"
          ${EndIf}
        ${Else}
          !insertmacro RunUninstaller HKLM "SOFTWARE\Microsoft\Windows\CurrentVersion\Uninstall"
        ${EndIf}
        ClearErrors
      ${EndIf}
      StrCpy $PathRest $PathIn
    ${LoopUntil} $PathRest == ""
  ${EndIf}

  ; ---- C3: pip uninstall Hermes packages from detected system pythons ----
  ${If} $S_C3 == 1
    StrCpy $PathRest $PyList
    ${Do}
      ${UnStrLoc} $PathPos $PathRest "|" "<"
      ${If} $PathPos == ""
        StrCpy $PathSeg $PathRest
        StrCpy $PathIn ""
      ${Else}
        StrCpy $PathSeg $PathRest $PathPos 0
        IntOp $PathPos $PathPos + 1
        StrCpy $PathIn $PathRest "" $PathPos
      ${EndIf}
      ${If} $PathSeg != ""
        ${UNLOG} "Removing Hermes packages via: $PathSeg\python.exe -m pip uninstall"
        ExecWait '"$PathSeg\python.exe" -m pip uninstall -y hermes-agent nemo-relay fetch-use browser-harness cdp-use firecrawl-anydoc'
      ${EndIf}
      StrCpy $PathRest $PathIn
    ${LoopUntil} $PathRest == ""
  ${EndIf}

  ; ---- C15: other AI tools (their uninstallers, then known data dirs) ----
  ${If} $S_C15 == 1
    StrCpy $PathRest $AiList
    ${Do}
      ${UnStrLoc} $PathPos $PathRest "|" "<"
      ${If} $PathPos == ""
        StrCpy $ScanKey $PathRest
        StrCpy $PathIn ""
      ${Else}
        StrCpy $ScanKey $PathRest $PathPos 0
        IntOp $PathPos $PathPos + 1
        StrCpy $PathIn $PathRest "" $PathPos
      ${EndIf}
      ${If} $ScanKey != ""
        ClearErrors
        ReadRegStr $ScanDisp HKLM "SOFTWARE\Microsoft\Windows\CurrentVersion\Uninstall\$ScanKey" "DisplayName"
        ${IfNot} ${Errors}
          !insertmacro RunUninstaller HKLM "SOFTWARE\Microsoft\Windows\CurrentVersion\Uninstall"
        ${Else}
          ClearErrors
          ReadRegStr $ScanDisp HKLM "SOFTWARE\WOW6432Node\Microsoft\Windows\CurrentVersion\Uninstall\$ScanKey" "DisplayName"
          ${IfNot} ${Errors}
            !insertmacro RunUninstaller HKLM "SOFTWARE\WOW6432Node\Microsoft\Windows\CurrentVersion\Uninstall"
          ${EndIf}
        ${EndIf}
        ClearErrors
      ${EndIf}
      StrCpy $PathRest $PathIn
    ${LoopUntil} $PathRest == ""
    ; known AI tool data directories (model weights included)
    StrCpy $PathRest $AiDirs
    ${Do}
      ${UnStrLoc} $PathPos $PathRest "|" "<"
      ${If} $PathPos == ""
        StrCpy $ScanKey $PathRest
        StrCpy $PathIn ""
      ${Else}
        StrCpy $ScanKey $PathRest $PathPos 0
        IntOp $PathPos $PathPos + 1
        StrCpy $PathIn $PathRest "" $PathPos
      ${EndIf}
      ${If} $ScanKey != ""
        ${UNLOG} "Removing AI tool directory: $ScanKey"
        RMDir /r "$ScanKey"
      ${EndIf}
      StrCpy $PathRest $PathIn
    ${LoopUntil} $PathRest == ""
  ${EndIf}

  ; ---- C14: LM Studio (uninstaller + dirs + weights) ----
  ${If} $S_C14 == 1
    StrCpy $PathRest $LMSKey
    ${Do}
      ${UnStrLoc} $PathPos $PathRest "|" "<"
      ${If} $PathPos == ""
        StrCpy $ScanKey $PathRest
        StrCpy $PathIn ""
      ${Else}
        StrCpy $ScanKey $PathRest $PathPos 0
        IntOp $PathPos $PathPos + 1
        StrCpy $PathIn $PathRest "" $PathPos
      ${EndIf}
      ${If} $ScanKey != ""
        ClearErrors
        ReadRegStr $ScanDisp HKLM "SOFTWARE\Microsoft\Windows\CurrentVersion\Uninstall\$ScanKey" "DisplayName"
        ${IfNot} ${Errors}
          !insertmacro RunUninstaller HKLM "SOFTWARE\Microsoft\Windows\CurrentVersion\Uninstall"
        ${Else}
          ClearErrors
        ${EndIf}
        ClearErrors
      ${EndIf}
      StrCpy $PathRest $PathIn
    ${LoopUntil} $PathRest == ""
    ${UNLOG} "Removing LM Studio directories and downloaded model weights"
    RMDir /r "$PROFILE\.lmstudio"
    RMDir /r "$PROFILE\.cache\lm-studio"
    RMDir /r "$LOCALAPPDATA\Programs\LM-Studio"
    RMDir /r "$LOCALAPPDATA\Programs\LM Studio"
    RMDir /r "$LOCALAPPDATA\LM-Studio"
    Delete "$SMPROGRAMS\LM Studio\*.lnk"
    RMDir "$SMPROGRAMS\LM Studio"
    Delete "$DESKTOP\LM Studio.lnk"
  ${EndIf}

  ; ---- C4: system-wide Python runtimes ----
  ${If} $S_C4 == 1
    ${UNLOG} "Removing system-wide Python runtimes and registry entries"
    StrCpy $PathRest $PyList
    ${Do}
      ${UnStrLoc} $PathPos $PathRest "|" "<"
      ${If} $PathPos == ""
        StrCpy $PathSeg $PathRest
        StrCpy $PathIn ""
      ${Else}
        StrCpy $PathSeg $PathRest $PathPos 0
        IntOp $PathPos $PathPos + 1
        StrCpy $PathIn $PathRest "" $PathPos
      ${EndIf}
      ${If} $PathSeg != ""
        ${UNLOG} "Removing Python runtime: $PathSeg"
        RMDir /r "$PathSeg"
      ${EndIf}
      StrCpy $PathRest $PathIn
    ${LoopUntil} $PathRest == ""
    StrCpy $ScanIdx 0
    ${Do}
      EnumRegKey $ScanKey HKLM "SOFTWARE\Python\PythonCore" $ScanIdx
      ${If} $ScanKey == ""
        ${Break}
      ${EndIf}
      IntOp $ScanIdx $ScanIdx + 1
      DeleteRegKey /ifempty HKLM "SOFTWARE\Python\PythonCore\$ScanKey\InstallPath"
      DeleteRegKey /ifempty HKLM "SOFTWARE\Python\PythonCore\$ScanKey"
    ${Loop}
    DeleteRegKey /ifempty HKLM "SOFTWARE\Python\PythonCore"
    StrCpy $ScanIdx 0
    ${Do}
      EnumRegKey $ScanKey HKCU "SOFTWARE\Python\PythonCore" $ScanIdx
      ${If} $ScanKey == ""
        ${Break}
      ${EndIf}
      IntOp $ScanIdx $ScanIdx + 1
      DeleteRegKey /ifempty HKCU "SOFTWARE\Python\PythonCore\$ScanKey\InstallPath"
      DeleteRegKey /ifempty HKCU "SOFTWARE\Python\PythonCore\$ScanKey"
    ${Loop}
    DeleteRegKey /ifempty HKCU "SOFTWARE\Python\PythonCore"
    Delete "$WINDIR\py.exe"
    Delete "$WINDIR\pyw.exe"
  ${EndIf}

  ; ---- C5: Node.js + npm ----
  ${If} $S_C5 == 1
    ${UNLOG} "Removing Node.js, npm and nvm"
    ReadRegStr $ScanDir HKLM "Software\Node.js" "InstallPath"
    ${If} $ScanDir != ""
      RMDir /r "$ScanDir"
    ${EndIf}
    RMDir /r "$PROGRAMFILES64\nodejs"
    RMDir /r "$APPDATA\npm"
    RMDir /r "$APPDATA\nvm"
    RMDir /r "$LOCALAPPDATA\npm-cache"
    DeleteRegKey HKLM "Software\Node.js"
    DeleteRegKey HKCU "Software\Node.js"
    DeleteRegKey HKLM "SOFTWARE\Microsoft\Windows\CurrentVersion\Uninstall\Node.js"
  ${EndIf}

  ; ---- C6: pnpm / uv ----
  ${If} $S_C6 == 1
    ${UNLOG} "Removing pnpm and uv package managers, stores and caches"
    RMDir /r "$LOCALAPPDATA\pnpm"
    RMDir /r "$LOCALAPPDATA\uv"
    RMDir /r "$APPDATA\uv"
    Delete "$PROFILE\.local\bin\uv.exe"
    Delete "$PROFILE\.local\bin\uvx.exe"
    Delete "$PROFILE\.cargo\bin\uv.exe"
    Delete "$PROFILE\.cargo\bin\uvx.exe"
  ${EndIf}

  ; ---- C7: Git ----
  ${If} $S_C7 == 1
    ${UNLOG} "Removing Git for Windows and portable Git"
    ReadRegStr $ScanDir HKLM "Software\GitForWindows" "InstallPath"
    ${If} $ScanDir != ""
      RMDir /r "$ScanDir"
    ${EndIf}
    RMDir /r "$PROGRAMFILES64\Git"
    DeleteRegKey HKLM "Software\GitForWindows"
  ${EndIf}

  ; ---- C10: package caches ----
  ${If} $S_C10 == 1
    ${UNLOG} "Removing package caches (pip, npm, pnpm)"
    RMDir /r "$LOCALAPPDATA\pip\Cache"
    RMDir /r "$LOCALAPPDATA\npm-cache"
    RMDir /r "$LOCALAPPDATA\pnpm\store"
    RMDir /r "$LOCALAPPDATA\pnpm-cache"
  ${EndIf}

  ; ---- C2: Hermes data ----
  ${If} $S_C2 == 1
    ${UNLOG} "Removing Hermes data directory: $PROFILE\.hermes"
    RMDir /r "$PROFILE\.hermes"
    ReadEnvStr $ScanVal "HERMES_HOME"
    ${If} $ScanVal != ""
      ${UNLOG} "Removing HERMES_HOME directory: $ScanVal"
      RMDir /r "$ScanVal"
    ${EndIf}
  ${EndIf}

  ; ---- C13: temp files and leftovers ----
  ${If} $S_C13 == 1
    ${UNLOG} "Removing temporary files and leftovers"
    RMDir /r "$TEMP\hermes"
    RMDir /r "$TEMP\hermes-agent"
    RMDir /r "$TEMP\HermesAgent"
    RMDir /r "$LOCALAPPDATA\HermesAgent"
    RMDir /r "$APPDATA\HermesAgent"
    RMDir /r "$LOCALAPPDATA\hermes-agent"
  ${EndIf}

  ; ---- C9: native libraries (reported; payload DLLs live inside $INSTDIR) ----
  ${If} $S_C9 == 1
    ${UNLOG} "Removing leftover native library directories"
    RMDir /r "$LOCALAPPDATA\hermes-libs"
  ${EndIf}

  ; ---- C11: environment variables, registry, shortcuts ----
  ${If} $S_C11 == 1
    ${UNLOG} "Deleting Hermes environment variables, registry entries and shortcuts"
    !insertmacro DelHermesEnvVars HKCU "Environment"
    !insertmacro DelHermesEnvVars HKLM "SYSTEM\CurrentControlSet\Control\Session Manager\Environment"
    DeleteRegKey HKCU "Software\HermesAgent"
    DeleteRegKey HKCU "Software\Microsoft\Windows\CurrentVersion\Uninstall\HermesAgent"
    Delete "$SMPROGRAMS\Hermes Agent\*.lnk"
    RMDir "$SMPROGRAMS\Hermes Agent"
    Delete "$DESKTOP\Hermes Agent (GUI).lnk"
    Delete "$DESKTOP\Hermes Agent.lnk"
  ${EndIf}

  ; ---- PATH cleanup (after all roots are removed) ----
  ${If} $PathKill != ""
    ${UNLOG} "Cleaning PATH entries of removed runtimes"
    Call un.CleanPathEnv
  ${EndIf}

  ; ---- C1: program files (last, so all helpers above still ran from a valid dir) ----
  ${If} $S_C1 == 1
    ${UNLOG} "Removing program directory: $INSTDIR"
    Delete "$INSTDIR\Uninstall.exe"
    RMDir /r "$INSTDIR"
    RMDir "$INSTDIR"
  ${EndIf}

  ${UNLOG} "=== Removal pass finished ==="
SectionEnd

; ------------------------------------------------------------
; Verification report page (second scan)
; ------------------------------------------------------------
Function un.ReportShow
  ${UNLOG} "=== Second verification scan ==="
  Call un.ScanAll
  StrCpy $RemCount 0
  StrCpy $LeftCount 0
  ${If} $S_C1 == 1
    IntOp $RemCount $RemCount + 1
  ${EndIf}
  ${If} $S_C2 == 1
    IntOp $RemCount $RemCount + 1
  ${EndIf}
  ${If} $S_C3 == 1
    IntOp $RemCount $RemCount + 1
  ${EndIf}
  ${If} $S_C4 == 1
    IntOp $RemCount $RemCount + 1
  ${EndIf}
  ${If} $S_C5 == 1
    IntOp $RemCount $RemCount + 1
  ${EndIf}
  ${If} $S_C6 == 1
    IntOp $RemCount $RemCount + 1
  ${EndIf}
  ${If} $S_C7 == 1
    IntOp $RemCount $RemCount + 1
  ${EndIf}
  ${If} $S_C8 == 1
    IntOp $RemCount $RemCount + 1
  ${EndIf}
  ${If} $S_C9 == 1
    IntOp $RemCount $RemCount + 1
  ${EndIf}
  ${If} $S_C10 == 1
    IntOp $RemCount $RemCount + 1
  ${EndIf}
  ${If} $S_C11 == 1
    IntOp $RemCount $RemCount + 1
  ${EndIf}
  ${If} $S_C12 == 1
    IntOp $RemCount $RemCount + 1
  ${EndIf}
  ${If} $S_C13 == 1
    IntOp $RemCount $RemCount + 1
  ${EndIf}
  ${If} $S_C14 == 1
    IntOp $RemCount $RemCount + 1
  ${EndIf}
  ${If} $S_C15 == 1
    IntOp $RemCount $RemCount + 1
  ${EndIf}
  ${If} $F_C1 == 1
    IntOp $LeftCount $LeftCount + 1
  ${EndIf}
  ${If} $F_C2 == 1
    IntOp $LeftCount $LeftCount + 1
  ${EndIf}
  ${If} $F_C3 == 1
    IntOp $LeftCount $LeftCount + 1
  ${EndIf}
  ${If} $F_C4 == 1
    IntOp $LeftCount $LeftCount + 1
  ${EndIf}
  ${If} $F_C5 == 1
    IntOp $LeftCount $LeftCount + 1
  ${EndIf}
  ${If} $F_C6 == 1
    IntOp $LeftCount $LeftCount + 1
  ${EndIf}
  ${If} $F_C7 == 1
    IntOp $LeftCount $LeftCount + 1
  ${EndIf}
  ${If} $F_C8 == 1
    IntOp $LeftCount $LeftCount + 1
  ${EndIf}
  ${If} $F_C9 == 1
    IntOp $LeftCount $LeftCount + 1
  ${EndIf}
  ${If} $F_C10 == 1
    IntOp $LeftCount $LeftCount + 1
  ${EndIf}
  ${If} $F_C11 == 1
    IntOp $LeftCount $LeftCount + 1
  ${EndIf}
  ${If} $F_C12 == 1
    IntOp $LeftCount $LeftCount + 1
  ${EndIf}
  ${If} $F_C13 == 1
    IntOp $LeftCount $LeftCount + 1
  ${EndIf}
  ${If} $F_C14 == 1
    IntOp $LeftCount $LeftCount + 1
  ${EndIf}
  ${If} $F_C15 == 1
    IntOp $LeftCount $LeftCount + 1
  ${EndIf}
  ; write English report file
  FileOpen $RepFile "$RepPath" w
  ${If} $RepFile != 0
    FileWrite $RepFile "Hermes Agent Complete Cleanup - verification report$\r$\n"
    FileWrite $RepFile "Removal pass covered $RemCount selected component group(s).$\r$\n"
    FileWrite $RepFile "Components still detected after removal: $LeftCount$\r$\n"
    FileWrite $RepFile "Full log: $LogPath$\r$\n"
    FileWrite $RepFile "--- still detected ---$\r$\n"
    ${If} $F_C1 == 1
      FileWrite $RepFile "Hermes program files still present: $INSTDIR$\r$\n"
    ${EndIf}
    ${If} $F_C2 == 1
      FileWrite $RepFile "Hermes data still present: $PROFILE\.hermes$\r$\n"
    ${EndIf}
    ${If} $F_C4 == 1
      FileWrite $RepFile "Python runtimes still present: $PyList$\r$\n"
    ${EndIf}
    ${If} $F_C5 == 1
      FileWrite $RepFile "Node.js still present$\r$\n"
    ${EndIf}
    ${If} $F_C6 == 1
      FileWrite $RepFile "pnpm/uv still present$\r$\n"
    ${EndIf}
    ${If} $F_C7 == 1
      FileWrite $RepFile "Git still present$\r$\n"
    ${EndIf}
    ${If} $F_C8 == 1
      FileWrite $RepFile "VC++ redistributables still present: $VCList$\r$\n"
    ${EndIf}
    ${If} $F_C10 == 1
      FileWrite $RepFile "Package caches still present$\r$\n"
    ${EndIf}
    ${If} $F_C11 == 1
      FileWrite $RepFile "Hermes registry entries still present$\r$\n"
    ${EndIf}
    ${If} $F_C13 == 1
      FileWrite $RepFile "Leftover files still present$\r$\n"
    ${EndIf}
    ${If} $F_C14 == 1
      FileWrite $RepFile "LM Studio still present$\r$\n"
    ${EndIf}
    ${If} $F_C15 == 1
      FileWrite $RepFile "Other AI tools still present: $AiList$AiDirs$\r$\n"
    ${EndIf}
    FileWrite $RepFile "--- end of report ---$\r$\n"
    FileClose $RepFile
  ${EndIf}
  ; UI: list of remaining components
  nsDialogs::Create 1018
  Pop $CompDialog
  ${NSD_CreateLabel} 0 0 100% 24u "$(UN_REPORT_INTRO)"
  Pop $0
  ${NSD_CreateListBox} 0 28u 100% 66u ""
  Pop $ReportList
  ${If} $LeftCount == 0
    ${NSD_LB_AddString} $ReportList "$(UN_NOTHING_LEFT)"
  ${EndIf}
  ${If} $F_C1 == 1
    ${NSD_LB_AddString} $ReportList "$(UN_REM_C1)"
  ${EndIf}
  ${If} $F_C2 == 1
    ${NSD_LB_AddString} $ReportList "$(UN_REM_C2)"
  ${EndIf}
  ${If} $F_C4 == 1
    ${NSD_LB_AddString} $ReportList "$(UN_REM_C4)"
  ${EndIf}
  ${If} $F_C5 == 1
    ${NSD_LB_AddString} $ReportList "$(UN_REM_C5)"
  ${EndIf}
  ${If} $F_C6 == 1
    ${NSD_LB_AddString} $ReportList "$(UN_REM_C6)"
  ${EndIf}
  ${If} $F_C7 == 1
    ${NSD_LB_AddString} $ReportList "$(UN_REM_C7)"
  ${EndIf}
  ${If} $F_C8 == 1
    ${NSD_LB_AddString} $ReportList "$(UN_REM_C8)"
  ${EndIf}
  ${If} $F_C10 == 1
    ${NSD_LB_AddString} $ReportList "$(UN_REM_C10)"
  ${EndIf}
  ${If} $F_C11 == 1
    ${NSD_LB_AddString} $ReportList "$(UN_REM_C11)"
  ${EndIf}
  ${If} $F_C13 == 1
    ${NSD_LB_AddString} $ReportList "$(UN_REM_C13)"
  ${EndIf}
  ${If} $F_C14 == 1
    ${NSD_LB_AddString} $ReportList "$(UN_REM_C14)"
  ${EndIf}
  ${If} $F_C15 == 1
    ${NSD_LB_AddString} $ReportList "$(UN_REM_C15)"
  ${EndIf}
  ${NSD_CreateLabel} 0 98u 100% 10u "$(UN_REPORT_FILE) $RepPath"
  Pop $0
  ${NSD_CreateLabel} 0 110u 100% 10u "$(UN_REPORT_FILE) (log) $LogPath"
  Pop $0
  nsDialogs::Show
FunctionEnd

Function un.ReportLeave
  ${If} $LogH != 0
    FileWrite $LogH "=== Cleanup finished; report: $RepPath ===$\r$\n"
    FileClose $LogH
    StrCpy $LogH 0
  ${EndIf}
FunctionEnd
