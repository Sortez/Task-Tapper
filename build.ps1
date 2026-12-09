$ErrorActionPreference = "Stop"

$Root = $PSScriptRoot
Set-Location $Root

# Rebuild native input-hook.exe if Cargo is installed
$Cargo = "$env:USERPROFILE\.cargo\bin\cargo.exe"
if (Test-Path $Cargo) {
    Push-Location "$Root\native_hook"
    & $Cargo test
    if ($LASTEXITCODE -ne 0) { exit $LASTEXITCODE }
    & $Cargo build --release
    if ($LASTEXITCODE -ne 0) { exit $LASTEXITCODE }
    Copy-Item "target\release\input-hook.exe" "$Root\bin\input-hook.exe" -Force
    Pop-Location
}

# Locate godot_console
$GodotConsole = Get-Command godot_console -ErrorAction SilentlyContinue | Select-Object -ExpandProperty Source
if (-not $GodotConsole) {
    $GodotConsole = Get-ChildItem -Path "$env:LOCALAPPDATA\Microsoft\WinGet\Packages\GodotEngine.GodotEngine*" -Filter "*console*.exe" -Recurse |
        Select-Object -First 1 -ExpandProperty FullName
}
if (-not $GodotConsole) {
    throw "Could not find godot_console. Make sure Godot 4.7.2 is installed."
}

New-Item -ItemType Directory -Force -Path "$Root\dist" | Out-Null
& $GodotConsole --headless --path $Root --export-release "Windows Desktop" "dist/Task-Tapper.exe"
if ($LASTEXITCODE -ne 0) { exit $LASTEXITCODE }

Write-Host "Built standalone executable: $Root\dist\Task-Tapper.exe"
