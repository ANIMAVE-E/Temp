# Git & GitHub Based Deployment

*DevOps Engineering Projects › beginner*

Source: https://algorithmxlr8.io/devops/engineering/home/projects/devops-engineering-project-git-github-based-deployment

Imagine you just fixed a bug in your app. Right now getting that fix onto your server means opening an SFTP client dragging the changed file over by hand and hoping you did not miss one. A week later you cannot even remember which files you changed for that fix.

Git already tracks every change you make with full history. GitHub already stores that history safely online. The missing piece is connecting the two. Your server should pull the exact same code straight from GitHub instead of you copying files by hand.

In this project you will set up a server that can securely pull your code from a private GitHub repository write a small script that deploys the latest version with one command and learn how to roll back instantly if something breaks. Every command is explained before you run it.

![A code push from a laptop lands on GitHub then a pull on the server updates the running app](../images/devops-engineering-project-git-github-based-deployment/1787128611674-525666654.png)

*This two step path replaces manually copying files onto a server.*

---

## 1. What You Will Build

> 💡 **Overview**
> 
> A server that pulls your app's code directly from a private GitHub repository using a secure deploy key. A small script deploys the latest commit with one command.- Launch and connect to a Linux server
> - Create a GitHub repository for a small app
> - Generate an SSH deploy key so the server can pull code privately
> - Clone a repository onto a server
> - Push a code change from your laptop and pull it on the server
> - Write a small deploy script that pulls installs and restarts the app
> - Use .gitignore to keep secrets out of your repository
> - Roll back to a previous commit if a deploy breaks something
> - Deploy only from a specific branch
> - See exactly where this manual approach reaches its limit
> 

---

## 2. Prerequisites

- A Linux server running Ubuntu 22.04. A free tier AWS EC2 t2.micro instance works fine.
- SSH access to that server along with a user that has sudo rights
- A free GitHub account
- Node.js and PM2 already set up on the server. This is covered in the Deploy a Java/Node.js Application on Linux project
- About 60 to 90 minutes of free time to go through every step without rushing

---

## 3. Concepts You Should Know First

This section explains every idea this project depends on in plain language before you touch a single command. If you already use Git and GitHub every day feel free to skip ahead to the architecture section.

### 3.1 What Is Git

Git is a tool that tracks every change made to a set of files over time. It keeps a full history so you can see exactly what changed when it changed and undo any change if it turns out to be wrong.

### 3.2 What Is a Git Repository

A repository is a folder that Git is tracking. It contains your actual files plus a hidden folder called .git that holds the entire history of every change ever made inside that folder.

> **Never Delete .git By Hand**
> 
> The .git folder holds your entire project history. Deleting it does not just undo your last change. It destroys every commit that ever existed for this repository with no way to recover them.

### 3.3 What Is a Commit

A commit is a saved snapshot of your files at one point in time along with a short message describing what changed. Every commit gets a unique identifier so you can always refer back to that exact snapshot later.

Write commit messages that describe what changed and why instead of a plain message like fixed stuff. A clear history of short honest messages is what makes step 14's rollback decision fast instead of guesswork.

### 3.4 What Is a Remote

A remote is a copy of your repository stored somewhere else. Most commonly that means GitHub. git push sends your local commits to a remote and git pull brings any new commits from a remote down to your own copy.

### 3.5 What Is an SSH Key Pair

An SSH key pair is two mathematically linked files. A private key never leaves the machine that created it and a public key gets shared with whoever you want to authenticate with. GitHub can confirm you are who you say you are just by checking that your private key matches a public key it already has on file.

### 3.6 What Is a Deploy Key

A deploy key is an SSH public key added to one single GitHub repository instead of your whole personal account. A server holding the matching private key can pull that one repository without ever having access to your other repositories or your GitHub password.

### 3.7 What Is .gitignore

A .gitignore file lists files and folders that Git should never track. Anything listed there stays on disk but never gets included in a commit. This is exactly how you keep passwords and API keys out of your repository's history.

### 3.8 What Is a Git Branch

A branch is an independent line of development inside the same repository. The main branch usually holds the stable version of your code while a feature branch lets you build and test something new without touching that stable version until you are ready to merge it in.

A tag works differently from a branch. A branch keeps moving forward as new commits land on it. A tag stays fixed on one exact commit forever which is exactly why step 17 uses one to mark a released version.

### 3.9 What Is Sudo

Installing Git and managing system level services both need administrator rights. sudo stands for superuser do. It temporarily runs a single command with full administrator rights after checking your password.

