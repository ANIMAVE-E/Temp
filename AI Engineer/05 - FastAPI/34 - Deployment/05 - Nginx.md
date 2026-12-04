# Nginx

*AI Engineer › FastAPI › Deployment* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/fastapi/nginx

This topic finally explains the reverse proxy mentioned earlier in this course in the HTTPS Redirect and Client Information topics. Nginx is the most common reverse proxy placed in front of a self hosted FastAPI application.

Instead of exposing Uvicorn directly to the internet Nginx accepts every connection first. It handles HTTPS and static files and slow clients and then forwards clean requests to the application server.

![A client request reaching Nginx a reverse proxy forwarded to Uvicorn or Gunicorn](../images/nginx/1786061777855-240180536.png)

---

## 1. Real-World Story & Problem It Solves

### 1.1 A real-life example

> 💡 **Real-world example**
> 
> A team exposed Uvicorn directly on port 443 and handled TLS inside the app with --ssl-certfile. Renewing the certificate meant restarting the app. Large uploads failed in confusing ways and every request looked like plain HTTP to their HTTPS redirect middleware which caused the redirect loop the HTTPS Redirect topic warned about. Putting Nginx in front to terminate HTTPS and pass X-Forwarded-Proto to Uvicorn fixed the loop. Certbot now renews the certificate with a simple Nginx reload and no app restart.

### 1.2 The business problem

> 💡 **The business problem**
> 
> An application server is built to run application code. HTTPS certificates and static files and limits on request size and spreading traffic over several app processes are better handled by a dedicated tool that has done this job for many years.

### 1.3 Why this concept is needed

> 💡 **Why this concept matters**
> 
> Nginx sits in front of Uvicorn or Gunicorn. It terminates HTTPS and serves static files and forwards requests with the right headers so the FastAPI app can focus on business logic.

---

## 2. Core Concepts

### 2.1 What a reverse proxy is

A reverse proxy receives requests on behalf of one or more servers behind it. The client only ever talks to Nginx. Nginx opens its own connection to Uvicorn with the proxy_pass directive and passes the response back. Because the app now sees Nginx as the client the real client details must be passed in headers.

### 2.2 HTTPS termination

Nginx holds the TLS certificate and decrypts HTTPS. It then forwards plain HTTP to the app over the local machine or private network. The app never touches certificates. It learns that the original request was HTTPS from the X-Forwarded-Proto header which Uvicorn trusts only from the addresses in --forwarded-allow-ips. The default of 127.0.0.1 is exactly right when Nginx runs on the same machine.

### 2.3 Serving static files directly

A location block with alias makes Nginx serve files such as images and CSS straight from disk. This is much faster than sending them through Python and the StaticFiles mount from the File Handling module. It also frees your workers for real API requests.

### 2.4 Load balancing across multiple app instances

An upstream block lists several app servers. Nginx spreads requests across them in round robin order by default or by fewest active connections with least_conn. It stops sending traffic to a server that fails to respond for a short time. This lets you run several Uvicorn processes or machines behind one address.

| Concern | Handled by |
|---|---|
| HTTPS certificates and TLS | Nginx |
| Static files | Nginx straight from disk |
| Request size limits and slow clients | Nginx |
| Spreading load over several app processes | Nginx upstream block |
| Business logic and validation | FastAPI behind Nginx |

---

## 3. How It Works

### 3.1 Step-by-step workflow

> 💡 **Step-by-step workflow setting up Nginx as a reverse proxy**
> 
> - Install Nginx and add a server block for your domain.
> - Point proxy_pass at the Uvicorn or Gunicorn address and set the Host and X-Forwarded headers.
> - Get a free Let's Encrypt certificate with certbot --nginx -d api.example.com which also sets up automatic renewal.
> - Add locations for static files and for WebSocket or streaming routes if the app has them.
> - Run nginx -t to check the config and then systemctl reload nginx to apply it without dropping connections.

![Uvicorn exposed directly missing HTTPS and static file handling while Nginx in front handles both and more](../images/nginx/1786061779691-826289147.png)

