# Basic GitHub Actions CI Pipeline

*DevOps Engineering Projects › beginner*

Source: https://algorithmxlr8.io/devops/engineering/home/projects/devops-engineering-project-basic-github-actions-ci-pipeline

Imagine you finished the Git and GitHub deployment project. You can now deploy with a single script instead of copying files by hand. That is real progress. But someone still has to remember to SSH in and run that script every single time. Forget once and the server keeps serving old broken code with nobody noticing.

GitHub Actions removes that last human step. The moment you push to main GitHub itself notices the change spins up a temporary machine runs your tests and if they pass connects to your server and deploys the new code automatically. No SSH session opened by hand and no script run from memory.

In this project you will turn the exact manual deploy workflow from the Git project into something that runs on its own the instant you push. Every workflow line is explained before you write it.

![A git push alone triggers a workflow that deploys over SSH with no human step in between](../images/devops-engineering-project-basic-github-actions-ci-pipeline/1787128928472-124999824.png)

*This is the exact gap the previous Git deployment project ended by pointing at.*

---

## 1. What You Will Build

> 💡 **Overview**
> 
> A GitHub Actions workflow that runs automated tests then deploys your app to a real server over SSH the instant you push to main. Zero manual steps.- Understand the difference between CI and CD
> - Create a GitHub Actions workflow file
> - Trigger a workflow automatically on every push to main
> - Store SSH credentials safely as GitHub Secrets
> - Run automated tests before anything gets deployed
> - SSH into a real server directly from a GitHub Actions runner
> - Automatically pull code and restart the app on every push
> - Watch a live workflow run inside GitHub's Actions tab
> - See exactly what happens when a step fails
> 

---

## 2. Prerequisites

- Everything from the Git & GitHub Based Deployment project already set up. That means the repository the server clone and the deploy.sh script
- A GitHub account with access to that repository's Settings tab
- Basic comfort with YAML and the terminal
- About 60 to 90 minutes of free time to go through every step without rushing

---

## 3. Concepts You Should Know First

This section explains every idea this project depends on in plain language before you touch a single line of workflow YAML. If you already work with GitHub Actions every day feel free to skip ahead to the architecture section.

### 3.1 What Is CI

CI stands for Continuous Integration. It means every code change gets automatically built and tested the moment it is pushed instead of waiting for someone to remember to test it manually later. Catching a broken change early is far cheaper than catching it after it reaches real users.

### 3.2 What Is CD

CD stands for Continuous Deployment. It means a change that passes every automated check gets shipped to a real server automatically with no human clicking a deploy button. CI catches problems early and CD is what ships the good changes.

### 3.3 What Is a Workflow

A workflow is a YAML file living inside a .github/workflows folder in your repository. It describes exactly what should happen and when. That covers everything from running tests to deploying code.

### 3.4 What Is a Runner

A runner is a temporary virtual machine GitHub creates just to execute your workflow. It starts fresh for every single run with none of your previous run's leftover state and gets destroyed the moment the workflow finishes.

Because every run starts completely fresh you cannot rely on anything installed or cached from a previous run unless you explicitly ask for it. This is exactly why step 9's workflow reinstalls dependencies with npm install every single time.

### 3.5 What Is a Job and a Step

A workflow is made of one or more jobs and each job is made of a sequence of steps. Steps inside the same job run in order one after another on the same runner. Separate jobs can run in parallel or depend on each other finishing first.

> **Parallel By Default**
> 
> Two jobs with no needs relationship between them run at the same time on two separate runners. This project's test and deploy jobs are the exception since needs: test forces them to run one after the other on purpose.

### 3.6 What Is a GitHub Secret

A secret is an encrypted value stored inside your repository's settings such as an SSH key or a password. A workflow can use it without ever exposing its real value in your code or in the workflow's logs.

Secrets can be scoped to an entire repository or narrowed down to just one specific environment like production. This gives you finer control over exactly which workflows are allowed to read a given value.

### 3.7 What Is a Workflow Trigger

A trigger defines the exact event that starts a workflow running. That could be a push to a specific branch a pull request being opened or even a manual button click inside GitHub's own interface.

