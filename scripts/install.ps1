[CmdletBinding()]
param(
  [string]$InstallDir = (Join-Path $HOME "stream-shorts"),
  [string]$Repo = "StevanFreeborn/stream-shorts"
)

$ErrorActionPreference = "Stop"

$assetNamePattern = "stream_shorts_windows_x64.zip"
$originalExeName = "StreamShorts.Console.exe"
$newExeName = "stream-shorts.exe"

$binDir = Join-Path $InstallDir "bin"
$zipFilePath = Join-Path $InstallDir $assetNamePattern

try {
  Write-Host "Installing/upgrading StreamShorts in '$InstallDir'..."

  if (-not (Test-Path -Path $InstallDir)) {
    New-Item -ItemType Directory -Path $InstallDir | Out-Null
  }

  if (-not (Test-Path -Path $binDir)) {
    Write-Host "Creating bin directory..."
    New-Item -ItemType Directory -Path $binDir | Out-Null
  }
  else {
    Write-Host "Cleaning bin directory (preserving appsettings.json)..."
    Get-ChildItem -Path $binDir -Recurse | Where-Object { $_.Name -ne "appsettings.json" } | Remove-Item -Recurse -Force
  }

  Write-Host "Fetching latest release from '$Repo'..."
  $releaseInfo = Invoke-RestMethod -Uri "https://api.github.com/repos/$Repo/releases/latest" -Method Get
  $asset = $releaseInfo.assets | Where-Object { $_.name -like $assetNamePattern } | Select-Object -First 1

  if (-not $asset) {
    throw "Could not find a release asset matching '$assetNamePattern'."
  }

  Write-Host "Downloading $($asset.name)..."
  Invoke-WebRequest -Uri $asset.browser_download_url -OutFile $zipFilePath

  Write-Host "Extracting to '$binDir'..."
  Expand-Archive -Path $zipFilePath -DestinationPath $binDir -Force

  $originalExePath = Join-Path $binDir $originalExeName
  $newExePath = Join-Path $binDir $newExeName
  if (Test-Path $originalExePath) {
    if (Test-Path $newExePath) { Remove-Item -Path $newExePath -Force }
    Rename-Item -Path $originalExePath -NewName $newExeName
  }

  Write-Host "StreamShorts installed to '$binDir'."
  Write-Host "Add '$binDir' to your PATH to run 'stream-shorts' from anywhere."
}
catch {
  Write-Error "Install failed: $_"
  exit 1
}
finally {
  if (Test-Path -Path $zipFilePath) {
    Remove-Item -Path $zipFilePath -Force
  }
}
