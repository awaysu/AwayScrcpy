# Package AwayScrcpy for release (run build.sh first):
#   sign dist\scrcpy.exe -> build installer -> sign installer -> portable zip -> SHA256SUMS.txt
# Output goes to release\. Signing is skipped when no code-signing certificate is found.
param(
    [string]$Version = '1.0.1',
    [string]$CertSubject = 'Awaysu'
)
$ErrorActionPreference = 'Stop'
Set-Location $PSScriptRoot

if (-not (Test-Path dist\scrcpy.exe)) { throw 'dist\scrcpy.exe not found; run build.sh first' }

$iscc = @("$env:LOCALAPPDATA\Programs\Inno Setup 6\ISCC.exe",
          "${env:ProgramFiles(x86)}\Inno Setup 6\ISCC.exe",
          "$env:ProgramFiles\Inno Setup 6\ISCC.exe") | Where-Object { Test-Path $_ } | Select-Object -First 1
if (-not $iscc) { throw 'Inno Setup 6 (ISCC.exe) not found' }

$signtool = Get-ChildItem "${env:ProgramFiles(x86)}\Windows Kits\10\bin\*\x64\signtool.exe" -ErrorAction SilentlyContinue |
    Sort-Object FullName | Select-Object -Last 1
$cert = Get-ChildItem Cert:\CurrentUser\My -CodeSigningCert |
    Where-Object { $_.Subject -match "CN=$CertSubject" -and $_.NotAfter -gt (Get-Date) } | Select-Object -First 1

function Invoke-Sign([string]$Path) {
    if (-not $signtool -or -not $cert) { Write-Warning "not signed (no signtool or certificate): $Path"; return }
    & $signtool.FullName sign /q /sha1 $cert.Thumbprint /fd SHA256 /tr http://timestamp.digicert.com /td SHA256 $Path
    if ($LASTEXITCODE -ne 0) { throw "signtool failed for $Path" }
}

Invoke-Sign (Resolve-Path dist\scrcpy.exe).Path

& $iscc /Q "/DAppVersion=$Version" installer.iss
if ($LASTEXITCODE -ne 0) { throw 'ISCC failed' }

Remove-Item release -Recurse -Force -ErrorAction SilentlyContinue
New-Item -ItemType Directory release | Out-Null
$setup = "release\AwayScrcpy-Setup-$Version.exe"
Move-Item "installer\AwayScrcpy-Setup-$Version.exe" $setup
Invoke-Sign (Resolve-Path $setup).Path

$zip = "release\AwayScrcpy-$Version-windows-portable.zip"
Compress-Archive -Path dist\* -DestinationPath $zip -CompressionLevel Optimal

$sums = Get-ChildItem release -File | Sort-Object Name | ForEach-Object {
    '{0}  {1}' -f (Get-FileHash $_.FullName -Algorithm SHA256).Hash.ToLower(), $_.Name
}
[IO.File]::WriteAllText("$PWD\release\SHA256SUMS.txt", ($sums -join "`n") + "`n")
Get-ChildItem release | Select-Object Name, Length
