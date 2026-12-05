param([ValidateSet('R01','R03','R04','R05','R06','R07','R08')][string]$Mode='R01',
      [ValidateRange(1,100)][int]$Runs=1,
      [ValidateRange(1,1000000)][int]$ExpectedTopics=10661)
$ErrorActionPreference='Stop'
$root=(Resolve-Path (Join-Path $PSScriptRoot '..\..\..\..')).Path
Set-Location -LiteralPath $root -ErrorAction Stop
$revision=& git -C diaries-responder rev-parse HEAD
if ($LASTEXITCODE -ne 0 -or $revision -ne '0a1b6d7ff1a43a7ea3d396bc72e421b576fa52ab') { throw 'Unexpected Responder revision' }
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
$lib=(Resolve-Path '.\diaries-responder\build\install\diaries-responder\lib').Path
$jar=Get-Item -LiteralPath (Join-Path $lib 'org.eclipse.paho.mqttv5.client-1.2.5.jar')
$java='C:\Program Files\OpenJDK\jdk-25.0.2\bin\java.exe'
$javac='C:\Program Files\OpenJDK\jdk-25.0.2\bin\javac.exe'
@("Responder: $revision", "Parent: $(& git rev-parse HEAD)", "Mode: $Mode", "Paho SHA256: $((Get-FileHash -LiteralPath $jar.FullName).Hash)") | Set-Content (Join-Path $out 'baseline.txt')
$classes=Join-Path $out 'classes'
New-Item -ItemType Directory -Path $classes | Out-Null
& $javac -proc:none -cp "$lib\*" -d $classes (Join-Path $PSScriptRoot 'PahoLifecycleProbe.java')
if ($LASTEXITCODE -ne 0) { throw 'Diagnostic compilation failed' }
$results=@()
for ($i=1; $i -le $Runs; $i++) {
    $log=Join-Path $out ('{0}-{1:D3}.log' -f $Mode,$i)
    Write-Host "===== $Mode iteration $i / $Runs ====="
    & $java -cp "$classes;$lib\*" PahoLifecycleProbe $config $Mode $ExpectedTopics 2>&1 | Tee-Object -FilePath $log
    $code=$LASTEXITCODE
    $content=Get-Content -LiteralPath $log -Raw
    # R05 deliberately cuts the subscriber socket; Java classifies each logged error.
    # All other modes retain the original strict asynchronous-error checks.
    $passed = $code -eq 0 -and $content -match "(?m)^RESULT PASS $Mode\s*$"
    if ($Mode -eq 'R05') {
        $passed = $passed -and $content -match '(?m)^ExpectedNetworkErrors=\d+ UnexpectedErrors=0\s*$' -and $content -notmatch 'NullPointerException|Uncaught worker error|RESULT FAIL'
    } else {
        $passed = $passed -and $content -notmatch 'NullPointerException|handleRunException|Paho SEVERE|Uncaught worker error|RESULT FAIL'
    }
    $result = if ($passed) { 'PASS' } else { 'FAIL' }
    $results+= [pscustomobject]@{Mode=$Mode;Iteration=$i;Result=$result;ExitCode=$code;Log=(Split-Path $log -Leaf)}
    $results | Export-Csv -LiteralPath (Join-Path $out 'results.csv')
    if ($result -ne 'PASS') { Write-Warning 'Diagnostic failure detected; stopping batch to preserve evidence'; break }
}
$results | Format-Table -AutoSize
Write-Host "Evidence: $out"