A workflow file can list several triggers at once. That is exactly what step 15 does by keeping the push trigger and adding workflow_dispatch alongside it.

### 3.8 What Is an Action

An action is a reusable packaged step that someone else already built and published. That could be checking out your code or setting up Node.js. Using an existing action saves you from writing that same boilerplate setup logic yourself in every single workflow.

An action's version number after the @ symbol matters. Pinning to a major version like v4 gets you automatic small fixes while staying protected from a sudden breaking change in v5.

### 3.9 What Is YAML

YAML is a plain text format for writing structured data using indentation instead of brackets. Workflow files are written in YAML which means spacing matters. Two spaces at the wrong level can silently change what a step does.

### 3.10 What Is a Concurrency Group

A concurrency group stops two runs of the same workflow from executing at the same time. Without one two quick pushes in a row could trigger two overlapping deploys that race against each other and leave the server in an unpredictable state.

### 3.11 What Is an Artifact

An artifact is a file or folder one job produces that another job in the same workflow can download and use. This project's two jobs do not need one since the deploy job pulls fresh code itself. Bigger pipelines often build once in one job and pass that exact build to a separate deploy job as an artifact.

---

## 4. Architecture Overview

> 💡 **Overview**
> 
> Every push to main triggers a fresh runner. That runner checks out your code runs your tests and only if every test passes connects to your server over SSH and runs the exact same deploy script you wrote by hand in the earlier Git project.

![A push triggers a workflow that checks out code runs tests then SSHes into the server to run the deploy script](../images/devops-engineering-project-basic-github-actions-ci-pipeline/1787128928760-944317031.png)

*This is the entire automated path a code change takes in this project.*

### 4.1 Why Automate What the Git Project Did By Hand

A manual process depends entirely on a human remembering every single step in the right order every single time. Automation removes that dependency completely.

| Manual Deploy From The Git Project | Automated Deploy In This Project |
|---|---|
| Someone has to remember to SSH in | Runs the instant you push with no memory needed |
| No check that the code even works before deploying | Tests must pass before the deploy step runs |
| Delay depends on when a human gets around to it | Deploy starts within seconds of the push |
| Easy to forget entirely | Impossible to forget since GitHub triggers it |

### 4.2 How GitHub Actions Reaches Your Server

The runner needs its own way to log in to your server. This is a completely different SSH key from the deploy key you set up earlier. The Git project's deploy key lets your server pull code from GitHub. This new key lets GitHub Actions log in to your server and run commands there. The two keys point in opposite directions and neither one can be reused for the other's job.

### 4.3 What Happens If the Server Is Unreachable

If the server is down or the network drops mid deploy the ssh-action step fails and the job shows a red X in the Actions tab. Nothing silently succeeds. The previous good deploy stays live on the server since deploy.sh never got a chance to run and overwrite it.

---

## 5. Step by Step Implementation

### Step 1: Confirm Your Server Deploy Setup

Connect to your server and confirm deploy.sh from the Git project still exists and runs cleanly on its own.

```bash
ssh -i my-key.pem ubuntu@<your-server-public-ip>
cd ~/deploy-demo-app
./deploy.sh
```

> 💡 **Verify**
> 
> The script should finish with no errors and Deploy finished printed at the end. This is the exact same output you saw when you first wrote it.

### Step 2: Generate a New SSH Key for GitHub Actions

Generate a brand new key pair on your own laptop specifically for GitHub Actions to use. Do not reuse the deploy key from the Git project since that one only has read access and points the wrong direction.

```bash
ssh-keygen -t ed25519 -f actions_key -N ""
```

Add the new public key to your server's list of accepted logins.

```bash
cat actions_key.pub | ssh -i my-key.pem ubuntu@<your-server-public-ip> "cat >> ~/.ssh/authorized_keys"
```

### Step 3: Add SSH Credentials as GitHub Secrets

On GitHub open your repository then go to Settings and Secrets and variables then Actions. Add three separate secrets.

