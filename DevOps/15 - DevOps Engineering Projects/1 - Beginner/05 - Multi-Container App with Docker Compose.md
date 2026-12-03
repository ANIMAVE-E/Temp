# Multi-Container App with Docker Compose

*DevOps Engineering Projects › beginner*

Source: https://algorithmxlr8.io/devops/engineering/home/projects/devops-engineering-project-multi-container-app-with-docker-compose

Imagine your app from the last project now needs a database. Running two separate docker run commands works but it gets messy fast. You need to remember exact flags create a shared network by hand and start things in the right order every single time. One missed step and the app cannot find the database.

Docker Compose solves this by letting you describe your entire multi-container application in one plain text file. Every service its image its ports its environment variables and how it connects to other services all live in one place. Bringing the whole thing up becomes a single command instead of five separate ones typed in the right order.

In this project you will take the app you containerized earlier add a Redis container next to it and orchestrate both together with Docker Compose. You will see exactly how containers find each other by name and how your data survives even after a container restarts.

![One docker-compose.yml file starts both an app container and a Redis container connected on a shared network](../images/devops-engineering-project-multi-container-app-with-docker-compose/1787128347877-837364977.png)

*This single command replaces several manual docker run commands typed in the right order.*

---

## 1. What You Will Build

> 💡 **Overview**
> 
> A two container application. A Node.js web app and a Redis database both defined in one docker-compose.yml file and started together with a single command.- Launch and connect to a Linux server
> - Install Docker Compose
> - Extend a Node.js app to talk to a Redis container
> - Write a docker-compose.yml file defining two services
> - Understand how Docker Compose networking connects containers
> - Use a named volume so data survives a container restart
> - Bring an entire multi-container stack up and down with one command
> - Scale a service to multiple replicas
> - View logs from every service at once
> - Use an environment file instead of hardcoding values
> 

---

## 2. Prerequisites

- A Linux server running Ubuntu 22.04 with Docker already installed. If Docker is not installed yet follow steps 1 to 3 of the Dockerize a Simple Web Application project first.
- SSH access to that server along with a user that has sudo rights
- Basic comfort with a terminal and a basic understanding of a single container Docker setup
- About 60 to 90 minutes of free time to go through every step without rushing

---

## 3. Concepts You Should Know First

This section explains every idea this project depends on in plain language before you touch a single command. If you already work with Docker Compose every day feel free to skip ahead to the architecture section.

### 3.1 What Is Docker Compose

Docker Compose is a tool that reads one YAML file describing multiple containers and starts every one of them together with a single command. Instead of typing several docker run commands by hand in the right order you describe the whole setup once and let Compose handle the rest.

### 3.2 What Is a Service

Inside a docker-compose.yml file each container you want to run is called a service. A service definition includes which image to use which ports to expose which environment variables to set and which other services it depends on.

### 3.3 What Is a Docker Network

A Docker network is a private virtual network that containers can be attached to so they can talk to each other. Compose automatically creates one shared network for every project and attaches every service in the file to it without you writing any networking code.

### 3.4 What Is a Named Volume

A named volume is storage that lives outside any single container and survives even after that container is removed. Without one every piece of data a container writes disappears the moment the container itself is deleted.

### 3.5 What Is YAML

YAML is a plain text format for writing structured data using indentation instead of brackets or braces. Docker Compose files are written in YAML which means spacing matters. Two spaces at the wrong indentation level can change what a file means.

### 3.6 What Is depends_on

depends_on tells Compose which order to start services in. Listing Redis as a dependency of your app service makes Compose start the Redis container first before it starts the app container.

### 3.7 What Is Redis

Redis is a fast in memory data store commonly used for caching and simple key value storage. This project uses it as a small example database so you can see two separate containers talking to each other. The exact same idea applies to any other database you might use instead.

### 3.8 What Is Service Discovery by Name

Inside a Compose network every service can reach every other service using its service name as a hostname. Your app container never needs to know Redis's actual IP address. It just connects to a host literally named redis and Compose's internal DNS resolves that name automatically.

### 3.9 What Is Sudo

Installing Docker Compose and managing system level services both need administrator rights. sudo stands for superuser do. It temporarily runs a single command with full administrator rights after checking your password.

### 3.10 What Is a Healthcheck

A healthcheck is a command Docker runs periodically inside a container to decide whether it is really ready and not just started. A container can be running while the actual program inside it is still booting up and not yet able to accept real traffic or connections.

---

## 4. Architecture Overview

