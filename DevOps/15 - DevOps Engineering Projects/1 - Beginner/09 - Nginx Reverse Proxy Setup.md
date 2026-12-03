# Nginx Reverse Proxy Setup

*DevOps Engineering Projects › beginner*

Source: https://algorithmxlr8.io/devops/engineering/home/projects/devops-engineering-project-nginx-reverse-proxy-setup

Imagine you have three small apps running on one server. One listens on port 3000. One listens on port 4000. One listens on port 5000. Visitors have to remember a different port for every app. Sharing a link means sharing an ugly URL with a random port number attached.

A reverse proxy fixes this completely. Nginx sits in front of every app and listens on the normal port 80. It reads each incoming request and quietly forwards it to the right backend app behind the scenes. Visitors never see a port number and never know how many separate apps are running back there.

In this project you will put Nginx in front of apps you already built in earlier projects. You will route by path and by subdomain. You will load balance across two copies of the same app. Every command is explained before you run it.

![Nginx sits on port 80 and forwards a request to a backend app running on its own port](../images/devops-engineering-project-nginx-reverse-proxy-setup/1787129710481-6657334.png)

*This one extra hop is what a reverse proxy does.*

---

## 1. What You Will Build

> 💡 **Overview**
> 
> Nginx configured as a reverse proxy in front of one or more backend apps. It routes by path and by subdomain and load balances across multiple instances of the same app.- Put Nginx in front of an existing app as a reverse proxy
> - Forward the real client IP to a backend app
> - Run two instances of the same app for load balancing
> - Load balance requests across both instances
> - Route different paths to completely different backend apps
> - Route different subdomains to different backend apps
> - Proxy WebSocket connections correctly
> - Add simple caching at the proxy layer
> - Terminate SSL at the proxy while the backend stays plain HTTP
> 

---

## 2. Prerequisites

- A Linux server with Nginx already installed. This is covered in the Deploy a Static Website with Nginx project
- At least one app already running on a port. This is covered in the Deploy a Java/Node.js Application on Linux project
- Basic comfort with a terminal and editing Nginx config files
- About 60 to 90 minutes of free time to go through every step without rushing

---

## 3. Concepts You Should Know First

This section explains every idea this project depends on in plain language before you touch a single config file. If you already run Nginx as a reverse proxy every day feel free to skip ahead to the architecture section.

### 3.1 What Is a Reverse Proxy

A reverse proxy sits between the outside world and your real apps. A client only ever talks to the proxy. The proxy decides which real backend app should handle each request and forwards it there. The backend's own port never gets exposed to the public internet at all.

This is different from a forward proxy which sits in front of clients instead of servers. It hides who is making a request rather than which server is answering it.

### 3.2 What Is an Upstream Block

An upstream block is a named group of backend servers Nginx can send traffic to. Instead of writing one backend address directly inside a location block you point at a named upstream group and Nginx spreads traffic across every server listed inside it.

The name you pick after the upstream keyword is arbitrary. It only needs to match whatever name proxy_pass references later in the same config. myapp_backend in this project is just a descriptive label and carries no special meaning to Nginx itself.

### 3.3 What Is Load Balancing

Load balancing spreads incoming requests across more than one backend instance instead of sending every single request to just one. If one instance gets slow or crashes the others keep serving traffic without the whole app going down.

This only works because both instances share the exact same code and can answer any request identically. Load balancing two truly different apps would just serve random mismatched responses depending on which instance happened to answer.

### 3.4 What Is X-Forwarded-For

Every request passing through a proxy looks like it came from the proxy's own IP address once it reaches the backend. X-Forwarded-For is a header the proxy adds that carries the real client IP along with it so the backend app can still see who sent the request.

### 3.5 What Is Path-Based Routing

Path-based routing sends a request to a different backend app depending on which URL path it requested. A request to slash api might go to one app while a request to slash admin goes to a completely different one. Both still share the same single domain.

This is the same idea a lot of real products use for a public marketing site and a separate application living behind the same top level domain. Only the path tells them apart.

