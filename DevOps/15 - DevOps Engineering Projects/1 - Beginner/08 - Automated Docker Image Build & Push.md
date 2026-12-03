# Automated Docker Image Build & Push

*DevOps Engineering Projects › beginner*

Source: https://algorithmxlr8.io/devops/engineering/home/projects/devops-engineering-project-automated-docker-image-build-push

Imagine you containerized your app in an earlier project and automated deployment with GitHub Actions in another. There is still one manual gap left. The image itself still gets built by hand with docker build whenever you remember to run it. The server still needs someone to manually pull the new image after that.

This project closes that gap completely. The moment you push code GitHub Actions builds a fresh Docker image tags it with the exact commit that produced it pushes it to Docker Hub and then tells your server to pull that exact image and restart the container. No human ever runs docker build again.

You will connect everything from the Dockerize a Simple Web Application project and the Basic GitHub Actions CI Pipeline project into one single automatic pipeline. Every workflow line is explained before you write it.

![A push triggers an image build in CI which gets pushed to Docker Hub then pulled and restarted on the server](../images/devops-engineering-project-automated-docker-image-build-push/1787129266438-916953451.png)

*This closes the last manual gap left after the earlier Docker and GitHub Actions projects.*

---

## 1. What You Will Build

> 💡 **Overview**
> 
> A GitHub Actions pipeline that builds a Docker image on every push tags it with the commit SHA pushes it to Docker Hub then automatically deploys it to a real server.- Understand why an image should be built in CI and not by hand on the server
> - Store Docker Hub credentials safely as GitHub Secrets
> - Build a Docker image automatically inside a GitHub Actions workflow
> - Tag an image using the exact git commit SHA for full traceability
> - Push the built image to Docker Hub automatically on every push
> - Use build caching inside the workflow to speed up repeated builds
> - SSH into the server and pull the freshly built image automatically
> - Restart a container with zero manual docker build ever run on the server
> - Shrink an image with a multi-stage Dockerfile
> - Roll back instantly to a previous image tag if something breaks
> 

---

## 2. Prerequisites

- The Dockerize a Simple Web Application project already completed. That means a working Dockerfile and a Docker Hub account
- The Basic GitHub Actions CI Pipeline project already completed. That means an SSH key GitHub Actions can use to reach your server
- A Linux server running Ubuntu 22.04 with Docker already installed
- About 60 to 90 minutes of free time to go through every step without rushing

---

## 3. Concepts You Should Know First

This section explains every idea this project depends on in plain language before you touch a single line of workflow YAML. If you already run automated image builds every day feel free to skip ahead to the architecture section.

### 3.1 What Is a Docker Hub Access Token

An access token is a generated credential you use instead of your real Docker Hub password when logging in from a script or a workflow. It can be revoked individually at any time without changing your actual account password.

Losing track of an old unused token is fine as long as it stays revoked. Losing track of your real account password is a much bigger problem since it likely protects far more than just this one repository.

### 3.2 What Is docker/build-push-action

This is a ready made GitHub Action published by Docker itself that handles building an image and pushing it to a registry in one single workflow step. It replaces writing raw docker build and docker push commands by hand inside the workflow.

Writing the equivalent by hand would mean several raw docker build and docker push commands plus manual login handling. One well maintained action replaces all of that with a handful of clearly named fields.

### 3.3 What Is Build Caching in CI

A workflow runner starts completely fresh every single time with no memory of previous runs. Build caching stores image layers from a previous build somewhere outside that fresh runner so a later build can reuse them instead of rebuilding everything from scratch every time.

### 3.4 What Is Tagging by Commit SHA

A commit SHA is the unique identifier Git already gives every single commit. Tagging an image with that exact SHA means you can always trace a running container back to the exact line of code that produced it with zero ambiguity.

A short seven character prefix of the full SHA is usually unique enough for a single repository. Most teams display that short version in dashboards and logs even though the full SHA is what git and Docker both use internally.

### 3.5 What Is the latest Tag and Why It Is Risky

latest is just a plain text tag with no special meaning to Docker itself. It commonly points at whichever image was pushed most recently. That also means you can never tell from the tag alone which commit produced whatever is currently running.

It still has real uses. Someone browsing Docker Hub manually or trying your image for the first time benefits from a predictable latest tag existing. That is exactly why step 6 pushes it alongside the SHA tag rather than instead of it.