> 💡 **Overview**
> 
> Docker Compose reads your docker-compose.yml file top to bottom. It creates one shared network for the whole project then starts every service defined in the file. It respects any depends_on order you set. Each service can reach every other service by its plain service name over that shared network.

![Compose reads the file creates a shared network then starts Redis and the app container which connects to Redis by name](../images/devops-engineering-project-multi-container-app-with-docker-compose/1787128348268-669899114.png)

*This is the exact sequence every docker compose up runs through.*

### 4.1 Why Not Just Two Separate docker run Commands

You could run app and Redis as two completely separate docker run commands but by default they land on different isolated networks and cannot see each other at all. You would need to manually create a network attach both containers to it and remember the exact commands every single time you restart anything. Compose captures all of that in one file you can commit to git.

### 4.2 How Compose Creates a Shared Network Automatically

The moment you run docker compose up Compose creates a dedicated network named after your project folder if one does not already exist. Every service listed in the file gets attached to that same network automatically with zero extra configuration from you.

### 4.3 Why depends_on Does Not Wait for Readiness

depends_on only waits for a container to start. It does not wait for the actual program inside it to be ready. Redis usually starts fast enough that this rarely causes a problem in this small project. A slower database can leave your app trying to connect before anything is listening. Step 19 fixes this properly with a healthcheck.

![The app container and the Redis container both sit on the same shared Compose network](../images/devops-engineering-project-multi-container-app-with-docker-compose/1787128348346-175882734.png)

*This one shared network is what makes service discovery by name possible.*

---

## 5. Step by Step Implementation

### Step 1: Get a Linux Server Ready

If you already completed the Dockerize a Simple Web Application project on this same server you can skip ahead to step 2. If not launch a free tier Ubuntu 22.04 EC2 instance and install Docker using steps 1 through 3 of that project first.

```bash
chmod 400 my-key.pem
ssh -i my-key.pem ubuntu@<your-server-public-ip>
```

> 💡 **Verify**
> 
> You should land on an Ubuntu shell prompt confirming you are connected to your server with Docker already installed.

### Step 2: Install Docker Compose

Modern Docker installations already include Compose as a plugin. Confirm it is available before installing anything extra.

```bash
docker compose version
```

> **If Missing**
> 
> If this command is not found install the plugin directly with sudo apt install docker-compose-plugin -y then run docker compose version again to confirm.

### Step 3: Confirm Docker Compose Is Installed

Check the exact version output from step 2 to confirm Compose is working before writing any configuration.

```bash
docker compose version
```

> 💡 **Verify**
> 
> You should see a version number starting with v2. Anything below that is an old standalone docker-compose tool with a slightly different command syntax than the one used in this project.

### Step 4: Create a Project Folder and Extend the App

Create a fresh folder for this project separate from any earlier Docker project.

```bash
mkdir ~/composeapp && cd ~/composeapp
npm init -y
npm install express redis
```

Create the application file.

```bash
nano app.js
```

Paste this into the file. It connects to Redis using a hostname read from an environment variable and counts how many times the page has been visited.

```javascript
const express = require('express');
const { createClient } = require('redis');

const app = express();
const PORT = process.env.PORT || 3000;
const REDIS_HOST = process.env.REDIS_HOST || 'localhost';

const client = createClient({ url: `redis://${REDIS_HOST}:6379` });
client.connect();

app.get('/', async (req, res) => {
  const count = await client.incr('visits');
  res.send(`This page has been visited ${count} times`);
});

app.listen(PORT, () => {
  console.log(`Server running on port ${PORT}`);
});
```

Save the file and exit the editor.

### Step 5: Write a Dockerfile for the App

Create a Dockerfile the same way you did in the earlier Docker project.

```bash
nano Dockerfile
```

```dockerfile
FROM node:20-alpine

WORKDIR /app

COPY package*.json ./
RUN npm install

COPY . .

EXPOSE 3000

CMD ["node", "app.js"]
```

### Step 6: Write the docker-compose.yml File

Create the Compose file in the same folder.

```bash
nano docker-compose.yml
```

Paste this into the file.

```yaml
version: "3.9"

services:
  app:
    build: .
    ports:
      - "3000:3000"
    environment:
      - REDIS_HOST=redis
    depends_on:
      - redis

  redis:
    image: redis:7-alpine
    volumes:
      - redis_data:/data

volumes:
  redis_data:
