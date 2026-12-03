# Deploy a Java/Node.js Application on Linux

*DevOps Engineering Projects › beginner*

Source: https://algorithmxlr8.io/devops/engineering/home/projects/devops-engineering-project-deploy-a-javanode-js-application-on-linux

Imagine you built a small backend application. It has a few API routes and returns some JSON data. Right now it only runs on your own laptop when you type npm start or java -jar app.jar in a terminal. The moment you close that terminal or shut your laptop the whole application disappears.

A real application needs to run on a server that stays on and it needs to keep running even after you log out of that server. It also needs to survive a crash and come back on its own instead of staying down until someone notices and restarts it by hand.

In this project you will take a simple Node.js application put it on a real Ubuntu server run it properly with a process manager and make sure it survives crashes and reboots. You will also see the same idea done for a Java application so you understand both paths. Every command is explained before you run it.

![Request flow from a browser through the internet to a Node.js process on a Linux server](../images/devops-engineering-project-deploy-a-javanode-js-application-on-linux/1787123871411-680702115.png)

*A browser reaches your server and your process manager keeps the application alive behind it.*

---

## 1. What You Will Build

> 💡 **Overview**
> 
> A working Ubuntu server running your own Node.js application through a process manager so it survives crashes SSH disconnects and full server reboots. You will also deploy the same application as a Java JAR file using the exact same process manager.- Launch and connect to a Linux server
> - Install Node.js and npm the correct way
> - Write and run a simple Express application
> - Understand why running an app manually in a terminal is not enough
> - Install and use PM2 to keep the app running forever
> - Make PM2 survive a server reboot
> - Use environment variables instead of hardcoded values
> - Read application logs like an engineer debugging a live issue
> - Open the firewall for your application's port
> - Deploy the same idea for a Java application using a JAR file
> - Know where a reverse proxy fits in for later
> 

---

## 2. Prerequisites

- A Linux server running Ubuntu 22.04. A free tier AWS EC2 t2.micro instance works fine. A local VM or WSL also works for practice.
- SSH access to that server along with a user that has sudo rights
- Basic comfort with a terminal. You do not need to be an expert
- A local machine with a terminal or an SSH client installed
- About 60 to 90 minutes of free time to go through every step without rushing

---

## 3. Concepts You Should Know First

This section explains every idea this project depends on in plain language before you touch a single command. If you already work with Node.js or Java servers every day feel free to skip ahead to the architecture section.

### 3.1 What Is Node.js

Node.js is a program that lets you run JavaScript outside a browser directly on a server. Normally JavaScript only runs inside a web page. Node.js takes the same language and lets it read files open network connections and respond to requests just like any other backend language.

### 3.2 What Is npm

npm stands for Node Package Manager. It ships together with Node.js and it is the tool that downloads and manages every external library your application depends on. A file called package.json lists every dependency your project needs and npm install reads that file and fetches all of them.

### 3.3 What Is a Process

A process is a running instance of a program on your computer. The moment you type node app.js the operating system creates a new process for it. That process keeps running only as long as something is keeping it alive. Close the terminal that started it and by default the process dies along with it.

### 3.4 What Is a Process Manager

A process manager is a small program whose only job is to watch over your application process. It restarts the app the moment it crashes it keeps the app running after you log out of the server and it can start the app again automatically after the whole server reboots. PM2 is the process manager you will use in this project.

### 3.5 What Is an Environment Variable

An environment variable is a named value that lives outside your code and gets read by your application when it starts. Instead of hardcoding a database password or a port number directly into your source file you store it as an environment variable. The exact same code can then run with different settings on your laptop and on the real server without ever being edited.

### 3.6 What Is the Java Virtual Machine

Java code does not run directly on your operating system. It first gets compiled into a format called bytecode and a program called the Java Virtual Machine or JVM reads that bytecode and runs it. Installing Java on a server really means installing this JVM along with the tools needed to compile and package code.

### 3.7 What Is a JAR File

A JAR file is a single packaged file that bundles your entire compiled Java application together with every class it needs to run. Instead of copying dozens of separate files to a server you build one JAR file and that one file is everything you need to run the application anywhere Java is installed.

### 3.8 What Is Maven

Maven is a build tool for Java projects. It reads a file called pom.xml that lists your project's dependencies and it handles downloading them compiling your code and packaging the final result into a JAR file. It plays roughly the same role for Java that npm plays for Node.js.

### 3.9 What Is Sudo

