# install or remove the firefox autoconfig files on windows.
# run in an administrator powershell:
#   .\install.ps1
#   .\install.ps1 -Remove
#   .\install.ps1 -FirefoxDir "D:\Firefox"
param(
  [string]$FirefoxDir = "C:\Program Files\Mozilla Firefox",
  [switch]$Remove
)

$ErrorActionPreference = "Stop"
$here = Split-Path -Parent $MyInvocation.MyCommand.Path
$prefDir = Join-Path $FirefoxDir "defaults\pref"

if (-not (Test-Path $FirefoxDir)) {
  Write-Error "could not find firefox install dir: $FirefoxDir (pass -FirefoxDir to override)"
  exit 1
}

if ($Remove) {
  Remove-Item -Path (Join-Path $FirefoxDir "mozilla.cfg") -Force -ErrorAction SilentlyContinue
  Remove-Item -Path (Join-Path $prefDir "autoconfig.js") -Force -ErrorAction SilentlyContinue
  Write-Host "removed from $FirefoxDir; fully quit and reopen firefox"
} else {
  New-Item -ItemType Directory -Path $prefDir -Force | Out-Null
  Copy-Item -Path (Join-Path $here "mozilla.cfg") -Destination (Join-Path $FirefoxDir "mozilla.cfg") -Force
  Copy-Item -Path (Join-Path $here "autoconfig.js") -Destination (Join-Path $prefDir "autoconfig.js") -Force
  Write-Host "installed to $FirefoxDir; fully quit and reopen firefox"
}
