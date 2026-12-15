[CmdletBinding()]
param(
    [ValidateSet('Detect','Install','Build','Remove')][string]$Action = 'Detect',
    [string]$Source,
    [string]$Inventory, [string]$Selection, [string]$FolderFile, [string]$IdeRoot,
    [switch]$LibraryPath, [switch]$WithSources, [switch]$KeepDemo, [string]$Prebuilt
)
$ErrorActionPreference = 'Stop'
if (!$Source) { $Source = Join-Path $PSScriptRoot 'delphi' }
$log = Join-Path $PSScriptRoot 'installation.log'
$summary = Join-Path $PSScriptRoot 'result.ini'
$manifest = Join-Path $PSScriptRoot 'registered.json'
# ID, name, registry branch. The Delphi 7 and BDS 7.0 keys are distinct.
$editions = [ordered]@{
    '37'='13 Florence';'23'='12 Athens';'22'='11 Alexandria';'21'='10.4 Sydney'
    '20'='10.3 Rio';'19'='10.2 Tokyo';'18'='10.1 Berlin';'17'='10 Seattle'
    '16'='XE8';'15'='XE7';'14'='XE6';'12'='XE5';'11'='XE4';'10'='XE3'
    '9'='XE2';'8'='XE';'7'='2010';'6'='2009';'5'='2007';'4'='2006';'3'='2005';'D7'='7'
}
function Get-Editions {
    foreach ($id in $editions.Keys) {
        $reg = switch ($id) {
            'D7' { 'Borland\Delphi\7.0' }
            {$_ -in '3','4'} { "Borland\BDS\$id.0" }
            {$_ -in '5','6','7'} { "CodeGear\BDS\$id.0" }
            default { "Embarcadero\BDS\$id.0" }
        }
        foreach ($arch in 'Win32','Win64') {
            if ($arch -eq 'Win64' -and $id -notin '37','23') { continue }
            [pscustomobject]@{
                Id="$id-$arch"; Title="Delphi $($editions[$id])  |  $arch"; Arch=$arch
                Reg=$reg; Key="HKCU:\Software\$reg"; Root=$null
                Compiler=if ($arch -eq 'Win64') {'dcc64.exe'} else {'dcc32.exe'}
            }
        }
    }
}
function Get-DelphiTargets {
    foreach ($target in Get-Editions) {
        $app = if ($target.Arch -eq 'Win64') {'App x64'} else {'App'}
        $paths = @()
        foreach ($hive in 'HKCU:\Software','HKLM:\Software\WOW6432Node','HKLM:\Software') {
            $key = "$hive\$($target.Reg)"
            if (!(Test-Path -LiteralPath $key)) { continue }
            $props = Get-ItemProperty -LiteralPath $key -ErrorAction SilentlyContinue
            if ($props.$app) {
                $exe = [Environment]::ExpandEnvironmentVariables($props.$app.Trim('"'))
                if (Test-Path -LiteralPath $exe -PathType Leaf) { $paths += Split-Path (Split-Path $exe) }
            }
            if ($props.RootDir) { $paths += [Environment]::ExpandEnvironmentVariables($props.RootDir.Trim('"')) }
        }
        foreach ($dir in $paths) {
            if (!(Test-Path -LiteralPath "$dir\bin\$($target.Compiler)" -PathType Leaf)) { continue }
            if ($target.Arch -eq 'Win64' -and !(Test-Path -LiteralPath "$dir\bin64\bds.exe")) { continue }
            $target.Root = [IO.Path]::GetFullPath($dir).TrimEnd('\')
            $target
            break
        }
    }
}
function Write-Inventory($items) {
    $lines = @('[Detected]',"Count=$($items.Count)")
    $i = 0
    foreach ($entry in $items) {
        $lines += "Id$i=$($entry.Id)"
        $lines += "Title$i=$($entry.Title)  |  $($entry.Root)"
        $i++
    }
    $all = @(Get-Editions)
    $lines += '[Manual]',"Count=$($all.Count)"
    $i = 0
    foreach ($entry in $all) {
        $lines += "Id$i=$($entry.Id)"
        $lines += "Title$i=$($entry.Title)"
        $i++
    }
    Set-Content -LiteralPath $Inventory -Value $lines -Encoding Unicode
}
function Write-Detail([string]$Line) {
    Add-Content -LiteralPath $log -Value $Line -Encoding UTF8
    Write-Host $Line
}
function Write-Result([string]$State,[string]$Message) {
    $Message = $Message -replace '[\r\n]',' '
    Set-Content -LiteralPath $summary -Encoding Unicode -Value @('[Result]',"State=$State","Message=$Message")
}
function Invoke-Tool($exe, [string[]]$parameters, $stage) {
    Write-Detail ("$stage > " + $exe + ' ' + ($parameters -join ' '))
    # Windows PowerShell 5.1 translates native stderr to ErrorRecord.
    $old = $ErrorActionPreference
    try {
        $ErrorActionPreference = 'Continue'
        $outputLines = @(& $exe @parameters 2>&1)
        $success = $?
        $exit = $LASTEXITCODE
    } finally { $ErrorActionPreference = $old }
    $messages = @($outputLines | ForEach-Object { $_.ToString() })
    foreach ($line in $messages) { Write-Detail $line }
    Write-Detail "Codigo de saida de $stage = $exit"
    if ($exit -ne 0 -or !$success) {
        $detail = $messages | Where-Object { $_ -match 'Fatal|Error|[EF]\d{4}' } | Select-Object -First 1
        if (!$detail) { $detail = $messages | Select-Object -Last 1 }
        throw "$stage (codigo $exit) $detail"
    }
}
function Invoke-DelphiBuild($target, $outDir) {
    $root = $target.Root
    $dcc = Join-Path $root "bin\$($target.Compiler)"
    if (!(Test-Path -LiteralPath $dcc -PathType Leaf)) { throw "Compilador ausente em $dcc" }
    if ($target.Arch -eq 'Win64' -and !(Test-Path -LiteralPath "$root\bin64\bds.exe")) {
        throw 'IDE x64 nao encontrada. Se usa uma IDE de 32 bits, escolha Win32 mesmo que o aplicativo seja Win64.'
    }
    $ideFiles = @("$root\bin\bds.exe","$root\bin\delphi32.exe")
    if ($target.Arch -eq 'Win64') { $ideFiles = @("$root\bin64\bds.exe") }
    foreach ($proc in Get-Process -Name bds,delphi32 -ErrorAction SilentlyContinue) {
        if ($proc.Path -and $proc.Path -in $ideFiles) { throw "Feche a IDE $($proc.Path) (PID $($proc.Id)) e tente novamente." }
    }
    $lib = Join-Path $root ("lib\" + $target.Arch + "\release")
    if (!(Test-Path -LiteralPath $lib)) { $lib = Join-Path $root 'lib' }
    if (!(Test-Path -LiteralPath "$lib\System.dcu")) { throw "Biblioteca RTL nao encontrada em $lib" }
    $dcp = Join-Path $root 'lib'
    if (!(Test-Path -LiteralPath "$lib\designide.dcp")) { Write-Detail "Procurando designide.dcp tambem em $dcp e nos caminhos do compilador." }
    $flags = @('-Q','-B',"-U$lib;$dcp;$Source","-I$Source","-R$lib;$Source","-E$outDir","-LE$outDir","-LN$outDir")
    # Do not point IDE navigation/debugging at temporary source files.
    if (!$WithSources) { $flags += @('-$D-','-$L-','-$Y-') }
    else { $flags += @('-$D+','-$L+','-$Y+') }
    if (Test-Path -LiteralPath "$lib\System.SysUtils.dcu") {
        $flags += @('-NSSystem;System.Win;Winapi;Data;Xml;Vcl;Vcl.Imaging;Vcl.Samples',"-N0$outDir")
    } else { $flags += "-N$outDir" }
    New-Item -ItemType Directory -Path $outDir -Force | Out-Null
    $previousPath = $env:PATH
    $previousBds = $env:BDS
    Push-Location -LiteralPath $Source
    try {
        $env:BDS = $root
        $env:PATH = "$root\bin;$previousPath"
        $projects = [ordered]@{
            'TestManager.dpr'='TestManager.exe'; 'TestAccounts.dpr'='TestAccounts.exe'
            'TestBanking.dpr'='TestBanking.exe'
            'ArgwsBankingR.dpk'='ArgwsBankingR.bpl'; 'ArgwsBankingD.dpk'='ArgwsBankingD.bpl'
            'TestComponent.dpr'='TestComponent.exe'
            'DemoVCL.dpr'='DemoVCL.exe'; 'DemoBanking.dpr'='DemoBanking.exe'
        }
        foreach ($file in $projects.Keys) {
            $binary = Join-Path $outDir $projects[$file]
            Invoke-Tool $dcc ($flags + @($file)) $file
            if (!(Test-Path -LiteralPath $binary -PathType Leaf)) { throw "Compilador nao gerou $binary" }
            if ($file -eq 'TestComponent.dpr') { Invoke-Tool $binary @('/palette') $projects[$file] }
            elseif ($file -like 'Test*.dpr') { Invoke-Tool $binary @() $projects[$file] }
            if ($file -eq 'DemoVCL.dpr') {
                $demo = Start-Process -FilePath $binary -ArgumentList '/selftest' -WindowStyle Hidden -PassThru -Wait
                Write-Detail "Teste VCL /selftest | codigo $($demo.ExitCode)"
                if ($demo.ExitCode -ne 0) {
                    $detail = Get-Content -LiteralPath "$binary.log" -ErrorAction SilentlyContinue -TotalCount 1
                    throw "Teste VCL falhou (codigo $($demo.ExitCode)) $detail"
                }
            }
        }
    } finally {
        Pop-Location
        $env:PATH = $previousPath
        $env:BDS = $previousBds
    }
}
function Remove-Registration($entry, [switch]$KeepLibrary, [switch]$KeepPackage, [switch]$KeepBrowse) {
    if ($entry.Key -notmatch '^HKCU:\\Software\\(Embarcadero\\BDS|CodeGear\\BDS|Borland\\BDS|Borland\\Delphi)\\[0-9]+\.0\\Known Packages( x64)?$') { throw 'Registro invalido' }
    $ownPath = $entry.DcuPath
    if (!$KeepPackage -and (Test-Path -LiteralPath $entry.Key) -and $entry.Bpl -like '*\ArgwsBankingD.bpl') {
        $value = (Get-Item -LiteralPath $entry.Key).GetValue($entry.Bpl)
        if ($value -eq 'ARGWS Banking') {
            Remove-ItemProperty -LiteralPath $entry.Key -Name $entry.Bpl
        }
    }
    if (!$KeepBrowse -and $entry.BrowsePath -and $entry.BrowseKey -match '^HKCU:\\Software\\.+\\Library(\\Win(32|64))?$' -and (Test-Path -LiteralPath $entry.BrowseKey)) {
        $previous = (Get-Item -LiteralPath $entry.BrowseKey).GetValue('Browsing Path','',[Microsoft.Win32.RegistryValueOptions]::DoNotExpandEnvironmentNames)
        if ($previous.Split(';') -contains $entry.BrowsePath) {
            $remaining = @($previous.Split(';') | Where-Object { $_ -ne $entry.BrowsePath }) -join ';'
            if (!$remaining -and $entry.CreatedBrowse) {
                Remove-ItemProperty -LiteralPath $entry.BrowseKey -Name 'Browsing Path'
            } else {
                Set-ItemProperty -LiteralPath $entry.BrowseKey -Name 'Browsing Path' -Value $remaining
            }
        }
    }
    if (!$KeepLibrary -and $ownPath -and $entry.Library -and $entry.Library -match '^HKCU:\\Software\\.+\\Library(\\Win(32|64))?$' -and (Test-Path -LiteralPath $entry.Library)) {
        $lib = Get-Item -LiteralPath $entry.Library
        $previous = $lib.GetValue('Search Path','',[Microsoft.Win32.RegistryValueOptions]::DoNotExpandEnvironmentNames)
        if ($previous.Split(';') -contains $ownPath) {
            $remaining = @($previous.Split(';') | Where-Object { $_ -ne $ownPath }) -join ';'
            Set-ItemProperty -LiteralPath $entry.Library -Name 'Search Path' -Value $remaining
        }
    }
}
function Add-Registration($target,$out) {
    $key = $target.Key + '\Known Packages'
    if ($target.Arch -eq 'Win64') { $key += ' x64' }
    $bpl = Join-Path $out 'ArgwsBankingD.bpl'
    $old = @($script:registered | Where-Object { $_.Key -eq $key })
    $entry = [pscustomobject]@{ Key=$key; Bpl=$bpl; Library=$null; DcuPath=$out; BrowseKey=$null; BrowsePath=$null; CreatedBrowse=$false }
    $added = $false
    $browseAdded = $false

    try {
        if (!(Test-Path -LiteralPath $key)) { New-Item -Path $key -Force | Out-Null }
        New-ItemProperty -LiteralPath $key -Name $bpl -Value 'ARGWS Banking' -PropertyType String -Force | Out-Null
        if ($LibraryPath) {
            $libPath = "$($target.Key)\Library\$($target.Arch)"
            if (!(Test-Path -LiteralPath $libPath)) { $libPath = "$($target.Key)\Library" }
            $lib = Get-Item -LiteralPath $libPath -ErrorAction SilentlyContinue
            if ($lib -and $lib.GetValue('Search Path')) {
                $previous = $lib.GetValue('Search Path','',[Microsoft.Win32.RegistryValueOptions]::DoNotExpandEnvironmentNames)
                if ($previous.Split(';') -notcontains $out) {
                    Set-ItemProperty -LiteralPath $libPath -Name 'Search Path' -Value "$previous;$out"
                    $added = $true
                    $entry.Library = $libPath
                } elseif (@($old | Where-Object { $_.DcuPath -eq $out -and $_.Library -eq $libPath }).Count) {
                    $entry.Library = $libPath
                }
            } else { Write-Detail "Adicione manualmente ao Search Path do projeto: $out" }
            if ($WithSources -and $lib) {
                $path = $lib.GetValue('Browsing Path',$null,[Microsoft.Win32.RegistryValueOptions]::DoNotExpandEnvironmentNames)
                $owned = $old | Where-Object { $_.BrowseKey -eq $libPath -and $_.BrowsePath -eq $Source } | Select-Object -First 1
                if (([string]$path).Split(';') -notcontains $Source) {
                    $value = if ($path) { "$path;$Source" } else { $Source }
                    Set-ItemProperty -LiteralPath $libPath -Name 'Browsing Path' -Value $value
                    $browseAdded = $true
                    $entry.CreatedBrowse = $null -eq $path
                } elseif ($owned) { $entry.CreatedBrowse = $owned.CreatedBrowse }
                if ($browseAdded -or $owned) {
                    $entry.BrowseKey = $libPath
                    $entry.BrowsePath = $Source
                }
            }
        }
        $next = @($script:registered | Where-Object { $_.Key -ne $key }) + @($entry)
        ConvertTo-Json -InputObject $next | Set-Content -LiteralPath "$manifest.tmp" -Encoding UTF8
        foreach ($item in $old) {
            $samePath = $item.DcuPath -eq $entry.DcuPath -and $item.Library -eq $entry.Library
            $sameBrowse = $item.BrowsePath -eq $entry.BrowsePath -and $item.BrowseKey -eq $entry.BrowseKey
            Remove-Registration $item -KeepBrowse:$sameBrowse -KeepPackage:($item.Bpl -eq $entry.Bpl) -KeepLibrary:$samePath
        }
        Move-Item -LiteralPath "$manifest.tmp" -Destination $manifest -Force
        $script:registered = $next
    } catch {
        Remove-Registration $entry -KeepLibrary:(!$added) -KeepBrowse:(!$browseAdded)
        foreach ($item in $old) {
            if ($item.BrowseKey -and $item.BrowsePath) {
                $path = (Get-Item -LiteralPath $item.BrowseKey).GetValue('Browsing Path','',[Microsoft.Win32.RegistryValueOptions]::DoNotExpandEnvironmentNames)
                if ($path.Split(';') -notcontains $item.BrowsePath) {
                    $value = if ($path) { "$path;$($item.BrowsePath)" } else { $item.BrowsePath }
                    Set-ItemProperty -LiteralPath $item.BrowseKey -Name 'Browsing Path' -Value $value
                }
            }
            if ($item.Library -and $item.DcuPath) {
                $path = (Get-Item -LiteralPath $item.Library).GetValue('Search Path','',[Microsoft.Win32.RegistryValueOptions]::DoNotExpandEnvironmentNames)
                if ($path.Split(';') -notcontains $item.DcuPath) {
                    Set-ItemProperty -LiteralPath $item.Library -Name 'Search Path' -Value "$path;$($item.DcuPath)"
                }
            }
            New-ItemProperty -LiteralPath $key -Name $item.Bpl -Value 'ARGWS Banking' -PropertyType String -Force | Out-Null
        }
        throw
    }
}

# Keep only the selected target's deliverables. Never recurse into user data.
$compiled = Join-Path $PSScriptRoot 'compiled'
$payload = @('ArgwsBankingD.bpl','ArgwsBankingR.bpl','ArgwsBankingR.dcp',
             'ArgwsBanking.dcu','ArgwsJson.dcu','ArgwsAccountEditor.dcu')
$installedFiles = $payload + @('DemoVCL.exe','compiler.txt')
$legacyFiles = $installedFiles + @('ArgwsBankingD.dcp','ArgwsRegister.dcu',
    'ArgwsAccountsForm.dcu','ArgwsDemoForm.dcu','TestBanking.exe','TestAccounts.exe',
    'TestComponent.exe','TestManager.exe','DemoBanking.exe')

function Test-LinkedItem($path) {
    if (!(Test-Path -LiteralPath $path)) { return $false }
    return [bool]((Get-Item -LiteralPath $path -Force).Attributes -band [IO.FileAttributes]::ReparsePoint)
}

function Get-OldOutputs($target, [switch]$IncludeCurrent) {
    if (!(Test-Path -LiteralPath $compiled) -or (Test-LinkedItem $compiled)) { return }
    $prefix = [regex]::Escape($target.Id)
    $first = ($target.Key -replace '[^a-zA-Z0-9.]','_') + '_' + $target.Arch
    foreach ($dir in Get-ChildItem -LiteralPath $compiled -Directory) {
        if ($dir.Name -notmatch "^$prefix-[a-f0-9]{8}$" -and $dir.Name -ne $first -and
            !($IncludeCurrent -and $dir.Name -eq $target.Id)) { continue }
        if ($dir.Attributes -band [IO.FileAttributes]::ReparsePoint) { continue }
        $path = $dir.FullName
        $marker = Join-Path $path 'compiler.txt'
        if (Test-Path -LiteralPath $marker -PathType Leaf) {
            if ((Test-LinkedItem $marker) -or ([string](Get-Content -LiteralPath $marker -Raw)).Trim() -notmatch "^$prefix [a-f0-9]{64}$") { continue }
        } elseif (!(Test-Path -LiteralPath "$path\ArgwsBankingD.bpl" -PathType Leaf) -or
                  !(Test-Path -LiteralPath "$path\ArgwsBankingR.bpl" -PathType Leaf)) {
            # A failed older installer could leave an empty folder.
            if (@(Get-ChildItem -LiteralPath $path -Force).Count) { continue }
        }
        $path
    }
}

function Remove-OldOutputs($target, [switch]$IncludeCurrent) {
    $key = $target.Key + '\Known Packages'
    if ($target.Arch -eq 'Win64') { $key += ' x64' }
    foreach ($path in @(Get-OldOutputs $target -IncludeCurrent:$IncludeCurrent)) {
        try {
            $bpl = Join-Path $path 'ArgwsBankingD.bpl'
            if (@($script:registered | Where-Object { $_.Bpl -eq $bpl -or $_.DcuPath -eq $path }).Count) { continue }
            foreach ($lib in "$($target.Key)\Library\$($target.Arch)","$($target.Key)\Library") {
                Remove-Registration ([pscustomobject]@{ Key=$key; Bpl=$bpl; Library=$lib; DcuPath=$path })
            }
            if ((Test-Path -LiteralPath $key) -and $null -ne (Get-Item -LiteralPath $key).GetValue($bpl)) {
                Write-Detail "Pasta preservada por registro externo: $path"
                continue
            }
            # Keep the ownership marker until all binaries are gone, including on a sharing violation.
            $files = @(Get-ChildItem -LiteralPath $path -File -Force)
            foreach ($file in ($files | Sort-Object { $_.Name -eq 'compiler.txt' })) {
                if ($file.Name -notin $legacyFiles -or ($file.Attributes -band [IO.FileAttributes]::ReparsePoint)) { continue }
                Remove-Item -LiteralPath $file.FullName -Force
            }
            if (@(Get-ChildItem -LiteralPath $path -Force).Count -eq 0) {
                [IO.Directory]::Delete($path)
                Write-Detail "Pasta anterior removida: $path"
            } else { Write-Detail "Arquivos adicionais preservados em $path" }
        } catch {
            Write-Detail "Aviso: limpeza pendente em $path - $($_.Exception.Message)"
        }
    }
}

function Test-DcuConsumer($target,$stage) {
    # Compile outside the sources, with the exact DCUs that will be installed.
    $dir = Join-Path $stage 'consumer'
    [IO.Directory]::CreateDirectory($dir) | Out-Null
    foreach ($name in $payload) {
        if ($name -like '*.dcu') { Copy-Item -LiteralPath "$stage\$name" -Destination $dir }
    }
    @'
program TestDcu;
{$APPTYPE CONSOLE}
uses ArgwsJson, ArgwsBanking;
var Bank:TArgwsBanking; Reply:TBankNode;
begin
  Bank:=TArgwsBanking.Create(nil);
  try
    Reply:=ParseBankJSON(Bank.Bancos('{}'));
    try
      if (Reply.Get('ambiente')<>'demo') or (Reply.Get('operacao')<>'bancos') then Halt(2);
    finally Reply.Free; end;
  finally Bank.Free; end;
end.
'@ | Set-Content -LiteralPath "$dir\TestDcu.dpr" -Encoding ASCII
    $root = $target.Root
    $dcc = Join-Path $root "bin\$($target.Compiler)"
    $lib = Join-Path $root ("lib\" + $target.Arch + "\release")
    if (!(Test-Path -LiteralPath $lib)) { $lib = Join-Path $root 'lib' }
    $flags = @('-Q',"-U$dir;$lib;$root\lib","-R$dir;$lib","-E$dir")
    if (Test-Path -LiteralPath "$lib\System.SysUtils.dcu") {
        $flags += @('-NSSystem;System.Win;Winapi;Data;Xml;Vcl;Vcl.Imaging;Vcl.Samples',"-N0$dir")
    } else { $flags += "-N$dir" }
    $previousBds = $env:BDS
    $previousPath = $env:PATH
    Push-Location -LiteralPath $dir
    try {
        $env:BDS = $root
        $env:PATH = "$root\bin;$previousPath"
        Invoke-Tool $dcc ($flags + @('TestDcu.dpr')) 'TestDcu.dpr'
        if (!(Test-Path -LiteralPath "$dir\TestDcu.exe" -PathType Leaf)) { throw 'TestDcu.exe ausente' }
        Invoke-Tool "$dir\TestDcu.exe" @() 'TestDcu.exe'
    } finally {
        Pop-Location
        $env:BDS = $previousBds
        $env:PATH = $previousPath
    }
}

function Publish-Output($target,$out,$from,$retain,$stamp) {
    $parent = Split-Path $out
    if ((Test-LinkedItem $parent) -or (Test-LinkedItem $out)) { throw "Destino redirecionado: $out" }
    [IO.Directory]::CreateDirectory($parent) | Out-Null
    $stage = Join-Path $parent ('.update-' + [guid]::NewGuid().ToString('N'))
    $backup = Join-Path $stage 'previous'
    $undoFailed = $false
    $written = @()
    try {
        [IO.Directory]::CreateDirectory($backup) | Out-Null
        foreach ($name in $retain) {
            if (!(Test-Path -LiteralPath "$from\$name" -PathType Leaf)) { throw "Arquivo ausente: $name" }
            Copy-Item -LiteralPath "$from\$name" -Destination $stage
        }
        Test-DcuConsumer $target $stage
        Set-Content -LiteralPath "$stage\compiler.txt" -Value $stamp -Encoding ASCII
        $existing = Test-Path -LiteralPath $out
        [IO.Directory]::CreateDirectory($out) | Out-Null
        try {
            # Back up managed files only. A locked BPL must not destroy the previous install.
            foreach ($name in $installedFiles) {
                $file = Join-Path $out $name
                if (Test-Path -LiteralPath $file) {
                    if (Test-LinkedItem $file) { throw "Arquivo redirecionado: $file" }
                    [IO.File]::Move($file,(Join-Path $backup $name))
                }
            }
            foreach ($name in ($retain + @('compiler.txt'))) {
                [IO.File]::Move((Join-Path $stage $name),(Join-Path $out $name))
                $written += $name
            }
            if ($Action -eq 'Install') { Add-Registration $target $out }
        } catch {
            $original = $_
            try {
                foreach ($name in $written) { [IO.File]::Delete((Join-Path $out $name)) }
                foreach ($file in Get-ChildItem -LiteralPath $backup -File -Force) {
                    [IO.File]::Move($file.FullName,(Join-Path $out $file.Name))
                }
                if (!$existing) { [IO.Directory]::Delete($out) }
            } catch {
                $undoFailed = $true
                throw "Recuperacao incompleta. Copia preservada em $backup. $original - $_"
            }
            throw $original
        }
    } finally {
        if (!$undoFailed) { Remove-Item -LiteralPath $stage -Recurse -Force -ErrorAction SilentlyContinue }
    }
}

if ($Action -eq 'Detect') {
    $found = @(Get-DelphiTargets)
    if ($Inventory) { Write-Inventory $found }
    $found | Format-Table -AutoSize Id,Title,Root
    exit 0
}
$guard = $null
try {
    $guard = [IO.File]::Open("$manifest.lock",[IO.FileMode]::OpenOrCreate,[IO.FileAccess]::ReadWrite,[IO.FileShare]::None)
    Set-Content -LiteralPath $log -Value "$(Get-Date -Format s) | $Action | PowerShell $($PSVersionTable.PSVersion)" -Encoding UTF8
    $registered = @()
    if (Test-Path -LiteralPath $manifest) { $registered = @((Get-Content -LiteralPath $manifest -Raw | ConvertFrom-Json)) }
    if ($Action -eq 'Remove') {
        foreach ($item in $registered) { Remove-Registration $item }
        $registered = @()
        foreach ($target in Get-Editions) { Remove-OldOutputs $target -IncludeCurrent }
        Remove-Item -LiteralPath $manifest -ErrorAction SilentlyContinue
        exit 0
    }
    if (!$Selection) { throw 'Selecione pelo menos uma IDE. Use -Action Detect para listar os IDs.' }
    $ids = @($Selection.Split(',') | Select-Object -Unique)
    if ($FolderFile) { $IdeRoot = [IO.File]::ReadAllText($FolderFile,[Text.Encoding]::Unicode).Trim() }
    if ($IdeRoot) {
        if ($ids.Count -ne 1) { throw 'Informe uma unica IDE para a pasta manual.' }
        $targets = @(Get-Editions | Where-Object { $_.Id -eq $Selection })
        if ($targets.Count -ne 1) { throw 'Versao ou arquitetura invalida.' }
        $root = (Resolve-Path -LiteralPath $IdeRoot).ProviderPath.TrimEnd('\')
        if ((Split-Path $root -Leaf) -in 'bin','bin64') { $root = Split-Path $root }
        $targets[0].Root = $root
    } else {
        $targets = @(Get-DelphiTargets | Where-Object { $_.Id -in $ids })
        if ($targets.Count -ne $ids.Count) { throw "IDE nao localizada: $Selection. Verifique a pasta manualmente." }
    }
    if ($WithSources -and $Prebuilt) { throw "Pacote binario sem fontes." }
    if (!$Prebuilt) {
        if (!(Test-Path -LiteralPath $Source)) { $Source = Join-Path $PSScriptRoot '..\delphi' }
        $Source = (Resolve-Path -LiteralPath $Source).ProviderPath
    }
    $errorsFound = @()
    $completed = @()
    foreach ($target in $targets) {
        $out = $null
        try {
            Write-Detail "=== $($target.Title) | $($target.Root) ==="
            $base = if ($Action -eq 'Build') { Join-Path $PSScriptRoot 'build' } else { $compiled }
            $out = Join-Path $base $target.Id
            $compilerHash = (Get-FileHash -LiteralPath "$($target.Root)\bin\$($target.Compiler)" -Algorithm SHA256).Hash
            $stamp = "$($target.Id) $compilerHash"
            $retain = $payload
            $work = $null
            try {
                if ($Prebuilt) {
                    if ((Get-Content -LiteralPath "$Prebuilt\compiler.txt" -Raw).Trim() -ne $stamp) {
                        throw "Esta distribuicao exige a mesma versao e arquitetura do compilador de origem."
                    }
                    $from = $Prebuilt
                } else {
                    $work = Join-Path ([IO.Path]::GetTempPath()) ("argws-" + [guid]::NewGuid().ToString('N'))
                    Invoke-DelphiBuild $target $work
                    $from = $work
                    if ($KeepDemo) { $retain += 'DemoVCL.exe' }
                }
                Publish-Output $target $out $from $retain $stamp
            } finally {
                if ($work) {
                    for ($retry=0; $retry -lt 4; $retry++) {
                        Remove-Item -LiteralPath $work -Recurse -Force -ErrorAction SilentlyContinue
                        if (!(Test-Path -LiteralPath $work)) { break }
                        Start-Sleep -Milliseconds 300
                    }
                    if (Test-Path -LiteralPath $work) { Write-Detail "Aviso: arquivos temporarios em uso em $work" }
                }
            }
            if ($Action -eq 'Install') {
                try { Remove-OldOutputs $target }
                catch { Write-Detail "Aviso: nao foi possivel limpar as pastas antigas. $($_.Exception.Message)" }
            }
            $completed += $target.Title
            Write-Detail "OK | $out"
        } catch {
            $failure = "$($target.Title) - $($_.Exception.Message)"
            $errorsFound += $failure
            Write-Detail "ERRO | $failure | $($_.ScriptStackTrace)"
        }
    }
    if ($errorsFound.Count) { throw "$($completed.Count) de $($targets.Count) concluidas. $($errorsFound[0])" }
    Write-Result 'ok' ($completed -join ', ')
} catch {
    if (!$guard) { Write-Error 'Nao foi possivel obter acesso exclusivo ao instalador.' -ErrorAction Continue; exit 1 }
    Write-Detail "Falha: $($_.Exception.Message)"
    Write-Result 'error' $_.Exception.Message
    exit 1
} finally {
    if ($guard) {
        $guard.Dispose()
        Remove-Item -LiteralPath "$manifest.lock" -Force -ErrorAction SilentlyContinue
    }
}
exit 0
