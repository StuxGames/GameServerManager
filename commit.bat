@echo off
setlocal
REM GameServerManager - Git commit + tag script (Windows)
REM Commits whatever's staged/unstaged and tags it with the version
REM currently in VERSION.md, read dynamically so this script never goes
REM stale the way a hardcoded version number does.
REM
REM Before the first stable release: SemVer 0.x.y. From the first stable
REM release on: Date Versioning (YY.MM.DD, -1, -2... for later releases the
REM same UTC day, see https://datevers.ing). No 1.0.0, and no going back.

set "DIR=%~dp0"
cd /d "%DIR%"
set /p VERSION=<"%DIR%VERSION.md"

REM Releases are made on test (or a branch off it). staging and main only change through
REM pull requests: test -> staging -> main.
for /f "delims=" %%b in ('git rev-parse --abbrev-ref HEAD') do set "BRANCH=%%b"
if "%BRANCH%"=="main" goto wrongbranch
if "%BRANCH%"=="staging" goto wrongbranch
goto branchok
:wrongbranch
echo You're on %BRANCH%. Releases are made on test, then go test -^> staging -^> main through pull requests: git switch test
exit /b 1
:branchok

REM Exit codes: 0 ok, 1 invalid, 2 future date, 3 past date (warn), 4 SemVer after Date Versioning
powershell -NoProfile -Command "$v = '%VERSION%'.Trim(); if ($v -match '^0\.(0|[1-9]\d*)\.(0|[1-9]\d*)$') { $tags = git tag --list 'v*'; foreach ($t in $tags) { if ($t -match '^v\d{2}\.(0[1-9]|1[0-2])\.(0[1-9]|[12]\d|3[01])(-[1-9]\d*)?$') { exit 4 } }; exit 0 }; if ($v -notmatch '^\d{2}\.(0[1-9]|1[0-2])\.(0[1-9]|[12]\d|3[01])(-[1-9]\d*)?$') { exit 1 }; $d = $v.Split('-')[0]; $p = [DateTime]::MinValue; if (-not [DateTime]::TryParseExact($d, 'yy.MM.dd', [Globalization.CultureInfo]::InvariantCulture, 'None', [ref]$p)) { exit 1 }; $t = [DateTime]::UtcNow.ToString('yy.MM.dd'); if ($d -gt $t) { exit 2 }; if ($d -lt $t) { exit 3 }; exit 0"
if errorlevel 4 (
    echo VERSION.md holds %VERSION%, but this project has already moved to Date Versioning. It can't go back to SemVer.
    exit /b 1
) else if errorlevel 3 (
    echo Warning: VERSION.md is dated before today ^(UTC^). Releasing today? Use today's date.
) else if errorlevel 2 (
    echo VERSION.md holds %VERSION%, which is dated in the future ^(UTC^). Date Versions can't be.
    exit /b 1
) else if errorlevel 1 (
    echo VERSION.md holds %VERSION%, which is neither a pre-stable SemVer version ^(0.x.y^) nor a Date Version ^(YY.MM.DD or YY.MM.DD-N^). There is no 1.0.0: the first stable release is a Date Version.
    exit /b 1
)

git add -A
git diff --cached --quiet
if errorlevel 1 (
    git commit -m "Release v%VERSION%" -m "See CHANGELOG.md for details."
) else (
    echo Nothing to commit - tagging the current HEAD as v%VERSION%.
)

git rev-parse "v%VERSION%" >nul 2>&1
if errorlevel 1 (
    git tag -a "v%VERSION%" -m "GameServerManager v%VERSION%"
    echo Tagged v%VERSION%.
) else (
    echo Tag v%VERSION% already exists - skipping.
)

echo Push with: git push origin %BRANCH% --tags
echo Then open a pull request into staging: gh pr create --base staging --head %BRANCH%
echo Once staging is checked, open one from staging into main: gh pr create --base main --head staging
