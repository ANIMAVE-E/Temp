# Dockerize a Simple Web Application

*DevOps Engineering Projects › beginner*

Source: https://algorithmxlr8.io/devops/engineering/home/projects/devops-engineering-project-dockerize-a-simple-web-application

Imagine you built a small web app. It works perfectly on your own laptop. You send the exact same code to a friend or push it onto a server and suddenly it breaks with a missing dependency error or the wrong Node version. Your machine and that machine are not identical and the app quietly depended on your machine's specific setup the whole time.

Docker solves this by packaging your app together with everything it needs to run into one single unit called an image. That includes the exact runtime version the exact dependencies and the exact configuration. The image behaves exactly the same no matter which machine runs it.

In this project you will take a simple web app write a Dockerfile for it build an image from that Dockerfile run it as a container and finally push it to a public registry so it can be pulled and run anywhere. Every command is explained before you run it.

![A Docker image built on one laptop runs identically on any server after being pushed and pulled](../images/devops-engineering-project-dockerize-a-simple-web-application/1787128064734-183907076.png)

*This portability is the entire reason Docker exists.*

---

## 1. What You Will Build

> 💡 **Overview**
> 
> A simple Node.js web app packaged into a portable Docker image. It runs as a container locally and gets pushed to Docker Hub so it can be pulled and run identically on any other machine.- Launch and connect to a Linux server
> - Write a simple Node.js web application
> - Install Docker the correct way
> - Write a Dockerfile from scratch line by line
> - Build a Docker image from that Dockerfile
> - Run a container from the image
> - Map a container port to a host port
> - Pass environment variables into a running container
> - Tag an image properly for a registry
> - Push the image to Docker Hub
> - Pull and run that same image on a different machine to prove it behaves identically everywhere
> 

---

## 2. Prerequisites

- A Linux server running Ubuntu 22.04. A free tier AWS EC2 t2.micro instance works fine. A local VM or WSL also works for practice.
- SSH access to that server along with a user that has sudo rights
- Basic comfort with a terminal. You do not need any prior Docker experience
- A free Docker Hub account. It takes under a minute to create at hub.docker.com
- About 60 to 90 minutes of free time to go through every step without rushing

---

## 3. Concepts You Should Know First

This section explains every idea this project depends on in plain language before you touch a single command. If you already work with Docker every day feel free to skip ahead to the architecture section.

### 3.1 What Is a Container

A container is a running process that stays isolated from the rest of the machine. It gets its own filesystem its own set of installed dependencies and its own view of the network. It still shares the same underlying operating system kernel as the host machine. A container behaves like a lightweight independent machine without being one.

### 3.2 What Is a Docker Image

A Docker image is a read only template that contains everything a container needs to run. That includes your application code a runtime like Node.js system libraries and configuration all bundled together. A container is simply a running instance of an image the same way a running program is an instance of a file sitting on disk.

### 3.3 What Is a Dockerfile

A Dockerfile is a plain text file containing a list of instructions that describe how to build an image. Each instruction tells Docker to do one specific thing. That could be installing a base operating system copying your code in or installing dependencies.

### 3.4 What Is a Docker Layer

Every instruction in a Dockerfile creates a separate layer inside the final image. Docker stacks these layers on top of each other and caches each one individually. If only your application code changes between builds Docker can reuse every earlier layer. It only rebuilds the layers after that change which makes repeated builds fast.

### 3.5 What Is a Container Registry

A container registry is a storage service for Docker images. Think of it the same way GitHub stores code repositories. Docker Hub is the most widely used public registry. Pushing an image uploads it there and pulling downloads it. Any machine with Docker installed can then run that exact same image.

### 3.6 What Is Image Tagging

A tag is a label attached to an image usually written as username slash image name colon version. Tags let you keep multiple versions of the same image around at once. Anyone pulling the image knows exactly which version they are getting instead of guessing.

### 3.7 What Is Port Mapping

A container has its own isolated network namespace by default completely separate from the host machine. Port mapping explicitly connects a port on the host machine to a port inside the container. Traffic arriving on the host then reaches the app running inside.

### 3.8 What Is a .dockerignore File

A .dockerignore file lists files and folders that should never be copied into the image during a build. It works the same way a .gitignore file works for git. This keeps node_modules local secrets and other unnecessary files out of your final image.

### 3.9 What Is Sudo

Installing Docker and managing system level services both need administrator rights. sudo stands for superuser do. It temporarily runs a single command with full administrator rights after checking your password.

---

## 4. Architecture Overview

