
# Check if running as Administrator
$currentPrincipal = New-Object Security.Principal.WindowsPrincipal(
    [Security.Principal.WindowsIdentity]::GetCurrent()
)

$isAdmin = $currentPrincipal.IsInRole(
    [Security.Principal.WindowsBuiltInRole]::Administrator
)

if (-not $isAdmin) {

    Write-Host "Administrator privileges required. Relaunching..." -ForegroundColor Yellow

    # Relaunch the current script in an elevated PowerShell window
    $encodedCommand = [Convert]::ToBase64String(
        [System.Text.Encoding]::Unicode.GetBytes($MyInvocation.MyCommand.Definition)
    )

    Start-Process powershell.exe -Verb RunAs -ArgumentList @(
        '-NoExit'
        '-NoProfile'
        '-ExecutionPolicy', 'Bypass'
        '-EncodedCommand', $encodedCommand
    )

    # IMPORTANT: Return without closing the original terminal
    return
}

Set-ExecutionPolicy Bypass Process

# If command errors out at any point, end script rather than continue
$ErrorActionPreference = 'Stop'

#  Ensures output of commands are visible to user
$ProgressPreference = 'Continue'

# Installs dependency NuGet required for PSwinodwsUpdate if not already installed
if (-not (Get-PackageProvider -ListAvailable NuGet -ErrorAction SilentlyContinue)) {
	Write-Host "Installing NuGet provider..."
	Install-PackageProvider NuGet -Force -Confirm:$false
} else {
	Write-Host "NuGet provider dependency already installed."
}

# Install the Windows Update Module if not already installed
if (-not (Get-Module -ListAvailable PSWindowsUpdate)) {
	Write-Host "Installing PSWindowsUpdate module..."
	Install-Module PSWindowsUpdate -Force -Confirm:$false
} else {
	Write-Host "PSWindowsUpdate module already installed."
}

# Import the Windows Update Module so it can be used
Write-Host "Importing Windows Update Powershell Module"
Import-Module PSWindowsUpdate | Out-Host

# Runs the windows update which will, check for available updates, downlaod them, install them, then restart automaitcally if needed
Write-Host "Running Windows Update"
Get-WindowsUpdate -Install -AcceptAll -AutoReboot | Out-Host
