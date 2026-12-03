# Complete CI/CD Pipeline with GitHub Actions

*DevOps Engineering Projects › intermediate*

Source: https://algorithmxlr8.io/devops/engineering/home/projects/devops-engineering-project-complete-cicd-pipeline-with-github-actions

Imagine your earlier CI pipeline pushes straight to your one and only server the moment tests pass. That works for a small side project. It breaks down the moment real users depend on that server staying up. A single broken test that slipped past your suite can now take down production in seconds with nobody reviewing the change first.

A complete pipeline adds real safety without slowing you down. Code lands on a staging server automatically. A health check confirms staging works. A human approves the change. Only then does it reach production. If production ever fails its own health check the pipeline rolls it back automatically with no human needing to react at 2am.

In this project you will build exactly that pipeline. You will test across multiple Node versions at once. You will scan for known vulnerabilities before deploying anything. You will gate production behind a manual approval and prove the automatic rollback works. Every workflow line is explained before you write it.

![A push runs the full pipeline and deploys to staging automatically before production waits on approval](../images/devops-engineering-project-complete-cicd-pipeline-with-github-actions/1787130367013-944352157.png)

*This staged path is what separates a toy pipeline from a real one.*

---

## 1. What You Will Build

> 💡 **Overview**
> 
> A complete multi-stage GitHub Actions pipeline covering linting a build matrix code coverage a security scan artifact based deployment staging production environment protection and automatic rollback.- Understand why staging exists before production in a real pipeline
> - Run tests across multiple Node versions at once with a build matrix
> - Measure and report code coverage
> - Run an automated security scan before anything gets deployed
> - Build once and pass that exact artifact between jobs
> - Deploy automatically to staging on every push to main
> - Run a health check right after every deploy
> - Require a human approval before a production deploy runs
> - Deploy to production only after that approval
> - Roll back automatically the instant a health check fails
> - Send a notification reporting whether the pipeline succeeded or failed
> 

---

## 2. Prerequisites

- The Basic GitHub Actions CI Pipeline project already completed
- The Deploy a Java/Node.js Application on Linux project already completed. PM2 is already set up
- Two Linux servers or two separate ports on one server. One acts as staging and one as production
- A GitHub account with admin access to the repository so you can create environments
- About 90 to 120 minutes of free time to go through every step without rushing

---

## 3. Concepts You Should Know First

This section explains every idea this project depends on in plain language before you touch a single line of workflow YAML. If you already run a full staging and production pipeline every day feel free to skip ahead to the architecture section.

### 3.1 What Is a Multi-Stage Pipeline

A multi-stage pipeline splits a deploy into separate distinct phases instead of one giant job. Lint runs first. Tests run next. A security scan runs after that. Only once every earlier stage passes does the pipeline attempt an actual deploy.

Splitting the pipeline this way also gives every stage its own independent log and its own independent pass or fail status. It becomes obvious at a glance whether a run failed at lint at test at the security scan or during an actual deploy.

Each stage in this project is its own separate job rather than a step inside one giant job. This matters directly since a job failure stops everything depending on it while letting unrelated jobs still finish and report their own result.

### 3.2 What Is a Build Matrix

A build matrix runs the same job multiple times with different input values automatically. Testing against Node 18 20 and 22 all in one workflow run means you catch a version specific bug before a user running an older Node version ever hits it.

Each cell in the matrix runs on its own separate runner in parallel rather than one after another. Testing three Node versions takes roughly the same wall clock time as testing just one.

### 3.3 What Is a GitHub Environment

An environment is a named deployment target inside GitHub itself. Commonly that means staging or production. Each environment can have its own secrets its own required reviewers and its own deployment history separate from every other environment.

A workflow references an environment purely by name inside a job's environment field. Nothing else in the YAML file needs to change if that environment's protection rules or secrets get updated later inside GitHub's own settings.

### 3.4 What Is Environment Protection

A protection rule attached to an environment can require a specific person or team to manually approve any job that targets it. The job pauses completely until that approval happens. This gives a human a final checkpoint before anything reaches production.