### 3.10 What Is a Merge Conflict

A merge conflict happens when Git cannot automatically combine two changes made to the same lines of the same file. Git pauses and asks you to manually decide which version to keep. This project's server only ever pulls and never edits code locally. A conflict on the server should never happen if you follow the workflow correctly.

---

## 4. Architecture Overview

> 💡 **Overview**
> 
> Every deploy in this project follows the same path. You commit a change on your laptop and push it to GitHub. The server then pulls that exact same commit down using its own deploy key and a small script restarts the app so the new code takes effect.

![A commit is pushed to GitHub then pulled on the server before a deploy script restarts the app](../images/devops-engineering-project-git-github-based-deployment/1787128612053-851112042.png)

*This is the entire path a code change takes in this project.*

### 4.1 Why Pulling Beats Copying Files by Hand

Copying files by hand has no history and no way to know exactly what changed. A git pull always fetches an exact known commit with a clear message attached to it. If a deploy ever goes wrong you know precisely which commit caused it and you can return to the previous one instantly.

### 4.2 Why a Deploy Key Instead of Your Personal Password

Putting your personal GitHub password or a full account level token on a server is risky. If that server is ever compromised an attacker gets access to every repository you own. A deploy key scoped to one single repository limits the damage to just that one project if the key is ever exposed.

### 4.3 What Happens If the Server Has Local Changes

git pull refuses to overwrite a file the server has modified locally instead of silently discarding it. This is a safety feature and not a bug. It is exactly why step 13 has you check git status before every single deploy so a surprising refusal never happens mid deploy.

---

## 5. Step by Step Implementation

### Step 1: Get a Linux Server Ready

If you already have a Linux server with a public IP you can skip ahead to step 2. If not launch a free tier Ubuntu 22.04 EC2 instance from the AWS console.

1. Sign in to the AWS console and search for EC2 in the top search bar
2. Click Launch Instance and give it a name such as my-git-deploy-server
3. Under Application and OS Images pick Ubuntu then select Ubuntu Server 22.04 LTS
4. Under Instance Type pick t2.micro so it stays inside the free tier
5. Under Key Pair click Create New Key Pair name it and download the .pem file
6. Under Network Settings confirm Allow SSH traffic is checked
7. Click Launch Instance then wait for its Instance State column to turn into Running

Lock down the key file's permissions then connect over SSH.

```bash
chmod 400 my-key.pem
ssh -i my-key.pem ubuntu@<your-server-public-ip>
```

> 💡 **Verify**
> 
> You should land on an Ubuntu shell prompt confirming you are connected to your server.

### Step 2: Install Git on the Server

Update the package list then install Git.

```bash
sudo apt update
sudo apt install git -y
```

> 💡 **Verify**
> 
> Run git --version. It should print a version number confirming Git is installed correctly.

### Step 3: Create a GitHub Repository

From your own laptop's browser go to github.com and create a new repository. Keep it private since it will hold your actual application code.

- Click the plus icon in the top right corner and choose New repository
- Name it something like deploy-demo-app
- Set visibility to Private
- Do not add a README or .gitignore yet. You will add those from the server
- Click Create repository

### Step 4: Generate an SSH Deploy Key on the Server

Back on the server generate a fresh SSH key pair dedicated to this one repository. The -f flag names the file and the -N flag sets an empty passphrase since this key will run inside an automated script later.

```bash
ssh-keygen -t ed25519 -f ~/.ssh/deploy_key -N ""
```

Print the public key so you can copy it in the next step.

```bash
cat ~/.ssh/deploy_key.pub
```

### Step 5: Add the Deploy Key to GitHub

Copy the entire output from step 4. On GitHub open your repository then go to Settings and Deploy keys.

- Click Add deploy key
- Give it a title such as production-server
- Paste the public key you copied
- Leave Allow write access unchecked since this server only needs to pull code
- Click Add key

> **Security Note**
> 
> Unchecking write access means even if this key were ever stolen an attacker could only read your code and never push malicious changes back to it.

### Step 6: Clone the Repository onto the Server

Tell SSH to use this specific deploy key whenever it talks to GitHub by adding a small config entry.

```bash
nano ~/.ssh/config
```

```text
Host github.com
  IdentityFile ~/.ssh/deploy_key
  IdentitiesOnly yes
```

Clone the repository using its SSH URL. You will find it on GitHub under the green Code button.

```bash
cd ~
git clone git@github.com:yourusername/deploy-demo-app.git
cd deploy-demo-app
```

