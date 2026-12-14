param(
    [string]$JavaHome = 'D:\Javadownloge',
    [string]$TomcatHome = 'D:\apache-tomcat-9.0.119',
    [string]$MavenHome = 'D:\apache-maven-3.9.16',
    [switch]$Build
)
$ErrorActionPreference = 'Stop'
$env:JAVA_HOME = $JavaHome
$env:JRE_HOME = $JavaHome
$env:CATALINA_HOME = $TomcatHome
$env:CATALINA_BASE = Join-Path $PSScriptRoot '.runtime\tomcat'
$project = Join-Path $PSScriptRoot 'grade-system'
$war = Join-Path $project 'target\grade-guard.war'
if ($Build -or !(Test-Path -LiteralPath $war)) {
    & "$MavenHome\bin\mvn.cmd" -f "$project\pom.xml" package
    if ($LASTEXITCODE -ne 0) { throw 'Maven build failed.' }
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
Copy-Item -LiteralPath "$PSScriptRoot\server.xml" -Destination "$env:CATALINA_BASE\conf\server.xml"
Copy-Item -LiteralPath $war -Destination "$env:CATALINA_BASE\webapps\grade-guard.war"
Write-Host 'GradeGuard: http://127.0.0.1:8081/grade-guard/login'
& "$TomcatHome\bin\catalina.bat" run
