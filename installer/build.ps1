<#
.SYNOPSIS
Builds <Name>-Setup-<version>.exe: the window with the setup made by Inno Setup in it.

It builds a copy of the kit in <out>\..\setup-work, with the words, the version and the icon of the app in it.

.EXAMPLE
.\build.ps1
The sample app "Lumen", into out\setup.

.EXAMPLE
.\build.ps1 -App ..\my-app\app.iss -Stage ..\my-app\out\stage -Version 1.4.0 -Out ..\my-app\out\setup
#>
param(
    # The folder with exactly the files to install. Without it: the sample.
    [string]$Stage,
    [string]$App = "$PSScriptRoot\app.iss",
    [string]$Script = "$PSScriptRoot\setup.iss",
    # Instead of AppVersion and AppIcon in app.iss.
    [string]$Version,
    [string]$Icon,
    [string]$Out = "$PSScriptRoot\..\out\setup",
    [string]$Iscc,
    # Blood 0.0.25, when it is not in the PATH.
    [string]$Blood = 'blood',
    # Signs the file at $args[0], for example { signtool sign /fd sha256 $args[0] }.
    [scriptblock]$Sign
)

$ErrorActionPreference = 'Stop'
Set-StrictMode -Version 3
$plain = [Text.UTF8Encoding]::new($false)

if (-not $Iscc) {
    $places = "$env:LOCALAPPDATA\Programs", ${env:ProgramFiles(x86)}, $env:ProgramFiles
    $Iscc = $places | ForEach-Object { "$_\Inno Setup 6\ISCC.exe" } | Where-Object { Test-Path $_ } | Select-Object -First 1
    if (-not $Iscc) { throw 'Inno Setup 6 is missing: https://jrsoftware.org/isdl.php' }
}
New-Item -ItemType Directory -Force $Out | Out-Null
$Out = (Resolve-Path $Out).Path
$work = "$(Split-Path $Out)\setup-work"
$copy = "$work\window"
New-Item -ItemType Directory -Force $copy | Out-Null
$kit = (Resolve-Path "$PSScriptRoot\..").Path

