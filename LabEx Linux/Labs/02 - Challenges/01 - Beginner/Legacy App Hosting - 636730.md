# Legacy App Hosting

| | |
|---|---|
| Type | Challenge |
| Level | Beginner |
| Time | 25 min |
| Access | Free |
| Content here | Full |
| In courses | none (skill tree only) |
| Skills | Terminal File Editing, Elevated Privileges, File Creation, Service Control, Filesystem Paths, Filesystem Links, Output Redirection, Text Pattern Searching |
| Lab page | [https://labex.io/labs/legacy-app-hosting-636730](https://labex.io/labs/legacy-app-hosting-636730) |

> In this challenge, you will migrate a legacy static site to a new Apache server, configuring virtual hosts, enabling .htaccess overrides, and setting up redirects and rewrite rules.

## Steps

1. Introduction
2. Host the Legacy Site *(checked)*
3. Enable .htaccess Overrides *(checked)*
4. Implement URL Redirects *(checked)*
5. Configure URL Rewriting *(checked)*
6. Summary

---

## 1. Introduction

You have just joined a tech startup as a Junior DevOps Engineer. Your first task is to migrate a critical internal documentation site, known as the "Legacy Project," to the company's new Apache server.

This isn't just a simple file copy. You need to configure the server to host the site properly, enable distributed configuration, fix old broken links, and modernize the URL structure.

Your objectives are:

1. **Host the Site**: Create a VirtualHost for the domain `legacy.local`.
2. **Unlock Configuration**: Enable `.htaccess` overrides for the site.
3. **Fix Links**: Redirect old URLs to their new locations.
4. **Modernize URLs**: Implement URL rewriting for cleaner paths.

## 2. Host the Legacy Site

Your first task is to create a VirtualHost configuration to serve the legacy site. The site files are located at `/var/www/legacy`.

### Tasks

1. Create a new configuration file named `legacy.conf` in `/etc/apache2/sites-available/`.
2. Configure the `VirtualHost` to listen on port `80`.
3. Set the `ServerName` to `legacy.local`.
4. Set the `DocumentRoot` to `/var/www/legacy`.

### Requirements

- The file must be named `/etc/apache2/sites-available/legacy.conf`.
- The file must define `VirtualHost *:80`, `ServerName legacy.local`, and `DocumentRoot /var/www/legacy`.
- Do not enable the site yet; only create the configuration in this step.

### Examples

At the end of this step, `legacy.conf` should contain a minimal VirtualHost definition for `legacy.local`, but there should still be no enabled-site symlink for it yet.

### Hints

<details>
<summary>VirtualHost Template</summary>

```apache
<VirtualHost *:80>
    ServerName legacy.local
    DocumentRoot /var/www/legacy
</VirtualHost>
```

</details>

*This step is checked by the lab.*

## 3. Enable .htaccess Overrides

To allow the web team to manage redirects and rewrite rules without asking for admin help every time, you need to enable `.htaccess` support for this site.

### Tasks

1. Edit `legacy.conf`.
2. Add a `<Directory>` block for `/var/www/legacy`.
3. Inside that block, set `AllowOverride All`.
4. Enable the site using `a2ensite`.
5. Reload Apache.

### Requirements

- The `Directory` directive must target `/var/www/legacy`.
- The site `legacy.conf` must be enabled in Apache.
- `AllowOverride All` must be inside the `<Directory /var/www/legacy>` block.

### Examples

After this step, Apache should have an enabled site for `legacy.conf`, and the VirtualHost file should include a `<Directory /var/www/legacy>` block with `AllowOverride All`.

### Hints

<details>
<summary>Directory Configuration</summary>

```apache
<VirtualHost *:80>
    ...
    <Directory /var/www/legacy>
        AllowOverride All
    </Directory>
</VirtualHost>
```

</details>

*This step is checked by the lab.*

## 4. Implement URL Redirects

The old blog has been moved. You need to permanently redirect all traffic from `/blog` to `/news`.

### Tasks

1. Create an `.htaccess` file in `/var/www/legacy`.
2. Add a `Redirect` rule.
3. Use a permanent redirect (301) to send `/blog` to `/news`.

### Requirements

- The file must be named `.htaccess`.
- Use the standard `Redirect` directive.
- The rule must permanently redirect `/blog` to `/news`.

### Examples

The `.htaccess` file should contain a redirect rule whose source path is `/blog` and whose destination path is `/news`, using a permanent redirect status.

### Hints

<details>
<summary>Redirect Syntax</summary>

```apache
Redirect permanent /blog /news
```

</details>

*This step is checked by the lab.*

## 5. Configure URL Rewriting

Finally, we want to serve the "about" page using a cleaner URL. When a user visits `/about`, they should see the content of `index.html` (since we don't have a real about page yet).

### Tasks

1. Enable the Apache `rewrite` module and restart the service.
2. Edit the `.htaccess` file.
3. Turn on the rewrite engine (`RewriteEngine On`).
4. Create a rule that rewrites `^about$` to `index.html`.

### Requirements

- `mod_rewrite` must be active.
- The `.htaccess` file must handle the rewriting.
- The rewrite rule must map the clean path `/about` to `index.html`.

### Examples

After the change, `.htaccess` should contain both `RewriteEngine On` and a rule that matches `about` and rewrites it to `index.html`.

### Hints

<details>
<summary>Rewrite Rule</summary>

```apache
RewriteEngine On
RewriteRule ^about$ index.html [L]
```

</details>

*This step is checked by the lab.*

## 6. Summary

Congratulations! You have successfully deployed the Legacy App.

In this challenge, you:

- Created a VirtualHost for `legacy.local`.
- Enabled `AllowOverride` to use `.htaccess` files.
- Implemented a 301 redirect for the old blog.
- Configured URL rewriting for the about page.

These skills are fundamental for any Apache administrator.

