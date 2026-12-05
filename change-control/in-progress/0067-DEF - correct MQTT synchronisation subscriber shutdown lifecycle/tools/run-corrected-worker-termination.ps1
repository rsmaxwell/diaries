$ErrorActionPreference='Stop'
$Mode='WORKERS'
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
$stamp=Get-Date -Format 'yyyyMMdd-HHmmss-fff'
$out=Join-Path $root "build\development-infrastructure\0067-lifecycle-$Mode-$stamp"
New-Item -ItemType Directory -Path $out | Out-Null
& .\gradlew.bat :diaries-responder:installDist --console=plain *> (Join-Path $out 'build.log')
if ($LASTEXITCODE -ne 0) { throw 'Runtime distribution build failed' }
$lib=(Resolve-Path '.\diaries-responder\build\install\diaries-responder\lib').Path
$jar=Get-Item -LiteralPath (Join-Path $lib 'org.eclipse.paho.mqttv5.client-1.2.5.jar')
$java='C:\Program Files\OpenJDK\jdk-25.0.2\bin\java.exe'
$javac='C:\Program Files\OpenJDK\jdk-25.0.2\bin\javac.exe'
@("Responder: $revision", "Parent: $(& git rev-parse HEAD)", "Mode: $Mode", "Paho SHA256: $((Get-FileHash -LiteralPath $jar.FullName).Hash)") | Set-Content (Join-Path $out 'baseline.txt')
$classes=Join-Path $out 'classes'
New-Item -ItemType Directory -Path $classes | Out-Null
& $javac -proc:none -cp "$lib\*" -d $classes (Join-Path $PSScriptRoot 'CorrectedWorkerTerminationProbe.java')
if ($LASTEXITCODE -ne 0) { throw 'Diagnostic compilation failed' }
$results = @()
foreach ($scenario in @('G01','G02','G03')) {
    $stdout=Join-Path $out "$scenario.stdout.log"
    $stderr=Join-Path $out "$scenario.stderr.log"
    $clock=[System.Diagnostics.Stopwatch]::StartNew()
    $arguments=@('-cp', ('"{0};{1}\*"' -f $classes,$lib), 'com.rsmaxwell.diaries.responder.sync.CorrectedWorkerTerminationProbe', $scenario)
    $process=Start-Process -FilePath $java -ArgumentList $arguments -RedirectStandardOutput $stdout -RedirectStandardError $stderr -PassThru -NoNewWindow
    $externalTimeout=$false
    if (-not $process.WaitForExit(20000)) {
        $externalTimeout=$true
        $process.Kill()
        $process.WaitForExit()
    }
    $clock.Stop()
    $process.Refresh()
    $code=$process.ExitCode
    $content=(Get-Content -LiteralPath $stdout -Raw)+"`n"+(Get-Content -LiteralPath $stderr -Raw)
    Get-Content -LiteralPath $stdout
    Get-Content -LiteralPath $stderr
    $passed=$process.HasExited -and -not $externalTimeout -and $code -eq 0 -and $content -match "(?m)^RESULT PASS $scenario\s*$" -and $content -notmatch 'NullPointerException|AssertionError'
    $result=if($passed){'PASS'}else{'FAIL'}
    $results += [pscustomobject]@{Mode=$scenario;Result=$result;ExitCode=$code;ProcessId=$process.Id;ProcessExited=$process.HasExited;ExternalTimeout=$externalTimeout;ProcessElapsedMs=$clock.ElapsedMilliseconds}
    $results | Export-Csv -LiteralPath (Join-Path $out 'results.csv')
    if(-not $passed){$results | Format-Table -AutoSize; Write-Host "Evidence: $out"; throw "$scenario failed"}
}
$results | Format-Table -AutoSize
Write-Host "Evidence: $out"
