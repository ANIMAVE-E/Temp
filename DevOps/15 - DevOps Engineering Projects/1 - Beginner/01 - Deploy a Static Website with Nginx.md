# Deploy a Static Website with Nginx

*DevOps Engineering Projects › beginner*

Source: https://algorithmxlr8.io/devops/engineering/home/projects/devops-engineering-project-deploy-a-static-website-with-nginx

Imagine you just built a small portfolio website for yourself. It has a home page a few photos and a contact section. Right now it only opens on your own laptop from a local file path. Nobody else on the internet can see it.

You want your friends and recruiters to open one link and see your work live. For that the website files need to sit on a computer that stays on all day and all night and a program on that computer needs to hand those files to any browser that asks for them. That program is called a web server and Nginx is one of the most used web servers in the world.

In this project you will rent a small Linux server put your website files on it install Nginx configure it the right way and open it to the public internet. Every command below is explained before you run it so you understand what is happening and not just what to type. By the end you will have a real website running on a real server with a public address anyone can visit.

![Request flow from a browser through the internet to an Nginx server serving static files](../images/devops-engineering-project-deploy-a-static-website-with-nginx/1787119437842-33414413.png)

*A browser reaches your server over the internet. Nginx picks up the request and hands back your website files.*

---

## 1. What You Will Build

> 💡 **Overview**
> 
> A working Ubuntu server with Nginx installed and serving your own static website over a public IP address. You will write a proper Nginx server block instead of relying on the default page compress your responses with gzip add basic security headers set up a custom error page and check the access logs like a real engineer would.- Launch and connect to a Linux server
> - Install and start Nginx the correct way
> - Understand every important folder inside /etc/nginx
> - Write your own website files
> - Create a dedicated Nginx server block for your site
> - Open the firewall so the world can reach port 80
> - Turn on gzip compression
> - Add basic security response headers
> - Set up a custom 404 error page
> - Read and understand Nginx access and error logs
> - Make Nginx start automatically on server reboot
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

This section explains every idea this project depends on in plain language before you touch a single command. If you already work with servers every day feel free to skip ahead to the architecture section.

### 3.1 What Is a Server

A server is just a computer that stays switched on and connected to the internet all the time. Your own laptop could technically be a server too but it turns off when you close the lid and it does not have a stable public address. A cloud provider like AWS rents out computers that stay on permanently in a data center and gives each one a public IP address that anyone on the internet can reach.

### 3.2 What Is SSH

SSH stands for Secure Shell. It lets you open a command line session on a computer that is sitting somewhere else in the world over an encrypted connection. Once connected everything you type runs on the remote server and not on your own laptop. Everything travels encrypted so nobody watching the network in between can read your commands or the server's replies.

### 3.3 What Is a Package Manager

Ubuntu ships with almost nothing installed by default to stay light. A package manager called apt is the tool that fetches and installs software for you from a trusted online catalog. Running apt install nginx tells Ubuntu to go download Nginx along with every library it needs and set it up correctly without you having to do that by hand.

### 3.4 What Is a Web Server

A web server is a program that sits listening on a network port day and night waiting for browsers to ask for a page. When a request arrives it decides what to send back. That could be a plain HTML file sitting on disk or something generated on the fly by another program behind it. Nginx focuses on serving files fast and handling a huge number of connections at once which is why so many large websites run on it.

### 3.5 What Is systemd

systemd is the part of Ubuntu that starts stops and keeps watch over background programs called services. Nginx runs as one of these services once installed. A command like systemctl status nginx is you asking systemd to report on the Nginx service and systemctl restart nginx is you asking systemd to bring it down and back up again.

### 3.6 What Is a Firewall

A firewall is a set of rules deciding which network traffic is allowed to reach your server and on which ports. Even with Nginx installed and running perfectly your server can still refuse every visitor if the firewall is blocking port 80. Think of it as a guard standing in front of your server that checks every request before it is even allowed to knock on Nginx's door.

### 3.7 What Is DNS

DNS is the internet's phone book. It maps a human friendly name like example.com to the actual numeric IP address of a server like 13.234.10.5. When you type a domain into a browser DNS quietly looks up which server that name points to before your browser sends the actual request there.

### 3.8 What Is a Port

