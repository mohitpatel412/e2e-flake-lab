# e2e-flake-lab

Dummy Playwright project with a basic ecommerce webpage, designed to produce flaky and failing CI runs so you can validate `mcp-flake-intel`.

## What this project gives you

- Intermittent Playwright failures (`tests/flaky.spec.ts`)
- Stable baseline coverage (`tests/regression.spec.ts`)
- Interactive webpage under `web/` served by `server.mjs`
- Artifacts and reports (`playwright-report/results.json`, `junit.xml`, HTML report)
- GitHub Actions workflow for run/history/artifact analysis
- Jenkins pipeline for URL-based Jenkins analysis

## Prerequisites

- Node.js 20+
- npm
- A GitHub repo to push this folder
- Jenkins job pointed at this repo (multibranch/job pipeline)

## Local setup

```bash
npm install
npx playwright install chromium
```

Run tests locally:

```bash
npm run test:e2e
```

Preview the webpage manually:

```bash
npm run start:web
```

## GitHub Actions

Workflow file: `.github/workflows/e2e-flaky.yml`

CI runs `npm run test:e2e:ci`.

Use these run IDs with `analyze_run_failure`, `get_run_commit_diff`, `list_run_artifacts`, and `check_flake_history`.

## Jenkins

Pipeline file: `Jenkinsfile`

Jenkins runs `npm run test:e2e:ci`.

Use the resulting Jenkins job/build URL with `analyze_jenkins_url`.

### Local Jenkins setup (ready-to-use)

From this project root:

1. Create `.env` from template and fill credentials:

```bash
cp .env.example .env
```

2. Start Jenkins:

```bash
npm run jenkins:up
```

Jenkins UI will be available at:

- `http://localhost:8085`
- user/password come from `.env` (`JENKINS_ADMIN_ID`, `JENKINS_ADMIN_PASSWORD`)

3. Create/update the pipeline job automatically (PowerShell):

```powershell
.\jenkins\setup-local.ps1 -RepoUrl "https://github.com/<your-user>/<your-repo>.git" -Branch "main" -JobName "e2e-flake-lab"
```

This uses only `.env` values for Jenkins URL/auth and creates a Pipeline job that reads this repo's `Jenkinsfile`.

Stop Jenkins:

```bash
npm run jenkins:down
```

## Suggested validation flow with mcp-flake-intel

1. Trigger 5-10 GitHub runs to build history (some pass, some flaky fail).
2. Call `check_flake_history` for this workflow.
3. Pick one failed run and call:
   - `analyze_run_failure`
   - `get_run_commit_diff`
   - `list_run_artifacts`
4. Run tests locally once and call `analyze_local_playwright_report` on `./playwright-report/results.json`.
5. Trigger Jenkins builds and call `analyze_jenkins_url` on the job/build URL.