### 3.6 What Is Subdomain-Based Routing

Subdomain-based routing sends a request to a different backend app depending on the domain name in the request itself. api.example.com and admin.example.com can point at two entirely different apps even though both live behind the exact same Nginx server.

Subdomains need their own DNS record pointing at the server as covered later in step 10. Path based routing needs no extra DNS setup at all since everything already shares one domain.

### 3.7 What Is a WebSocket Upgrade

A normal HTTP request opens finishes and closes right away. A WebSocket connection instead upgrades that same connection into a long lived two way channel. A proxy needs special headers to pass this upgrade through correctly or the connection breaks immediately.

Chat apps and live dashboards commonly rely on this upgrade so the server can push new data the moment it exists instead of the browser having to ask again and again.

### 3.8 What Is SSL Termination

SSL termination means the proxy handles all the HTTPS encryption work and talks to the backend using plain HTTP instead. The backend app itself never needs a certificate of its own since the proxy already dealt with encryption before the request ever reached it.

> **Internal Traffic Stays Trusted**
> 
> Plain HTTP between Nginx and the backend is normally fine since both run on the same server and that traffic never leaves the machine. A setup spanning multiple separate servers would need its own internal encryption between them instead.

### 3.9 What Is Sudo

Editing Nginx's configuration files and reloading the service both need administrator rights. sudo stands for superuser do. It temporarily runs a single command with full administrator rights after checking your password.

### 3.10 What Is a Load Balancing Algorithm

Round robin is the default and simplest algorithm. Nginx also supports least_conn which sends a new request to whichever backend currently has the fewest active connections. This helps when requests take very different amounts of time to finish.

### 3.11 What Is a Backup Server

A server marked backup inside an upstream block only ever receives traffic when every non backup server in that same group is unreachable. It sits idle the rest of the time purely as insurance against an outage.

---

## 4. Architecture Overview

> 💡 **Overview**
> 
> Every request in this project follows the same path. It reaches Nginx on port 80. Nginx checks its configuration to decide which backend should handle it based on the path or the domain requested. It forwards the request there and relays the response back to the client exactly as if the client had talked to that backend directly.

![Nginx matches a location block for an incoming request then forwards it to the correct backend and relays the response back](../images/devops-engineering-project-nginx-reverse-proxy-setup/1787129710767-931468990.png)

*This is the exact path every request in this project takes.*

### 4.1 Why Hide Backend Ports Behind One Proxy

Exposing every app on its own port means opening several firewall rules and giving every visitor several ugly URLs to remember. One proxy on port 80 needs only one firewall rule open and gives every app a clean shared domain. The real ports stay completely private on the server's own internal network.

### 4.2 How Nginx Decides Which Backend Gets a Request

Nginx checks a request's path and its Host header against every server and location block in its configuration in a defined order. The first matching block wins and its proxy_pass line decides exactly where that request goes.

### 4.3 What Happens When Two Location Blocks Could Both Match

Nginx does not simply use whichever block appears first in the file. Exact match blocks win first. Longer prefix matches beat shorter ones next. This is exactly why step 9's api location still matches correctly even though it sits above the plain slash location in the file.

---

## 5. Step by Step Implementation

### Step 1: Confirm Nginx and Your App Are Running

Connect to your server and confirm both Nginx and at least one app are already running from earlier projects.

```bash
sudo systemctl status nginx
pm2 status
```

> 💡 **Verify**
> 
> Nginx should show active running and pm2 status should list at least one app online. Most likely that is the app from the earlier Node.js project on port 3000.

### Step 2: Route All Traffic to One Backend

Edit your site's server block to forward every request straight through to your app instead of serving static files.

```bash
sudo nano /etc/nginx/sites-available/mysite
```

```nginx
server {
    listen 80;
    server_name your-domain.com;

    location / {
        proxy_pass http://localhost:3000;
    }
}
```

```bash
sudo nginx -t && sudo systemctl reload nginx
```