A single server can run many programs at once that all want to talk over the network. A port is just a number attached to a connection that tells the server which program should handle it. Port 80 is the standard port for plain HTTP traffic and port 443 is the standard port for encrypted HTTPS traffic. When you allow port 80 through a firewall you are specifically allowing web traffic through and nothing else.

### 3.9 What Is Sudo

Almost every command in this project starts with sudo. Ubuntu keeps a regular user from being able to change system files or install software by accident since a mistake there could break the whole machine. sudo stands for superuser do and it temporarily runs a single command with full administrator rights after checking your password. You will see it before any command that installs software edits a system config file under /etc or restarts a service.

---

## 4. Architecture Overview

> 💡 **Overview**
> 
> Every request to your website follows a fixed path. A browser sends an HTTP request to your server on port 80. The Nginx master process picks it up checks which server block matches the requested domain or IP and then reads the actual HTML file from disk before sending it back as a response.

![Nginx request flow from client through port 80 to the matched server block and back as an HTML response](../images/devops-engineering-project-deploy-a-static-website-with-nginx/1787119438154-7057136.png)

*Nginx decides which server block should answer a request before it ever touches your files.*

### 4.1 Why a Dedicated Server Block Matters

Nginx ships with a default server block that points at a demo page under /var/www/html. Most beginners edit that default file directly and it works for a single site. The moment you want a second site or a real production setup that habit breaks. A dedicated server block for your own domain keeps every site clean isolated and easy to remove later.

### 4.2 Where Nginx Looks for Configuration

Nginx reads one main file called nginx.conf and that file in turn includes every file inside a folder called sites-enabled. You will create your own configuration file inside sites-available and turn it on by linking it into sites-enabled. This two folder pattern is the standard Debian and Ubuntu way of managing multiple sites on one server.

---

## 5. Step by Step Implementation

### Step 1: Get a Linux Server Ready

If you already have a Linux server with a public IP you can skip ahead to step 2. If not launch a free tier Ubuntu 22.04 EC2 instance from the AWS console. Pick the t2.micro instance type since it falls under the free tier for a new account. Create a new key pair and download the private key file when prompted. This file is the only way you will be able to log in later so keep it safe.

1. Sign in to the AWS console and search for EC2 in the top search bar
2. Click Launch Instance and give it a name such as my-nginx-server
3. Under Application and OS Images pick Ubuntu then select Ubuntu Server 22.04 LTS
4. Under Instance Type pick t2.micro so it stays inside the free tier
5. Under Key Pair click Create New Key Pair name it and download the .pem file. This download happens only once so keep it safe
6. Under Network Settings confirm Allow SSH traffic is checked so you can connect once it boots
7. Click Launch Instance then wait for its Instance State column to turn into Running

Wait for the instance state to turn into running then copy its public IP address from the console. Before connecting Linux and Mac require the key file's permissions to be locked down or SSH will refuse to use it. The chmod command below removes every permission except read for your own user.

```bash
chmod 400 my-key.pem
```

Now connect to the server. The -i flag tells SSH which private key file to use for proving your identity and ubuntu is the default login user on Ubuntu AMIs on AWS.

```bash
ssh -i my-key.pem ubuntu@<your-server-public-ip>
```

> 💡 **Verify**
> 
> You should land on an Ubuntu shell prompt that looks like ubuntu@ip-xxx-xx-xx-xx followed by a dollar sign. That confirms you are connected to your server and every command from here on runs on that remote machine and not on your own laptop.

### Step 2: Update the System and Install Nginx

Before installing anything refresh the package list so Ubuntu knows about the latest available versions in its catalog. apt update does not install or change any software by itself. It only downloads a fresh index of what is available.

```bash
sudo apt update
```

apt upgrade then installs newer versions of any package that is already on your server and has an update waiting. The -y flag answers yes automatically to any confirmation prompt so the command does not stop and wait for you.

```bash
sudo apt upgrade -y
```

Now install Nginx itself. This single command pulls Nginx and every library it depends on then starts the service automatically once the install finishes.

```bash
sudo apt install nginx -y
```

### Step 3: Confirm Nginx Is Running

Check the service status directly on the server first before testing it in a browser. This asks systemd for the current state of the Nginx service.

```bash
sudo systemctl status nginx
```