- SERVER_HOST set to your server's public IP address
- SERVER_USER set to ubuntu
- SERVER_SSH_KEY set to the entire contents of actions_key. That is the private key file from step 2 and not the .pub file

> **Copy the Whole File**
> 
> Print the private key with cat actions_key and copy every line including the BEGIN and END markers exactly as they appear. A partial copy will fail to authenticate.

> **Never Echo a Secret**
> 
> Never add a debug step that prints a secret directly even temporarily while troubleshooting. GitHub automatically masks a secret's exact value in logs only when it is referenced normally. A workaround like splitting the string across multiple echo commands can defeat that masking entirely.

![A secret stored in GitHub gets injected as an environment variable at runtime and never appears in any log](../images/devops-engineering-project-basic-github-actions-ci-pipeline/1787128928933-893030590.png)

*This is exactly how SERVER_SSH_KEY reaches the workflow safely.*

### Step 4: Create the Workflow Folder and File

Workflows live in a specific folder GitHub looks for automatically. Create it inside your project's repository on your laptop.

```bash
mkdir -p .github/workflows
nano .github/workflows/deploy.yml
```

### Step 5: Write a Minimal Workflow First

Start with the smallest possible workflow just to prove the trigger itself works before adding anything complex.

```yaml
name: CI Pipeline

on:
  push:
    branches:
      - main

jobs:
  test:
    runs-on: ubuntu-latest
    steps:
      - run: echo "Workflow triggered successfully"
```

Commit and push this file.

```bash
git add .github/workflows/deploy.yml
git commit -m "Add first workflow"
git push origin main
```

### Step 6: Watch It Run

On GitHub open your repository's Actions tab.

> 💡 **Verify**
> 
> A new run titled Add first workflow should appear within a few seconds showing a green checkmark once finished. Click into it and open the test job to see Workflow triggered successfully printed in the logs.

![GitHub spins up a fresh runner for the triggered workflow executes every step then destroys that runner](../images/devops-engineering-project-basic-github-actions-ci-pipeline/1787128928848-596098359.png)

*This entire lifecycle just happened behind the scenes for your first run.*

### Step 7: Understand Every Line of the Workflow File

name is just a label shown in the Actions tab. The on block defines the trigger. Here that means any push to the main branch as covered in section 3.7.

jobs lists every job in this workflow. Here that means one job named test. runs-on picks which type of runner GitHub should use. ubuntu-latest is the standard choice for most projects.

steps lists the sequence of actions inside that job. The run keyword executes a plain shell command directly on the runner.

### Step 8: Add a Real Test to the App

Before the pipeline can meaningfully gate anything the app needs a real test. Add Node's own built in test runner which needs no extra dependency installed.

```bash
mkdir -p test
nano test/basic.test.js
```

```javascript
const test = require('node:test');
const assert = require('node:assert');

test('sanity check passes', () => {
  assert.strictEqual(1 + 1, 2);
});
```

Add a test script to package.json so npm test knows what to run.

```json
"scripts": {
  "test": "node --test"
}
```

```bash
npm test
```

> 💡 **Verify**
> 
> You should see 1 test passing printed locally before you ever commit this. Never add a test to a pipeline without confirming it passes on your own machine first.

### Step 9: Expand the Workflow to Check Out and Test the Code

The step from step 5 never even touched your real code. Replace the workflow with one that checks out the repository installs dependencies and runs the real test suite.

```yaml
name: CI Pipeline

on:
  push:
    branches:
      - main

jobs:
  test:
    runs-on: ubuntu-latest
    steps:
      - uses: actions/checkout@v4
      - uses: actions/setup-node@v4
        with:
          node-version: 20
      - run: npm install
      - run: npm test
```

actions/checkout@v4 and actions/setup-node@v4 are both actions from section 3.8 published by GitHub itself. They save you from writing that setup logic by hand.

```bash
git add .
git commit -m "Run real tests in the workflow"
git push origin main
```

> 💡 **Verify**
> 
> Open the Actions tab again. The run should show actions/checkout and actions/setup-node as separate steps followed by your test passing.

### Step 10: Add the Deploy Job

