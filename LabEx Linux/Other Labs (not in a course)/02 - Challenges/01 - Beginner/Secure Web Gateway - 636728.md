# Secure Web Gateway

| | |
|---|---|
| Type | Challenge |
| Level | Beginner |
| Time | 25 min |
| Access | Free |
| Content here | Full |
| In courses | none (skill tree only) |
| Skills | Terminal File Editing, Service Control, Connectivity Testing, File Creation, Elevated Privileges, Filesystem Paths, Authentication, Access Control Models |
| Lab page | [https://labex.io/labs/secure-proxy-server-636728](https://labex.io/labs/secure-proxy-server-636728) |

> In this challenge, you will deploy a secure Nginx gateway to manage backend services, serve static assets, handle errors, and implement access controls.

## Steps

1. Introduction
2. Configure API Reverse Proxy *(checked)*
3. Configure Static Asset Serving *(checked)*
4. Implement Custom 404 Page *(checked)*
5. Secure Admin Dashboard *(checked)*
6. Summary

---

## 1. Introduction

You have joined the DevOps team at a fast-paced tech startup. The developers have launched a new internal API and a marketing site, but they are running on temporary ports and lack security.

Your mission is to deploy a production-ready **Nginx Gateway** to manage this traffic.

You need to:

1. **Proxy** traffic to the internal API service.
2. **Serve** static marketing assets efficiently.
3. **Handle** "Page Not Found" errors with a friendly custom page.
4. **Secure** the administrative dashboard with a password.

This challenge will test your ability to combine the skills you learned in the Nginx labs.

## 2. Configure API Reverse Proxy

The development team has an internal service running on port `7000`. It acts as the backend API. Currently, this service is not accessible from the outside.

Your first task is to configure Nginx to act as a **Reverse Proxy**. When a user requests `/api`, Nginx should forward that request to `http://127.0.0.1:7000`.

### Tasks

1. Edit the default Nginx configuration file (`/etc/nginx/sites-enabled/default`).
2. Inside the `server` block, create a new `location` block for the path `/api`.
3. Use the `proxy_pass` directive to forward requests to the local backend service on port 7000.
4. Reload Nginx to apply the changes.
5. Verify that `curl http://localhost/api` returns the backend response.

### Requirements

- Edit `/etc/nginx/sites-enabled/default`.
- Create a `location /api { ... }` block.
- Forward traffic to `http://127.0.0.1:7000`.

### Examples

After you have completed the task, you can run the following command to verify that the reverse proxy is working:

```bash
curl http://localhost/api
```

You should see the following output:

```plain
Backend API Response: Success
```

### Hints

<details>
<summary>Hint: Proxy Pass Syntax</summary>

Recall from the Reverse Proxy lab:

```nginx
location /path {
    proxy_pass http://127.0.0.1:PORT;
}
```

Don't forget the semicolon `;` at the end!

</details>

*This step is checked by the lab.*

## 3. Configure Static Asset Serving

The marketing team has placed their files in `/var/www/static`. We need to serve these files when users visit the `/static` URL.

You learned about the `root` directive in the Virtual Hosts lab. When you define a `root` inside a block, Nginx appends the URI to that root path to find the file.

For example, if `root` is `/var/www` and the request is `/static/index.html`, Nginx looks for `/var/www` + `/static/index.html`.

### Tasks

1. In the same configuration file, add a new `location` block for `/static`.
2. Inside this block, set the `root` to `/var/www`.
3. Reload Nginx.
4. Verify that `curl http://localhost/static/index.html` serves the content.

### Requirements

- Create a `location /static { ... }` block.
- Use the `root` directive pointing to `/var/www`.
- This maps requests for `/static` to `/var/www/static`.

### Examples

After you have completed the task, you can run the following command to verify that the static files are served:

```bash
curl http://localhost/static/index.html
```

You should see the following output:

```plain
Static Content Served Successfully
```

### Hints

<details>
<summary>Hint: Root Directive</summary>

```nginx
location /foldername {
    root /parent/directory;
}
```

If you set `root /var/www;` for `location /static`, a request to `/static/file.html` looks in `/var/www/static/file.html`.

</details>

*This step is checked by the lab.*

## 4. Implement Custom 404 Page

A generic "404 Not Found" error is bad for user experience. We want to show a branded error page instead.

### Tasks

1. Create a custom HTML file named `custom_404.html` in `/var/www/html/`.
    - You can put any content in it, for example: `<h1>Oops! Page Not Found</h1>`.
2. Configure Nginx to use this file for **404** errors.
    - Use the `error_page` directive.
    - Create a `location` block for the file and mark it as `internal`.
3. Reload Nginx.
4. Test by trying to access a non-existent page (e.g., `curl http://localhost/nothing`).

### Requirements

- File: `/var/www/html/custom_404.html`.
- Directive: `error_page 404 /custom_404.html;` inside the server block.
- Location: `location = /custom_404.html { ... }` with `internal;`.

### Examples

After you have completed the task, you can run the following command to verify that the custom error page is served:

```bash
curl http://localhost/nothing
```

You should see the following output:

```plain
Oops! Page Not Found
```

### Hints

<details>
<summary>Hint: Internal Location</summary>

```nginx
location = /filename.html {
    root /path/to/file;
    internal;
}
```

</details>

*This step is checked by the lab.*

## 5. Secure Admin Dashboard

We have a sensitive area at `/admin` (mapped to `/var/www/html/admin` by default). We must ensure that only authorized personnel can access it.

### Tasks

1. Create a password file `.htpasswd` in `/etc/nginx/` for a user named `admin`.
2. Update the Nginx configuration to protect the location `/admin`.
3. Use **Basic Authentication** (`auth_basic`).
4. Reload Nginx.
5. Verify that `curl http://localhost/admin` returns a **401 Unauthorized** error.

### Requirements

- Password file: `/etc/nginx/.htpasswd`.
- User: `admin`.
- Location `/admin` must be protected.

### Examples

After you have completed the task, you can run the following command to verify that the admin area is protected:

```bash
curl http://localhost/admin
```

You should see the following output:

```plain
401 Unauthorized
```

### Hints

<details>
<summary>Hint: Creating Password File</summary>

Use `htpasswd -c` to create the file.

```bash
sudo htpasswd -c /etc/nginx/.htpasswd admin
```

</details>

<details>
<summary>Hint: Auth Config</summary>

```nginx
location /admin {
    auth_basic "Restricted";
    auth_basic_user_file /etc/nginx/.htpasswd;
}
```

</details>

*This step is checked by the lab.*

## 6. Summary

Congratulations! You have built a secure and functional Nginx gateway.

In this challenge, you demonstrated your ability to:

- **Proxy Traffic**: Seamlessly forwarding requests to backend applications.
- **Serve Static Content**: Efficiently delivering files using the `root` directive.
- **Improve UX**: Implementing custom error pages to handle 404s gracefully.
- **Secure Resources**: Protecting sensitive areas using Basic Authentication.

These are the core tasks of a Web Server Administrator. You are now ready to handle real-world deployment scenarios!