# ---- What app.iss says ----
$App = (Resolve-Path $App).Path
$lines = [IO.File]::ReadAllLines($App)
# The text of `#define name "text"`; Inno Setup writes a quote in it twice.
function Get-Text([string]$Name) {
    if ($Name -eq 'AppVersion' -and $Version) { return $Version }
    foreach ($line in $lines) {
        if ($line -match "^\s*#define $Name\s+`"(.*)`"\s*$") { return $Matches[1].Replace('""', '"') }
    }
    throw "$App has no line ``#define $Name `"...`"``"
}
# As a text of Blood.
function Get-Literal([string]$Text) { '"' + $Text.Replace('\', '\\').Replace('"', '\"').Replace('$', '\$') + '"' }
# Inno Setup shortens a longer one in the name of its uninstall key, where window.iss and installed.blood would then not
# find it.
if ((Get-Text AppId).Length -gt 57) { throw "$App`: AppId has at most 57 characters" }
foreach ($name in 'AppDir', 'DataDir') {
    $folder = Get-Text $name
    if ($folder -and $folder -notmatch '^(\{(localappdata|userappdata)\}|[A-Za-z]:)\\') {
        throw "$App`: $name begins with {localappdata}\ or {userappdata}\, or is a full path"
    }
}
$words = @('/// What app.iss says about the app; build.ps1 wrote it.', 'namespace setup', '')
foreach ($name in 'AppName', 'AppVersion', 'AppPublisher', 'AppId', 'AppExe', 'AppDir', 'DataDir', 'WaitText', 'DoneText', 'KeepText', 'DeleteText') {
    # AppName is APP_NAME.
    $constant = ($name -creplace '(?<=.)([A-Z])', '_$1').ToUpperInvariant()
    $words += "const $constant`: str = $(Get-Literal (Get-Text $name))"
}
$words += '', '/// A choice of the app before the installation.', 'struct AppSwitch { task: str, on: bool, text: str }', ''
$words += 'fn switches() -> Vec<AppSwitch> {', '    let all: Vec<AppSwitch> = ['
foreach ($name in 'Switch1', 'Switch2') {
    $line = Get-Text $name
    if (-not $line) { continue }
    $task, $on, $text = $line.Split('|') | ForEach-Object Trim
    if ($line.Split('|').Count -ne 3 -or $on -notin 'on', 'off') { throw "$App`: a switch is `"task | on or off | words`", not `"$line`"" }
    $words += "        AppSwitch { task: $(Get-Literal $task), on: $("$($on -eq 'on')".ToLower()), text: $(Get-Literal $text) },"
}
$words += '    ]', '    all', '}', ''
$name = Get-Text AppName
$Version = Get-Text AppVersion
$iconFile = if ($Icon) { (Resolve-Path $Icon).Path } else { Get-Text AppIcon }
# As Inno Setup reads it: from the folder of the script.
if (-not [IO.Path]::IsPathRooted($iconFile)) { $iconFile = Join-Path (Split-Path (Resolve-Path $Script).Path) $iconFile }

# ---- The window ----
function Set-Text([string]$File, [string]$Text) {
    # Left alone when nothing changed, so that nothing is built again.
    if (-not (Test-Path $File) -or [IO.File]::ReadAllText($File) -cne $Text) { [IO.File]::WriteAllText($File, $Text, $plain) }
}
foreach ($part in 'kit', 'desktop', 'installer') {
    robocopy "$kit\$part" "$copy\$part" /MIR /XF app.blood package.blood app.ico *_tests.blood *.iss *.ps1 /XD .blood lumen /NJH /NJS /NDL /NFL /NP | Out-Null
    if ($LASTEXITCODE -ge 8) { throw "robocopy ended with $LASTEXITCODE" }
    Copy-Item "$kit\$part\package.blood" "$copy\$part\package.blood"
}
Set-Text "$copy\installer\app.blood" ($words -join "`n")
$package = [IO.File]::ReadAllText("$kit\installer\package.blood").Replace("`r", '')
# The version of a file is numbers only: 1.4.0-beta.2 is 1.4.0 there.
$number = if ($Version -match '^\d+(\.\d+){0,2}') { (($Matches[0] + '.0.0').Split('.')[0..2]) -join '.' } else { throw "$Version is no version" }
$package = $package.Replace('version: "1.4.0"', "version: `"$number`"").Replace('"Lumen Setup"', (Get-Literal "$name Setup")).
    Replace('"Northwind"', (Get-Literal (Get-Text AppPublisher)))
Set-Text "$copy\installer\package.blood" $package
Copy-Item $iconFile "$copy\installer\app.ico"
Set-Text "$copy\workspace.blood" "/// Made by build.ps1.`nWorkspace {`n    members: [`"kit`", `"desktop`", `"installer`"]`n}`n"
Copy-Item "$kit\package.lock" "$copy\package.lock"
$remover = "$work\uninstall.exe"
Push-Location $copy
try { & "$kit\tools\release.ps1" setup.main $remover -Blood $Blood } finally { Pop-Location }
# Before it is signed: the setup is this file with a package in it.
Copy-Item $remover "$work\setup.exe" -Force
if ($Sign) { & $Sign $remover }
if (-not $Stage) {
    $Stage = "$work\sample"
    New-Item -ItemType Directory -Force $Stage | Out-Null
    Push-Location $kit
    try { & "$kit\tools\release.ps1" lumen.main "$Stage\lumen.exe" -Blood $Blood } finally { Pop-Location }
}
$Stage = (Resolve-Path $Stage).Path
# ---- The package of Inno Setup ----
$defines = "/DApp=$App", "/DStage=$Stage", "/DRemover=$remover"
# The folders of the app, each ended with |, a folder before those inside it: window.iss unlinks them.
# shortcut: on the command line, which Windows ends at 32,767 characters (ISCC then does not start); several hundred
# folders need a file for the list.
$base = (Get-Item $Stage).FullName.TrimEnd('\')
$folders = Get-ChildItem $base -Directory -Recurse -Force | ForEach-Object { $_.FullName.Substring($base.Length + 1) + '|' }
$defines += "/DFolders=$($folders -join '')"
$defines += "/DAppVersion=$Version"
$defines += "/DAppIcon=$iconFile"
# Without /Q, which hides warnings: a warning ends the build.
$ErrorActionPreference = 'Continue'
$log = & $Iscc "/O$work" @defines (Resolve-Path $Script).Path 2>&1 | ForEach-Object { "$_" }
$exit = $LASTEXITCODE
$ErrorActionPreference = 'Stop'
$log | Write-Host
if ($exit -ne 0) { throw "$Iscc ended with $exit" }
if ($log -match '^\s*Warning:') { throw 'ISCC reported warnings: see them above' }

# ---- Both in one file ----
$setup = Join-Path $Out "$($name -replace '[^\w.-]+', '-')-Setup-$Version.exe"
Copy-Item "$work\setup.exe" $setup -Force

Add-Type -Namespace Setup -Name Resources -MemberDefinition @'
[DllImport("kernel32", CharSet = CharSet.Unicode, SetLastError = true)]
public static extern IntPtr BeginUpdateResourceW(string file, bool deleteOthers);
[DllImport("kernel32", SetLastError = true)]
public static extern bool UpdateResourceW(IntPtr update, IntPtr type, IntPtr name, ushort language, byte[] data, int size);
[DllImport("kernel32", SetLastError = true)]
public static extern bool EndUpdateResourceW(IntPtr update, bool discard);
'@
function Assert-Win32([bool]$Ok, [string]$What) {
    if (-not $Ok) { throw "$What`: $([ComponentModel.Win32Exception]::new([Runtime.InteropServices.Marshal]::GetLastWin32Error()).Message)" }
}
[long]$bytes = (Get-ChildItem $Stage, $remover -Recurse -File | Measure-Object Length -Sum).Sum
# The ids in private.blood.
$parts = @{ 1 = [IO.File]::ReadAllBytes("$work\package.exe"); 2 = [BitConverter]::GetBytes($bytes) }
$update = [Setup.Resources]::BeginUpdateResourceW($setup, $false)
Assert-Win32 ($update -ne [IntPtr]::Zero) 'The setup can not be opened'
foreach ($id in $parts.Keys) {
    $rcdata = [IntPtr]10
    Assert-Win32 ([Setup.Resources]::UpdateResourceW($update, $rcdata, [IntPtr]$id, 0, $parts[$id], $parts[$id].Length)) 'The package does not fit'
}
Assert-Win32 ([Setup.Resources]::EndUpdateResourceW($update, $false)) 'The package was not written'
if ($Sign) { & $Sign $setup }

$size = { '{0:n1} MB' -f ((Get-Item $args[0]).Length / 1MB) }
Write-Host "The window alone: $(& $size $remover)"
Write-Host "The package:      $(& $size "$work\package.exe")"
Write-Host "$setup ($(& $size $setup))"