> 💡 **Verify**
> 
> Visit your server's public IP with no port number in the browser. You should see your app's response even though it is really running on port 3000 behind the scenes.

### Step 3: Understand proxy_pass

proxy_pass tells Nginx exactly where to forward a matching request. The trailing slash matters. Without one Nginx appends the full original path onto the backend URL. With one it replaces the matched location prefix instead. This becomes important once path routing is added in step 9.

Get this wrong once and a working app can suddenly return 404 errors for every nested path purely because of one missing or extra slash. It is worth double checking any time routing behaves oddly.

### Step 4: Add Forwarding Headers

Right now your backend sees every request coming from Nginx's own local address instead of the real visitor. Add headers so it can see the truth. This ties directly back to the concept from section 3.4.

```nginx
location / {
    proxy_pass http://localhost:3000;
    proxy_set_header Host $host;
    proxy_set_header X-Real-IP $remote_addr;
    proxy_set_header X-Forwarded-For $proxy_add_x_forwarded_for;
}
```

```bash
sudo nginx -t && sudo systemctl reload nginx
```

![Nginx adds the real client IP as a header before forwarding so the backend can see who sent the request](../images/devops-engineering-project-nginx-reverse-proxy-setup/1787129711023-943066743.png)

*This is exactly what the three proxy_set_header lines above just enabled.*

### Step 5: Run a Second Instance of the App

Start a second copy of your app on a different port so there is something real to load balance across.

```bash
cd ~/myapp
PORT=3001 pm2 start app.js --name myapp2
```

> 💡 **Verify**
> 
> pm2 status should now list two separate apps both online. One should be on port 3000 and one on port 3001.

### Step 6: Define an Upstream Block

Add an upstream block above the server block listing both instances. This ties directly back to the concept from section 3.2.

```nginx
upstream myapp_backend {
    server localhost:3000;
    server localhost:3001;
}

server {
    listen 80;
    server_name your-domain.com;

    location / {
        proxy_pass http://myapp_backend;
        proxy_set_header Host $host;
        proxy_set_header X-Real-IP $remote_addr;
        proxy_set_header X-Forwarded-For $proxy_add_x_forwarded_for;
    }
}
```

```bash
sudo nginx -t && sudo systemctl reload nginx
```

### Step 7: Confirm Load Balancing Is Happening

By default Nginx spreads requests across an upstream group in round robin order. This ties directly back to the concept from section 3.3.

```bash
curl http://localhost
curl http://localhost
curl http://localhost
```

![Incoming requests spread across every server listed inside the upstream group instead of all hitting one instance](../images/devops-engineering-project-nginx-reverse-proxy-setup/1787129710851-279839952.png)

*This is exactly what the two server lines inside upstream just enabled.*

### Step 8: Prove It With Separate Log Lines

Add a temporary console log line to each app instance's startup message so you can visually tell them apart. Then watch their logs while sending several requests.

```bash
pm2 logs
```

> 💡 **Verify**
> 
> You should see requests landing on both myapp and myapp2 alternating back and forth. This confirms load balancing is really spreading traffic and not always hitting one instance.

### Step 9: Route by Path to a Second Different App

Add a second unrelated app on port 4000 then route a specific path to it inside the same server block.

```nginx
location /api/ {
    proxy_pass http://localhost:4000/;
}

location / {
    proxy_pass http://myapp_backend;
}
```

```bash
sudo nginx -t && sudo systemctl reload nginx
```

![A request path decides which completely separate backend app handles it](../images/devops-engineering-project-nginx-reverse-proxy-setup/1787129710908-281340466.png)

*This is exactly what the two separate location blocks above just set up.*

> 💡 **Verify**
> 
> Visiting /api/ should reach the app on port 4000 while every other path still reaches the load balanced app from earlier steps.

### Step 10: Route by Subdomain Instead of Path

Add a second server block matching a different subdomain. This ties directly back to the concept from section 3.6.

```nginx
server {
    listen 80;
    server_name api.your-domain.com;

    location / {
        proxy_pass http://localhost:4000;
    }
}
```

