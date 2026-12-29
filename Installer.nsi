Unicode true
Target amd64-unicode
!include "MUI2.nsh"
!include "LogicLib.nsh"
!define PRODUCT "المكتبة الشاملة المطورة 3.1"
Name "${PRODUCT}"
OutFile "../Shamela-3.1-Setup.exe"
InstallDir "$LOCALAPPDATA\Shamela-3.1"
RequestExecutionLevel user
CRCCheck force
SetCompressor zlib
SetDatablockOptimize on
ShowInstDetails nevershow
BrandingText "Shamela 3.1"
VIProductVersion "3.1.0.0"
VIAddVersionKey "ProductName" "${PRODUCT}"
VIAddVersionKey "FileDescription" "${PRODUCT}"
VIAddVersionKey "FileVersion" "3.1.0.0"
VIAddVersionKey "LegalCopyright" "Shamela Mutawwara"
!define MUI_ABORTWARNING
!define MUI_DIRECTORYPAGE_TEXT_TOP "اختر مجلدًا جديدًا بحروف إنجليزية لتثبيت نسخة مستقلة. سيُضاف اختصار إلى سطح المكتب. ستبقى إصداراتك وكتبك السابقة في مكانها."
!define MUI_PAGE_CUSTOMFUNCTION_LEAVE CheckDirectory
!insertmacro MUI_PAGE_DIRECTORY
!insertmacro MUI_PAGE_INSTFILES
!define MUI_FINISHPAGE_RUN "$INSTDIR\shamela.exe"
!define MUI_FINISHPAGE_RUN_TEXT "تشغيل المكتبة الشاملة المطورة 3.1"
!insertmacro MUI_PAGE_FINISH
!insertmacro MUI_LANGUAGE "Arabic"

Function .onInit
  SetShellVarContext current
  System::Call 'kernel32::WideCharToMultiByte(i 20127, i 0, w "$INSTDIR", i -1, m .r2, i 1024, p 0, *i .r3)i.r4'
  StrCmp $3 0 +2
  StrCpy $INSTDIR "C:\Shamela-3.1"
FunctionEnd

Function CheckDirectory
  StrLen $0 $INSTDIR
  IntCmp $0 94 invalid check invalid
  check:
    System::Call 'kernel32::WideCharToMultiByte(i 20127, i 0, w "$INSTDIR", i -1, m .r2, i 1024, p 0, *i .r3)i.r4'
    StrCmp $4 0 invalid
    StrCmp $3 0 +2
    Goto invalid
    IfFileExists "$INSTDIR\*.*" exists
    IfFileExists "$DESKTOP\${PRODUCT}.lnk" shortcut
    Return
  invalid:
    MessageBox MB_ICONEXCLAMATION|MB_OK "اختر مسارًا قصيرًا بحروف إنجليزية." /SD IDOK
    Abort
  exists:
    MessageBox MB_ICONEXCLAMATION|MB_OK "هذا المجلد موجود. اختر مجلدًا جديدًا لحماية ملفاتك." /SD IDOK
    Abort
  shortcut:
    MessageBox MB_ICONEXCLAMATION|MB_OK "يوجد اختصار للإصدار 3.1 على سطح المكتب. لم يتغير شيء." /SD IDOK
    Abort
FunctionEnd

Section "Shamela" Main
  Call CheckDirectory
  SetOverwrite off
  SetOutPath "$INSTDIR"
  File /r /x ".git" "../shamela/*"
  IfErrors fail
  IfFileExists "$INSTDIR\shamela.exe" +2 fail
  Goto fail
  IfFileExists "$INSTDIR\ext_runtime\src\shamela-fast.jar" +2 fail
  Goto fail
  SetOutPath "$INSTDIR"
  CreateShortCut "$DESKTOP\${PRODUCT}.lnk" "$INSTDIR\shamela.exe" "" "$INSTDIR\shamela.exe" 0 SW_SHOWNORMAL "" "${PRODUCT}"
  IfErrors fail
  Goto done
  fail:
    MessageBox MB_ICONSTOP|MB_OK "تعذّر إكمال التثبيت. تحقق من مساحة القرص وصلاحية الكتابة." /SD IDOK
    Abort
  done:
SectionEnd