> 💡 **Verify**
> 
> Look for a green active (running) line in the output. If it says inactive or failed run sudo systemctl start nginx and check again.

You can also test it locally from inside the server itself using curl which is a command line tool that makes an HTTP request and prints the raw response.

```bash
curl http://localhost
```

> 💡 **Verify**
> 
> You should see raw HTML starting with something like  and containing the words Welcome to nginx. That is the default sample page proving Nginx is alive and answering requests on this machine.

### Step 4: Understand the Nginx Folder Structure

Before writing any configuration take a minute to know what lives where on disk. This one habit saves hours of confusion later when something does not behave the way you expect.

| Path | What It Holds |
|---|---|
| /etc/nginx/nginx.conf | The main configuration file that loads everything else |
| /etc/nginx/sites-available/ | Every server block you have written active or not |
| /etc/nginx/sites-enabled/ | Symlinks to the server blocks that are actually turned on |
| /var/www/html/ | Default location where website files are served from |
| /var/log/nginx/access.log | Every request that ever hit your server |
| /var/log/nginx/error.log | Every error Nginx ran into while serving requests |

The split between sites-available and sites-enabled exists so you can keep a configuration written and ready without it being active. A file only takes effect once a link to it exists inside sites-enabled which you will do yourself in step 7.

### Step 5: Write Your Own Website Files

Create a fresh folder for your site instead of touching the default one under /var/www/html. This keeps your work completely separate from the sample Nginx page and makes it obvious which files belong to your site.

```bash
sudo mkdir -p /var/www/mysite/html
```

The folder was just created by root through sudo so your own regular user does not have permission to edit files inside it yet. chown changes the folder's owner so you can edit files here directly without typing sudo every single time.

```bash
sudo chown -R $USER:$USER /var/www/mysite/html
```

Now open a fresh index.html file in the nano editor. If the file does not exist yet nano simply creates it for you the moment you save.

```bash
nano /var/www/mysite/html/index.html
```

Paste the following markup into the empty file. The head section sets the page title and some basic styling and the body section holds the actual visible content.

```html
<!DOCTYPE html>
<html lang="en">
<head>
  <meta charset="UTF-8">
  <title>My First Nginx Site</title>
  <style>
    body { font-family: sans-serif; background: #0f172a; color: #f8fafc; text-align: center; padding-top: 80px; }
    h1 { font-size: 2.5rem; }
  </style>
</head>
<body>
  <h1>My site is live on Nginx</h1>
  <p>Deployed by hand step by step on a real Ubuntu server.</p>
</body>
</html>
```

Save the file and exit the editor. If you used nano press Ctrl O to save then Enter to confirm the file name then Ctrl X to exit back to the shell.

### Step 6: Create a Dedicated Server Block

A server block tells Nginx which domain or IP it should respond to and which folder holds the matching files. Create a new configuration file for your site inside sites-available. This file does not exist yet so nano will create it.

```bash
sudo nano /etc/nginx/sites-available/mysite
```

Paste this server block into the empty file. It points Nginx at the folder you created in step 5.

```nginx
server {
    listen 80;
    listen [::]:80;

    server_name your-domain.com www.your-domain.com;

    root /var/www/mysite/html;
    index index.html;

    location / {
        try_files $uri $uri/ =404;
    }
}
```

Each line has a specific job. listen 80 tells Nginx to accept regular IPv4 traffic on port 80 and the second listen line does the same for IPv6. server_name is the domain or IP this block should answer for. root points at the folder holding your files and index names the file to serve when a visitor requests a bare folder path.

The location block controls what happens for every request. try_files checks in order whether the exact requested file exists then whether a matching folder exists and if neither is found it falls back to returning a 404 error instead of leaking a server error.

![Decision flow showing how try_files checks for an exact file then a folder then falls back to a 404](../images/devops-engineering-project-deploy-a-static-website-with-nginx/1787121011656-16725192.png)

*This is exactly what try_files decides for every single request.*

If you do not own a domain yet replace server_name with your server's public IP address or use a single underscore to make this block match every request that does not match a more specific server block.

### Step 7: Enable the Site and Disable the Default

A server block only takes effect once it is linked into sites-enabled. A symlink is a shortcut file that points at another file rather than a real copy so any edit you make later in sites-available is picked up automatically without needing to redo this step.

