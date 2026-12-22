# Windows x64. Dependencies are private to the checkout.
$ErrorActionPreference='Stop'
Set-Location "$PSScriptRoot\.."
$local=Join-Path $PWD '.local'
[void][IO.Directory]::CreateDirectory($local)
$repo,$commit=(Get-Content runtime.lock -First 1).Split(' ')
function Invoke-Checked([string]$program,[string[]]$arguments) {
    & $program @arguments
    if ($LASTEXITCODE) {throw "$program exited with $LASTEXITCODE"}
}
function Expand-Dependency($url,$zip,$hash,$marker) {
    if (!(Test-Path $zip)) {
        Invoke-Checked curl.exe @('-fsSL','--retry','3',$url,'-o',"$zip.part")
        Move-Item -LiteralPath "$zip.part" -Destination $zip
    }
    if ((Get-FileHash $zip).Hash -ne $hash) {throw "Checksum mismatch: $zip"}
    if (!(Test-Path $marker)) {Invoke-Checked tar.exe @('-xf',$zip,'-C',$local)}
}
Set-Location $local
if (!(Test-Path runtime-hd)) {
    Invoke-Checked git @('clone','--no-checkout',$repo,'runtime-hd')
    Invoke-Checked git @('-C','runtime-hd','checkout','--detach',$commit)
}
if ((git -C runtime-hd rev-parse HEAD) -ne $commit) {throw 'Unexpected runtime revision'}
$patch=Join-Path $PSScriptRoot 'aiwnios-hd.patch'
if (Test-Path runtime-hd/aiwnios.exe) {
    Invoke-Checked git @('-C','runtime-hd','apply','--reverse','--check',$patch)
    if (!(Test-Path runtime-hd/HCRT2.BIN)) {throw 'Incomplete runtime build'}
    Write-Host "Runtime already built at $commit"
    return
}
if (!(Select-String -Quiet -Path runtime-hd/c/windows.c -SimpleMatch '#define HW_SCREEN_W 1280')) {Invoke-Checked git @('-C','runtime-hd','apply',$patch)}
Invoke-Checked git @('-C','runtime-hd','submodule','update','--init','--recursive')
Expand-Dependency 'https://github.com/mstorsjo/llvm-mingw/releases/download/20261215/llvm-mingw-20261215-ucrt-x86_64.zip' llvm.zip '3A8A99A53BA23F48E8F9C41214E3170A97AEB1B0B7D9DD2EB4E2C514669A2797' llvm-mingw-20261215-ucrt-x86_64/bin/clang.exe
Expand-Dependency 'https://github.com/libsdl-org/SDL/releases/download/release-2.32.10/SDL2-devel-2.32.10-mingw.zip' sdl.zip 'F15CFF5FCA62EC9381A016EF1D42A95C638CD72D2F226BA5781C76FE43DBD1AC' SDL2-2.32.10/x86_64-w64-mingw32/include
if (!(Test-Path buildtools/bin/ninja.exe)) {Invoke-Checked py @('-m','pip','install','--target','buildtools','cmake==4.5.1','ninja==1.13.2')}
$s="$local\SDL2-2.32.10\x86_64-w64-mingw32"
$env:Path="$local\llvm-mingw-20261215-ucrt-x86_64\bin;$local\buildtools\cmake\data\bin;$local\buildtools\bin;$s\bin;$env:Path"
Set-Location runtime-hd
Invoke-Checked cmake @('-S','.','-B','build-win64','-G','Ninja','-DCMAKE_C_COMPILER=clang','-DCMAKE_CXX_COMPILER=clang++',"-DCMAKE_PREFIX_PATH=$s",'-DCMAKE_BUILD_TYPE=Release')
Invoke-Checked cmake @('--build','build-win64','-j','6')
