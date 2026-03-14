param(
  [Parameter(Mandatory = $true)]
  [string]$RepoUrl,
  [string]$Branch = "main",
  [string]$JobName = "e2e-flake-lab",
  [string]$JenkinsUrl = $env:JENKINS_URL,
  [string]$User = $env:JENKINS_USER,
  [string]$Password = $env:JENKINS_API_TOKEN
)

$ErrorActionPreference = "Stop"

if ([string]::IsNullOrWhiteSpace($JenkinsUrl) -or [string]::IsNullOrWhiteSpace($User) -or [string]::IsNullOrWhiteSpace($Password)) {
  throw "Missing required Jenkins auth settings. Set JENKINS_URL, JENKINS_USER, and JENKINS_API_TOKEN (for example via project .env)."
}

function Wait-ForJenkins {
  param(
    [string]$BaseUrl,
    [int]$TimeoutSeconds = 360
  )

  $start = Get-Date
  while ((Get-Date) - $start -lt [TimeSpan]::FromSeconds($TimeoutSeconds)) {
    try {
      $response = Invoke-WebRequest -Uri "$BaseUrl/login" -Method Get -UseBasicParsing -TimeoutSec 10
      if ($response.StatusCode -ge 200 -and $response.StatusCode -lt 500) {
        return
      }
    } catch {
      Start-Sleep -Seconds 3
    }
  }

  throw "Jenkins did not become ready within $TimeoutSeconds seconds."
}

function Get-Crumb {
  param(
    [string]$BaseUrl,
    [pscredential]$Credential
  )

  try {
    $crumbInfo = Invoke-RestMethod -Uri "$BaseUrl/crumbIssuer/api/json" -Method Get -Credential $Credential -UseBasicParsing
    return @{
      Name = $crumbInfo.crumbRequestField
      Value = $crumbInfo.crumb
    }
  } catch {
    Write-Host "Warning: Failed to fetch Jenkins crumb. Continuing without crumb header."
    return $null
  }
}

function New-JobConfigXml {
  param(
    [string]$Repo,
    [string]$BranchName
  )

@"
<?xml version='1.1' encoding='UTF-8'?>
<flow-definition plugin="workflow-job">
  <actions/>
  <description>Pipeline job for e2e-flake-lab MCP validation</description>
  <keepDependencies>false</keepDependencies>
  <properties/>
  <definition class="org.jenkinsci.plugins.workflow.cps.CpsScmFlowDefinition" plugin="workflow-cps">
    <scm class="hudson.plugins.git.GitSCM" plugin="git">
      <configVersion>2</configVersion>
      <userRemoteConfigs>
        <hudson.plugins.git.UserRemoteConfig>
          <url>$Repo</url>
        </hudson.plugins.git.UserRemoteConfig>
      </userRemoteConfigs>
      <branches>
        <hudson.plugins.git.BranchSpec>
          <name>*/$BranchName</name>
        </hudson.plugins.git.BranchSpec>
      </branches>
      <doGenerateSubmoduleConfigurations>false</doGenerateSubmoduleConfigurations>
      <submoduleCfg class="empty-list"/>
      <extensions/>
    </scm>
    <scriptPath>Jenkinsfile</scriptPath>
    <lightweight>true</lightweight>
  </definition>
  <triggers/>
  <disabled>false</disabled>
</flow-definition>
"@
}

$secure = ConvertTo-SecureString $Password -AsPlainText -Force
$credential = New-Object System.Management.Automation.PSCredential($User, $secure)

Write-Host "Waiting for Jenkins at $JenkinsUrl ..."
Wait-ForJenkins -BaseUrl $JenkinsUrl
Write-Host "Jenkins is up."

$crumb = Get-Crumb -BaseUrl $JenkinsUrl -Credential $credential
$headers = @{}
if ($crumb) {
  $headers[$crumb.Name] = $crumb.Value
}
$configXml = New-JobConfigXml -Repo $RepoUrl -BranchName $Branch

$jobEncoded = [Uri]::EscapeDataString($JobName)
$jobConfigUrl = "$JenkinsUrl/job/$jobEncoded/config.xml"

$exists = $false
try {
  Invoke-WebRequest -Uri "$JenkinsUrl/job/$jobEncoded/api/json" -Credential $credential -UseBasicParsing -TimeoutSec 10 | Out-Null
  $exists = $true
} catch {
  $exists = $false
}

if ($exists) {
  Write-Host "Updating existing job '$JobName'..."
  Invoke-WebRequest -Uri $jobConfigUrl -Method Post -Credential $credential -Headers $headers -ContentType "application/xml" -Body $configXml -UseBasicParsing | Out-Null
} else {
  Write-Host "Creating job '$JobName'..."
  Invoke-WebRequest -Uri "$JenkinsUrl/createItem?name=$jobEncoded" -Method Post -Credential $credential -Headers $headers -ContentType "application/xml" -Body $configXml -UseBasicParsing | Out-Null
}

Write-Host "Job ready: $JenkinsUrl/job/$jobEncoded/"