A job waiting on approval does not consume any runner minutes while it sits paused. Billing only starts once a reviewer approves and the job's steps begin executing for real.

### 3.5 What Is Code Coverage

Code coverage measures what percentage of your actual code ran during your test suite. A high number does not guarantee your tests are good. A very low number does reliably mean large parts of your app are running completely untested.

Coverage tools like c8 typically break the number down separately for lines branches and functions. A file can show high line coverage while an entire untested error handling branch inside it never runs.

### 3.6 What Is a Security Scan

A security scan checks your dependencies against a known database of vulnerabilities. npm audit is a built in tool that does exactly this for a Node.js project. It flags any installed package with a publicly known security issue.

A scan finding a real vulnerability is meant to block the pipeline outright. Running npm audit fix locally and committing the resulting lockfile change is the normal way to clear a finding before pushing again.

### 3.7 What Is a Build Artifact

An artifact is the actual packaged output of a build step. It gets saved so later jobs in the same workflow can reuse it without rebuilding from scratch. Building once and deploying that exact same artifact everywhere guarantees staging and production run identical code.

An artifact uploaded during a run stays downloadable directly from that run's own summary page for a limited retention window. This is useful for grabbing a build manually without needing to trigger a whole new pipeline run.

Two pipeline runs from two different commits never share an artifact by accident. Each run's upload-artifact call creates its own separate versioned copy scoped to that specific run alone.

### 3.8 What Is a Health Check

A health check is a simple request sent right after a deploy to confirm the app came up correctly. A dedicated /health endpoint returning a plain 200 status is the most common and reliable way to implement one.

A health check should stay lightweight and fast. A route that itself queries a database or calls another service can turn a slow dependency into a false failure that triggers an unnecessary rollback.

### 3.9 What Is Automated Rollback

Automated rollback means the pipeline itself detects a failed health check and redeploys the last known good version without waiting for a human to notice and react. This turns a bad deploy into a brief blip instead of an outage.

This project's rollback only protects against a health check failure discovered immediately after a deploy. A slow subtle bug that only shows up hours later under real traffic still needs a human to notice and trigger a fix. Automated rollback is not a substitute for real monitoring.

A production incident review after any real rollback should still happen even though the pipeline already fixed the immediate symptom. The underlying bug that caused the failed health check is still sitting in the codebase waiting to be fixed properly.

### 3.10 What Is a Deployment Notification

A notification step reports the pipeline's final result to a place a human will see it. Commonly that is a Slack or Discord channel. It closes the loop so nobody has to keep the Actions tab open just to know whether a deploy succeeded.

Reading needs.deploy-production.result inside the notify job's message means the exact same step reports success failure or even skipped without needing separate hardcoded messages for each outcome.

### 3.11 What Is a Reusable Workflow Step

A step used identically in more than one job such as a health check curl command is worth writing once and referencing rather than copying and pasting it into every job that needs it. This project keeps each occurrence explicit for clarity but flags where reuse would help.

This project's staging and production health check steps read almost identically apart from the host secret and port. A larger real pipeline would extract that shared logic into a separate reusable workflow file called with a workflow_call trigger.

### 3.12 What Is Sudo

Managing services and editing certain server files still need administrator rights on the servers this pipeline deploys to. sudo stands for superuser do. It temporarily runs a single command with full administrator rights after checking your password.

Every appleboy/ssh-action step in this workflow runs its script as the ubuntu user which already has passwordless sudo configured on a standard EC2 instance. This project never needs to type a sudo password inside a workflow itself.

### 3.13 What Is a Deployment Branch Policy

A deployment branch policy restricts which branches are even allowed to deploy to a protected environment. Limiting production to only ever accept deploys triggered from main stops a stray feature branch workflow from ever reaching it by accident.

Without this rule someone could still manually trigger a workflow_dispatch run from an unrelated branch and have it attempt a production deploy. That is true even though the normal push trigger only ever fires from main.

### 3.14 What Is a Wait Timer

A wait timer is a second type of protection rule alongside required reviewers. It forces a job to pause for a fixed number of minutes before it is allowed to proceed. This works as a cooling off period that gives a team time to notice a bad staging result before production is touched.