```

### Step 7: Understand Every Section of the Compose File

The services section lists every container this project needs. Here that means app and redis. The app service uses build meaning Compose builds an image from your local Dockerfile instead of pulling a pre made one.

The redis service instead uses image meaning Compose pulls the official Redis image directly from Docker Hub rather than building anything.

environment sets REDIS_HOST inside the app container to the literal value redis. That value works as a real hostname purely because Compose's internal DNS resolves it to the Redis service.

depends_on under app tells Compose to start the redis service first. volumes under redis attaches the named volume redis_data to Redis's internal data folder so its data survives a container restart.

### Step 8: Bring the Stack Up

Start both containers with one single command.

```bash
docker compose up -d
```

> 💡 **Verify**
> 
> Compose should print two lines confirming both the app and redis containers started. The -d flag runs everything in the background the same way it did for a single container in the earlier Docker project.

![docker compose up reads the file creates a network pulls or builds images then starts every container in order](../images/devops-engineering-project-multi-container-app-with-docker-compose/1787128348395-281226248.png)

*This is exactly what just happened when you ran the command above.*

### Step 9: Verify Both Containers Are Running

List every container Compose is managing for this project.

```bash
docker compose ps
```

> 💡 **Verify**
> 
> You should see two rows. One for app and one for redis both with a status of running or up.

### Step 10: Open the Firewall and Test the App

Open the firewall for the app's port the same way earlier projects did.

```bash
sudo ufw allow 3000
sudo ufw allow OpenSSH
sudo ufw enable
```

> **Safety Note**
> 
> If you are on AWS also open inbound port 3000 in the instance security group from the console. Redis's port 6379 does not need to be opened publicly since only the app container talks to it over the internal Compose network.

Visit your server's public IP on port 3000 in a browser and refresh a few times.

```text
http://<your-server-public-ip>:3000
```

> 💡 **Verify**
> 
> The visit count should go up by exactly one every time you refresh the page. That proves the app container is really talking to the Redis container.

### Step 11: See Service Discovery Working

Open a shell directly inside the running app container and try to reach Redis by its plain service name.

```bash
docker compose exec app sh
```

From inside that container's shell run this to confirm the name redis resolves to something.

```bash
ping -c 2 redis
```

Type exit to leave the container's shell and return to your normal server session.

```bash
exit
```

![The app container looks up the plain name redis through Compose's internal DNS which resolves it to the real Redis container](../images/devops-engineering-project-multi-container-app-with-docker-compose/1787128348666-114949757.png)

*This lookup is exactly what your app.js code relies on.*

### Step 12: View Logs From All Services at Once

Compose can stream logs from every service together in one combined view.

```bash
docker compose logs -f
```

Each line is prefixed with the service name it came from so you can tell app output apart from redis output at a glance. Press Ctrl C to stop following.

### Step 13: Prove the Named Volume Persists Data

Stop and remove the Redis container completely and not just the app. This proves its data really survives outside the container itself.

```bash
docker compose stop redis
docker compose rm -f redis
```

Start Redis again. Compose creates a brand new container but reattaches the same named volume from step 6.

```bash
docker compose up -d redis
```

> 💡 **Verify**
> 
> Refresh the app in your browser. The visit counter continues from where it left off instead of resetting back to one. This proves the data lived in the volume and not inside the container itself.

![Redis writes data into a named volume so a removed and recreated container reattaches to the exact same data](../images/devops-engineering-project-multi-container-app-with-docker-compose/1787128348565-653915629.png)

*This is exactly why your visit counter survived step 13's container removal.*

### Step 14: Restart a Single Service Without Restarting Everything

After a code change you often only need to restart one service instead of the whole stack.

```bash
docker compose restart app
```

Redis keeps running the entire time completely untouched. That matters far more once a real database holds real data you do not want interrupted.

### Step 15: Scale a Service to Multiple Replicas

Compose can run several copies of the same service at once behind the scenes.

```bash
docker compose up -d --scale app=3
```

> 💡 **Verify**
> 
> Run docker compose ps again. You should see three separate app containers all running at once. Each one can reach the same single Redis container.

![Three separate app containers all connect to the exact same Redis container over the shared network](../images/devops-engineering-project-multi-container-app-with-docker-compose/1787128348616-782961301.png)

*Every replica shares the same visit counter since they all read from the same Redis instance.*

Scale back down to one instance once you are done testing this.

```bash
docker compose up -d --scale app=1
```

### Step 16: Use an Environment File Instead of Hardcoding Values

Create a separate file for environment values instead of writing them directly inside docker-compose.yml.

```bash
nano .env
```

```text
REDIS_HOST=redis
PORT=3000
```

Update the app service in docker-compose.yml to read from this file instead of listing values directly.

```yaml
  app:
    build: .
    ports:
      - "3000:3000"
    env_file:
      - .env
    depends_on:
      - redis
