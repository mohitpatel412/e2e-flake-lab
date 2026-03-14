param(
  [Parameter(Mandatory = $true)]
  [string]$RepoUrl,
  [string]$Branch = "main",
  [string]$JobName = "e2e-flake-lab",
  [string]$JenkinsUrl = "http://localhost:8085",
  [string]$User = "admin",
  [string]$Password = "admin123"
)

$ErrorActionPreference = "Stop"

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

  $crumbInfo = Invoke-RestMethod -Uri "$BaseUrl/crumbIssuer/api/json" -Method Get -Credential $Credential -UseBasicParsing
  return @{
    Name = $crumbInfo.crumbRequestField
    Value = $crumbInfo.crumb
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
  <properties>
    <hudson.model.ParametersDefinitionProperty>
      <parameterDefinitions>
        <hudson.model.BooleanParameterDefinition>
          <name>FORCE_REGRESSION</name>
          <description>Set INTENTIONAL_REGRESSION=1 and force deterministic failure</description>
          <defaultValue>false</defaultValue>
        </hudson.model.BooleanParameterDefinition>
        <hudson.model.BooleanParameterDefinition>
          <name>FLAKE_MODE</name>
          <description>Set FLAKE_MODE=1 to increase intermittent failures</description>
          <defaultValue>true</defaultValue>
        </hudson.model.BooleanParameterDefinition>
        <hudson.model.BooleanParameterDefinition>
          <name>MARK_UNSTABLE_INSTEAD_OF_FAIL</name>
          <description>Convert test failures to UNSTABLE instead of FAILURE</description>
          <defaultValue>true</defaultValue>
        </hudson.model.BooleanParameterDefinition>
      </parameterDefinitions>
    </hudson.model.ParametersDefinitionProperty>
  </properties>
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
$headers = @{ $crumb.Name = $crumb.Value }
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