### 3.6 What Is a Container Restart Policy

A restart policy tells Docker what to do if a container stops unexpectedly. Setting it to always makes Docker bring the container back up on its own after a crash or even after the whole server reboots. No PM2 or any other separate process manager is needed.

Docker offers a few restart policy values beyond always. on-failure only restarts a container that exited with an error. unless-stopped behaves like always but respects a container you deliberately stopped by hand until you start it again yourself.

### 3.7 What Is Buildx

Buildx is Docker's modern builder engine already included by default in docker/build-push-action. It supports build caching and building for multiple CPU architectures at once. Both get used later in this project.

A plain docker build command on an older Docker install would not understand cache-from or cache-to at all. That is exactly why build-push-action sets up Buildx automatically behind the scenes before running anything.

### 3.8 What Is a Multi-Stage Build

A multi-stage Dockerfile uses more than one FROM instruction. An early stage can install every build tool needed to compile or prepare your app while the final stage copies over only the finished result. This leaves every build tool behind and produces a much smaller final image.

For this small Node.js app the size difference is modest since npm install is the only real build step. A compiled language like Go or a frontend build step like a React production bundle sees a far bigger drop from this same technique.

### 3.9 What Is Sudo

Installing Docker and managing system level services both need administrator rights. sudo stands for superuser do. It temporarily runs a single command with full administrator rights after checking your password.

### 3.10 What Is CPU Architecture Compatibility

An image built for one CPU architecture will not run on a different one. GitHub's standard runners build for amd64 by default. Most cloud servers including a free tier EC2 t2.micro also run amd64 so this matches automatically. A different server type like an ARM based instance would need a separate build step to match.

### 3.11 What Is a Deploy History

Because every image is tagged with its exact commit SHA Docker Hub's own tag list doubles as a complete deploy history. You can see exactly which commit was live at any point just by checking which SHA tagged image existed on any given date.

---

## 4. Architecture Overview

> 💡 **Overview**
> 
> Every push to main triggers a workflow that builds a fresh image tags it with the commit SHA and pushes it to Docker Hub. A second job then connects to the server over SSH pulls that exact image and restarts the container so the live app matches the code that was just pushed.

![A push builds and tags an image pushes it to Docker Hub then a deploy job pulls it on the server and restarts the container](../images/devops-engineering-project-automated-docker-image-build-push/1787129266719-400268483.png)

*This is the full automated path a code change takes in this project.*

### 4.1 Why Build in CI Instead of on the Server

Building on the server ties up its CPU and memory with compile work while it should be busy serving real traffic. A single small server can also fail a build for reasons that have nothing to do with your code such as running low on memory mid build. A dedicated CI runner builds the image somewhere else entirely and only ever hands the server a finished ready to run image.

### 4.2 How the Server Gets the New Image

The server never runs docker build at all in this project. It only ever runs docker pull to fetch an image that already exists on Docker Hub. It then restarts its container using that freshly pulled image.

### 4.3 What Happens on the First Ever Deploy

The very first time this pipeline runs there is no old container yet for docker stop or docker rm to act on. Both commands would normally fail and stop the script right there. The || true from step 11 catches exactly this case. It lets the workflow continue straight to docker run even when nothing existed to clean up first.

---

## 5. Step by Step Implementation

### Step 1: Confirm Your Existing Setup

Confirm the app from the Docker project still builds locally and that the server still has a container running from that same project.

```bash
cd ~/dockerapp
docker build -t dockerapp:local .
```

> 💡 **Verify**
> 
> The build should finish with Successfully tagged dockerapp:local. This confirms the Dockerfile from the earlier project is still intact and working.

### Step 2: Create a Docker Hub Access Token

Log in to hub.docker.com in your browser then open Account Settings and Security.

- Click New Access Token
- Give it a description such as github-actions-ci
- Set permissions to Read and Write
- Click Generate and copy the token immediately since it will never be shown again

> **Least Privilege**
> 
> If this token were only ever used to push images and never to pull or delete anything a Read Write scope is already the minimum needed. Avoid the broader Admin permission level unless a specific later step truly requires it.

### Step 3: Add Docker Hub Credentials as GitHub Secrets

On GitHub open your repository then go to Settings and Secrets and variables then Actions. Add two secrets.

- DOCKERHUB_USERNAME set to your Docker Hub username
- DOCKERHUB_TOKEN set to the access token you just generated

