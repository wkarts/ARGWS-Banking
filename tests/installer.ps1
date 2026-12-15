# Teste isolado apenas na VM efemera de Actions. Nao usa o Delphi do desenvolvedor.
param([Parameter(Mandatory=$true)][string]$Setup)
$ErrorActionPreference='Stop'
if ($env:GITHUB_ACTIONS -ne 'true' -or $env:RUNNER_ENVIRONMENT -ne 'github-hosted') { throw 'Requer runner descartavel' }
$root = Join-Path $env:RUNNER_TEMP 'IDE exemplo 37'
$app = Join-Path $env:LOCALAPPDATA 'ARGWS\Banking'
$key = 'HKCU:\Software\Embarcadero\BDS\37.0'
if ((Test-Path $key) -or (Test-Path $app)) { throw 'Perfil nao esta limpo' }
function Invoke-Setup([int]$Expected) {
    $p = Start-Process -FilePath $Setup -ArgumentList '/S','/IDE=37-Win32' -Wait -PassThru
    if (Test-Path "$app\installation.log") { Get-Content "$app\installation.log" }
    if ($p.ExitCode -ne $Expected) { throw "Saida inesperada $($p.ExitCode)" }
}
New-Item -ItemType Directory -Path "$root\bin","$root\lib\win32\release","$root\bin64" -Force | Out-Null
foreach ($file in 'System.dcu','System.SysUtils.dcu','designide.dcp') { Set-Content "$root\lib\win32\release\$file" 'mock' }
# O compilador simulado permite conferir argumentos, codigos, registro e limpeza.
Add-Type -OutputAssembly "$root\bin\dcc32.exe" -OutputType ConsoleApplication -TypeDefinition @'
using System;
using System.IO;
public class MockCompiler {
    public static int Main(string[] args) {
        if(args.Length==0 || args[0]=="/selftest") return 0;
        string target = args[args.Length-1];
        if (File.Exists(Path.Combine(Environment.GetEnvironmentVariable("BDS"), "broken"))) {
            Console.WriteLine("Fatal E9999 falha de teste"); return 1;
        }
        if(!File.Exists("ArgwsDemoForm.dfm") || !File.Exists(target)) return 10;
        string output = Array.Find(args, x => x.StartsWith("-E")).Substring(2);
        if(!Array.Exists(args,x=>x.StartsWith("-NSSystem"))) return 12;
        if(target.EndsWith(".dpr")) File.Copy(typeof(MockCompiler).Assembly.Location,Path.Combine(output,Path.ChangeExtension(target,"exe")));
        else {
            File.WriteAllText(Path.Combine(output,Path.ChangeExtension(target,"bpl")),"mock");
            File.WriteAllText(Path.Combine(output,Path.ChangeExtension(target,"dcp")),"mock");
            foreach(string name in new string[]{"ArgwsBanking.dcu","ArgwsJson.dcu"}) File.WriteAllText(Path.Combine(output,name),"mock");
        }
        return 0;
    }
}
'@
Copy-Item "$root\bin\dcc32.exe" "$root\bin\dcc64.exe"
Set-Content "$root\bin64\bds.exe" 'mock'
New-Item -Path "$key\Library\Win32" -Force | Out-Null
New-ItemProperty -LiteralPath $key -Name RootDir -Value $root | Out-Null
New-ItemProperty -LiteralPath "$key\Library\Win32" -Name 'Search Path' -Value 'original' | Out-Null
try {
    $inv = "$env:RUNNER_TEMP\ides.ini"
    & powershell.exe -NoProfile -File ./installer/Delphi.ps1 -Action Detect -Inventory $inv
    if ((Get-Content $inv -Raw) -notmatch 'Detected\]\s+Count=2') { throw 'Deteccao incorreta' }
    Invoke-Setup 0
    if (Get-ChildItem -LiteralPath $app -Recurse -Include *.pas,*.dpr,*.dfm,*.inc,Test*.exe,Demo*.exe) {
        throw 'Sobras de compilacao'
    }
    $registered=@((Get-Content "$app\registered.json" -Raw | ConvertFrom-Json))
    if ($registered.Count -ne 1 -or $registered[0].Key -ne "$key\Known Packages") { throw 'Selecao incorreta' }
    $bpl=$registered[0].Bpl
    if (!(Test-Path $bpl) -or (Get-Item "$key\Known Packages").GetValue($bpl) -ne 'ARGWS Banking') { throw 'Registro ausente' }
    if ((Get-Item "$key\Library\Win32").GetValue('Search Path') -ne "original;$(Split-Path $bpl)") { throw 'Library Path' }
    Set-Content "$root\broken" 'fail'
    Invoke-Setup 1
    if ((Get-Content "$app\result.ini" -Raw) -notmatch 'E9999') { throw 'Erro do compilador perdido' }
    if ((Get-Item "$key\Known Packages").GetValue($bpl) -ne 'ARGWS Banking') { throw 'Instalacao anterior alterada' }
    Remove-Item "$root\broken"
    Invoke-Setup 0
    if ((Get-Item "$key\Known Packages").GetValue($bpl)) { throw 'Registro duplicado' }
    & powershell.exe -NoProfile -File "$app\Delphi.ps1" -Action Remove
    if ($LASTEXITCODE -or (Get-Item "$key\Library\Win32").GetValue('Search Path') -ne 'original') { throw 'Remocao incompleta' }
    if ((Get-Item "$key\Known Packages").ValueCount -ne 0) { throw 'BPL ainda registrado' }
} finally { Remove-Item $key -Recurse -Force }