Unlike a required reviewer a wait timer needs no human action at all. It simply counts down. This makes it useful for a small team where a reviewer might not always be available within minutes of a staging deploy finishing.

---

## 4. Architecture Overview

> 💡 **Overview**
> 
> Every push to main runs lint tests across a build matrix a security scan and a build step that produces one artifact. That same artifact deploys automatically to staging. A health check confirms staging is healthy. A human then approves a production deploy which reuses the exact same artifact. A final health check confirms production is healthy or triggers an automatic rollback.

![Lint test security scan and build feed into a staging deploy then a manual approval gates the same build reaching production](../images/devops-engineering-project-complete-cicd-pipeline-with-github-actions/1787130367287-762641018.png)

*This is the full path every push takes through this pipeline.*

### 4.1 Why Staging Exists Before Production

Staging is a real running copy of your app that behaves exactly like production without any real users depending on it. A bug that only shows up under real deployment conditions and not just inside a test suite gets caught here instead of in front of actual customers.

A common real world example is a database migration that behaves fine against a small local test database but times out against staging's larger and more realistic dataset. This is a class of bug a unit test suite alone would never catch.

| Staging | Production |
|---|---|
| Deploys automatically on every push | Deploys only after manual approval |
| Safe to break while testing | Real users depend on it staying up |
| Used to catch deployment specific bugs | Where the finished verified build runs |
| Failure here blocks production automatically | Failure here triggers automatic rollback |

### 4.2 How Environment Protection Rules Gate a Deploy

The deploy-production job in this workflow targets a GitHub environment named production. That environment carries a required reviewer rule configured once in repository settings. The job reaches that point pauses completely and waits for a named person to click approve before a single command inside it runs.

### 4.3 What Build Once Deploy Many Fixes

An earlier project's pipeline built a fresh image separately for every environment it touched. Two separate builds from the same commit can end up subtly different if a dependency gets a new patch version published between the two build runs. This pipeline builds exactly one artifact in step 9 and reuses that same file for both staging and production. That removes this entire class of drift.

### 4.4 Why Environment Secrets Beat Repository Secrets Here

A single repository level secret would force staging and production to share the same server credentials. Splitting SERVER_HOST into STAGING_HOST and PROD_HOST inside two separate environments means a leaked staging credential still cannot touch production at all.

### 4.5 What Happens When Two Pushes Land Close Together

The concurrency guard added in step 20 makes the second push wait for the first pipeline run to finish completely rather than letting both race toward production at once. Without it two overlapping deploy-production jobs could both pass their own health check while stepping on each other's file changes mid deploy.

![A job targeting a protected environment pauses until a required reviewer approves it before continuing](../images/devops-engineering-project-complete-cicd-pipeline-with-github-actions/1787130367478-125012172.png)

*This is exactly what protects production from an unreviewed change reaching it.*

---

## 5. Step by Step Implementation

### Step 1: Prepare Two Deploy Targets

Set up a second PM2 process acting as staging on a different port from your existing production app.

```bash
ssh -i my-key.pem ubuntu@<your-server-ip>
cd ~
git clone git@github.com:yourusername/deploy-demo-app.git staging-app
cd staging-app
npm install
PORT=3500 pm2 start app.js --name staging-app
```

> 💡 **Verify**
> 
> pm2 status should now list both your original production app and a new staging-app both online on different ports.

### Step 2: Add a Health Endpoint

Add a dedicated health route to app.js used by every health check in this pipeline.

```javascript
app.get('/health', (req, res) => {
  res.status(200).send('OK');
});
```

```bash
git add .
git commit -m "Add health endpoint"
git push origin main
```

### Step 3: Create GitHub Environments

On GitHub open your repository then go to Settings and Environments.

- Click New environment and name it staging. Click Configure environment with no protection rules added
- Click New environment again and name it production
- Under Deployment protection rules check Required reviewers and add yourself or a teammate
- Save the production environment

### Step 4: Add Environment-Scoped Secrets

