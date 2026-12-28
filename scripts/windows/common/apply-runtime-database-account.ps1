param(
    [Parameter(Mandatory = $true)]
    [ValidateSet('development-infrastructure', 'local-docker-build', 'local-published-smoke')]
    [string]$ModeName,

    [Parameter(Mandatory = $true)]
    [string]$ProjectDir
)

# 0109-CHG: after a local database restore, (re)create the Responder runtime account and grant it its data rights.
#
# Backups are taken with --no-privileges and every restore drops and re-creates the database, so the runtime
# account (db.users[0], normally diaries_runtime) has no rights afterwards. This runs the Responder's own
# MigrateDatabase "accounts" and then "migrate"; every migrate ends with the afterMigrate callback that grants the
# rights (and applies any pending migrations to an older dump). Both connect as the migration account (db.admin).
#
#   development-infrastructure: Gradle migrateDatabase with the effective direct configuration
#                               (build\development-infrastructure\responder.effective.json).
#   local-docker-build,
#   local-published-smoke:      a one-off container of the mode's diaries-responder service (same image, same
#                               mounted responder configuration, same Docker network); the service itself is not
#                               started. The image must be from 0109 onwards.
#
# The database must be running. Passwords are read only by MigrateDatabase from the configuration file.

$ErrorActionPreference = 'Stop'
Set-StrictMode -Version 2.0

$project = [System.IO.Path]::GetFullPath($ProjectDir)
$commands = @('accounts', 'migrate')

function Invoke-Step {
    param([Parameter(Mandatory = $true)][string]$Label, [Parameter(Mandatory = $true)][scriptblock]$Action)
    Write-Host "Runtime database account: $Label"
    & $Action
    if ($LASTEXITCODE -ne 0) { throw "Runtime database account step failed ($Label), exit code $LASTEXITCODE." }
}

if ($ModeName -eq 'development-infrastructure') {
    $prepare = Join-Path $project 'scripts\windows\development-infrastructure\prepare-responder-config.bat'
    Invoke-Step -Label 'prepare the effective development configuration' -Action { & $prepare }
    $config = Join-Path $project 'build\development-infrastructure\responder.effective.json'
    if (-not (Test-Path -LiteralPath $config -PathType Leaf)) { throw "Effective responder configuration not found: $config" }
    $gradle = Join-Path $project 'gradlew.bat'
    foreach ($command in $commands) {
        Invoke-Step -Label $command -Action {
            & $gradle --no-daemon --quiet ':diaries-responder:migrateDatabase' "-PmigrateConfig=$config" "-PmigrateArgs=$command"
        }
    }
} else {
    $compose = @('compose',
        '--env-file', (Join-Path $project "config\environments\$ModeName.env"),
        '--env-file', (Join-Path $project 'config\environments\local.env'),
        '-f', (Join-Path $project "compose.$ModeName.yaml"))
    # The two images keep the JAR in different places; java ignores the classpath entry that does not exist.
    # 0111-FEAT: the JAR is a Spring Boot JAR, so other mains start through its PropertiesLauncher.
    $classpath = '/opt/diaries/diaries-responder.jar:/opt/diaries/lib/diaries-responder.jar'
    foreach ($command in $commands) {
        Invoke-Step -Label $command -Action {
            & docker @compose run --rm --no-deps -T --entrypoint java diaries-responder `
                -Dloader.main=com.rsmaxwell.diaries.responder.MigrateDatabase -cp $classpath `
                org.springframework.boot.loader.launch.PropertiesLauncher --config /config/responder.json $command
        }
    }
}

Write-Host 'Runtime database account: rights granted.'
