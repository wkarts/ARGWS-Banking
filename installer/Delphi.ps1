[CmdletBinding()]
param(
    [ValidateSet('Install','Remove','Build','Detect')][string]$Action = 'Install',
    [string]$Source = (Join-Path $PSScriptRoot 'delphi'),
    [string]$IdeRoot,
    [string]$IdeKey,
    [ValidateSet('Win32','Win64')][string]$Platform = 'Win32'
)
$ErrorActionPreference = 'Stop'
$ErrorView = 'NormalView'
function Get-DelphiTargets {
    $known = @{}
    foreach ($prefix in @('Borland\Delphi','Borland\BDS','CodeGear\BDS','Embarcadero\BDS')) {
        foreach ($hive in @('HKCU:\Software','HKLM:\Software\WOW6432Node','HKLM:\Software')) {
            $base = "$hive\$prefix"
            if (!(Test-Path $base)) { continue }
            foreach ($version in Get-ChildItem -LiteralPath $base) {
                $id = $version.PSChildName
                if ($id -notmatch '^\d+\.0$') { continue }
                if ($prefix -eq 'Borland\Delphi' -and $id -ne '7.0') { continue }
                if ($prefix -like '*\BDS' -and [int]($id.Split('.')[0]) -lt 3) { continue }
                $props = Get-ItemProperty -LiteralPath $version.PSPath
                $folder = $props.RootDir
                if (!$folder -and $props.App) { $folder = Split-Path (Split-Path $props.App) }
                if (!$folder) { continue }
                $key = "HKCU:\Software\$prefix\$id"
                foreach ($arch in @('Win32','Win64')) {
                    if ($arch -eq 'Win64' -and !($props.'App x64' -or (Test-Path "$folder\bin64\bds.exe"))) { continue }
                    $compiler = if ($arch -eq 'Win32') { 'dcc32.exe' } else { 'dcc64.exe' }
                    if (!(Test-Path "$folder\bin\$compiler")) { continue }
                    $unique = "$key-$arch"
                    if (!$known.ContainsKey($unique)) {
                        $known[$unique] = $true
                        [pscustomobject]@{Root=$folder; Key=$key; Arch=$arch}
                    }
                }
            }
        }
    }
}
function Invoke-DelphiBuild($Target, $OutDir) {
    $win64 = $Target.Arch -eq 'Win64'
    $compiler = if ($win64) { 'dcc64.exe' } else { 'dcc32.exe' }
    $dcc = Join-Path $Target.Root "bin\$compiler"
    if (!(Test-Path $dcc)) { throw "Compilador ausente: $dcc" }
    $lib = Join-Path $Target.Root ("lib\" + $Target.Arch + "\release")
    if (!(Test-Path $lib)) { $lib = Join-Path $Target.Root 'lib' }
    $flags = @('-Q','-B',"-U$lib;$Source","-I$Source","-E$OutDir","-LE$OutDir","-LN$OutDir")
    if (Test-Path (Join-Path $lib 'System.SysUtils.dcu')) {
        $flags += @('-NSSystem;System.Win;Winapi;Data;Xml;Vcl',"-N0$OutDir")
    } else { $flags += "-N$OutDir" }
    New-Item -ItemType Directory -Force -Path $OutDir | Out-Null
    Push-Location $Source
    try {
        foreach ($file in @('TestBanking.dpr','DemoBanking.dpr','ArgwsBankingR.dpk','ArgwsBankingD.dpk')) {
            & $dcc @flags $file
            if ($LASTEXITCODE -ne 0) { throw "Erro compilando $file com $dcc" }
            if ($file -eq 'TestBanking.dpr') {
                & (Join-Path $OutDir 'TestBanking.exe')
                if ($LASTEXITCODE -ne 0) { throw 'Testes da SDK falharam' }
            }
        }
        if (!(Test-Path "$OutDir\ArgwsBankingD.bpl")) { throw 'BPL de design ausente' }
    } finally { Pop-Location }
}
function Remove-Registration($Entry) {
    if ($Entry.Key -notmatch '^HKCU:\\Software\\(Embarcadero\\BDS|CodeGear\\BDS|Borland\\BDS|Borland\\Delphi)\\[0-9]+\.0\\Known Packages( x64)?$') { throw 'Registro invalido' }
    if ((Test-Path $Entry.Key) -and $Entry.Bpl -like '*\ArgwsBankingD.bpl') {
        $value = (Get-Item -LiteralPath $Entry.Key).GetValue($Entry.Bpl)
        if ($value -eq 'ARGWS Banking') {
            Remove-ItemProperty -LiteralPath $Entry.Key -Name $Entry.Bpl
        }
    }
}
$manifest = Join-Path $PSScriptRoot 'registered.json'
$registered = @()
if (Test-Path $manifest) { $registered = @(Get-Content $manifest -Raw | ConvertFrom-Json) }
if ($Action -eq 'Remove') {
    foreach ($entry in $registered) { Remove-Registration $entry }
    exit 0
}
if ($IdeRoot) {
    if ($Action -eq 'Install' -and !$IdeKey) { throw 'Informe IdeKey para registro manual' }
    $targets = @([pscustomobject]@{Root=$IdeRoot;Key=$IdeKey;Arch=$Platform})
} else { $targets = @(Get-DelphiTargets) }
if ($Action -eq 'Detect') { $targets | Format-Table -AutoSize; exit 0 }
if (!$targets.Count) {
    Write-Output 'Nenhum compilador Delphi encontrado. Fontes disponiveis para instalacao manual.'
    exit 2
}
$failures = 0
foreach ($target in $targets) {
    try {
        $label = ($target.Key -replace '[^a-zA-Z0-9.]','_') + '_' + $target.Arch
        $out = Join-Path $PSScriptRoot "compiled\$label"
        Invoke-DelphiBuild $target $out
        if ($Action -eq 'Install') {
            $key = $target.Key + '\Known Packages'
            if ($target.Arch -eq 'Win64') { $key += ' x64' }
            $bpl = Join-Path $out 'ArgwsBankingD.bpl'
            if (!(Test-Path $key)) { New-Item -Path $key -Force | Out-Null }
            New-ItemProperty -LiteralPath $key -Name $bpl -Value 'ARGWS Banking' -PropertyType String -Force | Out-Null
            $registered = @($registered | Where-Object { $_.Bpl -ne $bpl })
            $registered += [pscustomobject]@{ Key=$key; Bpl=$bpl }
            ConvertTo-Json -InputObject $registered | Set-Content -Encoding UTF8 $manifest
        }
    } catch {
        Write-Warning $_.Exception.Message
        $failures++
    }
}
if ($failures) { exit 1 }