```bash
sudo nginx -t && sudo systemctl reload nginx
```

![The domain name in the request decides which backend app answers even though every server block shares the same Nginx](../images/devops-engineering-project-nginx-reverse-proxy-setup/1787129710968-515294140.png)

*This is exactly what the separate server_name value above just set up.*

> **DNS Reminder**
> 
> A subdomain like api.your-domain.com only reaches your server once its own DNS A record is added pointing at the same public IP. This is in addition to the Nginx config above.

### Step 11: Proxy WebSocket Connections Correctly

A location proxying a WebSocket based app needs two extra headers or the upgrade fails immediately. This ties directly back to the concept from section 3.7.

```nginx
location /ws/ {
    proxy_pass http://localhost:3000;
    proxy_http_version 1.1;
    proxy_set_header Upgrade $http_upgrade;
    proxy_set_header Connection "upgrade";
}
```

![The Upgrade header passes through the proxy untouched letting the backend accept a long lived WebSocket connection](../images/devops-engineering-project-nginx-reverse-proxy-setup/1787129711079-587402570.png)

*This is exactly what the extra headers above just enabled.*

### Step 12: Add Basic Response Caching

A proxy can cache a backend's response and serve repeat requests without touching the backend at all.

```nginx
proxy_cache_path /var/cache/nginx levels=1:2 keys_zone=mycache:10m max_size=100m;
```

Add this line inside the http block in nginx.conf. Then reference the cache zone inside a location.

```nginx
location / {
    proxy_pass http://myapp_backend;
    proxy_cache mycache;
    proxy_cache_valid 200 10m;
}
```

```bash
sudo mkdir -p /var/cache/nginx
sudo nginx -t && sudo systemctl reload nginx
```

> 💡 **Verify**
> 
> Run curl -I against your app twice in a row. The second response should include an X-Cache-Status style header value confirming Nginx served it from cache instead of hitting the backend again.

> **Cache Only Static-Feeling Responses**
> 
> Caching works well for content that does not change per visitor such as a public homepage. Never cache a response that includes a logged in user's private data unless proxy_cache_key is set up carefully to vary by that user.

### Step 13: Terminate SSL at the Proxy

Install Certbot and issue a free certificate the same way the earlier Nginx project did. This ties directly back to the concept from section 3.8.

```bash
sudo apt install certbot python3-certbot-nginx -y
sudo certbot --nginx -d your-domain.com
```

![Nginx decrypts an incoming HTTPS request talks to the backend in plain HTTP then encrypts the response going back out](../images/devops-engineering-project-nginx-reverse-proxy-setup/1787129711134-880616608.png)

*This is exactly what SSL termination means in practice.*

### Step 14: Confirm the Backend Still Speaks Plain HTTP

Confirm the backend app itself never needed any certificate of its own.

```bash
curl http://localhost:3000
```

> 💡 **Verify**
> 
> This plain HTTP request straight to the backend port should still work perfectly. This proves all the certificate work in step 13 lives entirely inside Nginx and never touched the app itself.

### Step 15: Set Timeouts So a Slow Backend Does Not Hang Forever

Without a limit a stuck backend can leave a client waiting indefinitely. Add explicit timeouts to fail fast instead.

```nginx
location / {
    proxy_pass http://myapp_backend;
    proxy_connect_timeout 5s;
    proxy_read_timeout 10s;
}
```

### Step 16: Use a Health Check to Skip a Dead Backend

Mark a backend as a backup so Nginx only sends it traffic when the primary is truly unreachable.

```nginx
upstream myapp_backend {
    server localhost:3000;
    server localhost:3001 backup;
}
```

Stop the primary instance to prove this works.

```bash
pm2 stop myapp
```

> 💡 **Verify**
> 
> Requests should keep succeeding since Nginx automatically fails over to the backup instance the moment the primary stops responding.

```bash
pm2 start myapp
```

### Step 17: Switch to a Least Connections Algorithm

