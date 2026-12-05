$ErrorActionPreference='Stop'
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
if (Get-NetTCPConnection -LocalPort 8081 -State Listen -ErrorAction SilentlyContinue) { throw 'Port 8081 already in use' }
if (Get-CimInstance Win32_Process -Filter "Name='java.exe' OR Name='javaw.exe'" | Where-Object { $_.CommandLine -match 'com\.rsmaxwell\.diaries\.responder\.Responder(?:\s|$)' }) { throw 'Responder already running' }
$stamp=Get-Date -Format 'yyyyMMdd-HHmmss-fff'
$out=Join-Path $root "build\development-infrastructure\0067-lifecycle-FATALRESPONDER-$stamp"
New-Item -ItemType Directory -Path $out | Out-Null
& .\gradlew.bat :diaries-responder:installDist --console=plain *> (Join-Path $out 'build.log')
if ($LASTEXITCODE -ne 0) { throw 'Runtime distribution build failed' }
$lib=(Resolve-Path '.\diaries-responder\build\install\diaries-responder\lib').Path
$java='C:\Program Files\OpenJDK\jdk-25.0.2\bin\java.exe'
$jcmd='C:\Program Files\OpenJDK\jdk-25.0.2\bin\jcmd.exe'
$jar=Get-Item -LiteralPath (Join-Path $lib 'org.eclipse.paho.mqttv5.client-1.2.5.jar')
# Reuse only the local image, never the existing container's data or mounts.
$image=& docker inspect --format '{{.Image}}' diaries-development-db
if ($LASTEXITCODE -ne 0 -or $image -notmatch '^sha256:[a-f0-9]{64}$') { throw 'Cannot identify local PostgreSQL image' }
@("Responder: $revision", "Parent: $(& git rev-parse HEAD)", "PostgreSQL image: $image", "Paho SHA256: $((Get-FileHash -LiteralPath $jar.FullName).Hash)") | Set-Content (Join-Path $out 'baseline.txt')
$name='diaries-0067-fatal-'+[guid]::NewGuid().ToString('N').Substring(0,12)
$password=[guid]::NewGuid().ToString('N')
$config=Join-Path $out 'temporary-config.json'
$listener=$null; $socket=$null; $process=$null; $dump=$null; $containerId=$null
$externalTimeout=$false; $accepted=$false; $removed=$false; $configRemoved=$false
try {
    $oldPassword=$env:POSTGRES_PASSWORD
    try {
        $env:POSTGRES_PASSWORD=$password
        $containerId=& docker run --detach --pull never --name $name --label 'diaries.test=0067-fatal' --publish '127.0.0.1::5432' --tmpfs '/var/lib/postgresql:rw,size=512m' --env POSTGRES_PASSWORD --env 'POSTGRES_USER=diaries_test' --env 'POSTGRES_DB=diaries_test' $image
        if ($LASTEXITCODE -ne 0 -or $containerId -notmatch '^[a-f0-9]{64}$') { throw 'Disposable database creation failed' }
    } finally { $env:POSTGRES_PASSWORD=$oldPassword }
    $mapping=& docker port $containerId 5432/tcp
    if ($LASTEXITCODE -ne 0 -or $mapping -notmatch '^127\.0\.0\.1:(\d+)$') { throw 'Unexpected disposable DB port mapping' }
    $dbPort=[int]$Matches[1]
    $ready=$false
    for($i=0;$i -lt 60;$i++) {
        & docker exec $containerId pg_isready -h 127.0.0.1 -U diaries_test -d diaries_test *> (Join-Path $out 'db-ready.log')
        if($LASTEXITCODE -eq 0){$ready=$true;break}
        Start-Sleep -Milliseconds 500
    }
    if(-not $ready){throw 'Disposable PostgreSQL did not become ready'}
    $listener=[System.Net.Sockets.TcpListener]::new([System.Net.IPAddress]::Loopback,0)
    $listener.Start(1)
    $mqttPort=$listener.LocalEndpoint.Port
    $accept=$listener.AcceptTcpClientAsync()
    $files=Join-Path $out 'disposable-files'
    New-Item -ItemType Directory -Path $files | Out-Null
    # Fresh config: no production or development credentials, mounts or database names.
    $cfg=@{
        mqtt=@{host='127.0.0.1';port=$mqttPort;user=@{username='fault-test';password='disposable'}}
        db=@{host='127.0.0.1';port=$dbPort;database='diaries_test';jdbc=@{dbms='postgresql';driver='org.postgresql.Driver'};admin=@{username='diaries_test';password=$password};users=@();additionalConnectionProperties=@{'hibernate.hbm2ddl.auto'='none';'jakarta.persistence.schema-generation.database.action'='none'}}
        diaries=@{root=$files;diaries='diaries';files='files';baseUrl='http://127.0.0.1:8081'}
        refreshPeriod='1h';refreshExpiration='1d';secret=[guid]::NewGuid().ToString('N');normaliseOnStartup=$false;fragmentLockTtlSeconds=300
    }
    $cfg | ConvertTo-Json -Depth 10 | Set-Content -LiteralPath $config -Encoding utf8
    Remove-Variable cfg
    $stdout=Join-Path $out 'responder.stdout.log'; $stderr=Join-Path $out 'responder.stderr.log'
    $arguments=@('-cp', ('"{0}\*"' -f $lib), 'com.rsmaxwell.diaries.responder.Responder', '-c', ('"{0}"' -f $config))
    $clock=[System.Diagnostics.Stopwatch]::StartNew()
    $process=Start-Process -FilePath $java -ArgumentList $arguments -RedirectStandardOutput $stdout -RedirectStandardError $stderr -PassThru -NoNewWindow
    # Poll without blocking indefinitely if the application fails before MQTT startup.
    while(-not $accept.IsCompleted -and -not $process.HasExited -and $clock.ElapsedMilliseconds -lt 30000){Start-Sleep -Milliseconds 5}
    if($accept.IsCompletedSuccessfully){
        $socket=$accept.GetAwaiter().GetResult();$accepted=$true
        $socket.Close();$listener.Stop()
        # Capture the live stuck worker, without adding any code to Responder.
        $dump=Start-Process -FilePath $jcmd -ArgumentList @($process.Id,'Thread.print','-l') -RedirectStandardOutput (Join-Path $out 'responder.threads.txt') -RedirectStandardError (Join-Path $out 'jcmd.stderr.txt') -PassThru -NoNewWindow
    }
    if(-not $process.WaitForExit(30000)){$externalTimeout=$true;$process.Kill();$process.WaitForExit()}
    $clock.Stop();$process.Refresh()
    if($dump -and -not $dump.WaitForExit(5000)){$dump.Kill();$dump.WaitForExit()}
    $code=$process.ExitCode
    $log=(Get-Content -LiteralPath $stdout -Raw)+"`n"+(Get-Content -LiteralPath $stderr -Raw)
    Get-Content -LiteralPath $stdout; Get-Content -LiteralPath $stderr
    $stackFile=Join-Path $out 'responder.threads.txt'
    $stack=if(Test-Path -LiteralPath $stackFile){Get-Content -LiteralPath $stackFile -Raw}else{''}
    $r04=($stack -match '(?s)CommsReceiver\.start\(CommsReceiver\.java:86\).*?ClientComms\$ConnectBG\.run\(ClientComms\.java:785\)')
    $primary=$log -match 'MQTT Exception occurred:' -and $log -match '32109' -and $log -match 'EOFException'
    $suppressed=$log -match 'Suppressed: .*MqttLifecycleException: Temporary MQTT client syncronise-pub-.*failed during Paho termination' -and $log -match 'pahoTerminated=false, controlTerminated=true' -and $log -match 'Executor termination not established; close prohibited'
    $noRpc=$log -notmatch "Connecting to broker .* as '(responder|listener)'|Connected, subscribing to: 'diaries/rpc/request'"
    $noManifest=$log -notmatch 'Published retained manifest:'
    $subscriberClosed=$log -match 'Temporary MQTT client syncronise-sub-.*cleanup complete:'
    $portReleased=-not (Get-NetTCPConnection -LocalPort 8081 -State Listen -ErrorAction SilentlyContinue)
    $basic=$accepted -and $process.HasExited -and -not $externalTimeout -and $code -eq 1 -and $primary -and $noRpc -and $noManifest -and $subscriberClosed -and $portReleased -and $log -notmatch 'NullPointerException'
    $result=if($basic -and $suppressed -and $r04){'PASS'}elseif($basic -and (-not $suppressed -or -not $r04)){'INCONCLUSIVE'}else{'FAIL'}
    $summary=[pscustomobject]@{Mode='FATALRESPONDER';Result=$result;ExitCode=$code;ProcessId=$process.Id;ProcessExited=$process.HasExited;ExternalTimeout=$externalTimeout;ProcessElapsedMs=$clock.ElapsedMilliseconds;SocketAccepted=$accepted;PrimaryPreserved=$primary;SuppressedLifecycle=$suppressed;R04Stack=$r04;SubscriberClosed=$subscriberClosed;NoPermanentRpc=$noRpc;NoManifestPublished=$noManifest;HttpPortReleased=$portReleased}
} finally {
    if($socket){$socket.Dispose()};if($listener){$listener.Stop()}
    if($dump -and -not $dump.HasExited){$dump.Kill();$dump.WaitForExit()}
    if($process -and -not $process.HasExited){$process.Kill();$process.WaitForExit()}
    if(Test-Path -LiteralPath $config){Remove-Item -LiteralPath $config -Force}
    $configRemoved=-not (Test-Path -LiteralPath $config)
    if($containerId -and $containerId -match '^[a-f0-9]{64}$'){
        & docker rm -f -v $containerId *> (Join-Path $out 'db-removal.log')
        $removed=$LASTEXITCODE -eq 0
    }
    Write-Host "Evidence: $out"
    Write-Host "Disposable database removed: $removed; temporary config removed: $configRemoved"
}
$summary | Add-Member -NotePropertyName DisposableDatabaseRemoved -NotePropertyValue $removed
$summary | Add-Member -NotePropertyName TemporaryConfigRemoved -NotePropertyValue $configRemoved
if(-not $removed -or -not $configRemoved){$summary.Result='FAIL'}
$summary | Format-List
$summary | Export-Csv -LiteralPath (Join-Path $out 'results.csv')
if($summary.Result -ne 'PASS'){throw "FATALRESPONDER $($summary.Result); inspect evidence"}
