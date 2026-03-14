# e2e-flake-lab

Dummy Playwright project with a basic ecommerce webpage, designed to intentionally produce flaky and failing CI runs so you can validate `mcp-flake-intel`.

## What this project gives you

- Intermittent Playwright failures (`tests/flaky.spec.ts`)
- Optional deterministic regression failure (`tests/regression.spec.ts`)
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

Manual run controls (`workflow_dispatch`):

- `force_regression=true` -> deterministic failure
- `flake_mode=true` -> more intermittent flake

CI runs `npm run test:e2e:ci`. Behavior changes only through workflow inputs/environment.

Use these run IDs with `analyze_run_failure`, `get_run_commit_diff`, `list_run_artifacts`, and `check_flake_history`.

## Jenkins

Pipeline file: `Jenkinsfile`

Parameters:

- `FORCE_REGRESSION`: deterministic failure switch
- `FLAKE_MODE`: intermittent flake switch
- `MARK_UNSTABLE_INSTEAD_OF_FAIL`: mark red test stage as `UNSTABLE` for stability-pattern testing

Jenkins runs `npm run test:e2e:ci`; parameters only control environment.

Use the resulting Jenkins job/build URL with `analyze_jenkins_url`.

### Local Jenkins setup (ready-to-use)

From this project root:

```bash
npm run jenkins:up
```

Jenkins UI will be available at:

- `http://localhost:8085`
- default user: `admin`
- default password: `admin123`

Create/update the pipeline job automatically (PowerShell):

```powershell
.\jenkins\setup-local.ps1 -RepoUrl "https://github.com/<your-user>/<your-repo>.git" -Branch "main" -JobName "e2e-flake-lab"
```

This creates a Jenkins Pipeline job that reads this repo's `Jenkinsfile`.

Stop Jenkins:

```bash
npm run jenkins:down
```

## Suggested validation flow with mcp-flake-intel

1. Trigger 5-10 GitHub runs with mixed settings (some pass, some flaky fail, some forced fail).
2. Call `check_flake_history` for this workflow.
3. Pick one failed run and call:
   - `analyze_run_failure`
   - `get_run_commit_diff`
   - `list_run_artifacts`
4. Run tests locally once and call `analyze_local_playwright_report` on `./playwright-report/results.json`.
5. Trigger Jenkins builds with different parameter combinations and call `analyze_jenkins_url` on the job/build URL.
