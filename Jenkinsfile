pipeline {
  agent any

  parameters {
    booleanParam(name: 'FORCE_REGRESSION', defaultValue: false, description: 'Set INTENTIONAL_REGRESSION=1 and force deterministic failure')
    booleanParam(name: 'FLAKE_MODE', defaultValue: true, description: 'Set FLAKE_MODE=1 to increase intermittent failures')
    booleanParam(name: 'MARK_UNSTABLE_INSTEAD_OF_FAIL', defaultValue: true, description: 'Convert test failures to UNSTABLE instead of FAILURE')
  }

  options {
    timestamps()
    disableConcurrentBuilds()
  }

  environment {
    CI = 'true'
  }

  stages {
    stage('Checkout') {
      steps {
        checkout scm
      }
    }

    stage('Install Dependencies') {
      steps {
        script {
          if (isUnix()) {
            sh 'npm ci'
          } else {
            bat 'npm ci'
          }
        }
      }
    }

    stage('Install Playwright Browser') {
      steps {
        script {
          if (isUnix()) {
            sh 'npx playwright install chromium'
          } else {
            bat 'npx playwright install chromium'
          }
        }
      }
    }

    stage('Run Playwright') {
      steps {
        script {
          def envPrefix = "INTENTIONAL_REGRESSION=${params.FORCE_REGRESSION ? '1' : '0'} FLAKE_MODE=${params.FLAKE_MODE ? '1' : '0'}"
          def testCommand = "${envPrefix} npm run test:e2e:ci"

          if (params.MARK_UNSTABLE_INSTEAD_OF_FAIL) {
            catchError(buildResult: 'UNSTABLE', stageResult: 'FAILURE') {
              if (isUnix()) {
                sh testCommand
              } else {
                bat "set INTENTIONAL_REGRESSION=${params.FORCE_REGRESSION ? '1' : '0'} && set FLAKE_MODE=${params.FLAKE_MODE ? '1' : '0'} && npm run test:e2e:ci"
              }
            }
          } else {
            if (isUnix()) {
              sh testCommand
            } else {
              bat "set INTENTIONAL_REGRESSION=${params.FORCE_REGRESSION ? '1' : '0'} && set FLAKE_MODE=${params.FLAKE_MODE ? '1' : '0'} && npm run test:e2e:ci"
            }
          }
        }
      }
    }
  }

  post {
    always {
      archiveArtifacts artifacts: 'playwright-report/**,test-results/**', allowEmptyArchive: true
      junit allowEmptyResults: true, testResults: 'playwright-report/junit.xml'
    }
  }
}
