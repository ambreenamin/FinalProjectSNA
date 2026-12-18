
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


# Create LabAdmin account if it does not exist
if (-not (Get-LocalUser -Name "LabAdmin" -ErrorAction SilentlyContinue)) {

    Write-Host "Creating LabAdmin account..." -ForegroundColor Yellow

    do {
        $Password = Read-Host "Enter a strong password for LabAdmin" -AsSecureString

        $PlainPassword = [Runtime.InteropServices.Marshal]::SecureStringToBSTR($Password)
        try {
            $PasswordLength = [Runtime.InteropServices.Marshal]::PtrToStringBSTR($PlainPassword).Length
        }
        finally {
            [Runtime.InteropServices.Marshal]::ZeroFreeBSTR($PlainPassword)
        }

        if ($PasswordLength -lt 10) {
            Write-Host "Password must contain at least 10 characters. Try again." -ForegroundColor Red
        }

    } while ($PasswordLength -lt 10)

    try {
        New-LocalUser -Name "LabAdmin" `
            -Password $Password `
            -FullName "Office Lab Administrator" `
            -Description "Local account for FinalProjectSNA" `
            -ErrorAction Stop

        Add-LocalGroupMember -Group "Users" -Member "LabAdmin" -ErrorAction Stop

        Write-Host "LabAdmin account created successfully!" -ForegroundColor Green
    }
    catch {
        Write-Host "Account creation failed: $($_.Exception.Message)" -ForegroundColor Red
        throw
    }
}
else {
    Write-Host "LabAdmin account already exists." -ForegroundColor Yellow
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

Write-Host "Wallpaper applied successfully!" -ForegroundColor Green

# Local password policies
$NetExe = "$env:windir\System32\net.exe"

& $NetExe accounts /minpwlen:10 /maxpwage:90 /uniquepw:5

if ($LASTEXITCODE -ne 0) {
    throw "Password policy configuration failed!"
}

Write-Host "Password policy applied successfully!" -ForegroundColor Green

Write-Host "Client Policy Setup Completed!" -ForegroundColor Cyan