Inside each environment's own settings page add its own SSH secrets pointing at the correct server and port.

- Inside the staging environment add STAGING_HOST STAGING_PORT and SERVER_SSH_KEY
- Inside the production environment add PROD_HOST PROD_PORT and SERVER_SSH_KEY

> **Scoped Secrets**
> 
> A secret defined inside one specific environment is only ever visible to a job that explicitly targets that same environment. This keeps staging and production credentials fully separated from each other.

### Step 5: Create the Workflow File

```bash
mkdir -p .github/workflows
nano .github/workflows/full-pipeline.yml
```

Start with the trigger and the lint job.

```yaml
name: Full CI/CD Pipeline

on:
  push:
    branches:
      - main

jobs:
  lint:
    runs-on: ubuntu-latest
    steps:
      - uses: actions/checkout@v4
      - uses: actions/setup-node@v4
        with:
          node-version: 20
      - run: npm install
      - run: npm run lint --if-present
```

--if-present skips this step quietly for a project that has no lint script configured instead of failing the whole pipeline.

### Step 6: Add a Test Job With a Build Matrix

Add a second job right after lint that runs the same test suite across three Node versions. This ties back to the concept from section 3.2.

```yaml
  test:
    needs: lint
    runs-on: ubuntu-latest
    strategy:
      matrix:
        node-version: [18, 20, 22]
    steps:
      - uses: actions/checkout@v4
      - uses: actions/setup-node@v4
        with:
          node-version: ${{ matrix.node-version }}
      - run: npm install
      - run: npm test
```

![One push fans out into three separate test runs each on a different Node version and every one must pass](../images/devops-engineering-project-complete-cicd-pipeline-with-github-actions/1787130367397-974832749.png)

*This is exactly what the strategy matrix block above just set up.*

> 💡 **Verify**
> 
> Push this file and open the Actions tab. The test job should show three separate runs. One per Node version. All should complete under the same workflow run.

### Step 7: Add Code Coverage Reporting

Install a coverage tool and run it as part of the test job.

```bash
npm install --save-dev c8
```

> **Coverage Thresholds**
> 
> A team serious about coverage often fails the build below a set percentage using a flag like c8 check-coverage --lines 80 rather than only printing the number for someone to notice later.

```yaml
      - run: npx c8 npm test
```

c8 prints a coverage summary table directly in the job's log output right after the tests finish. This ties back to the concept from section 3.5.

### Step 8: Add a Security Scan Job

Add a job that runs after test checking every dependency for known vulnerabilities.

```yaml
  security:
    needs: test
    runs-on: ubuntu-latest
    steps:
      - uses: actions/checkout@v4
      - uses: actions/setup-node@v4
        with:
          node-version: 20
      - run: npm install
      - run: npm audit --audit-level=high
```

![npm audit checks every dependency against a known vulnerability database and fails the pipeline if a high severity issue is found](../images/devops-engineering-project-complete-cicd-pipeline-with-github-actions/1787130367790-874389474.png)

*This is exactly what --audit-level=high just enforces.*

--audit-level=high fails this step only for high or critical severity findings. Minor low risk advisories pass through without blocking every single deploy.

### Step 9: Add a Build Job That Produces an Artifact

Add a build job that packages the app once and uploads it. This ties back to the concept from section 3.7.

```yaml
  build:
    needs: security
    runs-on: ubuntu-latest
    steps:
      - uses: actions/checkout@v4
      - uses: actions/setup-node@v4
        with:
          node-version: 20
      - run: npm install
      - run: tar -czf app.tar.gz app.js package.json package-lock.json node_modules
      - uses: actions/upload-artifact@v4
        with:
          name: app-build
          path: app.tar.gz
```

![The build job uploads one artifact that a later deploy job downloads instead of rebuilding the app from scratch](../images/devops-engineering-project-complete-cicd-pipeline-with-github-actions/1787130367557-136197684.png)

*This is exactly what upload-artifact and download-artifact do together.*

### Step 10: Deploy the Artifact to Staging

Add a deploy-staging job that downloads that exact artifact and ships it to your staging server.

