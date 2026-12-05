param([ValidateRange(1,100)][int]$Runs=1,
      [ValidateRange(1,999)][int]$FirstRun=1,
      [ValidateRange(30,600)][int]$StartupTimeoutSeconds=120,
      [ValidatePattern('^[0-9a-fA-F]{7,40}$')][string]$ExpectedParentRevision='dabe7ea')
$ErrorActionPreference='Stop'
$root=(Resolve-Path (Join-Path $PSScriptRoot '..\..\..\..')).Path
Set-Location -LiteralPath $root -ErrorAction Stop
function GitText([string[]]$Arguments) {
    $result=& git @Arguments
    if ($LASTEXITCODE -ne 0) { throw "Git failed: $Arguments" }
    return ($result -join "`n")
}
function Assert-FreePort {
    if (Get-NetTCPConnection -LocalPort 8081 -State Listen -ErrorAction SilentlyContinue) {
        throw 'Port 8081 is occupied. Stop the manually launched Responder first.'
    }
    if (Get-CimInstance Win32_Process -Filter "Name='java.exe' OR Name='javaw.exe'" |
        Where-Object { $_.CommandLine -match 'com\.rsmaxwell\.diaries\.responder\.Responder(?:\s|$)' }) {
        throw 'A Responder JVM already exists. Stop it before running this harness.'
    }
}
function Read-Log($Path) {
    if (Test-Path -LiteralPath $Path) { return [string](Get-Content -LiteralPath $Path -Raw) }
    return ''
}
function Descendants([int]$Parent) {
    $all=@(Get-CimInstance Win32_Process)
    $queue=@($Parent); $found=@()
    while ($queue.Count -gt 0) {
        $current=$queue[0]; $queue=@($queue | Select-Object -Skip 1)
        $children=@($all | Where-Object { $_.ParentProcessId -eq $current })
        $found+= $children; $queue+= @($children | ForEach-Object { $_.ProcessId })
    }
    return $found
}
function Millis($Text,$Start,$End) {
    $a=[regex]::Match($Text,"(?m)^(\d\d:\d\d:\d\d\.\d{3})[^\r\n]*"+$Start)
    $b=[regex]::Match($Text,"(?m)^(\d\d:\d\d:\d\d\.\d{3})[^\r\n]*"+$End)
    if (!$a.Success -or !$b.Success) { return $null }
    $d=([TimeSpan]::Parse($b.Groups[1].Value)-[TimeSpan]::Parse($a.Groups[1].Value)).TotalMilliseconds
    if ($d -lt 0) { $d+=86400000 }
    return $d
}
# Resolve the explicitly approved parent checkpoint, rather than accepting arbitrary descendants.
$expectedParent=GitText @('rev-parse','--verify',($ExpectedParentRevision+'^{commit}'))
$actualParent=GitText @('rev-parse','HEAD')
if ($actualParent -ne $expectedParent) { throw "Unexpected parent revision: expected $expectedParent; actual $actualParent" }
if ((GitText @('branch','--show-current')) -ne 'main' -or (GitText @('-C','diaries-responder','branch','--show-current')) -ne 'main') { throw 'Unexpected branch' }
$revision=GitText @('-C','diaries-responder','rev-parse','HEAD')
if ($revision -ne 'c652c97e7dd6f226b5bc84bba3d744e01636a1d7') { throw 'Not the agreed corrected Responder checkpoint.' }
if (GitText @('-C','diaries-responder','status','--porcelain')) { throw 'Responder checkout is dirty.' }
Assert-FreePort
foreach ($name in @('diaries-development-db','diaries-development-mqtt')) {
    $health=& docker inspect --format '{{.State.Health.Status}}' $name
    if ($LASTEXITCODE -ne 0 -or $health -ne 'healthy') { throw "$name is not healthy" }
}
$jcmd=(Get-Command jcmd.exe -ErrorAction Stop).Source
$stamp=Get-Date -Format 'yyyyMMdd-HHmmss-fff'
$out=Join-Path $root "build\development-infrastructure\0067-corrected-startup-$stamp"
New-Item -ItemType Directory -Path $out | Out-Null
# Use the existing helper before starting any JVM; never print config contents.
& cmd.exe /d /c 'call scripts\windows\development-infrastructure\prepare-responder-config.bat' *> (Join-Path $out 'prepare.log')
if ($LASTEXITCODE -ne 0) { throw "Configuration preparation failed: $out" }
$config=Get-Content -Raw -LiteralPath (Join-Path $root 'build\development-infrastructure\responder.effective.json') | ConvertFrom-Json
if ($config.mqtt.host -notin @('localhost','127.0.0.1') -or $config.mqtt.port -ne 1883 -or
    $config.db.host -notin @('localhost','127.0.0.1') -or $config.db.port -ne 5433) { throw 'Effective config is not the expected local broker/database.' }