![Flow showing a config file in sites-available getting symlinked into sites-enabled and loaded by nginx.conf](../images/devops-engineering-project-deploy-a-static-website-with-nginx/1787121011251-891583369.png)

*The symlink is what turns a written config into a live one.*

```bash
sudo ln -s /etc/nginx/sites-available/mysite /etc/nginx/sites-enabled/
```

Now remove the default site's symlink so it stops competing with yours for incoming requests. This does not delete the original file in sites-available it only removes the shortcut that was making it active.

```bash
sudo rm /etc/nginx/sites-enabled/default
```

Before restarting anything always test the configuration syntax first. This single habit catches almost every mistake before it ever takes your site down.

```bash
sudo nginx -t
```

> 💡 **Verify**
> 
> You should see syntax is ok followed by test is successful. If you see an error instead it will tell you the exact file and line number to fix before you try again.

Once the test passes reload Nginx so it picks up the new configuration. reload is a graceful restart that finishes serving any request already in progress before applying the change so nobody visiting your site at that exact moment sees a dropped connection.

```bash
sudo systemctl reload nginx
```

### Step 8: Open the Firewall for Web Traffic

Even with Nginx running correctly nobody outside the server can reach it until the firewall allows web traffic through. On Ubuntu that firewall is called ufw. Allow the Nginx Full profile which opens both port 80 for regular traffic and port 443 for the HTTPS you may add later in step 14.

```bash
sudo ufw allow 'Nginx Full'
```

Also allow OpenSSH before turning the firewall on. If you skip this step the firewall can end up blocking your own SSH connection the moment it is enabled and you would be locked out of the server with no way back in.

```bash
sudo ufw allow OpenSSH
```

Now turn the firewall on and confirm the rules that are active.

```bash
sudo ufw enable
sudo ufw status
```

> **Safety Note**
> 
> ufw is only the operating system firewall running inside your server. On AWS there is a second independent layer called a security group attached to the instance itself. You must open inbound port 80 for HTTP and port 443 for future HTTPS in that security group from the AWS console too. Both layers need to allow the same traffic or visitors still get blocked.

![Two firewall layers. The cloud security group and the server ufw rules both need to allow port 80](../images/devops-engineering-project-deploy-a-static-website-with-nginx/1787121011735-248500451.png)

*A request has to clear both gates before it ever reaches Nginx.*

### Step 9: Test the Live Website

Open a browser on your own laptop and visit your server's public IP address directly.

```text
http://<your-server-public-ip>
```

> 💡 **Verify**
> 
> You should see the page you wrote in step 5 with the dark background and the heading My site is live on Nginx. If you still see the plain default Nginx welcome page double check that you removed the default symlink in step 7.

### Step 10: Turn On Gzip Compression

Gzip shrinks the size of text based responses like HTML CSS and JavaScript before sending them over the network which makes your site load noticeably faster with almost no extra work on your part. Images are usually skipped since most image formats are already compressed and gzip cannot shrink them further. Open the main config file to add this globally for every site on the server.

```bash
sudo nano /etc/nginx/nginx.conf
```

Find the http block near the top of the file and add or uncomment these lines inside it.

```nginx
gzip on;
gzip_vary on;
gzip_min_length 256;
gzip_types text/plain text/css application/json application/javascript text/xml application/xml image/svg+xml;
```

gzip on turns the feature on and gzip_vary tells caches downstream that the response can differ based on whether a client supports compression. gzip_min_length skips compressing anything smaller than 256 bytes since compressing tiny files rarely saves anything worthwhile. gzip_types lists exactly which content types are worth compressing.

![Pipeline showing a file getting gzip compressed before being sent and decompressed by the browser](../images/devops-engineering-project-deploy-a-static-website-with-nginx/1787121011837-127029312.png)

Save the file then test the configuration and reload Nginx so the change takes effect.

```bash
sudo nginx -t && sudo systemctl reload nginx
```

### Step 11: Add Basic Security Headers

A few response headers stop common browser level attacks with almost zero effort. Open your site's server block again to add them.

```bash
sudo nano /etc/nginx/sites-available/mysite
```

Add these lines inside the server block.