```yaml
  deploy-staging:
    needs: build
    runs-on: ubuntu-latest
    environment: staging
    steps:
      - uses: actions/download-artifact@v4
        with:
          name: app-build
      - name: Deploy to staging
        uses: appleboy/scp-action@v0.1.7
        with:
          host: ${{ secrets.STAGING_HOST }}
          username: ubuntu
          key: ${{ secrets.SERVER_SSH_KEY }}
          source: app.tar.gz
          target: ~/staging-app/
      - name: Extract and restart
        uses: appleboy/ssh-action@v1
        with:
          host: ${{ secrets.STAGING_HOST }}
          username: ubuntu
          key: ${{ secrets.SERVER_SSH_KEY }}
          script: |
            cd ~/staging-app
            tar -xzf app.tar.gz
            pm2 restart staging-app
```

environment: staging is what makes this job pull STAGING_HOST from the staging environment's own scoped secrets set up in step 4.

### Understand Every Field in the Staging Deploy Job

download-artifact pulls the exact file step 9 uploaded. It is identified purely by its name field and lands back onto this job's own fresh runner.

appleboy/scp-action copies that one file securely over SSH onto the target server. It handles the connection and authentication so you never have to write raw scp flags by hand.

appleboy/ssh-action then runs a completely separate SSH session that extracts the file and restarts the app. Splitting copy and execute into two actions keeps each one focused on a single responsibility.

Both actions authenticate using the exact same SERVER_SSH_KEY secret. Nothing about splitting the work into two steps requires two different credentials. It is purely a separation of the copy responsibility from the execute responsibility.

### Step 11: Add a Health Check After Staging Deploy

Confirm the deploy worked instead of assuming success just because no command errored.

```yaml
      - name: Health check staging
        uses: appleboy/ssh-action@v1
        with:
          host: ${{ secrets.STAGING_HOST }}
          username: ubuntu
          key: ${{ secrets.SERVER_SSH_KEY }}
          script: curl -f http://localhost:3500/health
```

![A curl request against the health endpoint right after a deploy confirms the app came up correctly](../images/devops-engineering-project-complete-cicd-pipeline-with-github-actions/1787130367616-831342678.png)

*This is exactly what confirms staging is healthy before production ever gets touched.*

> 💡 **Verify**
> 
> Push a change and confirm this step shows OK in its logs. That is the exact response your /health route from step 2 sends back.

### Step 12: Add the Production Deploy Job Behind Approval

Add a final job requiring approval. This ties back to the concept from section 3.4.

### Understand Why Production Never Rebuilds

Notice deploy-production has no checkout step and no npm install step at all. It only ever downloads the artifact step 9 already built and already scanned. Rebuilding here would risk pulling a newer dependency version than the one staging just verified. It would quietly reintroduce the exact drift problem section 4.3 covers.

This absence is deliberate and worth noticing specifically. A newcomer copying the staging job as a template for production would naturally add checkout and npm install back in without realizing that quietly reintroduces the drift risk this whole design avoids.

```yaml
  deploy-production:
    needs: deploy-staging
    runs-on: ubuntu-latest
    environment: production
    steps:
      - uses: actions/download-artifact@v4
        with:
          name: app-build
      - name: Deploy to production
        uses: appleboy/scp-action@v0.1.7
        with:
          host: ${{ secrets.PROD_HOST }}
          username: ubuntu
          key: ${{ secrets.SERVER_SSH_KEY }}
          source: app.tar.gz
          target: ~/deploy-demo-app/
```

![Every push auto deploys to staging but production only receives that same build after a manual approval](../images/devops-engineering-project-complete-cicd-pipeline-with-github-actions/1787130367735-135553182.png)

*This is exactly what environment: production paired with the required reviewer rule enforces.*

### Step 13: Push and Watch the Pipeline Pause for Approval

```bash
git add .
git commit -m "Test the full pipeline"
git push origin main
```

> 💡 **Verify**
> 
> Open the Actions tab. Every job through deploy-staging should complete automatically. deploy-production should show Waiting with a visible Review deployments button.