Almost every install and system level command in this project starts with sudo. A regular user cannot install software or edit system files by default since a mistake there could break the whole machine. sudo stands for superuser do and it temporarily runs a single command with full administrator rights after checking your password.

---

## 4. Architecture Overview

> 💡 **Overview**
> 
> Every request to your application follows a fixed path. A browser sends a request to your server on a specific port. Your process manager keeps the actual application process alive in the background and that process reads the incoming request matches it against a route and sends back a response.

![Request flow through a Node process listening on a port matching a route and returning a response](../images/devops-engineering-project-deploy-a-javanode-js-application-on-linux/1787123871759-932337430.png)

*This is the exact path every request to your app takes.*

### 4.1 Why Running an App Manually Is Risky

Typing node app.js directly in an SSH session works only as long as that session stays open. The moment your connection drops or you close your laptop lid the process gets killed along with it. A production application cannot depend on you keeping a terminal window open forever.

![Closing an SSH terminal sends SIGHUP which kills the Node process running inside it](../images/devops-engineering-project-deploy-a-javanode-js-application-on-linux/1787123871916-187041096.png)

*This is exactly what happens to a manually started process the moment your session ends.*

### 4.2 Where a Process Manager Fits In

PM2 sits between your operating system and your application. Instead of running node app.js directly you ask PM2 to run it for you. PM2 then keeps a permanent background record of that process independent of whichever terminal or SSH session started it.

---

## 5. Step by Step Implementation

### Step 1: Get a Linux Server Ready

If you already have a Linux server with a public IP you can skip ahead to step 2. If not launch a free tier Ubuntu 22.04 EC2 instance from the AWS console.

1. Sign in to the AWS console and search for EC2 in the top search bar
2. Click Launch Instance and give it a name such as my-node-server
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

### Step 2: Install Node.js and npm

Ubuntu's own default package list often carries an old version of Node.js. The NodeSource setup script adds an official up to date source before installing so you get a modern version instead of an outdated one.

```bash
curl -fsSL https://deb.nodesource.com/setup_20.x | sudo -E bash -
```

This script only adds the package source to your system. Now install Node.js itself which brings npm along with it automatically.

```bash
sudo apt install nodejs -y
```

### Step 3: Confirm the Installed Versions

Check both tools are installed and see which exact versions you have.

```bash
node -v
npm -v
```

> 💡 **Verify**
> 
> You should see a version number for each. Something like v20 for Node and 10 for npm. If you see a command not found error the install in step 2 did not finish correctly.

### Step 4: Write a Simple Express Application

Create a folder for your project and move into it.

```bash
mkdir ~/myapp && cd ~/myapp
```

Initialise a fresh Node.js project. This creates a package.json file that tracks every dependency you install from here onward.

```bash
npm init -y
```

Now install Express which is a small lightweight framework for writing web routes in Node.js.

```bash
npm install express
```

Create the main application file.

```bash
nano app.js
```

Paste this simple server into the file. It starts a server on a port and responds with a message on the home route. The port number is read from an environment variable called PORT and falls back to 3000 if none is set.

```javascript
const express = require('express');
const app = express();
const PORT = process.env.PORT || 3000;

app.get('/', (req, res) => {
  res.send('My app is live and running with PM2');
});

app.listen(PORT, () => {
  console.log(`Server running on port ${PORT}`);
});
```

Save the file and exit the editor.

### Step 5: Run the Application Manually

Start the app directly first to see it work before adding any process manager.

```bash
node app.js
```

> 💡 **Verify**
> 
> You should see Server running on port 3000 printed in the terminal. Leave this window open for now and do not press Ctrl C yet.

### Step 6: Open the Firewall for Your App's Port

Just like any other service your app stays invisible from outside until the firewall allows its port through. Allow your app's port then allow SSH so you do not lock yourself out then turn the firewall on.

```bash
sudo ufw allow 3000
sudo ufw allow OpenSSH
sudo ufw enable
sudo ufw status
```

![A request must pass both the cloud security group and the server firewall before reaching the application](../images/devops-engineering-project-deploy-a-javanode-js-application-on-linux/1787123872206-921162751.png)

*Both layers need to allow the same port or visitors get blocked.*

> **Safety Note**
> 
> If you are on AWS also open inbound port 3000 in the instance security group from the console. The OS firewall and the cloud security group are two separate layers and both need to allow the same port.

### Step 7: Test the App From a Browser

Open a browser on your own laptop and visit your server's public IP on port 3000.