> **Reuse Existing Secrets**
> 
> SERVER_HOST SERVER_USER and SERVER_SSH_KEY from the earlier GitHub Actions project are already in place and will be reused directly in this workflow with no changes needed.

### Step 4: Create the Workflow File

Create a new workflow file dedicated to this build and push pipeline.

```bash
mkdir -p .github/workflows
nano .github/workflows/build-push.yml
```

### Step 5: Log In to Docker Hub From the Workflow

Start the workflow file with a trigger and a first job that logs in to Docker Hub using the secrets from step 3.

```yaml
name: Build and Push

on:
  push:
    branches:
      - main

jobs:
  build-and-push:
    runs-on: ubuntu-latest
    steps:
      - uses: actions/checkout@v4
      - name: Log in to Docker Hub
        uses: docker/login-action@v3
        with:
          username: ${{ secrets.DOCKERHUB_USERNAME }}
          password: ${{ secrets.DOCKERHUB_TOKEN }}
```

### Step 6: Build and Push With build-push-action

Add the actual build and push step right after the login step. It tags the image with the commit SHA from section 3.4.

```yaml
      - name: Build and push image
        uses: docker/build-push-action@v6
        with:
          context: .
          push: true
          tags: |
            ${{ secrets.DOCKERHUB_USERNAME }}/dockerapp:${{ github.sha }}
            ${{ secrets.DOCKERHUB_USERNAME }}/dockerapp:latest
```

github.sha is a built in value GitHub Actions provides automatically. It contains the exact commit SHA that triggered this run with no extra setup needed to access it.

### Step 7: Understand Every Field in build-push-action

context: . tells it to use the current repository folder as the build context. This is the same folder your local docker build command used in step 1.

push: true tells it to push the finished image instead of only building it locally inside the runner and throwing it away.

tags lists every tag this one build should be pushed under. This workflow pushes two tags from a single build. That means the exact SHA and also latest for convenience.

### Step 8: Push and Watch the Image Build

Commit and push this workflow file.

```bash
git add .github/workflows/build-push.yml
git commit -m "Add automated image build and push"
git push origin main
```

> 💡 **Verify**
> 
> Open the Actions tab and watch the run. Once it finishes visit hub.docker.com open your dockerapp repository and confirm a new tag matching your latest commit SHA now exists.

![The commit SHA that triggered the workflow becomes the exact tag the built image is pushed under](../images/devops-engineering-project-automated-docker-image-build-push/1787129266830-215972749.png)

*This is exactly what github.sha provided in step 6.*

### Step 9: Add Build Caching

Right now every single run rebuilds every layer from zero even if nothing in your Dockerfile changed. Add caching so unchanged layers get reused.

```yaml
      - name: Build and push image
        uses: docker/build-push-action@v6
        with:
          context: .
          push: true
          cache-from: type=gha
          cache-to: type=gha,mode=max
          tags: |
            ${{ secrets.DOCKERHUB_USERNAME }}/dockerapp:${{ github.sha }}
            ${{ secrets.DOCKERHUB_USERNAME }}/dockerapp:latest
```

type=gha stores the cache using GitHub Actions's own cache storage between runs. This ties directly back to the concept covered in section 3.3.

> **Cache Has Limits**
> 
> GitHub Actions caps how much cache storage a repository can use. Once that limit is reached older cache entries get evicted automatically. An extremely large image may not benefit from caching as much as a small one.

![A layer that has not changed since the previous build gets reused from cache instead of rebuilt from scratch](../images/devops-engineering-project-automated-docker-image-build-push/1787129266889-156261143.png)

*This is exactly what the cache-from and cache-to fields you just added enable.*

> 💡 **Verify**
> 
> Push a small unrelated change like editing a comment and watch the workflow run again. It should finish noticeably faster than step 8's first run since most layers now come straight from cache.

### Step 10: Add the Deploy Job

Add a second job that runs after the build finishes. It connects to the server the exact same way the earlier GitHub Actions project did.

```yaml
  deploy:
    needs: build-and-push
    runs-on: ubuntu-latest
    steps:
      - name: Deploy over SSH
        uses: appleboy/ssh-action@v1
        with:
          host: ${{ secrets.SERVER_HOST }}
          username: ${{ secrets.SERVER_USER }}
          key: ${{ secrets.SERVER_SSH_KEY }}
          script: |
            docker pull ${{ secrets.DOCKERHUB_USERNAME }}/dockerapp:${{ github.sha }}
            docker stop dockerapp || true
            docker rm dockerapp || true
            docker run -d --name dockerapp -p 3000:3000 --restart always ${{ secrets.DOCKERHUB_USERNAME }}/dockerapp:${{ github.sha }}
```