```nginx
add_header X-Frame-Options "SAMEORIGIN" always;
add_header X-Content-Type-Options "nosniff" always;
add_header Referrer-Policy "strict-origin-when-cross-origin" always;
```

X-Frame-Options set to SAMEORIGIN stops other websites from secretly loading your page inside a hidden invisible frame on their own page to trick visitors into clicking something they did not mean to. X-Content-Type-Options set to nosniff stops the browser from guessing a file's type on its own which closes off a class of tricks where a file disguised as one type gets executed as another. Referrer-Policy controls how much of your page's own URL gets leaked to the next site a visitor clicks through to.

![Diagram showing an attacker page trying to load your site in a hidden frame and the header blocking it](../images/devops-engineering-project-deploy-a-static-website-with-nginx/1787121011987-815937616.png)

*This is the exact attack X-Frame-Options stops.*

Save the file then test and reload Nginx so the new headers start showing up on every response.

```bash
sudo nginx -t && sudo systemctl reload nginx
```

### Step 12: Set Up a Custom Error Page

A plain default 404 page looks broken to a visitor and gives away nothing about your brand. A small custom page keeps the experience consistent with the rest of your site. Create a new file for it.

```bash
nano /var/www/mysite/html/404.html
```

Paste this simple page into the file.

```html
<!DOCTYPE html>
<html>
<head><title>Page Not Found</title></head>
<body style="font-family:sans-serif;text-align:center;padding-top:80px;">
  <h1>404</h1>
  <p>This page does not exist on this site.</p>
  <a href="/">Go back home</a>
</body>
</html>
```

Now tell Nginx to serve this file whenever a request does not match anything real. Add this inside the same server block right after the location / block.

```nginx
error_page 404 /404.html;
location = /404.html {
    internal;
}
```

error_page tells Nginx which file to show for a 404 result and the internal keyword stops anyone from requesting /404.html directly from outside. It can only ever be shown as the result of a real error which keeps its behaviour predictable.

![Flow showing a request for a missing page triggering the custom 404 page instead of a broken default](../images/devops-engineering-project-deploy-a-static-website-with-nginx/1787121012043-637196341.png)

Save the file then test and reload Nginx.

```bash
sudo nginx -t && sudo systemctl reload nginx
```

### Step 13: Read the Access and Error Logs

Every request your site receives lands in the access log with the visitor's IP address the exact path requested and the status code returned. Every problem Nginx runs into while trying to serve a request lands in the error log instead. Watching these live while you test is one of the most useful debugging habits in this field.

```bash
sudo tail -f /var/log/nginx/access.log
```

The -f flag means follow. Instead of just printing the file once tail keeps the terminal open and prints every new line the moment it is written. Keep that running in one terminal tab then open your site in the browser from another tab or device. You should see a new line appear for every request including its status code.

```bash
sudo tail -f /var/log/nginx/error.log
```

Press Ctrl C to stop following either log file once you are done watching it.

### Step 14: Point a Real Domain and Add HTTPS (Optional)

If you own a domain name point its A record to your server's public IP address from your domain registrar's DNS settings. DNS changes can take a few minutes up to a couple of hours to spread across the internet so be patient here.

HTTPS encrypts every byte between a visitor's browser and your server using a small file called a TLS certificate. Without it anyone on the same network as a visitor could technically read the traffic between them and your site. Once the domain resolves to your server install Certbot which is a free tool that talks to a certificate authority called Let's Encrypt and proves you control the domain before issuing you a real certificate automatically.

```bash
sudo apt install certbot python3-certbot-nginx -y
sudo certbot --nginx -d your-domain.com -d www.your-domain.com
```

> 💡 **Verify**
> 
> Certbot edits your server block for you and reloads Nginx on its own. Visiting https://your-domain.com should now show a padlock icon in the browser address bar. Certbot also sets up an automatic renewal so the certificate refreshes on its own before it expires every ninety days.

![Flow showing Certbot contacting Lets Encrypt verifying domain ownership and installing a certificate in Nginx](../images/devops-engineering-project-deploy-a-static-website-with-nginx/1787121012099-347044726.png)

### Step 15: Make Nginx Survive a Reboot

