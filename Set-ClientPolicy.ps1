
# ==========================================
# FinalProjectSNA - Client Policy Script
# Member 3
# ==========================================

Write-Host "Starting Client Policy Setup..." -ForegroundColor Cyan

# Check administrator permission
$currentUser = [Security.Principal.WindowsIdentity]::GetCurrent()
$principal = New-Object Security.Principal.WindowsPrincipal($currentUser)

if (-not $principal.IsInRole(
    [Security.Principal.WindowsBuiltInRole]::Administrator
)) {
    Write-Host "Please run PowerShell as Administrator." -ForegroundColor Red
    exit
}

# Wallpaper settings
$WallpaperURL = "https://raw.githubusercontent.com/ambreenamin/FinalProjectSNA/main/wallpaper.jpg"
$WallpaperPath = "$env:ProgramData\OfficeWallpaper.jpg"

Write-Host "Downloading wallpaper..."

Invoke-WebRequest -Uri $WallpaperURL -OutFile $WallpaperPath

# Apply wallpaper
Set-ItemProperty -Path "HKCU:\Control Panel\Desktop" `
    -Name Wallpaper -Value $WallpaperPath

Set-ItemProperty -Path "HKCU:\Control Panel\Desktop" `
    -Name WallpaperStyle -Value "10"

Set-ItemProperty -Path "HKCU:\Control Panel\Desktop" `
    -Name TileWallpaper -Value "0"

Add-Type @'
using System;
using System.Runtime.InteropServices;
public class Wallpaper {
    [DllImport("user32.dll", SetLastError=true)]
    public static extern bool SystemParametersInfo(
        int action, int parameter, string path, int flags);
}
'@

[Wallpaper]::SystemParametersInfo(20, 0, $WallpaperPath, 3) | Out-Null

# Local password policies
$NetExe = "$env:windir\System32\net.exe"

& $NetExe accounts /minpwlen:10 /maxpwage:90 /uniquepw:5

if ($LASTEXITCODE -ne 0) {
    throw "Password policy configuration failed!"
}

Write-Host "Password policy applied successfully!"

