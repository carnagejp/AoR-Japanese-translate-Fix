@echo off
setlocal enabledelayedexpansion
set "PATCHDIR=%~dp0"
for %%I in ("%PATCHDIR%..") do set "GAMEROOT=%%~fI"
set "DATADIR="
for /d %%D in ("%GAMEROOT%\*_Data") do (
    if exist "%%D\resources.assets" set "DATADIR=%%D"
)
if not defined DATADIR goto :err_nodatadir
if not exist "%PATCHDIR%check_state.ps1" goto :err_missing
if not exist "%PATCHDIR%patch_ops.txt" goto :err_missing
echo 今の resources.assets を確認しています...
powershell -NoProfile -ExecutionPolicy Bypass -File "%PATCHDIR%check_state.ps1" -DataDir "!DATADIR!" -PatchDir "%PATCHDIR%."
set "STATE=!errorlevel!"
if "!STATE!"=="10" goto :already
if "!STATE!"=="12" goto :err_nobak
if not "!STATE!"=="11" goto :err_state
echo 日本語化パッチを外し、元の resources.assets に戻します。
copy /y "!DATADIR!\resources.assets.bak" "!DATADIR!\resources.assets" >nul
if errorlevel 1 goto :err_copy
del "!DATADIR!\resources.assets.bak" >nul 2>&1
del "!DATADIR!\resources.assets.jpmark" >nul 2>&1
echo 元に戻しました。このフォルダは削除して構いません。
pause
exit /b 0
:already
echo 今の resources.assets は無改造版です。戻す必要はありません。
pause
exit /b 0
:err_missing
echo [ERROR] パッチのファイル（check_state.ps1 / patch_ops.txt）が見つかりません。
echo ダウンロードしたフォルダの中身が全て揃っているか確認してください。
pause
exit /b 1
:err_state
echo [ERROR] 今の resources.assets は、このパッチで導入したものではありません。
echo ゲームが更新された可能性があるため、何も変更せずに終了します。
echo Steamの「ゲームファイルの整合性を確認」で元に戻せます。
pause
exit /b 1
:err_nodatadir
echo [ERROR] ゲームの「*_Data」フォルダが見つかりませんでした。
echo このフォルダをゲーム本体のexeと同じフォルダに置いてから実行してください。
pause
exit /b 1
:err_nobak
echo [ERROR] バックアップ（resources.assets.bak）が無いか、内容が違います。
echo Steamの「ゲームファイルの整合性を確認」で元に戻せます。
pause
exit /b 1
:err_copy
echo [ERROR] ファイルの復元に失敗しました。
pause
exit /b 1