Add a second job that only runs once the test job finishes successfully. It uses the appleboy/ssh-action to run your deploy script remotely.

```yaml
  deploy:
    needs: test
    runs-on: ubuntu-latest
    steps:
      - name: Deploy over SSH
        uses: appleboy/ssh-action@v1
        with:
          host: ${{ secrets.SERVER_HOST }}
          username: ${{ secrets.SERVER_USER }}
          key: ${{ secrets.SERVER_SSH_KEY }}
          script: |
            cd ~/deploy-demo-app
            ./deploy.sh
```

needs: test is what forces this job to wait for the test job to succeed first. This ties directly back to the job and step relationship from section 3.5.

![The runner loads the private key from a secret connects over SSH and executes the deploy script remotely](../images/devops-engineering-project-basic-github-actions-ci-pipeline/1787128929103-280634059.png)

*This is exactly what the deploy job's ssh-action step does under the hood.*

### Step 11: Push a Real Code Change and Watch It Deploy Automatically

Change the message in app.js on your laptop then push it.

```bash
git add .
git commit -m "Update app message"
git push origin main
```

> 💡 **Verify**
> 
> Watch the Actions tab. test should run first followed by deploy once it succeeds. Once both finish refresh your live app in the browser and confirm the new message shows up with zero manual steps from you.

### Step 12: Make a Test Fail on Purpose

Break the test on purpose to prove the pipeline protects your live app.

```javascript
assert.strictEqual(1 + 1, 3);
```

```bash
git add .
git commit -m "Introduce a broken test"
git push origin main
```

> 💡 **Verify**
> 
> The test job should fail with a red X. Critically the deploy job never even starts. Your live app keeps running the last good version untouched.

![A failing test stops the workflow completely so a broken deploy step never runs](../images/devops-engineering-project-basic-github-actions-ci-pipeline/1787128929050-842051357.png)

*This is exactly what just protected your live app from the broken commit.*

Fix the test back to the correct assertion and push again to restore the pipeline to a working state.

```javascript
assert.strictEqual(1 + 1, 2);
```

### Step 13: Restrict the Workflow to Only the main Branch

The on.push.branches setting from step 9 already limits this. Confirm it by pushing to a different branch and watching nothing happen.

```bash
git checkout -b test-branch
git commit --allow-empty -m "Test branch push"
git push origin test-branch
```

> 💡 **Verify**
> 
> Check the Actions tab. No new run should appear for this push. This confirms the branch filter from on.push.branches is working correctly.

![A push event only triggers the deploy job when the branch is main. Anything else gets skipped entirely](../images/devops-engineering-project-basic-github-actions-ci-pipeline/1787128929157-782569092.png)

*This is exactly why pushing to test-branch just now triggered nothing.*

### Step 14: View Workflow History and Logs

Every run stays listed permanently in the Actions tab with its full logs attached.

Click any past run then click into any individual step to see its complete output. This is exactly the kind of detail you would need to debug why a specific deploy failed weeks after it happened.

### Step 15: Add a Manual Trigger

Sometimes you want to redeploy without pushing a new commit. One example is after manually fixing something directly on the server that you now want overwritten with the correct code again. Add a second trigger type alongside the existing push trigger.

```yaml
on:
  push:
    branches:
      - main
  workflow_dispatch:
```

> 💡 **Verify**
> 
> Open the Actions tab and select your workflow from the left sidebar. A Run workflow button should now appear letting you trigger a fresh run on demand.

![A push a pull request or a manual click can all trigger the same workflow depending on which triggers are configured](../images/devops-engineering-project-basic-github-actions-ci-pipeline/1787128928991-548811071.png)

*workflow_dispatch is exactly the manual option you just added.*

### Step 16: Add a Concurrency Guard

Prevent two overlapping deploys from ever running at once by adding a concurrency block right under the on trigger. This ties directly back to the concept from section 3.10.

```yaml
concurrency:
  group: production-deploy
  cancel-in-progress: false
```

cancel-in-progress set to false means a second push waits patiently for the first run to finish instead of killing it halfway through a deploy.