By default Nginx starts automatically right after install but it is worth confirming it will also come back up on its own if the server itself ever restarts. That could be a planned maintenance window or an unexpected reboot.

```bash
sudo systemctl enable nginx
sudo systemctl is-enabled nginx
```

> 💡 **Verify**
> 
> The second command should print enabled. enable and start are two different things. start turns a service on right now while enable tells systemd to also turn it on automatically every time the machine boots. You want both so this server keeps serving your site with no manual step needed even after a restart.

---

## 6. Testing the Full Setup

Before calling this project done run through every check below in order. This is exactly how a real deployment gets verified before it is considered production ready.

![Full request lifecycle from browser through both firewall layers through Nginx to the final response](../images/devops-engineering-project-deploy-a-static-website-with-nginx/1787121012154-220996113.png)

*Every piece you built in this project working together on a single request.*

- curl -I http:// returns HTTP/1.1 200 OK
- The browser shows your own homepage and not the default Nginx page
- Visiting a made up path like /does-not-exist shows your custom 404 page
- Response headers include X-Frame-Options and X-Content-Type-Options
- Response headers include Content-Encoding: gzip for the HTML page
- sudo systemctl status nginx shows active (running)
- sudo nginx -t passes with no errors
- A new browser request creates a fresh line in access.log

Run this single command to check most of it at once. The -I flag asks curl to fetch only the response headers instead of the full page body which is enough to confirm status code compression and your security headers together.

```bash
curl -I http://<your-server-public-ip>
```

> 💡 **Verify**
> 
> Check the response headers directly in this output. You should see status 200 the gzip content encoding header and your two security headers all in the same response.

---

## 7. Troubleshooting Common Issues

1. 403 Forbidden on your homepage. This almost always means Nginx does not have permission to read your files or there is no index.html inside the root folder you pointed to. Check the root path in your server block matches the real folder and run sudo chmod -R 755 /var/www/mysite to fix permission issues.
2. nginx -t fails with a syntax error. Read the exact file name and line number in the error message. A missing semicolon at the end of a line or a missing closing brace is the most common cause. Fix that one line save the file and run the test again.
3. Site loads on the server with curl localhost but not in a browser. This is almost always a firewall problem and not an Nginx problem. Recheck both sudo ufw status on the server and the inbound rules on your cloud provider's security group. Port 80 needs to be open in both places at once.
4. You still see the default Nginx welcome page. The default server block in sites-enabled is still active and it is winning over your own block. Confirm you removed /etc/nginx/sites-enabled/default and check with ls -l /etc/nginx/sites-enabled/ that your own symlink is present.
5. Changes to a config file do not seem to apply. You edited the file but forgot to reload Nginx afterward. Every configuration change needs sudo systemctl reload nginx or sudo systemctl restart nginx before it takes effect.
6. Certbot fails to issue a certificate. This almost always means DNS has not finished pointing your domain at this server yet or port 80 is still blocked by the firewall. Certbot needs to reach your server over plain HTTP first to prove you control the domain before it can issue HTTPS. Wait for DNS to fully propagate and confirm step 9 already works before retrying.

---

## 8. Cleaning Up

If this server was launched only for practice stop it once you are done so it does not keep charging you or sitting open on the internet.

```bash
sudo systemctl stop nginx
```

> **Billing Reminder**
> 
> If you launched a real AWS EC2 instance for this project terminate it from the console once you are fully done. A stopped instance on some instance types can still be billed for its attached storage.

---

## 9. What You Learned

- How to launch and connect to a Linux server over SSH
- How to install and manage Nginx using systemctl
- The real purpose of every important folder inside /etc/nginx
- How to write and enable your own server block instead of editing the default file
- How firewall rules and cloud security groups both need to allow the same traffic
- How gzip compression and security headers work at the web server level
- How to set up a custom error page
- How to read access and error logs like an engineer debugging a live issue
- How to add free HTTPS with Certbot

---

## 10. Next Steps

Once this feels comfortable push yourself a little further with these natural follow ups.

- Put this same website inside a Docker container instead of installing Nginx directly on the server
- Add a second server block for a second site on the same server and see how Nginx tells them apart
- Automate steps 2 to 15 with a small shell script or an Ansible playbook so a fresh server can be set up in one command
- Put this server behind a load balancer and run the same site on two servers at once
