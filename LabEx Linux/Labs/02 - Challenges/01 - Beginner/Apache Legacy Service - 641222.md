# Apache Legacy Service

| | |
|---|---|
| Type | Challenge |
| Level | Beginner |
| Time | 20 min |
| Access | Free |
| Content here | Full |
| In courses | none (skill tree only) |
| Skills | Package Lifecycle, Terminal File Editing, File Creation, Service Control, Connectivity Testing, Network Connection Inspection |
| Lab page | [https://labex.io/labs/legacy-support-641222](https://labex.io/labs/legacy-support-641222) |

> In this challenge, you will deploy an Apache web server on a custom port and configure legacy URL redirection using .htaccess.

## Steps

1. Introduction
2. Apache Legacy Service *(checked)*
3. Summary

---

## 1. Introduction

Welcome to **Project: Hybrid Infrastructure Deployment**.

#### Phase 4: Legacy Support

While the modern Docker/Nginx stack is now live, GlobalTech still relies on a "Legacy CRM" system that requires the Apache HTTP Server. Because Nginx is already occupying port 80, this legacy system must run on a custom port.

Furthermore, the old application structure has changed. Users still bookmark `/old`, but the content has moved to `/legacy`. You must implement a redirect rule to ensure no links are broken.

**Goals:**

1. **Deploy** Apache on a custom port (8081).
2. **Migrate** the legacy content.
3. **Implement** URL redirection using .htaccess.

## 2. Apache Legacy Service

The legacy system cannot conflict with the new gateway. You need to configure Apache to listen on a custom port and implement redirect rules to handle old URL patterns.

### Tasks

Install Apache, move it to port `8081`, create the legacy content under `/var/www/html/legacy`, enable rewrite support with `AllowOverride All`, and add a `.htaccess` redirect from `/old` to `/legacy`.

### Requirements

- **Port**: Apache listening on `8081`.
- **Content**: `http://localhost:8081/legacy/` returns "Legacy System".
- **Redirect**: `http://localhost:8081/old` redirects (301 or 302) to `/legacy`.
- **Technique**: Must use `.htaccess` for the redirect, not the main config file.

### Examples

Testing the port:

```bash
curl http://localhost:8081/legacy/
## Output: Legacy System
```

Testing the redirect:

```bash
curl -I http://localhost:8081/old
## Output should show HTTP/1.1 301 Moved Permanently (or 302) and Location: .../legacy
```

### Hints

<details>
<summary>Hint: Apache changes</summary>

This challenge needs four change areas: the listen port, the virtual host port, rewrite support and overrides, and the `.htaccess` redirect rule.

</details>

*This step is checked by the lab.*

## 3. Summary

Mission accomplished. You have successfully:

1. Deployed a legacy Apache service alongside the modern stack.
2. Configured a custom port to avoid conflicts.
3. Implemented seamless URL redirection.

You have completed the **Hybrid Infrastructure Deployment** project. GlobalTech now has a modern containerized environment running in harmony with its critical legacy systems.