Click Review deployments then Approve and deploy to let the job continue.

### Step 14: Extract and Restart on Production

Add the final step that unpacks the deployed artifact and restarts the production app.

```yaml
      - name: Extract and restart
        uses: appleboy/ssh-action@v1
        with:
          host: ${{ secrets.PROD_HOST }}
          username: ubuntu
          key: ${{ secrets.SERVER_SSH_KEY }}
          script: |
            cd ~/deploy-demo-app
            cp app.js app.js.previous
            tar -xzf app.tar.gz
            pm2 restart deployapp
```

Saving app.js.previous right before overwriting it is what makes step 16's rollback possible without needing git at all on the production server.

### Step 15: Add a Production Health Check

```yaml
      - name: Health check production
        id: prod-health
        uses: appleboy/ssh-action@v1
        with:
          host: ${{ secrets.PROD_HOST }}
          username: ubuntu
          key: ${{ secrets.SERVER_SSH_KEY }}
          script: curl -f http://localhost:3000/health
```

Giving this step an explicit id lets a later step check whether it specifically succeeded or failed. The rollback step in the next section depends on exactly that.

### Step 16: Add Automatic Rollback on a Failed Health Check

Add a final conditional step that only runs when the health check above it failed. This ties back to the concept from section 3.9.

```yaml
      - name: Rollback on failure
        if: failure()
        uses: appleboy/ssh-action@v1
        with:
          host: ${{ secrets.PROD_HOST }}
          username: ubuntu
          key: ${{ secrets.SERVER_SSH_KEY }}
          script: |
            cd ~/deploy-demo-app
            cp app.js.previous app.js
            pm2 restart deployapp
```

![A failed health check triggers a step that restores the previous version and restarts the app automatically](../images/devops-engineering-project-complete-cicd-pipeline-with-github-actions/1787130367671-466582120.png)

*This is exactly what if: failure() combined with the saved previous file just enabled.*

### Step 17: Prove the Rollback Works

Deliberately break the app to trigger a real rollback instead of only trusting the logic on paper.

> **Never Test Rollback Only in Theory**
> 
> A rollback path that has never been triggered is not a verified safety net. It is an assumption. Step 17's deliberate break is what turns that assumption into a proven fact.

```javascript
app.get('/health', (req, res) => {
  res.status(500).send('Broken on purpose');
});
```

```bash
git add .
git commit -m "Break health check on purpose"
git push origin main
```

> 💡 **Verify**
> 
> Approve the production deploy when prompted. The health check step should fail and the rollback step should run right after it. It restores the previous working app.js automatically.

Fix the health route back to returning 200 and push again to restore the pipeline to a normal working state.

### Step 18: Add a Pipeline Result Notification

Add a final job that reports success or failure to a webhook regardless of which earlier job ran. This ties back to the concept from section 3.10.

```yaml
  notify:
    needs: [deploy-production]
    if: always()
    runs-on: ubuntu-latest
    steps:
      - name: Send notification
        run: |
          curl -X POST -H 'Content-type: application/json' \
            --data "{\"text\":\"Pipeline finished with status: ${{ needs.deploy-production.result }}\"}" \
            "${{ secrets.WEBHOOK_URL }}"
```

if: always() is what makes this job run even when an earlier job in the chain failed. A failure notification matters just as much as a success one.

### Step 19: Review the Full Pipeline Visualization

Open any completed run in the Actions tab and look at its visual graph view.

> 💡 **Verify**
> 
> You should see every job from lint through notify laid out as a connected graph. deploy-production should be visibly gated behind the approval icon from step 12.

### Step 20: Add a Concurrency Guard

Two rapid pushes could otherwise trigger two overlapping pipeline runs racing toward the same production deploy.

```yaml
concurrency:
  group: full-pipeline
  cancel-in-progress: false
```

### Step 21: Restrict Which Branches Can Deploy to Production

Add a deployment branch policy on the production environment so it physically cannot be targeted by anything other than main. This ties back to the concept from section 3.13.

