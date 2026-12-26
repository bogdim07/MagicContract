; MagiContract, instalator pentru Windows 11.
; Instalează aplicația pentru utilizatorul curent, fără drepturi de administrator, în
; %LOCALAPPDATA%\Programs\MagiContract. La dezinstalare se șterg aplicația și scurtăturile,
; dar nu datele utilizatorului (%APPDATA%\MagiContract).
; Se compilează din scripts\creeaza-windows.ps1, care dă VERSION, STAGE, OUTFILE și ICON.

Unicode true
SetCompressor /SOLID lzma

!ifndef VERSION
  !error "Lipsește VERSION, de exemplu /DVERSION=1.1.0"
!endif
!ifndef STAGE
  !error "Lipsește STAGE, folderul cu aplicația pregătită"
!endif
!ifndef OUTFILE
  !error "Lipsește OUTFILE, fișierul instalatorului"
!endif
!ifndef ICON
  !error "Lipsește ICON, pictograma instalatorului"
!endif

!define APP_NAME "MagiContract"
!define APP_REL "bin\MagiContract.exe"
!define UNINST_KEY "Software\Microsoft\Windows\CurrentVersion\Uninstall\${APP_NAME}"

Name "${APP_NAME} ${VERSION}"
BrandingText "${APP_NAME} ${VERSION}"
OutFile "${OUTFILE}"
InstallDir "$LOCALAPPDATA\Programs\${APP_NAME}"
RequestExecutionLevel user

!include "MUI2.nsh"

!define MUI_ICON "${ICON}"
!define MUI_UNICON "${ICON}"
!define MUI_ABORTWARNING

!insertmacro MUI_PAGE_WELCOME
!insertmacro MUI_PAGE_INSTFILES
!define MUI_FINISHPAGE_RUN "$INSTDIR\${APP_REL}"
!define MUI_FINISHPAGE_RUN_TEXT "Pornește ${APP_NAME}"
!insertmacro MUI_PAGE_FINISH

!insertmacro MUI_UNPAGE_CONFIRM
!insertmacro MUI_UNPAGE_INSTFILES

!insertmacro MUI_LANGUAGE "Romanian"

VIProductVersion "${VERSION}.0"
VIAddVersionKey "ProductName" "${APP_NAME}"
VIAddVersionKey "CompanyName" "BogdanM"
VIAddVersionKey "FileDescription" "Instalator ${APP_NAME}"
VIAddVersionKey "FileVersion" "${VERSION}"
VIAddVersionKey "LegalCopyright" "BogdanM"

Section "Aplicația"
  SetOutPath "$INSTDIR\bin"
  File /r "${STAGE}\bin\*.*"
  SetOutPath "$INSTDIR\share"
  File /r "${STAGE}\share\*.*"

  WriteUninstaller "$INSTDIR\Dezinstaleaza.exe"

  CreateDirectory "$SMPROGRAMS\${APP_NAME}"
  CreateShortcut "$SMPROGRAMS\${APP_NAME}\${APP_NAME}.lnk" "$INSTDIR\${APP_REL}" "" "$INSTDIR\${APP_REL}" 0
  CreateShortcut "$SMPROGRAMS\${APP_NAME}\Dezinstaleaza ${APP_NAME}.lnk" "$INSTDIR\Dezinstaleaza.exe"
  CreateShortcut "$DESKTOP\${APP_NAME}.lnk" "$INSTDIR\${APP_REL}" "" "$INSTDIR\${APP_REL}" 0

  WriteRegStr HKCU "${UNINST_KEY}" "DisplayName" "${APP_NAME}"
  WriteRegStr HKCU "${UNINST_KEY}" "DisplayVersion" "${VERSION}"
  WriteRegStr HKCU "${UNINST_KEY}" "Publisher" "BogdanM"
  WriteRegStr HKCU "${UNINST_KEY}" "DisplayIcon" "$INSTDIR\${APP_REL}"
  WriteRegStr HKCU "${UNINST_KEY}" "InstallLocation" "$INSTDIR"
  WriteRegStr HKCU "${UNINST_KEY}" "UninstallString" "$\"$INSTDIR\Dezinstaleaza.exe$\""
  WriteRegDWORD HKCU "${UNINST_KEY}" "NoModify" 1
  WriteRegDWORD HKCU "${UNINST_KEY}" "NoRepair" 1
SectionEnd

Section "un.Aplicația"
  Delete "$DESKTOP\${APP_NAME}.lnk"
  Delete "$SMPROGRAMS\${APP_NAME}\${APP_NAME}.lnk"
  Delete "$SMPROGRAMS\${APP_NAME}\Dezinstaleaza ${APP_NAME}.lnk"
  RMDir "$SMPROGRAMS\${APP_NAME}"
  RMDir /r "$INSTDIR\bin"
  RMDir /r "$INSTDIR\share"
  Delete "$INSTDIR\Dezinstaleaza.exe"
  RMDir "$INSTDIR"
  DeleteRegKey HKCU "${UNINST_KEY}"
SectionEnd
