param([ValidateRange(1,1000000)][int]$ExpectedTopics=10661)
$ErrorActionPreference='Stop'
$root=(Resolve-Path (Join-Path $PSScriptRoot '..\..\..\..')).Path
Set-Location -LiteralPath $root -ErrorAction Stop
$revision=& git -C diaries-responder rev-parse HEAD
if ($LASTEXITCODE -ne 0 -or $revision -ne 'c652c97e7dd6f226b5bc84bba3d744e01636a1d7') { throw 'Unexpected Responder revision' }
$branch=& git -C diaries-responder branch --show-current
if ($LASTEXITCODE -ne 0 -or $branch -ne 'main') { throw 'Unexpected Responder branch' }
$dirty=& git -C diaries-responder status --porcelain
if ($LASTEXITCODE -ne 0 -or $dirty) { throw 'Responder checkout dirty or verification failed' }
if (Get-NetTCPConnection -LocalPort 8081 -State Listen -ErrorAction SilentlyContinue) { throw 'Stop Responder first' }
if (Get-CimInstance Win32_Process -Filter "Name='java.exe' OR Name='javaw.exe'" | Where-Object { $_.CommandLine -match 'com\.rsmaxwell\.diaries\.responder\.Responder(?:\s|$)' }) { throw 'Responder JVM still running' }
foreach ($name in @('diaries-development-db','diaries-development-mqtt')) {
    $health=& docker inspect --format '{{.State.Health.Status}}' $name
    if ($LASTEXITCODE -ne 0 -or $health -ne 'healthy') { throw "$name not healthy" }
}
$out=Join-Path $root ('build\development-infrastructure\0067-projection-'+(Get-Date -Format 'yyyyMMdd-HHmmss-fff'))
New-Item -ItemType Directory -Path $out | Out-Null
& cmd.exe /d /c 'call scripts\windows\development-infrastructure\prepare-responder-config.bat' *> (Join-Path $out 'prepare.log')
if ($LASTEXITCODE -ne 0) { throw 'Effective configuration preparation failed' }
$config=Join-Path $root 'build\development-infrastructure\responder.effective.json'
$cfg=Get-Content -LiteralPath $config -Raw | ConvertFrom-Json
if ($cfg.mqtt.host -notin @('localhost','127.0.0.1') -or $cfg.mqtt.port -ne 1883 -or $cfg.db.host -notin @('localhost','127.0.0.1') -or $cfg.db.port -ne 5433) { throw 'Unexpected development endpoints' }
Remove-Variable cfg
& .\gradlew.bat :diaries-responder:installDist --console=plain *> (Join-Path $out 'build.log')
if ($LASTEXITCODE -ne 0) { throw "Runtime distribution build failed: $out" }
$lib=(Resolve-Path '.\diaries-responder\build\install\diaries-responder\lib').Path
$java='C:\Program Files\OpenJDK\jdk-25.0.2\bin\java.exe'
$javac='C:\Program Files\OpenJDK\jdk-25.0.2\bin\javac.exe'
$classes=Join-Path $out 'classes'
New-Item -ItemType Directory -Path $classes | Out-Null
& $javac -proc:none -cp "$lib\*" -d $classes (Join-Path $PSScriptRoot 'RetainedProjectionProbe.java')
if ($LASTEXITCODE -ne 0) { throw "Probe compilation failed: $out" }
@("Responder: $revision", "Parent: $(& git rev-parse HEAD)", "Expected data topics: $ExpectedTopics", 'Database: read-only transaction; MQTT: non-retained drain markers only') | Set-Content (Join-Path $out 'checkpoint.txt')
$stdout=Join-Path $out 'projection.stdout.log'; $stderr=Join-Path $out 'projection.stderr.log'
$arguments='-cp "{0};{1}\*" com.rsmaxwell.diaries.responder.sync.RetainedProjectionProbe "{2}" {3}' -f $classes,$lib,$config,$ExpectedTopics
$proc=Start-Process -FilePath $java -ArgumentList $arguments -WorkingDirectory $root -RedirectStandardOutput $stdout -RedirectStandardError $stderr -PassThru -WindowStyle Hidden
try {
    if (!$proc.WaitForExit(180000)) { $proc.Kill(); $proc.WaitForExit(); throw "Projection probe timed out: $out" }
    $code=$proc.ExitCode
} finally { $proc.Dispose() }
Get-Content -LiteralPath $stdout
Get-Content -LiteralPath $stderr
$text=Get-Content -LiteralPath $stdout -Raw
$err=Get-Content -LiteralPath $stderr -Raw
$ok=$code -eq 0 -and $text -match '(?m)^RESULT PASS PROJECTION\s*$' -and ($text+"`n"+$err) -notmatch 'NullPointerException|handleRunException|Paho SEVERE|Uncaught worker error|RESULT FAIL|\bERROR\s'
Write-Host "Evidence: $out"
if (!$ok) { throw "Projection verification failed (exit $code)" }
Write-Host 'Projection verification PASS'
