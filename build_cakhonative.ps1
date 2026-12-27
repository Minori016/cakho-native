$ErrorActionPreference = 'Stop'
$root = Split-Path -Parent $MyInvocation.MyCommand.Path
$gitDir = Split-Path (Get-Command git).Source -Parent
$tc = "C:\Users\xuhoa\.gemini\antigravity\scratch\.toolchain"
$jdk = (Get-ChildItem "$tc\jdk17" -Directory | Select-Object -First 1 -ExpandProperty FullName)
$pydir = "C:\Users\xuhoa\AppData\Local\Programs\Python\Python312"
$shim = "C:\Users\xuhoa\.gemini\antigravity\brain\5021ee90-6523-4c69-a387-f8ad818d16d7\scratch\bin"
$env:PYTHONHOME = $pydir
$env:ANDROID_HOME = "$tc\android-sdk"
$env:ANDROID_SDK_ROOT = "$tc\android-sdk"
$env:JAVA_HOME = $jdk
$env:CARGO_HOME = "$tc\cargo"
$env:RUSTUP_HOME = "$tc\rustup"
$env:GRADLE_USER_HOME = "$tc\gradle-home"
$env:PATH = "$shim;$jdk\bin;$tc\cargo\bin;$pydir;$gitDir;C:\Windows\System32;C:\Windows"

if (-not $env:NX_SIGN_STORE) { $env:NX_SIGN_STORE = "c:\Users\xuhoa\p5r_work\cakhonative.jks" }
if (-not $env:NX_SIGN_ALIAS) { $env:NX_SIGN_ALIAS = "cakhonative" }
if (-not $env:NX_SIGN_PASS) { Write-Host "NX_SIGN_PASS unset; falling back to debug signing" }

$games = @(
    '010035F022078000',
    '01005CA01580E000',
    '01006A800016E000',
    '01007EF00011E000',
    '0100A00019DE0000',
    '0100A3501946E000',
    '0100C49025D3E000',
    '0100CBF022E18000',
    '0100E95004038000',
    '0100F43008C44000'
)

Set-Location $root
$onlyArgs = @('scripts/tables.py', 'get')
foreach ($g in $games) { $onlyArgs += @('--only', $g) }
& "$shim\python3.exe" @onlyArgs
if ($LASTEXITCODE -ne 0) { throw "tables.py get failed ($LASTEXITCODE)" }

Set-Location "$root\app"
& .\gradlew.bat `
    "-PnxApp=peanuts" `
    "-PnxAppId=cakhonative" `
    "-PnxLabel=cakhonative" `
    "-PnxVersion=0.2.3-cakho1" `
    "-PnxPackEngine=fake" `
    "-PnxGames=$($games -join ',')" `
    apk --console=plain
if ($LASTEXITCODE -ne 0) { throw "gradle apk failed ($LASTEXITCODE)" }
Get-Item "$root\app\out\nxnative-android-peanuts.apk" | Select-Object FullName, Length
