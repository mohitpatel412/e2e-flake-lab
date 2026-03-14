param(
  [Parameter(Mandatory = $true)]
  [string]$RepoUrl,
  [string]$Branch = "main",
  [string]$JobName = "e2e-flake-lab"
)

$ErrorActionPreference = "Stop"

Push-Location $PSScriptRoot
try {
  docker compose -f .\docker-compose.yml up -d --build
  .\create-job.ps1 -RepoUrl $RepoUrl -Branch $Branch -JobName $JobName
} finally {
  Pop-Location
}