> 💡 **Overview**
> 
> Every container starts the same way. A Dockerfile describes how to build an image. Docker builds that image layer by layer. Running the image creates a container which is an isolated process with its own filesystem that still runs directly on the host machine's kernel.

![A Dockerfile is built into an image which is run as a container that responds on its mapped port](../images/devops-engineering-project-dockerize-a-simple-web-application/1787128065120-2667248.png)

*This is the exact path from source file to a running app.*

### 4.1 Why a Container Is Not a Virtual Machine

A virtual machine and a container both isolate an application but they work in very different ways underneath.

| Virtual Machine | Container |
|---|---|
| Runs its own full operating system and kernel | Shares the host machine's kernel directly |
| Takes minutes to boot up | Starts in under a second |
| Needs gigabytes of disk space per instance | Needs megabytes of disk space per image layer |
| Fully isolated at the hardware level | Isolated at the process level using kernel features |

### 4.2 How Docker Runs a Container Using the Host Kernel

Docker relies on features already built into the Linux kernel called namespaces and cgroups. Namespaces give a container its own isolated view of processes network and filesystem. cgroups limit exactly how much CPU and memory a container is allowed to use. Docker itself does not virtualize anything. It just uses these existing kernel features directly which is why containers start so fast.

---

## 5. Step by Step Implementation

### Step 1: Get a Linux Server Ready

If you already have a Linux server with a public IP you can skip ahead to step 2. If not launch a free tier Ubuntu 22.04 EC2 instance from the AWS console.

1. Sign in to the AWS console and search for EC2 in the top search bar
2. Click Launch Instance and give it a name such as my-docker-server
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
> You should land on an Ubuntu shell prompt that looks like ubuntu@ip-xxx-xx-xx-xx followed by a dollar sign. That confirms you are connected to your server.

### Step 2: Install Docker

Ubuntu's default package repository often carries an older version of Docker. The official Docker installation script adds a real up to date source before installing.

```bash
curl -fsSL https://get.docker.com -o get-docker.sh
```

Run the script it just downloaded.

```bash
sudo sh get-docker.sh
```

### Step 3: Confirm Docker and Add Your User to the Docker Group

Check Docker installed correctly and see its version.

```bash
docker --version
```

By default only root can run Docker commands directly. Add your own user to the docker group so you do not need sudo before every single docker command.

```bash
sudo usermod -aG docker $USER
newgrp docker
```

> 💡 **Verify**
> 
> Run docker ps with no sudo in front of it. If it lists an empty table instead of a permission error your user now has direct Docker access.

### Step 4: Write a Simple Node.js Web Application

Install Node.js first since you need it to test the app outside Docker before containerizing it.

```bash
curl -fsSL https://deb.nodesource.com/setup_20.x | sudo -E bash -
sudo apt install nodejs -y
```

Create a project folder and set up a fresh Node.js project.

```bash
mkdir ~/dockerapp && cd ~/dockerapp
npm init -y
npm install express
```

Create the application file.

```bash
nano app.js
```

Paste this simple server into the file.

```javascript
const express = require('express');
const app = express();
const PORT = process.env.PORT || 3000;

app.get('/', (req, res) => {
  res.send('This app is running inside a Docker container');
});

app.listen(PORT, () => {
  console.log(`Server running on port ${PORT}`);
});
```

Save the file and exit the editor.

### Step 5: Test the App Without Docker First

Confirm the app works before you containerize anything. If something breaks later you will know for certain it is a Docker problem and not an app problem.

```bash
node app.js
```

> 💡 **Verify**
> 
> Server running on port 3000 should print. Press Ctrl C once confirmed to stop it.

### Step 6: Write a Dockerfile

Create a new file named exactly Dockerfile with no file extension in the same folder as app.js.

```bash
nano Dockerfile
```

Paste this into the file.

```dockerfile
FROM node:20-alpine

WORKDIR /app

COPY package*.json ./
RUN npm install

COPY . .

EXPOSE 3000

CMD ["node", "app.js"]
```

### Step 7: Understand Every Line of the Dockerfile

FROM node:20-alpine picks a small pre built base image that already has Node.js 20 installed on a lightweight Linux distribution called Alpine.

WORKDIR /app sets the working directory inside the image. Every instruction after this line runs relative to this folder.

COPY package*.json ./ followed by RUN npm install copies only the dependency list first and installs it before copying the rest of your code. This ordering matters directly because of the layer caching covered in section 3.4 since your dependencies change far less often than your actual code.

