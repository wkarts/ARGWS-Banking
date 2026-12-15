[CmdletBinding()]
param([Parameter(Mandatory=$true)][string]$Selection, [string]$IdeRoot,
      [string]$MakeNSIS = 'makensis.exe')
$ErrorActionPreference = 'Stop'
if ($Selection -notmatch '^(D7|[0-9]+)-Win(32|64)$') { throw 'Selecione uma IDE por instalador.' }
$repo = Split-Path $PSScriptRoot
$version = (Get-Content -LiteralPath "$repo\VERSION" -Raw).Trim()
if ($version -notmatch '^\d+\.\d+\.\d+$') { throw 'VERSION invalido' }
$params = @{ Action='Build'; Source="$repo\delphi"; Selection=$Selection }
if ($IdeRoot) { $params.IdeRoot = $IdeRoot }
& "$PSScriptRoot\Delphi.ps1" @params
if ($LASTEXITCODE) { throw 'Falha na compilacao. Consulte installation.log.' }
$output = Join-Path $PSScriptRoot "build\$Selection"
if (!(Test-Path -LiteralPath "$output\compiler.txt")) { throw 'Pasta de distribuicao nao encontrada.' }
New-Item -ItemType Directory -Path "$repo\dist" -Force | Out-Null
& $MakeNSIS "/DVERSION=$version" "/DTARGET=$Selection" "/DBINDIR=$output" "$PSScriptRoot\setup.nsi"
if ($LASTEXITCODE) { throw 'Falha ao criar o instalador NSIS' }
Get-FileHash -LiteralPath "$repo\dist\ARGWS-Banking-$Selection-$version.exe" -Algorithm SHA256
