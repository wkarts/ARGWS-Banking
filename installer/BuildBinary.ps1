[CmdletBinding()]
param([Parameter(Mandatory=$true)][string]$Selection, [string]$IdeRoot,
      [string]$MakeNSIS = 'makensis.exe')
$ErrorActionPreference = 'Stop'
if ($Selection -notmatch '^(D7|[0-9]+)-Win(32|64)$') { throw 'Selecione uma IDE por instalador.' }
$repo = Split-Path $PSScriptRoot
$version = (Get-Content -LiteralPath "$repo\VERSION" -Raw).Trim()
if ($version -notmatch '^\d+\.\d+\.\d+$') { throw 'VERSION invalido' }
$oldFolders = @(Get-ChildItem "$PSScriptRoot\compiled" -Directory -ErrorAction SilentlyContinue | ForEach-Object { $_.FullName })
$params = @{ Action='Build'; Source="$repo\delphi"; Selection=$Selection }
if ($IdeRoot) { $params.IdeRoot = $IdeRoot }
& "$PSScriptRoot\Delphi.ps1" @params
if ($LASTEXITCODE) { throw 'Falha na compilacao. Consulte installation.log.' }
$dirs = @(Get-ChildItem "$PSScriptRoot\compiled" -Directory | Where-Object { $_.Name -like "$Selection-*" -and $_.FullName -notin $oldFolders })
if ($dirs.Count -ne 1) { throw 'Nao foi possivel identificar a pasta de saida.' }
New-Item -ItemType Directory -Path "$repo\dist" -Force | Out-Null
& $MakeNSIS "/DVERSION=$version" "/DTARGET=$Selection" "/DBINDIR=$($dirs[0].FullName)" "$PSScriptRoot\setup.nsi"
if ($LASTEXITCODE) { throw 'Falha ao criar o instalador NSIS' }
Get-FileHash -LiteralPath "$repo\dist\ARGWS-Banking-$Selection-$version.exe" -Algorithm SHA256