COPY . . copies every remaining file from your project folder into the image.

EXPOSE 3000 documents which port the app listens on inside the container. It is informational and does not publish the port on its own.

CMD node app.js is the command that runs the moment a container starts from this image.

### Step 8: Add a .dockerignore File

Without this file Docker would copy your local node_modules folder straight into the build context which is slow and pointless since npm install already rebuilds it fresh inside the container.

```bash
nano .dockerignore
```

```text
node_modules
npm-debug.log
.env
.git
```

### Step 9: Build the Docker Image

Run the build command from inside the same folder as your Dockerfile. The dot at the end tells Docker to use the current folder as the build context.

```bash
docker build -t dockerapp:v1 .
```

> 💡 **Verify**
> 
> Watch each instruction from your Dockerfile print as it runs. The final line should say something like Successfully tagged dockerapp:v1.

![Docker reads a Dockerfile top to bottom and either reuses a cached layer or builds a new one before tagging the final image](../images/devops-engineering-project-dockerize-a-simple-web-application/1787128065262-898563077.png)

*This caching is exactly why step 9 gets noticeably faster on a second run.*

### Step 10: Run a Container From the Image

Start a container from the image you just built.

```bash
docker run dockerapp:v1
```

> 💡 **Verify**
> 
> You should see Server running on port 3000 printed just like the manual run in step 5. This time it is happening entirely inside an isolated container.

![A Docker image is built from stacked layers. A base OS layer a dependencies layer and an application code layer](../images/devops-engineering-project-dockerize-a-simple-web-application/1787128065204-547435837.png)

*Every image you build is really just these layers stacked and cached.*

### Step 11: Map the Container Port to the Host

Stop the previous container with Ctrl C. Start it again this time explicitly mapping a port on the host to the port the app listens on inside the container.

```bash
docker run -p 3000:3000 dockerapp:v1
```

The first number is the host port and the second number is the container port. They do not need to match. Mapping 8080 to 3000 works exactly the same way.

![A request to the host port only reaches the app if Docker has an explicit port mapping to the container port](../images/devops-engineering-project-dockerize-a-simple-web-application/1787128065320-793831185.png)

*Without this mapping step 10's container was completely unreachable from outside.*

### Step 12: Open the Firewall for the App's Port

Just like any other service your app stays invisible from outside until the firewall allows its port through.

```bash
sudo ufw allow 3000
sudo ufw allow OpenSSH
sudo ufw enable
sudo ufw status
```

> **Safety Note**
> 
> If you are on AWS also open inbound port 3000 in the instance security group from the console. The OS firewall and the cloud security group are two separate layers and both need to allow the same port.

### Step 13: Test the Containerized App From a Browser

Open a browser and visit your server's public IP on port 3000.

```text
http://<your-server-public-ip>:3000
```

> 💡 **Verify**
> 
> You should see the message This app is running inside a Docker container in the browser.

### Step 14: Run the Container in Detached Mode

Every container you have run so far ties up your terminal and stops the moment you close the session. This is the exact same weakness a manually started application has outside Docker. The -d flag runs a container in the background instead.

```bash
docker run -d -p 3000:3000 --name myapp dockerapp:v1
```

--name gives the container a friendly name instead of Docker's randomly generated one which makes it far easier to reference in later commands.

### Step 15: View Running Containers and Logs

List every container currently running.

```bash
docker ps
```

The STATUS column shows how long a container has been up and the PORTS column shows its exact port mapping. Now check what the app itself has been printing.

```bash
docker logs myapp
```

Add the follow flag to watch new log lines appear live the same way tail -f works on a plain file.

```bash
docker logs -f myapp
```

### Step 16: Pass Environment Variables Into the Container

The -e flag sets an environment variable inside the container at start time without ever changing your source code or your Dockerfile.

```bash
docker stop myapp && docker rm myapp
docker run -d -p 3000:3000 --name myapp -e NODE_ENV=production dockerapp:v1
```

![The -e flag passes a variable into the container at start time which the app reads through process.env](../images/devops-engineering-project-dockerize-a-simple-web-application/1787128065640-953211690.png)

*This is exactly how you would set a real database URL or API key without hardcoding it.*

### Step 17: Stop and Remove a Container

A container needs to be stopped before it can be removed.

```bash
docker stop myapp
```

Removing it frees up the name so you can reuse it for a fresh container later.

```bash
docker rm myapp
```

![A container moves from created to running to stopped to removed as you run each Docker command](../images/devops-engineering-project-dockerize-a-simple-web-application/1787128065500-907112603.png)