![The deploy job pulls the freshly built image stops the old container then runs a fresh container from the new image](../images/devops-engineering-project-automated-docker-image-build-push/1787129266975-864692182.png)

*This is exactly what needs: build-and-push guarantees happens in the right order.*

### Step 11: Understand the Deploy Job's Commands

docker pull fetches the exact same image tag the build job just pushed. It uses github.sha again so the two jobs always agree on precisely which image is meant to go live.

The two || true segments let the workflow continue even if no old container exists yet to stop or remove. This matters the very first time this pipeline ever runs.

--restart always applies the restart policy from section 3.6 directly to the running container. It survives a crash or a server reboot without needing PM2 at all.

### Step 12: Push a Real Change and Watch the Full Pipeline

Change the message in your app's source file then push it.

```bash
git add .
git commit -m "Update app message"
git push origin main
```

> 💡 **Verify**
> 
> Watch the Actions tab. build-and-push should finish first followed by deploy. Once both succeed visit your server's public IP on port 3000 and confirm the new message shows up with zero manual steps.

### Step 13: Roll Back to a Previous Image Tag

Find an earlier commit SHA from your git log then SSH into the server and run that exact tag directly.

```bash
git log --oneline -5
```

```bash
docker pull yourdockerhubusername/dockerapp:<previous-sha>
docker stop dockerapp
docker rm dockerapp
docker run -d --name dockerapp -p 3000:3000 --restart always yourdockerhubusername/dockerapp:<previous-sha>
```

> 💡 **Verify**
> 
> The app should immediately reflect the older commit's content. Confirm this by refreshing the browser.

![A known bad image tag gets replaced by running the container from a previous known good SHA tag instead](../images/devops-engineering-project-automated-docker-image-build-push/1787129267027-668944164.png)

*This is exactly what just brought your app back to a working state.*

### Step 14: Shrink the Image With a Multi-Stage Build

Update the Dockerfile to use two stages. This ties directly back to the concept covered in section 3.8.

```dockerfile
FROM node:20-alpine AS build
WORKDIR /app
COPY package*.json ./
RUN npm install
COPY . .

FROM node:20-alpine
WORKDIR /app
COPY --from=build /app ./
EXPOSE 3000
CMD ["node", "app.js"]
```

The final stage starts fresh from a clean base image and copies over only the finished app folder from the build stage. It leaves behind any build only tooling that stage might have needed.

![A build stage prepares everything needed then a final stage copies only the finished output into a clean small image](../images/devops-engineering-project-automated-docker-image-build-push/1787129267134-866191727.png)

*This is exactly what the two FROM instructions above just set up.*

### Step 15: Confirm the Restart Policy Works

Prove the restart policy from step 10 protects the container by killing it directly and watching Docker bring it back.

```bash
docker kill dockerapp
```

```bash
docker ps
```

> 💡 **Verify**
> 
> dockerapp should already be listed as running again by the time you check. Docker restarted it automatically with no PM2 and no human intervention.

![A crashed container gets restarted automatically by Docker itself when its restart policy is set to always](../images/devops-engineering-project-automated-docker-image-build-push/1787129267083-671969515.png)

*This is exactly what just happened after you killed the container by hand.*

### Step 16: Avoid the latest Tag Trap in Production

Notice the deploy job in step 10 always deploys the exact github.sha tag and never latest even though the build job also pushes a latest tag for convenience. Deploying by SHA guarantees the server always runs precisely the commit that triggered this specific pipeline run and never an unrelated later push that happened to land while this run was still in progress.

### Step 17: Add a Concurrency Guard

Two rapid pushes could otherwise trigger two overlapping deploy jobs racing to restart the same container. Add a concurrency block under the trigger to prevent that.

```yaml
concurrency:
  group: image-deploy
  cancel-in-progress: false
```

### Step 18: Clean Up Old Images on the Server

Every deploy pulls a brand new tag onto the server. Old unused image versions quietly pile up and eat disk space over time.

```bash
docker image prune -a -f --filter "until=168h"
```

