param(
  [Parameter(Mandatory = $true)]
  [string]$RepoUrl,
  [string]$Branch = "main",
  [string]$JobName = "e2e-flake-lab"
)

$ErrorActionPreference = "Stop"

function Import-DotEnv {
  param([string]$Path)

  if (!(Test-Path $Path)) {
    throw "Missing env file at '$Path'. Copy .env.example to .env and fill values."
  }

  Get-Content $Path | ForEach-Object {
    $line = $_.Trim()
    if (-not $line -or $line.StartsWith("#")) { return }
    $parts = $line -split "=", 2
    if ($parts.Length -ne 2) { return }
    $key = $parts[0].Trim()
    $value = $parts[1].Trim().Trim('"')
    if ($key) {
      Set-Item -Path "Env:$key" -Value $value
    }
  }
}

$projectRoot = (Resolve-Path (Join-Path $PSScriptRoot "..")).Path
Import-DotEnv -Path (Join-Path $projectRoot ".env")

$requiredVars = @("JENKINS_ADMIN_ID", "JENKINS_ADMIN_PASSWORD", "JENKINS_URL", "JENKINS_USER", "JENKINS_API_TOKEN")
foreach ($varName in $requiredVars) {
  if ([string]::IsNullOrWhiteSpace([Environment]::GetEnvironmentVariable($varName))) {
    throw "Missing required env var '$varName' in $projectRoot\\.env"
  }
}

Push-Location $PSScriptRoot
try {
  docker compose -f .\docker-compose.yml up -d --build
  .\create-job.ps1 `
    -RepoUrl $RepoUrl `
    -Branch $Branch `
    -JobName $JobName `
    -JenkinsUrl $env:JENKINS_URL `
    -User $env:JENKINS_USER `
    -Password $env:JENKINS_API_TOKEN
} finally {
  Pop-Location
}
