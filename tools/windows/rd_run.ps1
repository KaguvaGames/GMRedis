# Redis demo: build with Igor and run the autotest (GMREDIS_AUTOTEST=1). Run inside the desktop session (rd_task.ps1).
$ErrorActionPreference = 'Continue'
$proj = 'C:\gmx\redis\repo\source\Redis_gml\Redis.yyp'
$work = 'C:\gmx\redis\work'
$out = "$work\out"
New-Item -ItemType Directory -Force $work, $out | Out-Null
Get-ChildItem $out -File | Remove-Item -Force
$rtRoot = 'C:\ProgramData\GameMakerStudio2\Cache\runtimes'
$rt = (Get-ChildItem $rtRoot -Directory -Filter 'runtime-*' | Sort-Object { [version]($_.Name -replace 'runtime-', '') } -Descending | Select-Object -First 1).FullName
$igor = Join-Path $rt 'bin\igor\windows\x64\Igor.exe'
$runner = Join-Path $rt 'windows\x64\Runner.exe'
$uf = Get-ChildItem "$env:APPDATA\GameMakerStudio2" -Directory | Where-Object { Test-Path (Join-Path $_.FullName 'licence.plist') } | Select-Object -First 1
"runtime: $rt"
Remove-Item -Recurse -Force "$work\cache", "$work\temp", "$work\game.zip" -ErrorAction SilentlyContinue
$bin = "$work\bin"
Remove-Item -Recurse -Force $bin -ErrorAction SilentlyContinue
New-Item -ItemType Directory -Force $bin | Out-Null
Push-Location $work
& $igor -j=8 "--project=$proj" "--rp=$rt" "--uf=$($uf.FullName)" "--cache=$work\cache" "--temp=$work\temp" "--of=$bin\game.win" "--tf=$work\game.zip" -r=VM -- windows PackageZip *> "$out\igor.log"
Pop-Location
$errs = @(Select-String -Path "$out\igor.log" -Pattern '^Error|: Error|error :|ERROR' | ForEach-Object { $_.Line } | Select-Object -Unique)
if (-not (Test-Path "$work\game.zip")) { 'COMPILE FAILED'; $errs | Select-Object -First 40; Get-Content "$out\igor.log" -Tail 25; exit 1 }
'build ok'
Expand-Archive "$work\game.zip" -DestinationPath $bin -Force
Get-ChildItem $bin -Filter *.dll | ForEach-Object { "  bin: $($_.Name) $($_.Length)" }
$save = Join-Path $env:LOCALAPPDATA 'Redis'
Get-ChildItem $save -Filter 'redis_autotest_*' -ErrorAction SilentlyContinue | Remove-Item -Force
$env:GMREDIS_AUTOTEST = '1'
$cfg = 'C:\gmx\redis\server.txt'   # host;port;password of the throwaway test server
if (Test-Path $cfg) { $h, $p, $pw = (Get-Content $cfg -Raw).Trim() -split ';'; $env:GMREDIS_HOST = $h; $env:GMREDIS_PORT = $p; $env:GMREDIS_PASSWORD = $pw }
$p = Start-Process -FilePath $runner -ArgumentList "-game `"$bin\data.win`" -debugoutput `"$out\runner.log`"" -WorkingDirectory $bin -PassThru
if (-not $p.WaitForExit(300000)) { $p.Kill(); 'TIMEOUT' }
"exit code: $($p.ExitCode)"
Get-ChildItem $save -Filter 'redis_autotest_*' -ErrorAction SilentlyContinue | Copy-Item -Destination $out
if (Test-Path "$out\redis_autotest_log.txt") { Get-Content "$out\redis_autotest_log.txt" } else { 'no autotest_log.txt' }
Select-String -Path "$out\runner.log" -Pattern 'ERROR|exception|Exception|\[Redis' | ForEach-Object { $_.Line } | Select-Object -First 40