---

## 4. Architecture & System Design

### 4.1 Architecture diagram

Nginx takes on three separate jobs in front of the app: HTTPS termination and static file serving and reverse proxying. Each job is configured in its own block so it can be changed without touching application code.

![Nginx handling HTTPS termination static file serving and reverse proxying to the app](../images/nginx/1786061781521-834076313.png)

---

## 5. Examples

### 5.1 A simple example

A minimal server block forwarding every request on port 80 to a local Uvicorn on port 8000.

```nginx
server {
    listen 80;
    server_name localhost;

    location / {
        proxy_pass http://127.0.0.1:8000;
        proxy_set_header Host $host;
        proxy_set_header X-Real-IP $remote_addr;
        proxy_set_header X-Forwarded-For $proxy_add_x_forwarded_for;
        proxy_set_header X-Forwarded-Proto $scheme;
    }
}
```

### 5.2 A slightly bigger example

A production style config. It redirects HTTP to HTTPS and spreads load over two app processes. It serves static files and raises the upload limit and has special locations for WebSockets and streamed LLM responses.

```nginx
upstream fastapi_app {
    least_conn;
    server 127.0.0.1:8000;
    server 127.0.0.1:8001;
}

location /chat/stream {
    proxy_pass http://fastapi_app;
    proxy_buffering off;
    proxy_read_timeout 300s;
}
```

This snippet shows only the two new ideas. The upstream block goes in the http context next to the server blocks and the location goes inside the HTTPS server block. The complete file is in section 6. proxy_buffering off lets Server Sent Events from the Streaming module reach the browser token by token.

### 5.3 A real-world production example

> 💡 **Real-world production example**
> 
> A team serving an LLM chat endpoint through Nginx saw replies arrive all at once after a long pause instead of word by word. Some long answers ended in a 504 error. Nginx was buffering the streamed response and its default proxy_read_timeout of 60 seconds was shorter than the slowest generations. Turning proxy_buffering off for the streaming route and raising proxy_read_timeout for that route only fixed both problems.

---

## 6. Code Implementation

The full production config from section 5.2. Certbot fills in the certificate paths under /etc/letsencrypt/live when it issues the certificate.

```nginx
upstream fastapi_app {
    server 127.0.0.1:8000;
    server 127.0.0.1:8001;
}

server {
    listen 80;
    server_name api.example.com;
    return 301 https://$host$request_uri;
}

server {
    listen 443 ssl;
    server_name api.example.com;

    ssl_certificate /etc/letsencrypt/live/api.example.com/fullchain.pem;
    ssl_certificate_key /etc/letsencrypt/live/api.example.com/privkey.pem;

    client_max_body_size 20m;

    location /static/ {
        alias /srv/myapp/static/;
        expires 7d;
    }

    location /ws/ {
        proxy_pass http://fastapi_app;
        proxy_http_version 1.1;
        proxy_set_header Upgrade $http_upgrade;
        proxy_set_header Connection "upgrade";
        proxy_set_header Host $host;
        proxy_read_timeout 3600s;
    }

    location /chat/stream {
        proxy_pass http://fastapi_app;
        proxy_set_header Host $host;
        proxy_set_header X-Forwarded-For $proxy_add_x_forwarded_for;
        proxy_set_header X-Forwarded-Proto $scheme;
        proxy_buffering off;
        proxy_read_timeout 300s;
    }

    location / {
        proxy_pass http://fastapi_app;
        proxy_set_header Host $host;
        proxy_set_header X-Real-IP $remote_addr;
        proxy_set_header X-Forwarded-For $proxy_add_x_forwarded_for;
        proxy_set_header X-Forwarded-Proto $scheme;
    }
}
```

---

## 7. Libraries & Ecosystem

- Nginx which is a widely used open source web server and reverse proxy.
- Certbot which gets free TLS certificates from Let's Encrypt and renews them automatically.
- Uvicorn or Gunicorn from the earlier topics which is the app server Nginx forwards requests to.
- Caddy and Traefik which are alternatives with automatic HTTPS built in. Traefik is popular with Docker and Kubernetes.

