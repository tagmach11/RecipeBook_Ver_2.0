@echo off
REM PowerShell을 열고 Flutter 경로를 자동으로 추가하는 스크립트

echo Flutter 경로를 추가하고 PowerShell을 시작합니다...
echo.

REM PowerShell을 열고 환경 변수를 추가한 후 현재 디렉토리로 이동
powershell -NoExit -Command "cd 'C:\Dev\HamuRecipeBook'; $env:Path += ';C:\Users\sosiw\Downloads\flutter_windows_3.38.3-stable\flutter\bin'; Write-Host 'Flutter 경로가 추가되었습니다!' -ForegroundColor Green; Write-Host '이제 flutter 명령어를 사용할 수 있습니다.' -ForegroundColor Green; Write-Host ''; Write-Host '사용 예시:' -ForegroundColor Yellow; Write-Host '  flutter run -d emulator-5556' -ForegroundColor Cyan; Write-Host '  flutter pub get' -ForegroundColor Cyan"



