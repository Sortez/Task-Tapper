param(
    [Parameter(Mandatory = $true)]
    [string]$Version
)

$ErrorActionPreference = "Stop"
$Root = $PSScriptRoot
Set-Location $Root

$CleanVersion = $Version.TrimStart("v", "V")
$Tag = "v$CleanVersion"

# 1. Update APP_VERSION in scripts/theme_data.gd
$ThemePath = Join-Path $Root "scripts\theme_data.gd"
$ThemeContent = Get-Content -Path $ThemePath -Raw
$Updated = $ThemeContent -replace 'const APP_VERSION := "[^"]+"', "const APP_VERSION := `"$CleanVersion`""
if ($Updated -eq $ThemeContent) {
    Write-Host "APP_VERSION is already $CleanVersion"
} else {
    Set-Content -Path $ThemePath -Value $Updated -NoNewline
    Write-Host "Updated APP_VERSION to $CleanVersion in scripts/theme_data.gd"
}

# 2. Ensure Task-Tapper.exe is not running
if (Get-Process -Name "Task-Tapper" -ErrorAction SilentlyContinue) {
    throw "Close running Task-Tapper.exe before exporting a release."
}

# 3. Export standalone Windows executable
$GodotConsole = Get-Command godot_console -ErrorAction SilentlyContinue | Select-Object -ExpandProperty Source
if (-not $GodotConsole) {
    $GodotConsole = Get-ChildItem -Path "$env:LOCALAPPDATA\Microsoft\WinGet\Packages\GodotEngine.GodotEngine*" -Filter "*console*.exe" -Recurse |
        Select-Object -First 1 -ExpandProperty FullName
}
if (-not $GodotConsole) {
    throw "Could not find godot_console."
}

New-Item -ItemType Directory -Force -Path "$Root\dist" | Out-Null
& $GodotConsole --headless --path $Root --export-release "Windows Desktop" "dist/Task-Tapper.exe"
if ($LASTEXITCODE -ne 0) { exit $LASTEXITCODE }

# 4. Commit & push version bump if needed
git add scripts/theme_data.gd
$staged = git diff --cached --name-only
if ($staged) {
    git commit -m "Release $Tag"
    git push origin main
}

# 5. Create GitHub Release with Task-Tapper.exe attached
gh release create $Tag "$Root\dist\Task-Tapper.exe" --title "Task-Tapper $Tag" --generate-notes
if ($LASTEXITCODE -ne 0) { exit $LASTEXITCODE }

Write-Host "Published $Tag! Friends will automatically see the update in Task-Tapper."
