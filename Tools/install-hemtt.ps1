#Requires -Version 5.1
param (
    [string]$InstallDirectory = (Join-Path $env:LOCALAPPDATA 'Programs\HEMTT'),
    [switch]$SkipPath,
    [switch]$LatestVersion
)

$ErrorActionPreference = 'Stop'
$architecture = $env:PROCESSOR_ARCHITEW6432
if (-not $architecture) { $architecture = $env:PROCESSOR_ARCHITECTURE }
if ($architecture -notin 'AMD64', 'ARM64') {
    throw 'The official HEMTT Windows build is x64 and requires an x64-capable Windows installation.'
}

$directory = $ExecutionContext.SessionState.Path.GetUnresolvedProviderPathFromPSPath($InstallDirectory)
$release = Invoke-RestMethod -UseBasicParsing -Uri 'https://api.github.com/repos/BrettMayson/HEMTT/releases/latest'
$assets = @($release.assets | Where-Object name -CEQ 'windows-x64.zip')
if ($assets.Count -ne 1 -or $assets[0].digest -notmatch '\Asha256:([a-f0-9]{64})\z') {
    throw "HEMTT $($release.tag_name) does not provide a Windows x64 ZIP with a SHA-256 digest."
}
$sha256 = $Matches[1]
if ($LatestVersion) {
    if ([string]::IsNullOrWhiteSpace($release.tag_name)) {
        throw 'GitHub did not provide a HEMTT release version.'
    }
    $release.tag_name
    return
}

$temp = Join-Path ([IO.Path]::GetTempPath()) ("au-hemtt-" + [guid]::NewGuid().ToString('N'))
New-Item -ItemType Directory -Path $temp | Out-Null
try {
    $archive = Join-Path $temp 'hemtt.zip'
    Write-Host "Downloading HEMTT $($release.tag_name) for Windows x64..."
    Invoke-WebRequest -UseBasicParsing -Uri $assets[0].browser_download_url -OutFile $archive
    if ((Get-FileHash -LiteralPath $archive -Algorithm SHA256).Hash -ne $sha256) {
        throw 'The HEMTT download did not match its published SHA-256 digest.'
    }

    Expand-Archive -LiteralPath $archive -DestinationPath $temp
    $executable = Join-Path $temp 'hemtt.exe'
    if (-not (Test-Path -LiteralPath $executable -PathType Leaf)) {
        throw 'The verified Windows ZIP does not contain hemtt.exe at its root.'
    }
    [IO.Directory]::CreateDirectory($directory) | Out-Null
    Copy-Item -LiteralPath $executable -Destination (Join-Path $directory 'hemtt.exe') -Force

    if (-not $SkipPath) {
        $userPath = [Environment]::GetEnvironmentVariable('Path', 'User')
        $otherEntries = $userPath -split ';' | Where-Object { $_ -and [Environment]::ExpandEnvironmentVariables($_).TrimEnd('\') -ne $directory.TrimEnd('\') }
        [Environment]::SetEnvironmentVariable('Path', ((@($directory) + @($otherEntries)) -join ';'), 'User')
        $env:Path = "$directory;$env:Path"
    }
    Write-Host "Installed HEMTT $($release.tag_name) in $directory."
}
finally {
    Remove-Item -LiteralPath $temp -Recurse -Force
}