*Every container you touch in this project moves through exactly these four states.*

### Step 18: Tag the Image Properly

A tag needs to start with your own Docker Hub username so Docker Hub knows which account it belongs to when you push it.

```bash
docker tag dockerapp:v1 yourdockerhubusername/dockerapp:v1
```

### Step 19: Push the Image to Docker Hub

Log in to Docker Hub from the terminal first.

```bash
docker login
```

Push the tagged image.

```bash
docker push yourdockerhubusername/dockerapp:v1
```

![docker push uploads the image to Docker Hub where docker pull on another machine downloads the identical image](../images/devops-engineering-project-dockerize-a-simple-web-application/1787128065444-164082292.png)

*The image you just pushed is now available to any machine with Docker installed.*

### Step 20: Pull and Run the Image on a Fresh Machine

This step proves the whole point of the project. Pulling on a different server or even your own laptop with Docker installed produces the exact same working app with zero setup beyond Docker itself.

```bash
docker pull yourdockerhubusername/dockerapp:v1
docker run -d -p 3000:3000 yourdockerhubusername/dockerapp:v1
```

> 💡 **Verify**
> 
> Visit that machine's address on port 3000. You should see the exact same message with zero manual setup beyond installing Docker and running these two commands.

### Step 21: Clean Up Unused Images and Containers

Over time old images and stopped containers pile up and quietly eat disk space.

```bash
docker system prune -a
```

> **Caution**
> 
> This command removes every stopped container and every image not currently used by a running container. Confirm nothing important is stopped but still needed before running it.

---

## 6. Testing the Full Setup

Before calling this project done run through every check below in order. This is exactly how a real deployment gets verified before it is considered production ready.

![The full path from Dockerfile through build tag push pull and run ending in the same app running identically](../images/devops-engineering-project-dockerize-a-simple-web-application/1787128065699-150443104.png)

*Every piece you built in this project chained together into one path.*

- docker build completes with no errors and tags the image
- docker run -p 3000:3000 responds correctly in a browser
- docker ps shows the container as up and healthy
- docker logs myapp shows real request activity
- An environment variable set with -e shows up correctly inside the running app
- docker push succeeds and the image appears on your Docker Hub profile
- Pulling that same image on a separate machine and running it works with zero code changes

```bash
docker ps
```

> 💡 **Verify**
> 
> Your container should show a STATUS of Up along with the correct PORTS mapping. If STATUS instead shows Restarting check docker logs immediately for the real error.

---

## 7. Troubleshooting Common Issues

1. docker command not found right after installing it. Log out and log back in over SSH once so your shell session picks up the new docker group membership from step 3.
2. Build fails during npm install inside the container. Confirm package.json exists in the build context and that the build machine has internet access. npm install needs to reach the real npm registry.
3. Container exits immediately after docker run with no error visible. Run docker logs on that container immediately. The real crash reason almost always shows up there even after the container has already stopped.
4. Port mapping works with curl on the server itself but not from a browser on another machine. This is almost always a firewall problem and not a Docker problem. Recheck both ufw status and your cloud security group.
5. docker push fails with a denied or access forbidden error. The tag's username must exactly match the account you ran docker login with. A typo in the username is the most common cause.
6. Code changes do not show up after rebuilding the image. An old container built from the previous image is often still running. Stop and remove it then run a fresh container from the newly built image.

---

## 8. Cleaning Up

Stop and remove the running container once you are done practicing.

```bash
docker stop myapp
docker rm myapp
```

> **Billing Reminder**
> 
> If you launched a real AWS EC2 instance for this project terminate it from the console once you are fully done. A stopped instance on some instance types can still be billed for its attached storage.

---

## 9. What You Learned

- The real difference between a container and a virtual machine
- How to install Docker and manage it without sudo on every command
- How to write a Dockerfile line by line and understand what each instruction does
- How Docker layers and caching make repeated builds fast
- How to build tag and run a Docker image
- How port mapping connects a host port to a container port
- How to run a container in detached mode and read its logs
- How to pass environment variables into a container without touching your code
- How to push an image to Docker Hub and pull it on a completely different machine

---

## 10. Next Steps

Once this feels comfortable push yourself a little further with these natural follow ups.

- Run this same app together with a database container using Docker Compose
- Automate the build and push steps in a CI pipeline instead of running them by hand
- Put this container behind Nginx as a reverse proxy the same way the Deploy a Static Website with Nginx project set one up
- Add a health check to the Dockerfile so Docker itself can detect a broken container
