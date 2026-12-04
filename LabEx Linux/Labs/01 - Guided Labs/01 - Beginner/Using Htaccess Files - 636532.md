# Using Htaccess Files

| | |
|---|---|
| Type | Guided Lab |
| Level | Beginner |
| Time | 20 min |
| Access | Free |
| Content here | Full |
| In courses | none (skill tree only) |
| Skills | Terminal File Editing, Service Control, Elevated Privileges, Directory Navigation, File Creation, Directory Listing, Output Redirection, Connectivity Testing |
| Lab page | [https://labex.io/labs/using-htaccess-files-636532](https://labex.io/labs/using-htaccess-files-636532) |

> In this lab, you will learn how to use .htaccess files for decentralized directory-level configuration in Apache, enabling you to manage website rules without altering the main server config.

## Steps

1. Introduction
2. Enable .htaccess Overrides *(checked)*
3. Create the .htaccess File *(checked)*
4. Configure a Redirect Rule *(checked)*
5. Test the Redirect *(checked)*
6. Summary

---

## 1. Introduction

In this lab, you will learn about **.htaccess** files.

Apache's main configuration file (`/etc/apache2/apache2.conf`) controls the settings for the entire server. Modifying this file usually requires administrative privileges and a server restart.

But what if you want to apply rules to just **one specific folder** (like a single website) without affecting the rest of the server? Or what if you want to make changes without restarting Apache?

That is where `.htaccess` files come in. Apache reads these per-directory configuration files and applies the instructions only to that directory and its subdirectories.

So `.htaccess` is a decentralized configuration mechanism. Instead of putting every rule in the central server config, Apache can let directory-level files participate in request handling.

This feature is convenient because it allows decentralized control, but it also has tradeoffs. Because Apache may need to check for `.htaccess` files during request handling, many administrators prefer central configuration when possible for performance and clarity.

In this lab, you will:

1. **Enable Overrides**: Configure Apache to look for and respect `.htaccess` files.
2. **Create the File**: Add an `.htaccess` file to a web directory.
3. **Add a Rule**: Implement a simple page redirect.
4. **Test**: Verify the rule works without restarting the server.

## 2. Enable .htaccess Overrides

By default, Apache ignores `.htaccess` files for performance and security reasons. It is configured with `AllowOverride None`. We must change this to `AllowOverride All` for the directory where we want to use these files.

This default is important. Apache does not automatically trust per-directory overrides because checking for them on every request adds overhead and expands the configuration surface.

Open the main Apache configuration file:

```bash
sudo nano /etc/apache2/apache2.conf
```

Scroll down (use the arrow keys) until you find the block for `/var/www/`. It typically looks like this:

```apache
<Directory /var/www/>
    Options Indexes FollowSymLinks
    AllowOverride None
    Require all granted
</Directory>
```

Change **`AllowOverride None`** to **`AllowOverride All`**:

```apache
<Directory /var/www/>
    Options Indexes FollowSymLinks
    AllowOverride All
    Require all granted
</Directory>
```

Press `Ctrl+O` then `Enter` to save, and `Ctrl+X` to exit.

For this change to take effect, you must restart Apache one last time. Future changes in `.htaccess` files will not require a restart.

That is the tradeoff in a single sentence: one-time central setup, then easier directory-level changes afterward.

```bash
sudo service apache2 restart
```

*This step is checked by the lab.*

## 3. Create the .htaccess File

Now that Apache is configured to look for `.htaccess` files, let's create one.

Navigate to the directory prepared for this lab:

```bash
cd /var/www/html/mysite
```

Create a new file named `.htaccess`:

```bash
touch .htaccess
```

The dot (`.`) at the beginning of the filename makes it a hidden file on Linux systems. Verify it was created by listing all files, including hidden ones:

```bash
ls -la
```

You should see `.htaccess` in the list.

*This step is checked by the lab.*

## 4. Configure a Redirect Rule

We will now add a **Redirect** rule to the `.htaccess` file. This is useful when you have moved a page and want to automatically send users from the old location to the new one.

Open the file with `nano`:

```bash
nano .htaccess
```

Add the following line to the file:

```apache
Redirect /mysite/old.html /mysite/new.html
```

Save (`Ctrl+O`, `Enter`) and exit (`Ctrl+X`).

**Note:** You **do not** need to restart Apache. As soon as you save the `.htaccess` file, the rule is active. This instant application is the primary benefit of using `.htaccess` files for development and minor adjustments.

This convenience is why `.htaccess` remained popular in shared hosting and legacy environments, even though many administrators prefer central configuration on modern managed servers.

*This step is checked by the lab.*

## 5. Test the Redirect

Let's verify that the redirect works as expected using `curl`.

We will request the "old" page (`old.html`) which does not actually exist. If our rule works, the server should tell us to go to `new.html` instead.

Run the following command:

```bash
curl -I http://localhost/mysite/old.html
```

- `-I`: Fetches only the HTTP headers, which is where the redirect information lives.

Look for the `Location` header in the output:

```plaintext
HTTP/1.1 302 Found
Date: ...
Server: Apache/...
Location: http://localhost/mysite/new.html
...
```

The `302 Found` status code and the `Location` header confirm that Apache processed your `.htaccess` file and is redirecting the request to the new page.

*This step is checked by the lab.*

## 6. Summary

In this lab, you successfully configured and used `.htaccess` files. You learned how to:

- Modify the main Apache configuration to allow overrides (`AllowOverride All`).
- Create an `.htaccess` file in a specific directory.
- Implement a `Redirect` rule to forward traffic.
- Verify that changes in `.htaccess` take effect immediately without restarting the server.

These files provide a powerful way to manage website configuration on a per-directory basis, essential for shared hosting environments or quick configuration changes.