### Step 17: Add a Timeout to the Deploy Step

Without a limit a stuck SSH connection could leave a workflow hanging for hours. Add a timeout so a stuck run fails cleanly instead.

```yaml
  deploy:
    needs: test
    runs-on: ubuntu-latest
    timeout-minutes: 5
```

> 💡 **Verify**
> 
> Push a small change and confirm the deploy job still finishes well within the 5 minute limit under normal conditions.

### Step 18: Add a Status Badge to Your README

GitHub can generate a small badge image showing whether the latest run passed or failed. It is useful for anyone glancing at your repository's front page.

```markdown
![CI Pipeline](https://github.com/yourusername/deploy-demo-app/actions/workflows/deploy.yml/badge.svg)
```

Paste this line into your README.md commit it and the badge will update automatically after every future run.

---

## 6. Testing the Full Setup

Before calling this project done run through every check below in order. This is exactly how a real deployment pipeline gets verified before it is considered production ready.

![A push to main triggers tests then an SSH deploy ending with the live app updated with zero manual steps](../images/devops-engineering-project-basic-github-actions-ci-pipeline/1787128929213-94103884.png)

*Every piece you built in this project chained together into one path.*

- A push to main automatically triggers a new workflow run
- The test job runs npm test and reports a real pass or fail result
- The deploy job only starts after the test job succeeds
- A failing test correctly blocks the deploy job from running at all
- A push to any branch other than main triggers nothing
- workflow_dispatch lets you trigger a fresh run manually from the Actions tab
- The live app reflects the exact content of the latest successfully deployed commit

```bash
git log --oneline -3
```

> 💡 **Verify**
> 
> The top commit here should exactly match whatever the Actions tab shows as the most recent successful deploy run.

---

## 7. Troubleshooting Common Issues

1. Workflow never triggers at all after a push. Confirm the file lives at .github/workflows/deploy.yml and not some other path. Confirm the branch you pushed to matches the on.push.branches list.
2. Deploy step fails with a permission or authentication error. Recheck that SERVER_SSH_KEY contains the entire private key file including its BEGIN and END lines. Confirm the matching public key was added to the server's authorized_keys file in step 2.
3. Test job passes locally but fails inside the workflow. The runner starts with a completely clean environment. A missing npm install step or a dependency your laptop has installed globally but the workflow does not are the most common causes.
4. Deploy job runs even though the test job failed. Confirm the deploy job's needs field is spelled exactly needs: test and matches the test job's real name.
5. appleboy/ssh-action reports connected successfully but the app never updates. SSH into the server yourself and run deploy.sh manually to see the real error. ssh-action often only shows a short summary in its own logs.
6. workflow_dispatch button never appears in the Actions tab. Confirm the workflow file with this trigger has been pushed to and merged into the default branch. GitHub only reads triggers from the version of the file on that branch.

---

## 8. Cleaning Up

If you added a test-branch for step 13 delete it once you are done practicing.

```bash
git push origin --delete test-branch
git branch -d test-branch
```

> **Billing Reminder**
> 
> If you launched a real AWS EC2 instance for this project terminate it from the console once you are fully done. A stopped instance on some instance types can still be billed for its attached storage.

---

## 9. What You Learned

- The real difference between continuous integration and continuous deployment
- How to write a GitHub Actions workflow file from scratch
- How jobs and steps run in sequence or in parallel
- How to store SSH credentials safely as GitHub Secrets
- How a failing test blocks a broken deploy from ever reaching your server
- How to SSH into a real server directly from a GitHub Actions runner
- How branch filters control exactly which pushes trigger a workflow
- How to add a manual trigger alongside an automatic one

---

## 10. Next Steps

Once this feels comfortable push yourself a little further with these natural follow ups.

- Automate building and pushing a Docker image inside this same pipeline. This is covered in the Automated Docker Image Build & Push project
- Add a staging environment that deploys automatically while production still requires manual approval
- Run tests against multiple Node.js versions at once using a workflow matrix
- Add a Slack notification step that reports whether a deploy succeeded or failed
