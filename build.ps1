param(
    [string]$Sdk = $env:ANDROID_HOME,
    [string]$Jdk = $env:JAVA_HOME,
    [string]$Platform = "36",
    [string]$BuildTools = "36.1.0",
    [switch]$DesktopOnly,
    [switch]$AndroidOnly
)
$ErrorActionPreference = 'Stop'
Set-Location -LiteralPath $PSScriptRoot
function Invoke-QingMicTool {
    param([string]$Program, [string[]]$Arguments)
    & $Program @Arguments
    if ($LASTEXITCODE -ne 0) { throw "Build failed ($LASTEXITCODE): $Program" }
}
$work = Join-Path $PSScriptRoot 'build'
$dist = Join-Path $PSScriptRoot 'out'
New-Item -ItemType Directory -Path $work,$dist -Force | Out-Null
if (-not $AndroidOnly) {
    $csc = Join-Path $env:WINDIR 'Microsoft.NET\Framework64\v4.0.30319\csc.exe'
    $compile = @('/nologo','/codepage:65001','/optimize+')
    Invoke-QingMicTool $csc ($compile + @('/out:build\IconGen.exe','tools\IconGen.cs'))
    Invoke-QingMicTool "$work\IconGen.exe" @("$work\QingMic.ico")
    Invoke-QingMicTool $csc ($compile + @('/target:winexe','/win32icon:build\QingMic.ico','/out:out\QingMic.exe','windows\*.cs'))
    Invoke-QingMicTool $csc ($compile + @('/out:build\ProtocolCheck.exe','windows\Protocol.cs','windows\Audio.cs','windows\PasteGuard.cs','tests\ProtocolCheck.cs'))
    Invoke-QingMicTool "$work\ProtocolCheck.exe" @()
    Invoke-QingMicTool $csc ($compile + @('/out:build\RadioCheck.exe','windows\Bluetooth.cs','windows\Protocol.cs','tests\RadioCheck.cs'))
    Invoke-QingMicTool $csc ($compile + @('/out:build\Tone.exe','windows\Audio.cs','windows\Protocol.cs','tests\Tone.cs'))
}
if ($DesktopOnly) { return }
if (-not $Jdk -or -not $Sdk) { throw 'Specify -Sdk and -Jdk, or set ANDROID_HOME and JAVA_HOME.' }
$env:JAVA_HOME = $Jdk
$bt = Join-Path $Sdk "build-tools\$BuildTools"
$androidJar = Join-Path $Sdk "platforms\android-$Platform\android.jar"
$compileDir = Join-Path $work ('apk-' + [Guid]::NewGuid().ToString('N').Substring(0,8))
New-Item -ItemType Directory -Path "$compileDir\gen","$compileDir\classes","$compileDir\dex" | Out-Null
Invoke-QingMicTool "$bt\aapt2.exe" @('compile','--dir','android\res','-o',"$compileDir\res.zip")
Invoke-QingMicTool "$bt\aapt2.exe" @('link','-I',$androidJar,'--manifest','android\AndroidManifest.xml','--java',"$compileDir\gen",'-o',"$compileDir\base.apk","$compileDir\res.zip")
$src = @(Get-ChildItem -Recurse -Path 'android\src',"$compileDir\gen" -Filter '*.java' -File | ForEach-Object FullName)
Invoke-QingMicTool "$Jdk\bin\javac.exe" (@('-encoding','UTF-8','-g:none','-source','8','-target','8','-bootclasspath',"$androidJar;$bt\core-lambda-stubs.jar",'-d',"$compileDir\classes") + $src)
Invoke-QingMicTool "$Jdk\bin\jar.exe" @('cf',"$compileDir\classes.jar",'-C',"$compileDir\classes",'.')
Invoke-QingMicTool "$Jdk\bin\java.exe" @('-cp',"$bt\lib\d8.jar",'com.android.tools.r8.D8','--release','--lib',$androidJar,'--min-api','26','--output',"$compileDir\dex","$compileDir\classes.jar")
Invoke-QingMicTool "$Jdk\bin\jar.exe" @('uf',"$compileDir\base.apk",'-C',"$compileDir\dex",'classes.dex')
Invoke-QingMicTool "$bt\zipalign.exe" @('-f','4',"$compileDir\base.apk","$compileDir\aligned.apk")
$keys = Join-Path $env:LOCALAPPDATA 'QingMic\signing'
New-Item -ItemType Directory -Path $keys -Force | Out-Null
$passFile = Join-Path $keys 'password.dpapi'
$keyStore = Join-Path $keys 'android.p12'
if (-not (Test-Path -LiteralPath $passFile)) {
    if (Test-Path -LiteralPath $keyStore) { throw 'Signing key exists but its DPAPI file is missing.' }
    $rng = [Security.Cryptography.RandomNumberGenerator]::Create()
    $entropy = New-Object byte[] 32
    $rng.GetBytes($entropy)
    $rng.Dispose()
    ConvertTo-SecureString ([Convert]::ToBase64String($entropy)) -AsPlainText -Force | ConvertFrom-SecureString | Set-Content -LiteralPath $passFile -Encoding ASCII
}
$secureKey = Get-Content -LiteralPath $passFile | ConvertTo-SecureString
try {
    $env:QINGMIC_SIGNING_PASS = [Net.NetworkCredential]::new('', $secureKey).Password
    if (-not (Test-Path -LiteralPath $keyStore)) {
        Invoke-QingMicTool "$Jdk\bin\keytool.exe" @('-genkeypair','-alias','qingmic','-keyalg','RSA','-keysize','3072','-validity','10000','-keystore',$keyStore,'-storetype','PKCS12','-storepass:env','QINGMIC_SIGNING_PASS','-dname','CN=QingMic Local')
    }
    Invoke-QingMicTool "$Jdk\bin\java.exe" @('-jar',"$bt\lib\apksigner.jar",'sign','--ks',$keyStore,'--ks-pass','env:QINGMIC_SIGNING_PASS','--v4-signing-enabled','false','--out',"$dist\QingMic.apk","$compileDir\aligned.apk")
} finally { Remove-Item Env:QINGMIC_SIGNING_PASS -ErrorAction SilentlyContinue }
Invoke-QingMicTool "$Jdk\bin\java.exe" @('-jar',"$bt\lib\apksigner.jar",'verify','--verbose',"$dist\QingMic.apk")
Invoke-QingMicTool "$bt\aapt2.exe" @('dump','permissions',"$dist\QingMic.apk")
Get-ChildItem -Path "$dist\QingMic.*" -File | Select-Object Name,Length