```yaml
# Configured in Settings and Environments, not inside the workflow file itself
# Deployment branches and tags: Selected branches and tags
# Add rule: main
```

*Set this inside the production environment's own settings page*

### Step 22: Add a Wait Timer as a Second Protection Layer

A wait timer adds a fixed cooling off period on top of the required reviewer rule. This ties back to the concept from section 3.14.

```yaml
# Also configured in Settings and Environments
# Wait timer: 5 (minutes)
```

*Set this alongside the required reviewers rule on the production environment*

> **Two Layers Together**
> 
> Required reviewers and a wait timer can both be active on the same environment at once. The job waits for whichever condition finishes last. This gives production two independent layers of protection instead of one.

### Step 23: Debug a Failed Job From Its Logs

Every job's logs stay attached to its run permanently. Open the Actions tab click a failed run then click the specific failed job to expand its full log.

```bash
# Inside the expanded log look for the exact line starting with Error
# or a non zero exit code printed right before the job stopped
```

The very first red line in a failed step's log is almost always the real cause. Everything printed after it is usually just the shell reporting that the earlier command already failed.

Scrolling straight to the bottom of a long log and reading upward from there is usually faster than reading top to bottom. The actual failure is almost always near the very end right before the job stops.

### Step 24: Manually Re-Run a Single Failed Job

A flaky network blip does not always mean your code is broken. GitHub lets you re-run just the one job that failed instead of the entire pipeline from the start.

> **Re-Run Sparingly**
> 
> Re-running a job to make a real failure disappear without understanding why it failed just delays the same problem to the next deploy. Only re-run when you have a specific reason to suspect a transient issue like a network timeout.

> 💡 **Verify**
> 
> Open a completed run click the three dot menu next to a failed job and choose Re-run this job. Only that one job runs again while every already-successful job's results stay untouched.

### Step 25: View Deployment History Per Environment

GitHub tracks every deploy to every environment separately from the workflow runs themselves.

This same page is often the fastest way to answer the question which commit is live right now on production. It is faster than reconstructing the answer from workflow run history alone.

Open your repository's main page then click Environments in the right sidebar. Clicking into staging or production shows a complete timeline of every deploy that environment has ever received. That includes exactly which commit each one shipped.

### Step 26: Verify the Deployed Artifact Matches the Build

Confirm the file that landed on the server is byte for byte the same file the build job produced instead of assuming the copy step worked correctly.

```bash
sha256sum app.tar.gz
```

> **When This Matters**
> 
> A checksum mismatch is rare but real. A flaky network connection between the runner and the server or an interrupted upload are the two most common causes. This single command rules both out in seconds instead of guessing.

Compare this against the checksum shown in the build job's own log output for the same artifact. A mismatch would point at a corrupted transfer rather than a code problem. That distinction matters when debugging a strange production issue.

> 💡 **Verify**
> 
> Both checksums should match exactly. If they do not the deploy itself is suspect even if every workflow step reported success.

### Step 27: Clean Up Old Artifacts

Uploaded artifacts count against your GitHub storage quota and accumulate with every single run.

A public repository on GitHub gets a generous default storage allowance. A private repository's quota is shared across every workflow in the same account. That makes a sensible retention window worth setting from the very first pipeline you write.

```yaml
  build:
    needs: security
    runs-on: ubuntu-latest
    steps:
      - uses: actions/checkout@v4
      - uses: actions/setup-node@v4
        with:
          node-version: 20
      - run: npm install
      - run: tar -czf app.tar.gz app.js package.json package-lock.json node_modules
      - uses: actions/upload-artifact@v4
        with:
          name: app-build
          path: app.tar.gz
          retention-days: 7
```

retention-days limits how long GitHub keeps this artifact before deleting it automatically. Seven days is more than enough time to debug a recent deploy without letting storage grow forever.

---

## 6. Testing the Full Setup

This checklist assumes a fresh push through the entire pipeline. Run through it once end to end rather than checking individual pieces in isolation. A real deploy failure often only shows up when every stage runs together in sequence.

Before calling this project done run through every check below in order. This is exactly how a real staged deployment pipeline gets verified before it is considered production ready.

