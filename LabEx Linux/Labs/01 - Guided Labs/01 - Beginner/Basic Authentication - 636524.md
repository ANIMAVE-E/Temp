# Basic Authentication

| | |
|---|---|
| Type | Guided Lab |
| Level | Beginner |
| Time | 20 min |
| Access | Free |
| Content here | Full |
| In courses | none (skill tree only) |
| Skills | Elevated Privileges, Authentication, Package Updates, Package Lifecycle, File Creation, Password Security, Terminal File Editing, Service Control, Access Control Models, Connectivity Testing |
| Lab page | [https://labex.io/labs/basic-authentication-636524](https://labex.io/labs/basic-authentication-636524) |

> In this lab, you will learn how to secure web resources by setting up Basic Authentication using Nginx and apache2-utils. You will create a password file and configure Nginx to require credentials for access.

## Steps

1. Introduction
2. Install Password Tools *(checked)*
3. Create User Credentials *(checked)*
4. Configure Nginx for Authentication *(checked)*
5. Test Security *(checked)*
6. Summary

---

## 1. Introduction

Imagine you have a VIP section on your website. You don't want just anyone walking in; you want them to show an ID card first. In web terms, this is called **Authentication**.

In this lab, you will learn how to implement **Basic Authentication** on Nginx. This is one of the simplest ways to protect web content: when someone visits a secured page, the browser prompts for a username and password.

Basic Authentication is easy to configure and still useful for internal tools, temporary admin pages, or low-complexity protection. It is not a full identity platform, but it remains important to understand because you will see it often in operations work.

It is also important to know its limits. Basic Authentication sends credentials in a simple form that should normally be protected with HTTPS in real deployments.

You will:

1. Install the tools needed to create encrypted passwords.
2. Create a "guest list" (a password file) with authorized users.
3. Configure Nginx to check this list before letting anyone in.
4. Test the security to ensure unauthorized visitors are blocked.

## 2. Install Password Tools

To secure our website, we need a way to create and encrypt passwords. Nginx doesn't come with a built-in tool for this, so we use a standard utility called `htpasswd`.

Interestingly, `htpasswd` is part of the `apache2-utils` package (originally made for the Apache web server), but it works perfectly with Nginx too.

This is a good reminder that web ecosystem tools are often reusable across servers. Nginx can enforce the authentication policy even though the helper utility came from the Apache world.

First, update your package list:

```bash
sudo apt update
```

Next, install the utility package:

```bash
sudo apt install apache2-utils -y
```

Verify that the tool is installed correctly by checking its version:

```bash
htpasswd -v
```

You should see the version number printed, confirming you are ready to create credentials.

*This step is checked by the lab.*

## 3. Create User Credentials

Now you will create the "guest list"—a file containing usernames and encrypted passwords. Nginx will check this file whenever someone tries to log in.

We will create a hidden file named `.htpasswd` in the `/etc/nginx/` directory and add a user named `user1`.

Run the following command:

```bash
sudo htpasswd -c /etc/nginx/.htpasswd user1
```

**Crucial Warning:**

The `-c` flag stands for **Create**. It creates a *new* file. If you use `-c` on an existing file, **it will erase all existing users**! Use it only for the first user you add.

When prompted, enter the password `labex`. You will type it twice.
*Note: You won't see the characters on screen as you type. This is normal security behavior.*

Let's check if the file was created and what it looks like:

```bash
cat /etc/nginx/.htpasswd
```

You should see something like `user1:$apr1$xyz...`. That scrambled text is the encrypted password. Nginx can read it, but humans can't easily reverse it.

So the password file is storing hashes, not plain text passwords. This is a basic but important security property for any credential store.

*This step is checked by the lab.*

## 4. Configure Nginx for Authentication

Now we need to tell the "bouncer" (Nginx) to check the "guest list" (password file) before letting anyone into the `/secure` directory.

Open the default configuration file:

```bash
sudo nano /etc/nginx/sites-enabled/default
```

We need to add a new `location` block specifically for our secured folder. Scroll down inside the `server { ... }` block and add the following lines:

```nginx
    location /secure {
        auth_basic "Restricted Content";
        auth_basic_user_file /etc/nginx/.htpasswd;
    }
```

**What do these lines do?**

1. `location /secure { ... }`: Applies these rules only when a user visits `http://your-site/secure`.
2. `auth_basic "Restricted Content";`: Turns on authentication. The text in quotes is the message displayed on the login popup.
3. `auth_basic_user_file ...`: Tells Nginx where to find the file we created in Step 2.

This is another example of path-based behavior in Nginx. Different URL locations can have different security rules, which lets you protect only the parts of a site that need restriction.

Save the file (`Ctrl+O`, `Enter`) and exit (`Ctrl+X`).

Before reloading, always check for typos:

```bash
sudo nginx -t
```

If the test is successful, reload Nginx to activate the security:

```bash
sudo service nginx reload
```

*This step is checked by the lab.*

## 5. Test Security

It's time to verify that our security measures are working.

**Test 1: Access without password**

Try to access the secured page without providing any credentials:

```bash
curl -I http://localhost/secure/
```

You should see `HTTP/1.1 401 Unauthorized`.

That 401 response is the standard HTTP way for a server to say "authentication is required before I will serve this resource."

This means Nginx successfully blocked the request. It is asking for identification.

**Test 2: Access with password**

Now, provide the credentials using the `-u` flag (`username:password`).

```bash
curl -u user1:labex http://localhost/secure/
```

You should see the HTML content: `<h1>Welcome to the Secured Area</h1>`.

This confirms that:

1. Strangers are blocked (401 Unauthorized).
2. Authorized users are admitted (200 OK).

*This step is checked by the lab.*

## 6. Summary

In this lab, you successfully implemented Basic Authentication to protect a website directory. You learned how to:

1. **Install** `apache2-utils` to get the password generation tool.
2. **Generate** a secure password file using `htpasswd`.
3. **Configure** Nginx to restrict access using `auth_basic`.
4. **Verify** access control using `curl` status codes.

This provides a quick and effective layer of security for protecting sensitive areas of your web server.