Round robin assumes every request costs roughly the same. Switch to least_conn if some requests take much longer than others. This ties back to the concept from section 3.10.

```nginx
upstream myapp_backend {
    least_conn;
    server localhost:3000;
    server localhost:3001;
}
```

```bash
sudo nginx -t && sudo systemctl reload nginx
```

### Step 18: Add a Custom Log Format to Track the Upstream

The default access log does not show which backend served a request. Add a custom format that does.

```nginx
log_format upstream_log '$remote_addr - $upstream_addr - $request';
access_log /var/log/nginx/access.log upstream_log;
```

> 💡 **Verify**
> 
> Send a few requests then tail the access log. Each line should now show exactly which backend port handled that specific request.

---

## 6. Testing the Full Setup

Before calling this project done run through every check below in order. This is exactly how a real reverse proxy setup gets verified before it is considered production ready.

![Nginx matches a route decides between path or subdomain load balances across an upstream group then relays the response back](../images/devops-engineering-project-nginx-reverse-proxy-setup/1787129711189-463924170.png)

*Every piece you built in this project chained together into one path.*

- Visiting the server's plain IP or domain with no port reaches the load balanced app
- Repeated requests visibly alternate between two app instances
- /api/ reaches a completely separate backend app
- api.your-domain.com reaches that same separate app through its own subdomain
- A WebSocket connection upgrades successfully through the proxy
- A second identical request is served from cache instead of hitting the backend again
- HTTPS works correctly while the backend itself only ever speaks plain HTTP
- Stopping the primary backend fails over cleanly to the backup

```bash
curl -I https://your-domain.com
```

> 💡 **Verify**
> 
> The response should show status 200 along with any cache header from step 12. This confirms the full proxy chain is working end to end.

---

## 7. Troubleshooting Common Issues

1. 502 Bad Gateway on every request. This means Nginx cannot reach the backend at all. Confirm the app is running on the port referenced in proxy_pass with pm2 status.
2. Load balancing always hits the same instance. Confirm both server lines inside the upstream block use different ports and that both app instances are really running and not just one restarted twice.
3. Path routing sends every request to the wrong app. Check the trailing slash on both the location path and the proxy_pass URL. A mismatch there changes what gets forwarded in ways that are easy to miss.
4. Subdomain never reaches the server at all. Confirm a DNS A record for that exact subdomain exists and points at the server's public IP. Nginx config alone cannot fix a missing DNS entry.
5. WebSocket connection fails immediately after upgrading. Confirm both proxy_set_header Upgrade and proxy_set_header Connection upgrade lines are present. Missing either one breaks the handshake.
6. Cached response never updates after a real code change. proxy_cache_valid keeps a response for the full duration configured regardless of backend changes. Clear the cache directory manually or lower the value while testing.

---

## 8. Cleaning Up

Stop the second app instance created for load balancing once you are done practicing.

```bash
pm2 stop myapp2
pm2 delete myapp2
```

> **Billing Reminder**
> 
> If you launched a real AWS EC2 instance for this project terminate it from the console once you are fully done. A stopped instance on some instance types can still be billed for its attached storage.

---

## 9. What You Learned

- Why a reverse proxy hides backend ports behind one clean entry point
- How proxy_pass forwards a request and why its trailing slash matters
- How to forward the real client IP to a backend with X-Forwarded-For
- How an upstream block enables load balancing across multiple instances
- How to route different paths and different subdomains to different apps
- How to proxy a WebSocket connection correctly
- How basic response caching reduces load on a backend
- How SSL termination keeps HTTPS entirely inside Nginx
- How a backup server provides automatic failover

---

## 10. Next Steps

Once this feels comfortable push yourself a little further with these natural follow ups.

- Add rate limiting at the proxy layer to protect a backend from being overwhelmed
- Explore a dedicated load balancer like an AWS Application Load Balancer for larger setups
- Put this same reverse proxy in front of a Dockerized app instead of a PM2 managed one
- Add access logging with custom fields to track which backend served each request
