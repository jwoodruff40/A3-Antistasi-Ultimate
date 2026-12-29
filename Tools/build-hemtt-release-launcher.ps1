#Requires -Version 5.1

$ErrorActionPreference = 'Stop'
$compiler = Join-Path $env:WINDIR 'Microsoft.NET\Framework64\v4.0.30319\csc.exe'
if (-not (Test-Path -LiteralPath $compiler -PathType Leaf)) {
    throw 'The .NET Framework 4.x C# compiler was not found. Build the launcher on 64-bit Windows with .NET Framework 4.x.'
}

$source = Join-Path $PSScriptRoot 'HemttReleaseLauncher.cs'
$output = Join-Path $PSScriptRoot 'hemtt-release.exe'
$hemtt = Join-Path $env:LOCALAPPDATA 'Programs\HEMTT\hemtt.exe'
if (-not (Test-Path -LiteralPath $hemtt -PathType Leaf)) {
    $hemtt = (Get-Command hemtt -CommandType Application).Source
}
$paa = Join-Path $PSScriptRoot '..\A3A\addons\core\Pictures\antistasi_ultimate_logo.paa'
$ico = Join-Path ([IO.Path]::GetTempPath()) ("au-builder-logo-" + [guid]::NewGuid().ToString('N') + '.ico')
try {
    & $hemtt utils paa convert $paa $ico
    if ($LASTEXITCODE -ne 0 -or -not (Test-Path -LiteralPath $ico -PathType Leaf)) {
        throw 'HEMTT could not convert the builder logo to a Windows icon.'
    }
    & $compiler /nologo /target:winexe /platform:x64 /reference:System.Windows.Forms.dll /reference:System.Drawing.dll "/win32icon:$ico" "/out:$output" $source
    if ($LASTEXITCODE -ne 0) {
        throw "Launcher compilation failed (exit code $LASTEXITCODE)."
    }
}
finally {
    if (Test-Path -LiteralPath $ico) {
        Remove-Item -LiteralPath $ico
    }
}
Write-Host "Built $output"
