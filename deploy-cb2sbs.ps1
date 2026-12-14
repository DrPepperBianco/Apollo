# Installs the patched sunshine.exe + stereo remap shaders into Apollo. Run as Administrator.
# Undo: .\deploy-cb2sbs.ps1 -Restore
param([switch]$Restore, [int]$Mode = 1)
$ErrorActionPreference = 'Stop'
$apollo = 'C:\Program Files\Apollo'
$src    = $PSScriptRoot
$conf   = "$apollo\config\sunshine.conf"

Stop-Service ApolloService
Get-Process sunshine -ErrorAction SilentlyContinue | Stop-Process -Force
Start-Sleep 2

if ($Restore) {
    Copy-Item "$apollo\sunshine.exe.orig" "$apollo\sunshine.exe" -Force
    (Get-Content $conf) | Where-Object { $_ -notmatch '^\s*stereo_' } | Set-Content $conf
} else {
    if (-not (Test-Path "$apollo\sunshine.exe.orig")) { Copy-Item "$apollo\sunshine.exe" "$apollo\sunshine.exe.orig" }
    Copy-Item "$src\build\sunshine.exe" "$apollo\sunshine.exe" -Force
    Copy-Item "$src\src_assets\windows\assets\shaders\directx\stereo_remap_*.hlsl" "$apollo\assets\shaders\directx\" -Force
    # Keep existing stereo settings (e.g. stereo_swap_eyes); only add stereo_remap if missing
    $lines = @(Get-Content $conf)
    if (-not ($lines -match '^\s*stereo_remap\s*=')) { $lines += "stereo_remap = $Mode" }
    $lines | Set-Content $conf
}

Start-Service ApolloService
Write-Host "Fertig. stereo_remap = $(if ($Restore) {'entfernt (Original)'} else {$Mode})"