```text
http://<your-server-public-ip>:3000
```

> 💡 **Verify**
> 
> You should see the message My app is live and running with PM2 in the browser.

### Step 8: Watch the Manual Run Fail

This step proves why running an app directly in a terminal is not good enough. Go back to the terminal where node app.js is still running and close that terminal window completely instead of pressing Ctrl C. Do not type exit. Close the terminal application itself or disconnect your network so the SSH session drops on its own.

Now open a fresh terminal SSH into the server again and try reaching the app.

```bash
curl http://localhost:3000
```

> 💡 **What Just Happened**
> 
> The request fails with a connection refused error. Closing the terminal ended your SSH session and the operating system sent a signal called SIGHUP to every process that session started. Your Node process had nothing protecting it so it got killed along with the session.

### Step 9: Install PM2

PM2 is installed globally using npm so it becomes available as its own command from anywhere on the server.

```bash
sudo npm install -g pm2
```

### Step 10: Run the App With PM2

If node app.js is still running anywhere press Ctrl C to stop it first. Then start the same app through PM2 instead of running it directly.

```bash
cd ~/myapp
pm2 start app.js --name myapp
```

PM2 immediately detaches this process from your terminal. Confirm it is running with its own status list.

```bash
pm2 status
```

> 💡 **Verify**
> 
> You should see myapp listed with a status of online. Now repeat step 8. Close the terminal completely and reconnect fresh then run curl http://localhost:3000 again. This time the app keeps responding since PM2 kept it alive independent of your SSH session.

![PM2 detects a crashed process and restarts it automatically keeping the application online](../images/devops-engineering-project-deploy-a-javanode-js-application-on-linux/1787123871977-484398453.png)

*This same protection is what saved your app from the SSH disconnect in step 8.*

### Step 11: Make PM2 Survive a Reboot

PM2 keeping your app alive across SSH sessions is not the same as surviving a full server reboot. Two more commands handle that. pm2 startup generates a command specific to your system that hooks PM2 into systemd so it starts automatically on boot.

```bash
pm2 startup
```

Copy the exact command this prints on your screen and run it. It will look close to this one but always use the exact line PM2 printed for your server.

```bash
sudo env PATH=$PATH:/usr/bin pm2 startup systemd -u ubuntu --hp /home/ubuntu
```

Now save the current process list so PM2 knows exactly what to restore after a reboot.

```bash
pm2 save
```

![systemd starts the PM2 service on boot which then resurrects every saved process automatically](../images/devops-engineering-project-deploy-a-javanode-js-application-on-linux/1787123872035-423657924.png)

*This is what makes your app come back on its own after a real reboot.*

### Step 12: Use Environment Variables Instead of Hardcoded Values

Right now the port number only falls back to 3000 because of the code you wrote in step 4. A cleaner way is to set it explicitly outside the code using an environment file.

```bash
nano ~/myapp/.env
```

```text
PORT=3000
NODE_ENV=production
```

Install a small library that loads this file automatically when the app starts.

```bash
cd ~/myapp && npm install dotenv
```

Add one line at the very top of app.js so it loads these values before anything else in the file runs.

```javascript
require('dotenv').config();
```

Restart the app through PM2 so it picks up the change.

```bash
pm2 restart myapp
```

![The app reads its PORT and other settings from the .env file at startup instead of a hardcoded value](../images/devops-engineering-project-deploy-a-javanode-js-application-on-linux/1787123872091-138606095.png)

*The same code now runs correctly on any server without ever being edited.*

### Step 13: Read Application Logs With PM2

PM2 automatically captures everything your app prints to the console into its own log files.

```bash
pm2 logs myapp
```

Press Ctrl C to stop following the logs. You can also see a live dashboard of every app PM2 is managing.

```bash
pm2 monit
```

### Step 14: Deploy the Java Equivalent

The exact same problem and the exact same solution apply to a Java application. Here is the same journey using Java instead of Node.js. Install the Java runtime and Maven.

```bash
sudo apt install openjdk-17-jdk maven -y
```

Confirm both are installed.

```bash
java -version
mvn -version
```

If you already have a Spring Boot project build it into a single JAR file from inside your project folder using Maven's package step.

```bash
mvn clean package
```

This produces a JAR file inside a target folder. Run it directly first to confirm it works exactly like step 5 did for Node.js.

```bash
java -jar target/myapp-0.0.1-SNAPSHOT.jar
```