![GitHub checks the server's private key against the public deploy key on file before granting pull access](../images/devops-engineering-project-git-github-based-deployment/1787128612154-991175251.png)

*This handshake is what step 6's git clone just relied on.*

### Step 7: Push Your App Code to GitHub From Your Laptop

On your own laptop set up the same small Express app used in earlier projects inside a fresh folder connected to this same repository.

```bash
git clone git@github.com:yourusername/deploy-demo-app.git
cd deploy-demo-app
npm init -y
npm install express
```

Create app.js with a simple server.

```javascript
const express = require('express');
const app = express();
const PORT = process.env.PORT || 3000;

app.get('/', (req, res) => {
  res.send('Version 1 deployed through Git');
});

app.listen(PORT, () => {
  console.log(`Server running on port ${PORT}`);
});
```

Commit and push this first version.

> **Key Scope Reminder**
> 
> Your laptop pushes using your own regular GitHub SSH key or login tied to your full account. The server only ever uses the separate read only deploy key from step 5. Keeping these two completely separate is exactly what limits the blast radius if either machine is ever compromised.

```bash
git add .
git commit -m "Add initial app"
git push origin main
```

### Step 8: Pull the Latest Code on the Server

Back on the server pull the commit you just pushed.

```bash
cd ~/deploy-demo-app
git pull origin main
```

> 💡 **Verify**
> 
> Run ls and confirm app.js and package.json now exist in this folder on the server. They were pulled directly from GitHub with no manual file transfer.

### Step 9: Install Dependencies and Start the App With PM2

Install the dependencies this commit needs then start the app the same way earlier projects did.

```bash
npm install
sudo npm install -g pm2
pm2 start app.js --name deployapp
```

> 💡 **Verify**
> 
> Visit your server's public IP on port 3000 in a browser. You should see Version 1 deployed through Git.

### Step 10: Make a Code Change and Deploy It

On your laptop change the message in app.js to something like Version 2 deployed through Git. Commit and push it.

```bash
git add .
git commit -m "Update to version 2"
git push origin main
```

Back on the server pull and restart.

```bash
cd ~/deploy-demo-app
git pull origin main
pm2 restart deployapp
```

> 💡 **Verify**
> 
> Refresh the browser. It should now show Version 2 deployed through Git. This proves the exact commit you pushed is what is now running.

### Step 11: Write a Deploy Script

Steps 10's three commands are worth turning into one reusable script.

```bash
nano ~/deploy-demo-app/deploy.sh
```

```bash
#!/bin/bash
cd ~/deploy-demo-app
git pull origin main
npm install
pm2 restart deployapp
echo "Deploy finished"
```

Make it executable and run it directly instead of typing every command by hand.

```bash
chmod +x deploy.sh
./deploy.sh
```

![A deploy script pulls the latest code installs dependencies and restarts the app in one single run](../images/devops-engineering-project-git-github-based-deployment/1787128612445-435506031.png)

*This script replaces the three manual commands you ran in step 10.*

### Step 12: Add a .gitignore File

Before this repository grows further make sure node_modules and any secret files never get committed.

```bash
nano .gitignore
```

```text
node_modules
.env
npm-debug.log
```

Commit this file so it applies to every future commit from now on.

```bash
git add .gitignore
git commit -m "Add gitignore"
git push origin main
```

![A file listed in .gitignore stays on disk but never becomes part of any commit](../images/devops-engineering-project-git-github-based-deployment/1787128612562-986367149.png)

*This is exactly how a real .env file with real secrets stays out of your Git history.*

### Step 13: Understand Git Status Before Every Deploy

Before pulling always check what state your local server copy is in.

```bash
git status
```

A clean working tree with nothing to commit means it is safe to pull. Uncommitted local changes on the server are a warning sign. That usually means someone edited a file directly on the server outside of Git which defeats the entire purpose of this workflow.

### Step 14: Roll Back to a Previous Commit

View recent commit history to find the commit you want to return to.

```bash
git log --oneline -5
```

Reset back to a specific earlier commit using the short hash from that log.

```bash
git reset --hard <commit-hash>
pm2 restart deployapp
```

> 💡 **Verify**
> 
> The app should immediately show the older version's content again. Confirm this by refreshing the browser.

![A bad commit is reverted with git reset back to the last known working commit](../images/devops-engineering-project-git-github-based-deployment/1787128612355-946114878.png)

*This is exactly what just brought your app back to its previous working state.*

### Step 15: Deploy From a Specific Branch

Create a feature branch on your laptop for a change you are not ready to put live yet.

```bash
git checkout -b new-feature
```

Make a change commit it and push this branch instead of main.

```bash
git add .
git commit -m "Try a new feature"
git push origin new-feature
```

The server's deploy script only ever pulls main so this branch has zero effect on the live app until it is merged.

![A feature branch only reaches production once it passes review and gets merged into main](../images/devops-engineering-project-git-github-based-deployment/1787128612501-810930887.png)

*This is exactly why pushing to a feature branch just now changed nothing on your live server.*

### Step 16: See the Limits of This Approach

Every deploy so far needed you to personally SSH into the server and run deploy.sh by hand. Nothing happens automatically the moment you push to GitHub. Forget to run the script and the server keeps serving old code indefinitely with no warning.

![A push to GitHub alone does nothing. Someone still has to remember to SSH in and run the deploy script](../images/devops-engineering-project-git-github-based-deployment/1787128612683-47997590.png)

*This exact gap is what the next project's GitHub Actions pipeline closes completely.*

### Step 17: Tag a Release

A branch name changes constantly as new commits land on it. A tag instead points permanently at one exact commit. That makes it a clean way to mark exactly what was live at any point in time.

```bash
git tag -a v1.0 -m "First deployed version"
git push origin v1.0
```

From now on you can always check out this exact tagged commit later even after main has moved far ahead of it.

```bash
git checkout v1.0
```

> 💡 **Verify**
> 
> git tag with no arguments should list v1.0 in the output. This confirms the tag was created and pushed successfully.

---

## 6. Testing the Full Setup

Before calling this project done run through every check below in order. This is exactly how a real deployment gets verified before it is considered production ready.

![A push to GitHub followed by a pull and a PM2 restart on the server ends with the live app updated](../images/devops-engineering-project-git-github-based-deployment/1787128612622-32844690.png)

*Every piece you built in this project chained together into one path.*

- git clone using the deploy key succeeds with no password prompt
- A push from your laptop is pullable on the server with git pull
- ./deploy.sh runs end to end with no errors
- The live app reflects the exact content of the latest pushed commit
- git reset --hard to an older commit followed by a restart reverts the app correctly
- A push to a feature branch has zero effect on the live app
- .env and node_modules never show up in git status as trackable files

```bash
git log --oneline -3
```

> 💡 **Verify**
> 
> The top commit shown here should exactly match whatever the live app is currently displaying in the browser.

---

## 7. Troubleshooting Common Issues

1. git clone or git pull asks for a password instead of using the deploy key. Confirm the ~/.ssh/config file from step 6 exists and points IdentityFile at the exact right key path.
2. Permission denied publickey error when connecting to GitHub. The public key was likely never added to the repository's deploy keys. Or it was added to the wrong repository entirely.
3. deploy.sh fails partway through. Run each line inside it manually one at a time to see exactly which command is failing and why.
4. App still shows old content after a successful git pull. You pulled the code but forgot to restart PM2. pm2 restart deployapp is what loads the new code into the running process.
5. git reset --hard says the commit hash does not exist. Run git fetch first to make sure the server has the full commit history downloaded before trying to reset to an older one.
6. Pushing to a feature branch unexpectedly shows up on the live app. The server's deploy script or a cron job is likely pulling a branch other than main. Double check exactly which branch deploy.sh's git pull line references.

---

## 8. Cleaning Up

Stop the app once you are done practicing.

```bash
pm2 stop deployapp
pm2 delete deployapp
```

> **Billing Reminder**
> 
> If you launched a real AWS EC2 instance for this project terminate it from the console once you are fully done. A stopped instance on some instance types can still be billed for its attached storage.

---

## 9. What You Learned

- How Git tracks changes with full history instead of overwriting files silently
- How an SSH deploy key lets a server pull code without your personal password
- How to clone push and pull between a laptop GitHub and a live server
- How to turn a repeated deploy sequence into one reusable script
- How .gitignore keeps secrets out of your commit history
- How to roll back instantly to a previous working commit
- Why deploying only from a specific branch protects your live app
- Exactly where a manual deploy workflow like this one reaches its limit

---

## 10. Next Steps

Once this feels comfortable push yourself a little further with these natural follow ups.

- Automate this exact deploy with GitHub Actions so a push alone triggers it. This is covered in the Basic GitHub Actions CI Pipeline project
- Add a webhook so GitHub notifies your server the moment new code lands on main
- Protect the main branch on GitHub so nobody can push directly without a review
- Store real secrets like API keys in a proper secrets manager instead of a plain .env file on the server
