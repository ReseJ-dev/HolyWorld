param([ValidateSet('Smoke','Sync','Test','Negative','Replay','Play')]$Mode='Test')
$ErrorActionPreference='Stop'
Set-Location "$PSScriptRoot\.."
$root=(Resolve-Path .local/runtime).Path
$exe=Join-Path $root aiwnios.exe
$files=git ls-files -- '*.HC'
if ($LASTEXITCODE -or !$files) {throw 'No tracked HolyC sources'}
foreach ($file in $files) {
    if ($file -notmatch '^[A-Za-z0-9_/]+\.HC$') {throw "Unsafe path $file"}
    $target=Join-Path $root "Civ/$file"
    $dir=Split-Path $target
    [void][IO.Directory]::CreateDirectory($dir)
    for ($p=$dir; $p -ne $root; $p=Split-Path $p) {
        if ((Get-Item -LiteralPath $p).Attributes -band [IO.FileAttributes]::ReparsePoint) {throw "Linked path $p"}
    }
    Copy-Item -LiteralPath $file -Destination $target -Force
}
if ($Mode -eq 'Sync') {return}
Write-Host "$exe $(git -C $root rev-parse HEAD)"
function Invoke-HolyTest($file) {
    $id=[guid]::NewGuid().ToString()
    $log="$root/$id.out"
    $err="$root/$id.err"
    try {
        $p=Start-Process $exe -WorkingDirectory $root -ArgumentList "-dFc -t . Civ/$file.HC" -PassThru -WindowStyle Hidden -RedirectStandardOutput $log -RedirectStandardError $err
        [void]$p.Handle
        if (!$p.WaitForExit(30000)) {$p.Kill(); throw "Timeout $file"}
        $p.WaitForExit()
        $out=Get-Content $log
        Get-Content $err
        $out
        if ($p.ExitCode -ne 0 -or (@($out)[-1] -ne 'HOLYWORLD_TESTS_PASS')) {throw "Failed $file ($($p.ExitCode))"}
    } finally {Remove-Item -LiteralPath $log,$err -ErrorAction SilentlyContinue}
}
if ($Mode -eq 'Play') {
    Invoke-HolyTest 'Boot'
    Set-Location $root
    & $exe -t .
} else {Invoke-HolyTest "tests/$Mode"}