> **Schedule This**
> 
> Add this exact command to a cron job the same way the Linux Server Monitoring Script project scheduled its own script. Old images then get cleaned up automatically instead of needing a manual check.

### Step 19: Confirm the Image Runs on Your Server's Architecture

Check your server's CPU architecture directly and compare it against what the workflow built. This ties back to the concept from section 3.10.

```bash
uname -m
```

> 💡 **Verify**
> 
> x86_64 means your server is amd64 matching GitHub's default runner exactly with nothing extra needed. aarch64 instead would mean an ARM server needing docker/build-push-action's platforms field set explicitly to linux/arm64.

### Step 20: Check Image Size Before and After the Multi-Stage Change

Confirm step 14's multi-stage rewrite made a real difference instead of just assuming it did.

```bash
docker images yourdockerhubusername/dockerapp
```

> 💡 **Verify**
> 
> Compare the SIZE column for the image built before step 14 against a fresh push after it. A meaningful drop confirms the multi-stage build is really leaving build tools out of the final image.

---

## 6. Testing the Full Setup

Before calling this project done run through every check below in order. This is exactly how a real image based deployment pipeline gets verified before it is considered production ready.

![A push builds and tags an image pushes it to Docker Hub then pulls and restarts it on the server ending with the app live](../images/devops-engineering-project-automated-docker-image-build-push/1787129267187-810507506.png)

*Every piece you built in this project chained together into one path.*

- A push to main automatically builds and pushes a new image tagged with the commit SHA
- The build job's cache noticeably speeds up a second run with no Dockerfile changes
- The deploy job only starts after the build job succeeds
- The live app reflects the exact content of the latest pushed commit
- docker ps on the server shows the container's restart policy as always
- Killing the container directly brings it back automatically within seconds
- Running an older SHA tag manually rolls the app back correctly

```bash
docker ps
```

> 💡 **Verify**
> 
> The dockerapp container should show a status of Up along with the correct restart policy. This confirms the full pipeline is working end to end.

---

## 7. Troubleshooting Common Issues

1. Build job fails at the login step. Confirm DOCKERHUB_USERNAME and DOCKERHUB_TOKEN are spelled exactly right in both the secret name and the workflow file. Confirm the token in step 2 was generated with Read and Write access.
2. Image builds successfully but never shows up on Docker Hub. Confirm push: true is set in the build-push-action step. A missing or false value silently just builds locally inside the runner and throws the result away.
3. Deploy job fails to pull the image on the server. Manually run the exact same docker pull command from step 10 directly on the server to see the real error. It is often a typo in the username or tag.
4. Cache does not seem to speed anything up on a second run. Confirm both cache-from and cache-to are present. A missing cache-to means nothing ever gets saved for a future run to find.
5. Container restarts in a crash loop after a deploy. Run docker logs dockerapp on the server immediately. The real startup error almost always shows up there even though the container keeps restarting.
6. Rolling back to an older SHA tag fails with a not found error. Old tags can be pruned from Docker Hub's storage over time depending on your plan. Confirm the tag still exists on hub.docker.com before trying to pull it.

---

## 8. Cleaning Up

Stop and remove the running container once you are done practicing.

```bash
docker stop dockerapp
docker rm dockerapp
```

> **Billing Reminder**
> 
> If you launched a real AWS EC2 instance for this project terminate it from the console once you are fully done. A stopped instance on some instance types can still be billed for its attached storage.

---

## 9. What You Learned

- Why building an image in CI beats building it by hand on a live server
- How to store Docker Hub credentials safely as GitHub Secrets
- How to build and push a Docker image automatically using docker/build-push-action
- How tagging by commit SHA makes every deployed image fully traceable
- How build caching speeds up repeated image builds inside a workflow
- How to pull and restart a container on a server automatically over SSH
- How a restart policy keeps a container alive without needing PM2
- How a multi-stage Dockerfile produces a smaller cleaner final image
- How to roll back instantly to a previous image tag if something breaks

---

## 10. Next Steps

Once this feels comfortable push yourself a little further with these natural follow ups.

- Add an automated test job before the build job the same way the Basic GitHub Actions CI Pipeline project did
- Deploy the image to multiple servers at once instead of just one
- Explore Kubernetes as a more advanced way to run and update containers at scale
- Add a Slack notification step that reports whether a build and deploy succeeded or failed
