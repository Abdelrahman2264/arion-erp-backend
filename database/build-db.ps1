param(
    [string]$Server = '.',
    [string]$User,
    [string]$Password,
    [switch]$Force
)
$ErrorActionPreference = 'Stop'

# Safety: local servers only
$hostPart = (($Server -replace '^tcp:', '') -split '[\\,]')[0].Trim()
$localNames = @('.', 'localhost', '(local)', '127.0.0.1', $env:COMPUTERNAME)
if ($localNames -notcontains $hostPart) {
    throw "Refusing to run: '$Server' is not a local server."
}

if (-not (Get-Command sqlcmd -ErrorAction SilentlyContinue)) {
    throw "sqlcmd was not found. Install it first."
}

# Ask for the password so it never appears in the command history
if ($User -and -not $Password) {
    $secure = Read-Host "Password for $User" -AsSecureString
    $Password = [System.Net.NetworkCredential]::new('', $secure).Password
}

$auth = if ($User) { @('-U', $User, '-P', $Password) } else { @('-E') }
$common = @('-S', $Server, '-C', '-b') + $auth

if (-not $Force) {
    $answer = Read-Host "This will DROP and recreate ArionDb on '$Server'. Type YES to continue"
    if ($answer -ne 'YES') { Write-Host 'Cancelled.'; return }
}

Write-Host 'Dropping ArionDb if it exists...'
$drop = "IF DB_ID(N'ArionDb') IS NOT NULL BEGIN ALTER DATABASE ArionDb SET SINGLE_USER WITH ROLLBACK IMMEDIATE; DROP DATABASE ArionDb; END"
& sqlcmd @common -d master -Q $drop
if ($LASTEXITCODE -ne 0) { throw 'Dropping the database failed.' }

Write-Host 'Running 00_Deploy_All.sql ...'
Push-Location $PSScriptRoot
try {
    & sqlcmd @common -i '00_Deploy_All.sql'
    if ($LASTEXITCODE -ne 0) { throw 'Deployment failed. Read the error above.' }
}
finally { Pop-Location }

Write-Host 'ArionDb is ready.' -ForegroundColor Green