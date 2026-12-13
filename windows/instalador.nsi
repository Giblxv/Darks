; Sábado Sombrio — instalador para Windows (NSIS 3)
; Compilar: makensis windows/instalador.nsi

Unicode true
!include "MUI2.nsh"

!define NOME     "Sábado Sombrio"
!define VERSAO   "1.0.0"
!define CHAVE    "Software\Microsoft\Windows\CurrentVersion\Uninstall\SabadoSombrio"
!define ABRIR    '-NoProfile -WindowStyle Hidden -ExecutionPolicy Bypass -File "$INSTDIR\servidor.ps1"'

Name "${NOME}"
OutFile "SabadoSombrio-Instalador.exe"
InstallDir "$LOCALAPPDATA\SabadoSombrio"
RequestExecutionLevel user
SetCompressor /SOLID lzma
BrandingText "${NOME} ${VERSAO}"

VIProductVersion "${VERSAO}.0"
VIAddVersionKey "ProductName" "${NOME}"
VIAddVersionKey "FileDescription" "Instalador do estúdio ${NOME}"
VIAddVersionKey "FileVersion" "${VERSAO}"
VIAddVersionKey "LegalCopyright" "${NOME}"

!define MUI_ICON   "icone.ico"
!define MUI_UNICON "icone.ico"
!define MUI_ABORTWARNING
!define MUI_WELCOMEPAGE_TITLE "Instalar o estúdio ${NOME}"
!define MUI_WELCOMEPAGE_TEXT "Este assistente instala o estúdio de Shorts ${NOME} neste computador.$\r$\n$\r$\nO estúdio abre no seu navegador e roda só nesta máquina. Para gerar roteiros e vídeos, cole sua chave de API do Gemini na aba Vídeo (Gemini).$\r$\n$\r$\nNão precisa de permissão de administrador."
!define MUI_FINISHPAGE_RUN
!define MUI_FINISHPAGE_RUN_TEXT "Abrir o ${NOME} agora"
!define MUI_FINISHPAGE_RUN_FUNCTION AbrirEstudio

!insertmacro MUI_PAGE_WELCOME
!insertmacro MUI_PAGE_DIRECTORY
!insertmacro MUI_PAGE_INSTFILES
!insertmacro MUI_PAGE_FINISH
!insertmacro MUI_UNPAGE_CONFIRM
!insertmacro MUI_UNPAGE_INSTFILES
!insertmacro MUI_LANGUAGE "PortugueseBR"

Function AbrirEstudio
  ExecShell "" "powershell.exe" '${ABRIR}' SW_HIDE
FunctionEnd

Section "Estúdio" SecMain
  SetOutPath "$INSTDIR"
  ; Para servidor antigo, se estiver rodando, antes de copiar
  nsExec::Exec 'powershell.exe -NoProfile -Command "try{Invoke-WebRequest -UseBasicParsing -TimeoutSec 2 http://localhost:8765/__sair | Out-Null}catch{}"'
  File "..\agente\index.html"
  File "servidor.ps1"
  File "icone.ico"

  CreateShortcut "$DESKTOP\${NOME}.lnk" "powershell.exe" '${ABRIR}' "$INSTDIR\icone.ico" 0 SW_SHOWMINIMIZED
  CreateDirectory "$SMPROGRAMS\${NOME}"
  CreateShortcut "$SMPROGRAMS\${NOME}\${NOME}.lnk" "powershell.exe" '${ABRIR}' "$INSTDIR\icone.ico" 0 SW_SHOWMINIMIZED
  CreateShortcut "$SMPROGRAMS\${NOME}\Desinstalar ${NOME}.lnk" "$INSTDIR\Desinstalar.exe"

  WriteUninstaller "$INSTDIR\Desinstalar.exe"
  WriteRegStr HKCU "${CHAVE}" "DisplayName" "${NOME}"
  WriteRegStr HKCU "${CHAVE}" "DisplayVersion" "${VERSAO}"
  WriteRegStr HKCU "${CHAVE}" "Publisher" "${NOME}"
  WriteRegStr HKCU "${CHAVE}" "DisplayIcon" "$INSTDIR\icone.ico"
  WriteRegStr HKCU "${CHAVE}" "InstallLocation" "$INSTDIR"
  WriteRegStr HKCU "${CHAVE}" "UninstallString" '"$INSTDIR\Desinstalar.exe"'
  WriteRegDWORD HKCU "${CHAVE}" "NoModify" 1
  WriteRegDWORD HKCU "${CHAVE}" "NoRepair" 1
SectionEnd

Section "Uninstall"
  nsExec::Exec 'powershell.exe -NoProfile -Command "try{Invoke-WebRequest -UseBasicParsing -TimeoutSec 2 http://localhost:8765/__sair | Out-Null}catch{}"'
  Delete "$DESKTOP\${NOME}.lnk"
  RMDir /r "$SMPROGRAMS\${NOME}"
  Delete "$INSTDIR\index.html"
  Delete "$INSTDIR\servidor.ps1"
  Delete "$INSTDIR\icone.ico"
  Delete "$INSTDIR\Desinstalar.exe"
  RMDir "$INSTDIR"
  DeleteRegKey HKCU "${CHAVE}"
SectionEnd
