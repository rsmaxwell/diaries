$ErrorActionPreference='Stop'
$Mode='EARLYCUT'
$root=(Resolve-Path (Join-Path $PSScriptRoot '..\..\..\..')).Path
Set-Location -LiteralPath $root -ErrorAction Stop
& git status --short --branch
if ($LASTEXITCODE -ne 0) { throw 'Parent status failed' }
& git submodule status
if ($LASTEXITCODE -ne 0) { throw 'Submodule status failed' }
$revision=& git -C diaries-responder rev-parse HEAD
if ($LASTEXITCODE -ne 0 -or $revision -ne 'c652c97e7dd6f226b5bc84bba3d744e01636a1d7') { throw 'Unexpected Responder revision' }
$dirty=& git -C diaries-responder status --porcelain
if ($LASTEXITCODE -ne 0 -or $dirty) { throw 'Responder checkout is dirty or could not be verified' }
if (Get-NetTCPConnection -LocalPort 8081 -State Listen -ErrorAction SilentlyContinue) { throw 'Stop the Responder before running this diagnostic' }
if (Get-CimInstance Win32_Process -Filter "Name='java.exe' OR Name='javaw.exe'" | Where-Object { $_.CommandLine -match 'com\.rsmaxwell\.diaries\.responder\.Responder(?:\s|$)' }) { throw 'Responder JVM still running' }
$health=& docker inspect --format '{{.State.Health.Status}}' diaries-development-mqtt
if ($LASTEXITCODE -ne 0 -or $health -ne 'healthy') { throw 'Development Mosquitto is not healthy' }
$stamp=Get-Date -Format 'yyyyMMdd-HHmmss-fff'
$out=Join-Path $root "build\development-infrastructure\0067-lifecycle-$Mode-$stamp"
New-Item -ItemType Directory -Path $out | Out-Null
& cmd.exe /d /c 'call scripts\windows\development-infrastructure\prepare-responder-config.bat' *> (Join-Path $out 'prepare.log')
if ($LASTEXITCODE -ne 0) { throw 'Effective configuration preparation failed' }
$config=Join-Path $root 'build\development-infrastructure\responder.effective.json'
$cfg=Get-Content -LiteralPath $config -Raw | ConvertFrom-Json
if ($cfg.mqtt.host -notin @('localhost','127.0.0.1') -or $cfg.mqtt.port -ne 1883) { throw 'Unexpected broker' }
Remove-Variable cfg
& .\gradlew.bat :diaries-responder:installDist --console=plain *> (Join-Path $out 'build.log')
if ($LASTEXITCODE -ne 0) { throw 'Runtime distribution build failed' }
$lib=(Resolve-Path '.\diaries-responder\build\install\diaries-responder\lib').Path
$jar=Get-Item -LiteralPath (Join-Path $lib 'org.eclipse.paho.mqttv5.client-1.2.5.jar')
$java='C:\Program Files\OpenJDK\jdk-25.0.2\bin\java.exe'
$javac='C:\Program Files\OpenJDK\jdk-25.0.2\bin\javac.exe'
@("Responder: $revision", "Parent: $(& git rev-parse HEAD)", "Mode: $Mode", "Paho SHA256: $((Get-FileHash -LiteralPath $jar.FullName).Hash)") | Set-Content (Join-Path $out 'baseline.txt')
$classes=Join-Path $out 'classes'
New-Item -ItemType Directory -Path $classes | Out-Null
& $javac -proc:none -cp "$lib\*" -d $classes (Join-Path $PSScriptRoot 'CorrectedEarlyCutProbe.java')
if ($LASTEXITCODE -ne 0) { throw 'Diagnostic compilation failed' }
$stdout=Join-Path $out 'earlycut.stdout.log'
$stderr=Join-Path $out 'earlycut.stderr.log'
$clock=[System.Diagnostics.Stopwatch]::StartNew()
# Start-Process joins argument strings; explicitly quote paths containing spaces.
$arguments=@('-cp', ('"{0};{1}\*"' -f $classes,$lib), 'com.rsmaxwell.diaries.responder.sync.CorrectedEarlyCutProbe', ('"{0}"' -f $config))
$process=Start-Process -FilePath $java -ArgumentList $arguments -RedirectStandardOutput $stdout -RedirectStandardError $stderr -PassThru -NoNewWindow
$pidOfProbe=$process.Id
$externalTimeout=$false
if (-not $process.WaitForExit(45000)) {
    $externalTimeout=$true
    $process.Kill()
    $process.WaitForExit()
}
$clock.Stop()
$process.Refresh()
$code=$process.ExitCode
$exited=$process.HasExited
$content=(Get-Content -LiteralPath $stdout -Raw)+"`n"+(Get-Content -LiteralPath $stderr -Raw)
Get-Content -LiteralPath $stdout
Get-Content -LiteralPath $stderr
$passed=$exited -and -not $externalTimeout -and $code -eq 2 -and $clock.ElapsedMilliseconds -lt 30000 -and $content -match '(?m)^RESULT PASS EARLYCUT\s*$' -and $content -match 'PahoTerminated=false ControlTerminated=true R04Stack=true CloseProhibited=true PrimaryPreserved=true' -and $content -notmatch 'RESULT FAIL|NullPointerException'
$result=if($passed){'PASS'}elseif($code -eq 3 -and $content -match 'RESULT INCONCLUSIVE EARLYCUT'){'INCONCLUSIVE'}else{'FAIL'}
[pscustomobject]@{Mode='EARLYCUT';Result=$result;ExitCode=$code;ProcessId=$pidOfProbe;ProcessExited=$exited;ExternalTimeout=$externalTimeout;ProcessElapsedMs=$clock.ElapsedMilliseconds} | Tee-Object -Variable summary | Format-List
$summary | Export-Csv -LiteralPath (Join-Path $out 'results.csv')
Write-Host "Evidence: $out"
if(-not $passed){throw "EARLYCUT $result; inspect evidence"}