![The JVM starts loads the application classes and the embedded server begins listening on its port](../images/devops-engineering-project-deploy-a-javanode-js-application-on-linux/1787123872148-940321058.png)

*This is what happens the moment you run java -jar.*

Closing this terminal kills the Java process for the exact same reason it killed the Node process in step 8. PM2 can manage a Java process too since PM2 can run any command and not just Node.js scripts.

```bash
pm2 start java --name myjavaapp -- -jar target/myapp-0.0.1-SNAPSHOT.jar
```

Save the process list again so this survives a reboot the same way you did in step 11.

```bash
pm2 save
```

### Step 15: Know Where Nginx Fits In

Right now your app is reachable directly on its own port like 3000. In a real production setup you normally put Nginx in front of it on port 80 so visitors never need to know or type a custom port number. Nginx also lets you run several apps behind one server using different domain names. Setting up Nginx as a reverse proxy is covered in full detail in the separate Deploy a Static Website with Nginx project. Here is the short version of what changes inside that setup.

```nginx
location / {
    proxy_pass http://localhost:3000;
    proxy_set_header Host $host;
}
```

This single block goes inside an Nginx server block and forwards every request straight through to your PM2 managed application.

---

## 6. Testing the Full Setup

Before calling this project done run through every check below in order. This is exactly how a real deployment gets verified before it is considered production ready.

![Full request lifecycle from browser through both firewall layers through the PM2 managed process to the final response](../images/devops-engineering-project-deploy-a-javanode-js-application-on-linux/1787123872261-492850351.png)

*Every piece you built in this project working together on a single request.*

- pm2 status shows myapp online
- curl http://localhost:3000 responds correctly on the server itself
- Visiting http://:3000 works from your own browser
- Closing your SSH session does not kill the app anymore
- pm2 startup and pm2 save are both configured
- .env values are being read instead of hardcoded ones
- pm2 logs myapp shows real request activity
- The Java version also runs and stays online through PM2

```bash
pm2 status
```

> 💡 **Verify**
> 
> Every app you started through PM2 should show a status of online along with a low restart count. A high restart count usually means the app keeps crashing right after PM2 starts it. Check pm2 logs for the real error.

---

## 7. Troubleshooting Common Issues

1. curl connection refused on port 3000. This almost always means either the app is not running or the firewall is still blocking the port. Run pm2 status first to confirm the app is online then recheck both ufw status and your cloud security group.
2. pm2 command not found right after installing it. This usually means npm's global install path is not in your shell's PATH yet. Log out and log back in over SSH once so your shell picks up the updated PATH.
3. App works with node app.js but not through PM2. Check pm2 logs myapp first. A common cause is running pm2 start from the wrong folder so it cannot find app.js or its dependencies.
4. Environment variables are not being read. Confirm the require dotenv config line sits at the very top of app.js before any other code tries to read process.env. Also confirm the .env file is saved directly inside the same folder as app.js.
5. App works after pm2 save but does not come back after a real reboot. This almost always means the command pm2 startup printed was never copied and run with sudo. Repeat step 11 carefully using the exact command it prints for your server.
6. Java jar file fails with a port already in use error. This means the old Node.js app or a previous Java run is still holding that port. Run pm2 status to see everything currently running and stop the conflicting process before starting a new one.

---

## 8. Cleaning Up

Stop every process PM2 is managing once you are done practicing so nothing keeps running in the background.

```bash
pm2 stop all
pm2 delete all
```

> **Billing Reminder**
> 
> If you launched a real AWS EC2 instance for this project terminate it from the console once you are fully done. A stopped instance on some instance types can still be billed for its attached storage.

---

## 9. What You Learned

- How running a process manually in a terminal is not enough for a real deployment
- How to install Node.js and npm the correct way
- How to write and run a simple Express application
- Why a process manager exists and what problem it solves
- How to keep an app alive with PM2 across crashes and SSH disconnects
- How to make PM2 survive a full server reboot
- How to use environment variables instead of hardcoded values
- How to read application logs through PM2
- How the exact same idea applies to a Java application through a JAR file
- Where Nginx fits in as a reverse proxy in front of your app

---

## 10. Next Steps

Once this feels comfortable push yourself a little further with these natural follow ups.

- Put this app behind Nginx as a reverse proxy using the Deploy a Static Website with Nginx project as your guide
- Add HTTPS using Certbot the same way once your app sits behind Nginx
- Connect this app to a real database instead of returning static text
- Set up a second app on the same server and run both through PM2 at once