![Lint test security scan and build feed a staging deploy with a health check then approval gates production with its own health check](../images/devops-engineering-project-complete-cicd-pipeline-with-github-actions/1787130367846-832799692.png)

*Every piece you built in this project chained together into one path.*

- A push to main automatically runs lint the full test matrix and the security scan
- The build job produces one artifact that both deploy jobs reuse without rebuilding
- Staging deploys automatically and its health check passes
- Production visibly pauses waiting for a manual approval
- Approving the deploy ships the exact same artifact staging already verified
- Breaking the health endpoint on purpose triggers an automatic rollback
- The notification step fires with the correct final status either way

```bash
curl -I http://localhost:3000/health
```

> 💡 **Verify**
> 
> This should return status 200 confirming production is currently healthy. That could be from a normal deploy or a rollback that just ran.

---

## 7. Troubleshooting Common Issues

Every issue below was reproduced deliberately while building this exact pipeline and not guessed at. If something else breaks the log reading habit from step 23 is the fastest way to find the real cause on your own.

1. deploy-production never shows a Review deployments button. Confirm the job's environment field is spelled exactly production and that the required reviewer rule was saved in Settings and Environments.
2. Build matrix only shows one Node version instead of three. Confirm the strategy and matrix keys are indented correctly under the test job and not accidentally nested under a single step.
3. Artifact download fails in the deploy job. Confirm the artifact name in download-artifact matches the name used in upload-artifact exactly. A mismatch here is the most common cause.
4. Health check always fails even though the app looks fine manually. Confirm the port in the curl command matches the actual port that specific server's app is running on. Staging and production commonly use different ports.
5. Rollback step never runs even after a real failure. Confirm if: failure() is on the rollback step itself and not accidentally placed on the health check step above it.
6. Notification never fires after a failed run. Confirm if: always() is present on the notify job. Without it a job is skipped entirely whenever any of its dependencies fail.

---

## 8. Cleaning Up

Every server credential created for this project stays valid until you revoke it by hand. That includes the deploy key from the Git project and the SSH key from the earlier GitHub Actions project.

Stop both the staging and production apps once you are done practicing.

```bash
pm2 stop staging-app deployapp
pm2 delete staging-app deployapp
```

> **Billing Reminder**
> 
> If you launched real AWS EC2 instances for this project terminate them from the console once you are fully done. A stopped instance on some instance types can still be billed for its attached storage.

> **Rotate Test Credentials**
> 
> If any secret used in this project was ever pasted somewhere outside GitHub's own secret storage while testing generate a fresh one and update the secret rather than reusing a value that may have leaked.

---

## 9. What You Learned

This project covered a lot of ground compared to the earlier single stage pipelines. Reading back through this list is a good way to confirm every piece truly clicked before moving on to the next project.

- Why a real pipeline separates staging from production instead of deploying straight to one server
- How a build matrix tests multiple runtime versions in one workflow run
- How code coverage and a security scan act as automated quality gates
- How building once and passing an artifact keeps every environment running identical code
- How environment protection rules pause a job for a real human approval
- How a health check confirms a deploy worked instead of just assuming success
- How automatic rollback turns a bad deploy into a brief blip instead of an outage
- How to notify a team of a pipeline's final result regardless of success or failure

---

## 10. Next Steps

> **This Is a Real Pattern**
> 
> Every piece built in this project ties together. Staged environments artifact reuse manual approval and automatic rollback mirror how real companies run production deploys. Nothing here was simplified away for the sake of the tutorial.

Once this feels comfortable push yourself a little further with these natural follow ups.

- Move this same pipeline onto Kubernetes instead of PM2 managed servers
- Add a canary deployment step that shifts a small percentage of traffic before a full production rollout
- Store deploy history and rollback targets in a proper database instead of a single previous file copy
- Add integration tests that run against the actual staging deployment before approving production

Each of these four extensions builds naturally on a concept already covered in this project rather than introducing something unrelated. Canary deployment for instance is really just a more gradual version of the same staged rollout pattern used here.
