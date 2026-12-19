param(
    [string]$JavaHome = 'D:\Javadownloge',
    [string]$TomcatHome = 'D:\apache-tomcat-9.0.119',
    [string]$MavenHome = 'D:\apache-maven-3.9.16',
    [string]$MySqlHome = 'C:\Program Files\MySQL\MySQL Server 8.4',
    [switch]$Local,
    [switch]$StopLocal,
    [switch]$ConfigureDeepSeek,
    [switch]$Build
)
$ErrorActionPreference = 'Stop'
$deepSeekPath = Join-Path $PSScriptRoot '.runtime\deepseek.dpapi'
if ($ConfigureDeepSeek) {
    Import-Module Microsoft.PowerShell.Security
    $apiKey = Read-Host 'DeepSeek API Key' -AsSecureString
    if ($apiKey.Length -eq 0) { throw 'API key required.' }
    New-Item -ItemType Directory -Force -Path (Split-Path -Parent $deepSeekPath) | Out-Null
    $apiKey | ConvertFrom-SecureString | Set-Content -LiteralPath $deepSeekPath -Encoding ASCII
    Write-Host 'Saved for this Windows user. Restart GradeGuard with Stop-Local.cmd and Start-Local.cmd.'
    return
}

$env:JAVA_HOME = $JavaHome
$env:JRE_HOME = $JavaHome
$env:CATALINA_HOME = $TomcatHome
$env:CATALINA_BASE = Join-Path $PSScriptRoot '.runtime\tomcat'
$project = Join-Path $PSScriptRoot 'grade-system'
$war = Join-Path $project 'target\grade-guard.war'
$database = Join-Path $PSScriptRoot '.runtime\mysql'
$serverConfig = Join-Path $env:CATALINA_BASE 'conf\server.xml'

function Test-LocalListener([int]$Port) {
    $listeners = [System.Net.NetworkInformation.IPGlobalProperties]::GetIPGlobalProperties().GetActiveTcpListeners()
    return $listeners.Port -contains $Port
}

if ($StopLocal) {
    if (Test-LocalListener 18005) {
        & "$TomcatHome\bin\catalina.bat" stop
        if ($LASTEXITCODE -ne 0) { throw 'Tomcat shutdown failed.' }
    }
    for ($i = 0; $i -lt 30 -and (Test-LocalListener 8081); $i++) {
        Start-Sleep -Milliseconds 500
    }
    if (Test-LocalListener 8081) { throw 'Web server is still running. Database left running.' }
    if (Test-LocalListener 13317) {
        Push-Location -LiteralPath $database
        try {
            & "$MySqlHome\bin\mysqladmin.exe" --defaults-file=./owner.cnf shutdown
            if ($LASTEXITCODE -ne 0) { throw 'Database shutdown failed.' }
        } finally {
            Pop-Location
        }
    }
    Write-Host 'GradeGuard stopped.'
    return
}

if ($Local -and (Test-LocalListener 8081)) {
    $page = Invoke-WebRequest -UseBasicParsing -Uri 'http://127.0.0.1:8081/grade-guard/login' -TimeoutSec 10
    if ($page.Content -notmatch 'id="adminForm"') { throw 'Port 8081 is occupied.' }
    Write-Host 'GradeGuard is already running at http://127.0.0.1:8081/grade-guard/login'
    return
}

if ($Build -or !(Test-Path -LiteralPath $war)) {
    & "$MavenHome\bin\mvn.cmd" -f "$project\pom.xml" package
    if ($LASTEXITCODE -ne 0) { throw 'Maven build failed.' }
}

