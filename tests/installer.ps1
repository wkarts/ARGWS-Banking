# Teste isolado apenas na VM efemera de Actions. Nao usa o Delphi do desenvolvedor.
param([Parameter(Mandatory=$true)][string]$Setup)
$ErrorActionPreference='Stop'
if ($env:GITHUB_ACTIONS -ne 'true' -or $env:RUNNER_ENVIRONMENT -ne 'github-hosted') { throw 'Requer runner descartavel' }
$root = Join-Path $env:RUNNER_TEMP 'IDE exemplo 37'
$app = Join-Path $env:LOCALAPPDATA 'ARGWS\Banking'
$key = 'HKCU:\Software\Embarcadero\BDS\37.0'
if ((Test-Path $key) -or (Test-Path $app)) { throw 'Perfil nao esta limpo' }
# Confere a pagina real do NSIS. Examina somente as janelas deste instalador.
Add-Type -TypeDefinition @'
using System;
using System.Text;
using System.Runtime.InteropServices;
public static class Wizard {
    delegate bool Visit(IntPtr h, IntPtr arg);
    [DllImport("user32.dll")] static extern bool EnumChildWindows(IntPtr parent, Visit fn, IntPtr arg);
    [DllImport("user32.dll")] static extern bool IsWindowVisible(IntPtr h);
    [DllImport("user32.dll")] static extern int GetClassName(IntPtr h,StringBuilder name,int max);
    [DllImport("user32.dll")] public static extern IntPtr GetDlgItem(IntPtr parent,int id);
    [DllImport("user32.dll")] public static extern bool PostMessage(IntPtr h,uint msg,int w,int l);
    [DllImport("user32.dll")] public static extern IntPtr SendMessage(IntPtr h,uint msg,int w,int l);
    public static IntPtr GetList(IntPtr parent) {
        IntPtr result = IntPtr.Zero;
        if (parent==IntPtr.Zero) return result;
        EnumChildWindows(parent,delegate(IntPtr h,IntPtr arg) {
            StringBuilder name=new StringBuilder(100);
            GetClassName(h,name,100);
            if(IsWindowVisible(h) && name.ToString().ToLower()=="listbox") result=h;
            return true;
        },IntPtr.Zero);
        return result;
    }
}
'@
function Test-SelectionPage {
    $setupProcess = Start-Process -FilePath $Setup -PassThru
    try {
        for ($i=0;$i -lt 100;$i++) {
            $setupProcess.Refresh()
            $wnd = $setupProcess.MainWindowHandle
            if ($wnd -ne [IntPtr]::Zero -and [Wizard]::GetDlgItem($wnd,1) -ne [IntPtr]::Zero) { break }
            Start-Sleep -Milliseconds 100
        }
        if ($wnd -eq [IntPtr]::Zero) { throw 'Janela inicial nao encontrada' }
        [void][Wizard]::PostMessage([Wizard]::GetDlgItem($wnd,1),0xF5,0,0)
        for ($i=0;$i -lt 150;$i++) {
            $list = [Wizard]::GetList($wnd)
            if ($list -ne [IntPtr]::Zero) { break }
            Start-Sleep -Milliseconds 100
        }
        if ($list -eq [IntPtr]::Zero) { throw 'Lista de IDEs ausente' }
        if ([Wizard]::SendMessage($list,0x18B,0,0).ToInt32() -ne 2) { throw 'Esperava duas IDEs' }
        if ([Wizard]::SendMessage($list,0x190,0,0).ToInt32() -ne 0) { throw 'Selecao inicial ambigua' }
        [void][Wizard]::SendMessage($list,0x185,1,0)
        [void][Wizard]::SendMessage($list,0x185,1,1)
        if ([Wizard]::SendMessage($list,0x190,0,0).ToInt32() -ne 2) { throw 'Selecao multipla indisponivel' }
        [void][Wizard]::SendMessage($list,0x185,0,1)
        if ([Wizard]::SendMessage($list,0x190,0,0).ToInt32() -ne 1) { throw 'Erro ao desmarcar IDE' }
        Write-Host 'Tela de selecao validada com Win32 e Win64'
    } finally {
        if (!$setupProcess.HasExited) {
            [void][Wizard]::PostMessage($wnd,0x10,0,0)
            if (!$setupProcess.WaitForExit(1500)) { $setupProcess.Kill() }
        }
    }
}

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
        if(args.Length==0) return 0;
        if(args[0]=="/palette") {
            string bpl = Path.Combine(Path.GetDirectoryName(typeof(MockCompiler).Assembly.Location),"ArgwsBankingD.bpl");
            if(!File.Exists(bpl)) return 14;
            File.WriteAllText(Path.Combine(Environment.GetEnvironmentVariable("BDS"),"palette"),"ok");
            return 0;
        }
        if(args[0]=="/selftest") {
            System.Threading.Thread.Sleep(400);
            string root = Environment.GetEnvironmentVariable("BDS");
            File.WriteAllText(Path.Combine(root,"selftest"),typeof(MockCompiler).Assembly.Location);
            return File.Exists(Path.Combine(root,"failVcl")) ? 7 : 0;
        }
        string target = args[args.Length-1];
        if (File.Exists(Path.Combine(Environment.GetEnvironmentVariable("BDS"), "broken"))) {
            Console.WriteLine("Fatal E9999 falha de teste"); return 1;
        }
        string home = Environment.GetEnvironmentVariable("BDS");
        if(target=="TestDcu.dpr") {
            if(!File.Exists(target) || Directory.GetFiles(".","*.pas").Length!=0 ||
                Directory.GetFiles(".","*.inc").Length!=0 || Array.Exists(args,x=>x.StartsWith("-I"))) return 15;
            foreach(string unit in new string[]{"ArgwsBanking","ArgwsJson","ArgwsAccountEditor"})
                if(!File.Exists(unit+".dcu")) return 16;
            if(File.Exists(Path.Combine(home,"failConsumer"))) { Console.WriteLine("Fatal E9998 DCU"); return 17; }
            File.Copy(typeof(MockCompiler).Assembly.Location,"TestDcu.exe");
            File.WriteAllText(Path.Combine(home,"consumer"),"ok");
            return 0;
        }
        string mode = File.Exists(Path.Combine(home,"sources")) ? "+" : "-";
        foreach(string flag in new string[]{"-$D","-$L","-$Y"})
            if(Array.IndexOf(args,flag+mode)<0) return 18;
        if(!File.Exists("ArgwsExamples.pas") || File.ReadAllText("ArgwsBanking.pas").Contains(".inc}")) return 19;
        if(!File.Exists("ArgwsPalette.dcr") || !File.ReadAllText("ArgwsRegister.pas").Contains("ArgwsPalette.dcr")) return 13;
        if(!File.Exists("ArgwsDemoForm.dfm") || !File.Exists(target)) return 10;
        string output = Array.Find(args, x => x.StartsWith("-E")).Substring(2);
        if(!Array.Exists(args,x=>x.StartsWith("-NSSystem"))) return 12;
        if(target.EndsWith(".dpr")) File.Copy(typeof(MockCompiler).Assembly.Location,Path.Combine(output,Path.ChangeExtension(target,"exe")));
        else {
            File.WriteAllText(Path.Combine(output,Path.ChangeExtension(target,"bpl")),"mock");
            File.WriteAllText(Path.Combine(output,Path.ChangeExtension(target,"dcp")),"mock");
            foreach(string name in new string[]{"ArgwsBanking.dcu","ArgwsJson.dcu","ArgwsAccountEditor.dcu"}) File.WriteAllText(Path.Combine(output,name),"mock");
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
    Test-SelectionPage
    # Previous releases kept a fresh suffix for every update, even with one IDE.
    $old = @()
    foreach ($id in 'e224fbb3','316b250c','50504a54','e4e8c65d','20d17170','ce021dd3') {
        $dir = "$app\compiled\37-Win32-$id"
        New-Item -ItemType Directory -Path $dir -Force | Out-Null
        foreach ($name in 'ArgwsBankingD.bpl','ArgwsBankingR.bpl','ArgwsJson.dcu') {
            Set-Content "$dir\$name" 'previous'
        }
        if ($id -ne 'ce021dd3') { Set-Content "$dir\compiler.txt" ("37-Win32 " + ('a'*64)) }
        $old += $dir
    }
    $other = "$app\compiled\37-Win64-55667788"
    New-Item -ItemType Directory -Path $other | Out-Null
    Set-Content "$other\compiler.txt" ("37-Win64 " + ('a'*64))
    Set-Content "$other\ArgwsBankingD.bpl" 'other'
    Set-Content "$other\projeto.txt" 'preserve'
    $legacy = [pscustomobject]@{ Key="$key\Known Packages"; Bpl="$($old[0])\ArgwsBankingD.bpl"; Library="$key\Library\Win32"; DcuPath=$old[0] }
    New-Item -Path $legacy.Key -Force | Out-Null
    New-ItemProperty -LiteralPath $legacy.Key -Name $legacy.Bpl -Value 'ARGWS Banking' | Out-Null
    Set-ItemProperty -LiteralPath $legacy.Library -Name 'Search Path' -Value "original;$($old[0]);$($old[1])"
    ConvertTo-Json -InputObject @($legacy) | Set-Content "$app\registered.json" -Encoding UTF8
    Set-Content "$root\broken" 'fail'
    Invoke-Setup 1
    if (@($old | Where-Object { Test-Path $_ }).Count -ne 6) { throw 'Limpeza antes da validacao' }
    Remove-Item "$root\broken"
    Invoke-Setup 0
    if (@($old | Where-Object { Test-Path $_ }).Count) { throw 'Pastas antigas restantes' }
    if (!(Test-Path "$other\ArgwsBankingD.bpl")) { throw 'Arquitetura nao selecionada removida' }
    if (!(Test-Path "$root\consumer")) { throw 'Teste de DCU sem fontes nao foi executado' }
    if (!(Test-Path "$root\palette")) { throw 'Teste de icones nao executado' }
    if ((Get-Item $legacy.Key).GetValue($legacy.Bpl)) { throw 'Registro antigo restante' }
    $files = @(Get-ChildItem -LiteralPath $app -Recurse -File)
    $files.FullName | Write-Host
    $extra = @($files | Where-Object { $_.Extension -in '.pas','.dpr','.dfm','.inc','.dpk','.dcr' -or $_.Name -like 'Test*.exe' -or $_.Name -like 'Demo*.exe' })
    if ($extra.Count) { throw "Sobras de compilacao: $($extra.FullName -join ', ')" }
    $registered=@((Get-Content "$app\registered.json" -Raw | ConvertFrom-Json))
    if ($registered.Count -ne 1 -or $registered[0].Key -ne "$key\Known Packages") { throw 'Selecao incorreta' }
    $bpl=$registered[0].Bpl
    if ($bpl -ne "$app\compiled\37-Win32\ArgwsBankingD.bpl") { throw 'Caminho variavel' }
    if (!(Test-Path $bpl) -or (Get-Item "$key\Known Packages").GetValue($bpl) -ne 'ARGWS Banking') { throw 'Registro ausente' }
    if ((Get-Item "$key\Library\Win32").GetValue('Search Path') -ne "original;$(Split-Path $bpl)") { throw 'Library Path' }
    if (!(Test-Path "$(Split-Path $bpl)\ArgwsAccountEditor.dcu")) { throw 'Falta editor VCL' }
    if ((Get-Content "$root\selftest" -Raw) -like "$app\*") { throw 'Teste dentro do diretorio de instalacao' }
    Set-Content $bpl 'installed'
    Set-Content "$root\failConsumer" 'fail'
    Invoke-Setup 1
    if ((Get-Content "$app\result.ini" -Raw) -notmatch 'E9998' -or (Get-Content $bpl -Raw).Trim() -ne 'installed') {
        throw 'Erro de consumo dos DCUs ignorado ou versao anterior alterada'
    }
    Remove-Item "$root\failConsumer"
    Set-Content "$root\failVcl" 'fail'
    Invoke-Setup 1
    if ((Get-Content "$app\result.ini" -Raw) -notmatch 'codigo 7') { throw 'Resultado VCL ignorado' }
    Remove-Item "$root\failVcl"
    Set-Content "$root\broken" 'fail'
    Invoke-Setup 1
    if ((Get-Content "$app\result.ini" -Raw) -notmatch 'E9999') { throw 'Erro do compilador perdido' }
    if ((Get-Item "$key\Known Packages").GetValue($bpl) -ne 'ARGWS Banking') { throw 'Instalacao anterior alterada' }
    Remove-Item "$root\broken"
    # Force a failure after the new binaries have been copied.
    Set-Content -LiteralPath $bpl -Value 'rollback'
    New-Item -ItemType Directory -Path "$app\registered.json.tmp" | Out-Null
    try { Invoke-Setup 1 } finally { Remove-Item "$app\registered.json.tmp" -Force }
    if ((Get-Content $bpl -Raw).Trim() -ne 'rollback') { throw 'Falha na restauracao do BPL' }
    if ((Get-Item "$key\Known Packages").GetValue($bpl) -ne 'ARGWS Banking') { throw 'Falha na restauracao do registro' }
    $sourceDir = (Resolve-Path ./delphi).Path
    Set-Content "$root\sources" 'yes'
    New-ItemProperty -LiteralPath $legacy.Library -Name 'Browsing Path' -Value 'custom' | Out-Null
    foreach ($pass in 1,2) {
        & powershell.exe -NoProfile -File "$app\Delphi.ps1" -Action Install -Selection 37-Win32 -LibraryPath -WithSources -Source $sourceDir
        if ($LASTEXITCODE -or (Get-Item $legacy.Library).GetValue('Browsing Path') -ne "custom;$sourceDir") {
            throw 'Navegacao dos fontes ausente ou duplicada'
        }
    }
    Remove-Item "$root\sources"
    Set-Content "$app\compiled\37-Win32\usuario.ini" 'preserve'
    Invoke-Setup 0
    if ((Get-Item $legacy.Library).GetValue('Browsing Path') -ne 'custom') { throw 'Browsing Path nao restaurado' }
    if ((Get-Content $bpl -Raw).Trim() -ne 'mock') { throw 'BPL nao foi atualizado' }
    if (@(Get-ChildItem "$app\compiled" -Directory -Filter '37-Win32*').Count -ne 1) { throw 'Pastas duplicadas' }
    if ((Get-Item "$key\Known Packages").ValueCount -ne 1 -or
        (Get-Item "$key\Known Packages").GetValue($bpl) -ne 'ARGWS Banking') { throw 'Registro duplicado ou ausente' }
    if ((Get-Item "$key\Library\Win32").GetValue('Search Path') -ne "original;$(Split-Path $bpl)") { throw 'Library Path duplicado ou ausente' }
    & powershell.exe -NoProfile -File "$app\Delphi.ps1" -Action Remove
    if ($LASTEXITCODE -or (Get-Item "$key\Library\Win32").GetValue('Search Path') -ne 'original') { throw 'Remocao incompleta' }
    if ((Test-Path $bpl) -or !(Test-Path "$app\compiled\37-Win32\usuario.ini") -or !(Test-Path "$other\projeto.txt")) { throw 'Remocao de arquivos incorreta' }
    if ((Get-Item "$key\Known Packages").ValueCount -ne 0) { throw 'BPL ainda registrado' }
} finally { Remove-Item $key -Recurse -Force }
