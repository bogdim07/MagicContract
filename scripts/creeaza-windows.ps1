# Construiește MagiContract pentru Windows: testele, instalatorul .exe (pentru utilizatorul curent)
# și arhiva portabilă .zip. Rulare din folderul proiectului:
#   powershell -ExecutionPolicy Bypass -File scripts\creeaza-windows.ps1
# Cere MSYS2 (UCRT64) cu pachetele din README, secțiunea Build pe Windows, inclusiv NSIS.
param(
    [string]$Msys2 = 'C:\msys64',
    [string]$BuildDir = (Join-Path $env:LOCALAPPDATA 'MagiContract-build')
)

$root = Split-Path -Parent $PSScriptRoot
$ucrt = Join-Path $Msys2 'ucrt64'
if (-not (Test-Path (Join-Path $ucrt 'bin\cmake.exe'))) {
    Write-Error "Nu găsesc cmake în $ucrt. Instalează pachetele MSYS2 din README, secțiunea Build pe Windows."
    exit 1
}
$makensis = Join-Path $ucrt 'bin\makensis.exe'
if (-not (Test-Path $makensis)) {
    Write-Error "Nu găsesc makensis în $ucrt. Instalează pachetul mingw-w64-ucrt-x86_64-nsis din README."
    exit 1
}

# Uneltele MSYS2 intră în PATH doar pentru acest proces.
$env:PATH = (Join-Path $ucrt 'bin') + ';' + $env:PATH
$qtPrefix = $ucrt -replace '\\', '/'

# Folderul de build stă în afara OneDrive, ca OneDrive să nu sincronizeze fișierele de compilare.
cmake -S $root -B $BuildDir -G Ninja -DCMAKE_BUILD_TYPE=Release "-DCMAKE_PREFIX_PATH=$qtPrefix"
if ($LASTEXITCODE -ne 0) { Write-Error 'Configurarea a eșuat.'; exit 1 }

cmake --build $BuildDir
if ($LASTEXITCODE -ne 0) { Write-Error 'Construirea a eșuat.'; exit 1 }

ctest --test-dir $BuildDir --output-on-failure
if ($LASTEXITCODE -ne 0) { Write-Error 'Testele au eșuat. Nu se creează pachetele.'; exit 1 }

# Aplicația, cu Qt, DLL-urile și clauzele, într-un folder de pregătire. De aici pleacă instalatorul și arhiva.
$stage = Join-Path $BuildDir 'stage'
if (Test-Path $stage) { Remove-Item -Recurse -Force $stage }
cmake --install $BuildDir --prefix $stage
if ($LASTEXITCODE -ne 0) { Write-Error 'Instalarea în folderul de pregătire a eșuat.'; exit 1 }

$version = [regex]::Match((Get-Content (Join-Path $root 'CMakeLists.txt') -Raw), 'project\(MagiContract VERSION ([0-9.]+)').Groups[1].Value
if (-not $version) { Write-Error 'Nu găsesc versiunea în CMakeLists.txt.'; exit 1 }

# Instalatorul: un singur .exe, cu asistent, pentru utilizatorul curent.
$setup = Join-Path $BuildDir "MagiContract-$version-win64-setup.exe"
if (Test-Path $setup) { Remove-Item -Force $setup }
$icon = Join-Path $root 'resources\icons\magicontract.ico'
$nsi = Join-Path $root 'packaging\windows\magicontract.nsi'
& $makensis /V2 "/DVERSION=$version" "/DSTAGE=$stage" "/DOUTFILE=$setup" "/DICON=$icon" $nsi
if ($LASTEXITCODE -ne 0 -or -not (Test-Path $setup)) { Write-Error 'makensis a eșuat.'; exit 1 }

# Arhiva portabilă, fără instalare.
Push-Location $BuildDir
cpack -G ZIP
$packOk = ($LASTEXITCODE -eq 0)
Pop-Location
if (-not $packOk) { Write-Error 'cpack a eșuat.'; exit 1 }

Get-ChildItem -Path $BuildDir -File | Where-Object { $_.Name -like "MagiContract-$version-win64*" } | ForEach-Object {
    Write-Output ('Pachet: ' + $_.FullName)
}