```

Apply the change by recreating the app service.

```bash
docker compose up -d app
```

### Step 17: Rebuild After a Code Change

Compose does not automatically rebuild your image just because you changed app.js. Edit the app to change the visit message then rebuild explicitly.

```bash
docker compose up -d --build app
```

> 💡 **Verify**
> 
> Refresh the browser and confirm your edited message shows up. The --build flag is what forced Compose to rebuild the image from your changed Dockerfile and source code.

### Step 18: Bring the Stack Down

Stop and remove every container and network Compose created for this project in one command.

```bash
docker compose down
```

> **Data Note**
> 
> docker compose down removes containers and the shared network but leaves named volumes alone by default. Your Redis data from step 13 survives even this. Add the -v flag only if you really want to delete that data too.

### Step 19: Add a Healthcheck for Redis

Fix the readiness gap from section 4.3 by adding an explicit healthcheck to the redis service and changing depends_on to wait for it.

```yaml
  redis:
    image: redis:7-alpine
    volumes:
      - redis_data:/data
    healthcheck:
      test: ["CMD", "redis-cli", "ping"]
      interval: 5s
      timeout: 3s
      retries: 5
```

Update the app service's depends_on to require this healthcheck to pass instead of just waiting for the container to start.

```yaml
  app:
    build: .
    ports:
      - "3000:3000"
    env_file:
      - .env
    depends_on:
      redis:
        condition: service_healthy
```

Recreate the stack for this change to take effect.

```bash
docker compose up -d
```

> 💡 **Verify**
> 
> Run docker compose ps. Redis should show a status that includes healthy before app even starts. This proves depends_on is now waiting for real readiness and not just a started container.

---

## 6. Testing the Full Setup

Before calling this project done run through every check below in order. This is exactly how a real deployment gets verified before it is considered production ready.

![docker compose up creates the network and volumes then starts every container in order until the app is reachable](../images/devops-engineering-project-multi-container-app-with-docker-compose/1787128348717-417142004.png)

*Every piece you built in this project chained together into one path.*

- docker compose up -d starts both services with no errors
- docker compose ps shows both app and redis as running
- Visiting the app in a browser increments a counter backed by Redis
- docker compose exec app sh followed by ping redis succeeds
- Removing and recreating the redis container does not lose its data
- docker compose logs -f shows combined output from both services
- Scaling app to multiple replicas still shares the same visit count

```bash
docker compose ps
```

> 💡 **Verify**
> 
> Every service should show a status of running with no restart loop. A service stuck restarting almost always means check docker compose logs for that specific service next.

---

## 7. Troubleshooting Common Issues

1. App container cannot connect to Redis at all. Confirm REDIS_HOST is set to the literal service name redis and not localhost. localhost inside a container refers to that container itself and never to another service.
2. docker compose up fails immediately with a YAML error. Indentation is almost always the cause. YAML uses spaces not tabs and every nested level needs a consistent number of spaces.
3. Redis data disappears after every restart. Confirm the volumes section under the redis service and the top level volumes block both exist and use the exact same volume name.
4. Port 3000 already in use when starting the stack. An old container from an earlier project is probably still holding that port. Run docker ps across all projects and stop the conflicting container first.
5. Changes to app.js do not show up after docker compose up. Compose reused the old cached image. Run docker compose up -d --build to force a real rebuild.
6. docker compose exec app sh fails with no such service. Confirm you are running the command from inside the same folder as docker-compose.yml. Compose commands are scoped to the project in your current directory.

---

## 8. Cleaning Up

Bring the entire stack down once you are done practicing.

```bash
docker compose down
```

> **Billing Reminder**
> 
> If you launched a real AWS EC2 instance for this project terminate it from the console once you are fully done. A stopped instance on some instance types can still be billed for its attached storage.

---

## 9. What You Learned

- Why running multiple containers by hand gets messy fast
- How to write a docker-compose.yml file describing multiple services
- How Compose creates a shared network automatically
- How service discovery lets containers reach each other by plain name
- How depends_on controls the order services start in
- How named volumes keep data alive across container restarts
- How to view combined logs from every service at once
- How to scale a service to multiple replicas
- How to use an environment file instead of hardcoding configuration

---

## 10. Next Steps

Once this feels comfortable push yourself a little further with these natural follow ups.

- Add a real database like PostgreSQL as a third service instead of Redis
- Put this whole stack behind Nginx as a reverse proxy
- Automate building and pushing the app image in a CI pipeline
- Explore Kubernetes as the next step up once running multiple containers on one server feels comfortable