if ($Local) {
    if (Test-LocalListener 18005) { throw 'Tomcat control port 18005 is occupied.' }
    $env:GRADEGUARD_DB_PORT = '13317'
    $env:GRADEGUARD_DB_USER = 'grade_guard_app'
    $env:GRADEGUARD_DB_PASSWORD = (Get-Content -Raw -LiteralPath "$database\app.key").Trim()
    if (!(Test-LocalListener 13317)) {
        $options = @('--no-defaults','--datadir=./data','--port=13317','--bind-address=127.0.0.1',
                     '--mysqlx=OFF','--log-error=../server.log','--pid-file=grade-guard.pid')
        $dbProcess = Start-Process -FilePath "$MySqlHome\bin\mysqld.exe" -ArgumentList $options `
            -WorkingDirectory $database -WindowStyle Hidden -PassThru
        for ($i = 0; $i -lt 60 -and !(Test-LocalListener 13317); $i++) {
            if ($dbProcess.HasExited) { throw 'MySQL stopped. See .runtime\mysql\server.log.' }
            Start-Sleep -Milliseconds 500
        }
    }
    Push-Location -LiteralPath $database
    try {
        & "$MySqlHome\bin\mysql.exe" --defaults-file=./owner.cnf --database=grade_guard `
            --execute='SELECT log_id FROM access_log LIMIT 0'
        if ($LASTEXITCODE -ne 0) { throw 'The local grade_guard database is unavailable.' }
        & "$MySqlHome\bin\mysql.exe" --defaults-file=./owner.cnf --database=grade_guard `
            --execute='source ../../grade-system/sql/07_log_analysis.sql'
        if ($LASTEXITCODE -ne 0) { throw 'Could not initialize the local analysis table.' }
    } finally {
        Pop-Location
    }
}
if (!$env:GRADEGUARD_DB_USER) {
    $env:GRADEGUARD_DB_USER = Read-Host 'MySQL user for grade_guard'
}
if (!$env:GRADEGUARD_DB_PASSWORD) {
    $password = Read-Host 'MySQL password' -AsSecureString
    $env:GRADEGUARD_DB_PASSWORD = [System.Net.NetworkCredential]::new('', $password).Password
}

foreach ($folder in 'conf','logs','temp','work','webapps') {
    New-Item -ItemType Directory -Force -Path "$env:CATALINA_BASE\$folder" | Out-Null
}
foreach ($name in 'web.xml','context.xml','catalina.properties','logging.properties') {
    Copy-Item -LiteralPath "$TomcatHome\conf\$name" -Destination "$env:CATALINA_BASE\conf\$name"
}
[xml]$config = Get-Content -Raw -LiteralPath "$PSScriptRoot\server.xml"
if ($Local) {
    $config.Server.SetAttribute('address', '127.0.0.1')
    $config.Server.SetAttribute('port', '18005')
    $config.Server.SetAttribute('shutdown', [Guid]::NewGuid().ToString('N'))
}
$config.Save($serverConfig)
Copy-Item -LiteralPath $war -Destination "$env:CATALINA_BASE\webapps\grade-guard.war"
$legacySaltPath = Join-Path $PSScriptRoot '.runtime\legacy-salt.dpapi'
if (!$env:GRADEGUARD_LEGACY_SALT -and (Test-Path -LiteralPath $legacySaltPath)) {
    Import-Module Microsoft.PowerShell.Security
    $legacySalt = Get-Content -LiteralPath $legacySaltPath | ConvertTo-SecureString
    $env:GRADEGUARD_LEGACY_SALT = [System.Net.NetworkCredential]::new('', $legacySalt).Password
}
if (!$env:DEEPSEEK_API_KEY -and (Test-Path -LiteralPath $deepSeekPath)) {
    try {
        $savedKey = Get-Content -LiteralPath $deepSeekPath | ConvertTo-SecureString
        $env:DEEPSEEK_API_KEY = [System.Net.NetworkCredential]::new('', $savedKey).Password
    } catch {
        Write-Warning 'Cannot load the DeepSeek key for this Windows user. Run Configure-DeepSeek.cmd again.'
    }
}
Write-Host 'GradeGuard: http://127.0.0.1:8081/grade-guard/login'
& "$TomcatHome\bin\catalina.bat" run