@("Parent: $(GitText @('rev-parse','HEAD'))", "Responder: $revision", "Branch: $(GitText @('-C','diaries-responder','branch','--show-current'))", "Submodules:", (GitText @('submodule','status')), 'Stop method: forced termination of owned launcher process tree after observation; not a graceful JVM shutdown test.') | Set-Content (Join-Path $out 'checkpoint.txt')
$results=@()
for ($i=$FirstRun; $i -lt $FirstRun+$Runs; $i++) {
    Assert-FreePort
    $label='C{0:D2}' -f $i
    $stdout=Join-Path $out "$label.stdout.log"; $stderr=Join-Path $out "$label.stderr.log"
    $dump=Join-Path $out "$label.threads.txt"; $dumpErr=Join-Path $out "$label.jcmd.stderr.txt"
    $proc=$null; $diag=$null; $ready=$false; $threadOK=$false; $tempCount=$null; $issue=''; $cleanupOK=$false
    Write-Host "Starting $label"
    try {
        $proc=Start-Process -FilePath $env:ComSpec -ArgumentList '/d /c call diaries-responder\scripts\windows\run-responder.bat' -WorkingDirectory $root -RedirectStandardOutput $stdout -RedirectStandardError $stderr -WindowStyle Hidden -PassThru
        $clock=[Diagnostics.Stopwatch]::StartNew()
        while ($clock.Elapsed.TotalSeconds -lt $StartupTimeoutSeconds) {
            $text=Read-Log $stdout
            if ($text -match 'MQTT connect complete \(reconnect=false\)' -and $text -match "Connected, subscribing to: 'diaries/rpc/request'") { $ready=$true; break }
            if ($proc.HasExited) { throw "Launcher exited early: $($proc.ExitCode)" }
            Start-Sleep -Milliseconds 200
        }
        if (!$ready) { throw 'Startup timeout' }
        $jvms=@(Descendants $proc.Id | Where-Object { $_.Name -eq 'java.exe' -and $_.CommandLine -match 'com\.rsmaxwell\.diaries\.responder\.Responder(?:\s|$)' })
        if ($jvms.Count -ne 1) { throw 'Cannot identify exactly one owned Responder JVM' }
        $javaPid=$jvms[0].ProcessId
        if (!(Get-NetTCPConnection -LocalPort 8081 -State Listen -ErrorAction SilentlyContinue | Where-Object OwningProcess -eq $javaPid)) { throw 'Owned JVM does not own HTTP listener' }
        $diag=Start-Process -FilePath $jcmd -ArgumentList "$javaPid Thread.print -l" -RedirectStandardOutput $dump -RedirectStandardError $dumpErr -PassThru -WindowStyle Hidden
        if (!$diag.WaitForExit(15000)) { $diag.Kill(); throw 'jcmd timed out' }
        if ($diag.ExitCode -ne 0) { throw 'jcmd failed' }
        $threads=Read-Log $dump
        if ($threads -notmatch 'Full thread dump') { throw 'Invalid thread dump' }
        $tempCount=[regex]::Matches($threads,'(?im)^"[^"\r\n]*(?:syncronise|synchronise)-(?:sub|pub)-[^"\r\n]*"').Count
        $threadOK=($tempCount -eq 0)
        foreach ($client in @('responder','listener')) { foreach ($kind in @('Rec','Snd','Call','Ping')) { if ($threads -notmatch ('(?m)^"MQTT '+$kind+': '+$client+'"')) { $threadOK=$false } } }
        # Observation window, not a proposed shutdown fix.
        Start-Sleep -Seconds 2
        if ($proc.HasExited) { throw 'Responder exited during observation' }
    } catch { $issue=$_.Exception.Message } finally {
        if ($proc -and !$proc.HasExited) {
            # Target only the exact cmd process created above, and its children.
            & taskkill.exe /PID $proc.Id /T /F *> (Join-Path $out "$label.stop.log")
            if ($LASTEXITCODE -ne 0) { $issue+="; taskkill failed" }
            $null=$proc.WaitForExit(10000)
        }
        try { Assert-FreePort; $cleanupOK=$true } catch { $issue+="; $($_.Exception.Message)" }
    }
    $text=Read-Log $stdout; $errors=Read-Log $stderr
    $combined=$text+"`n"+$errors
    $exception=($combined -match '(?i)NullPointerException|pendingFlows.*null|MqttLifecycleException|Exception in thread "MQTT|recovered from graceful disconnect failure|Could not (?:forcibly disconnect|close|disconnect).*synchronization')
    $tree=[regex]::Match($text,'sizeof\(topicTreeMap\) = (\d+)').Groups[1].Value
    $db=[regex]::Match($text,'sizeof\(databaseMap\) = (\d+)').Groups[1].Value
    $sync=($text -match 'synchronise: ok' -and $text -match 'Published retained manifest:')
    # Both positive cleanup records must occur after acknowledged manifest and before permanent RPC connection.
    $sub=[regex]::Matches($text,'Temporary MQTT client syncronise-sub-([^\s]+) cleanup complete: elapsedMs=(\d+)')
    $pub=[regex]::Matches($text,'Temporary MQTT client syncronise-pub-([^\s]+) cleanup complete: elapsedMs=(\d+)')
    $manifest=[regex]::Match($text,'Published retained manifest:')
    $rpc=[regex]::Match($text,"Connecting to broker [^\r\n]* as 'responder'")
    $subMs=$null; $pubMs=$null; $ordered=$false; $timingOK=$false
    if ($sub.Count -eq 1 -and $pub.Count -eq 1) {
        $subMs=[long]$sub[0].Groups[2].Value; $pubMs=[long]$pub[0].Groups[2].Value
        $ordered=($manifest.Success -and $rpc.Success -and $manifest.Index -lt $sub[0].Index -and $sub[0].Index -lt $pub[0].Index -and $pub[0].Index -lt $rpc.Index -and $sub[0].Groups[1].Value -eq $pub[0].Groups[1].Value)
        $timingOK=($subMs -lt 250 -and $pubMs -lt 250)
    }
    $result=if ($ready -and $sync -and $tree -eq '10661' -and $db -eq $tree -and $threadOK -and $ordered -and $timingOK -and !$exception -and $cleanupOK -and !$issue) {'PASS'} else {'FAIL'}
    $row=[pscustomobject]@{Run=$label;Result=$result;Tree=$tree;Database=$db;Corrections=[regex]::Matches($text,'Difference detected on topic:').Count;Ready=$ready;Sync=$sync;Exception=$exception;SubscriberCleanupMs=$subMs;PublisherCleanupMs=$pubMs;CleanupOrderOK=$ordered;CleanupTimingOK=$timingOK;TemporaryThreads=$tempCount;ThreadCheck=$threadOK;StartupMs=(Millis $text 'Static server running at:' 'MQTT connect complete \(reconnect=false\)');ManifestToConnectMs=(Millis $text 'Published retained manifest:' "Connecting to broker .* as 'responder'");Stopped=$cleanupOK;Issue=$issue}
    $results+= $row
    $results | Export-Csv -NoTypeInformation -Path (Join-Path $out 'results.csv')
    $row | Format-List | Out-Host
    if ($result -ne 'PASS') { Write-Warning 'Stopping sequence after operational failure'; break }
}
$results | Format-Table -AutoSize | Out-Host
Write-Host "Evidence: $out"
if ($results.Count -ne $Runs -or @($results | Where-Object Result -ne 'PASS').Count -gt 0) { exit 1 }
