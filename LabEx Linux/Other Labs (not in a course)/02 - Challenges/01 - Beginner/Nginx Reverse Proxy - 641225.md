# Nginx Reverse Proxy

| | |
|---|---|
| Type | Challenge |
| Level | Beginner |
| Time | 20 min |
| Access | Free |
| Content here | Full |
| In courses | none (skill tree only) |
| Skills | Package Lifecycle, Terminal File Editing, Service Control, Connectivity Testing, Network Connection Inspection |
| Lab page | [https://labex.io/labs/gateway-configuration-641225](https://labex.io/labs/gateway-configuration-641225) |

> In this challenge, you will configure Nginx as a reverse proxy to route external traffic to an internal backend service.

## Steps

1. Introduction
2. Nginx Reverse Proxy *(checked)*
3. Summary

---

## 1. Introduction

Welcome to **Project: Hybrid Infrastructure Deployment**.

#### Phase 3: Gateway Configuration

With the application containerized and the database secured, GlobalTech's architecture now requires a single entry point for all web traffic. This "Gateway" will handle client requests and route them to the appropriate backend applications.

You have an internal application running on port `5000` (simulated). Your task is to install Nginx and configure it as a **Reverse Proxy**.

**Goals:**

1. **Install** Nginx as the web server.
2. **Configure** a reverse proxy to forward traffic from port `80` to port `5000`.
3. **Ensure** transparent access to the internal service.

## 2. Nginx Reverse Proxy

To route traffic effectively, you will configure Nginx as a reverse proxy. This setup will direct incoming requests from the public port 80 to your internal application running on port 5000.

### Tasks

Install Nginx, configure the default server block so requests to `/` are proxied to `http://127.0.0.1:5000`, verify the configuration syntax, and reload the service.

### Requirements

- **Service**: Nginx running on port `80`.
- **Proxy Target**: `http://127.0.0.1:5000`.
- **Behavior**: `curl http://localhost` must return "Internal Application Running".

### Examples

Testing the proxy:

```bash
curl http://localhost
## Output: Internal Application Running
```

### Hints

<details>
<summary>Hint: Reverse proxy structure</summary>

Your server block needs a `location /` section that forwards requests to the backend service with `proxy_pass`.

</details>

*This step is checked by the lab.*

## 3. Summary

Mission accomplished. You have successfully:

1. Deployed Nginx as a central gateway.
2. Configured reverse proxying to an internal application.
3. Decoupled the public entry point from backend logic.

The gateway is active. In the final phase, you will ensure the **Legacy CRM** system remains operational alongside this modern stack.