---

## 8. Advantages & Limitations

### 8.1 Advantages

- Separates infrastructure concerns such as HTTPS and static files from application code.
- Serves static files far faster than Python and shields the app from slow clients.
- Can load balance across several app processes or machines with a few lines of config.
- Config changes apply with a reload that does not drop open connections.

### 8.2 Limitations

- Adds another piece of infrastructure to configure and patch and monitor.
- Wrong forwarded headers or a wrong trusted IP list break client IP detection and HTTPS detection.
- Default limits such as a 1 MB request body and a 60 second read timeout surprise apps that upload files or stream long responses.
- Managed platforms already include a load balancer so Nginx is often unnecessary there.

### 8.3 Alternatives to consider

On the managed platforms covered later in this module a load balancer and HTTPS come built in so you rarely configure Nginx yourself. Caddy is a simpler choice when you want automatic HTTPS with a very short config file.

---

## 9. Best Practices

- Always pass Host and X-Forwarded-For and X-Forwarded-Proto and trust only Nginx in Uvicorn with --forwarded-allow-ips.
- Terminate HTTPS at Nginx and redirect all port 80 traffic to HTTPS.
- Set client_max_body_size to match the largest upload your API accepts.
- Turn off proxy_buffering and raise proxy_read_timeout only on streaming routes.
- Run nginx -t before every reload.

---

## 10. Real Company Usage

Nginx is one of the most widely used web servers on the internet according to public surveys such as W3Techs and Netcraft.

The FastAPI documentation on deployment concepts describes TLS termination proxies such as Nginx and Traefik and Caddy as the standard way to add HTTPS in front of the app.

Let's Encrypt with Certbot is the common free route to HTTPS on self managed servers and the Certbot nginx plugin edits the server block for you.

---

## 11. Hands-on Project

Put Nginx in front of a FastAPI app running on your own machine and see how Nginx reports a missing app.

```nginx
server {
    listen 80;
    server_name localhost;

    location / {
        proxy_pass http://127.0.0.1:8000;
        proxy_set_header Host $host;
        proxy_set_header X-Real-IP $remote_addr;
        proxy_set_header X-Forwarded-For $proxy_add_x_forwarded_for;
        proxy_set_header X-Forwarded-Proto $scheme;
    }
}
```

Run the /whoami app from the Uvicorn topic with uvicorn main:app --port 8000. Add this server block to Nginx and run nginx -t and then reload Nginx. Open localhost/whoami on port 80 and confirm the request shows up in both the Nginx access log and the Uvicorn log. Now stop Uvicorn and refresh the page. Nginx answers with 502 Bad Gateway because it cannot reach the app. Start Uvicorn again and the page works without touching Nginx.

---

## 12. Production Tips & Debugging

- If the app sees the Nginx IP for every user check the X-Forwarded-For header and the --forwarded-allow-ips setting in Uvicorn.
- A 502 Bad Gateway means Nginx could not reach the app. Check the app is running and proxy_pass points to the right address.
- A 504 Gateway Timeout means the app took longer than proxy_read_timeout. Raise it for slow routes or make the route faster.
- A 413 Request Entity Too Large means the upload exceeded client_max_body_size.
- Check certificate expiry with certbot renew --dry-run. An expired certificate is a full outage for every user.

> **Common mistake**
> 
> Exposing Uvicorn directly to the public internet with no proxy in front. The app then has to handle certificates and slow clients and static files itself and the client IP and HTTPS detection logic becomes fragile.

---

## 13. Summary

Nginx sits in front of Uvicorn or Gunicorn. It terminates HTTPS and serves static files and forwards requests with the right headers so the app can focus on business logic.

- Pass forwarded headers and trust only your proxy in Uvicorn.
- Tune body size and timeouts and buffering for uploads and WebSockets and streaming routes.
- The next topic covers deploying to a VPS which puts Uvicorn and Docker and Nginx together on one server.

