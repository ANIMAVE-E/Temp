# Configuring Virtual Hosts

| | |
|---|---|
| Type | Guided Lab |
| Level | Beginner |
| Time | 20 min |
| Access | Free |
| Content here | Full |
| In courses | none (skill tree only) |
| Skills | Elevated Privileges, File Creation, Directory Creation, File Ownership, File Viewing, Directory Navigation, File Metadata, Terminal File Editing, Filesystem Paths, Service Control, Connectivity Testing, Host Name Resolution |
| Lab page | [https://labex.io/labs/configuring-virtual-hosts-636525](https://labex.io/labs/configuring-virtual-hosts-636525) |

> In this lab, you will learn how to configure Nginx virtual hosts (server blocks) to serve multiple websites from a single server instance on Ubuntu.

## Steps

1. Introduction
2. Set Up the Website Directory *(checked)*
3. Create a Configuration File *(checked)*
4. Define the Server Block *(checked)*
5. Test and Enable the Configuration *(checked)*
6. Summary

---

## 1. Introduction

In the world of web hosting, it is common to host multiple websites on a single server (computer). Think of your server like a large apartment building. Just as one building can have many different families living in different apartments, one Nginx server can host many different websites.

In Nginx specifically, this feature is called **server blocks**. In Apache and many older tutorials, the similar concept is often called a **virtual host**.

The core idea is name-based hosting. One server process can decide which site configuration to use based on the hostname sent by the client in the HTTP request.

By using server blocks, you can tell Nginx to respond differently depending on the requested hostname. This is fundamental to modern web hosting because one machine often serves many sites or applications.

In this lab, you will learn how to:

1. Create a dedicated folder (Document Root) for a new website.
2. Write a configuration file (the "rule book") for that site.
3. Tell Nginx to listen for that specific website name.
4. Restart Nginx to make the new site go live.

We will simulate a domain name `site1.test` locally on your server so you can see it in action.

## 2. Set Up the Website Directory

The "Document Root" is simply the folder where your website's files live. Nginx needs to know exactly where to look when someone requests your site.

This is the static-file serving model: the web server maps requested URLs to files on disk and returns those files directly when the rules match.

In this step, we will create a folder for `site1.test` and place a simple HTML page inside it.

First, create the directory (folder). We will put it in `/var/www/`, which is a standard location for web files on Linux.

```bash
sudo mkdir -p /var/www/site1
```

Next, we need to ensure you have permission to edit this folder. By default, `sudo` makes the `root` user the owner. We want to change ownership so that you (the current user) can edit files easily without needing `sudo` every time.

```bash
sudo chown -R $USER:$USER /var/www/site1
```

Now, let's create the homepage. We will create a file named `index.html`. This is the standard name for the main page of any website.

We will use `nano`, a beginner-friendly text editor in the terminal.

```bash
nano /var/www/site1/index.html
```

Type or copy the following HTML code into the editor:

```html
<html>
  <head>
    <title>Welcome to Site 1</title>
  </head>
  <body>
    <h1>Success! Site 1 is working!</h1>
  </body>
</html>
```

**How to save in Nano:**

1. Press `Ctrl + O` (then hit `Enter` to confirm the filename).
2. Press `Ctrl + X` to exit the editor.

Let's double-check that the file was created correctly by printing its content to the screen:

```bash
cat /var/www/site1/index.html
```

*This step is checked by the lab.*

## 3. Create a Configuration File

Nginx follows instructions found in "configuration files." On Ubuntu, Nginx is pre-configured to automatically look for any files ending in `.conf` inside the directory `/etc/nginx/conf.d/`.

This file-based design is one reason Nginx is popular in operations work. Each site or feature can be described declaratively in configuration, reviewed as text, and tested before reload.

This setup is very convenient because it allows us to keep the configuration for each website in its own separate file. This is much cleaner than having one giant, messy file for every single site.

In this step, we will create an empty configuration file for our new site.

First, navigate to the configuration directory:

```bash
cd /etc/nginx/conf.d/
```

Now, create a new empty file named `site1.conf`. Naming it after the website helps keep things organized.

```bash
sudo touch site1.conf
```

Verify that the file has been created:

```bash
ls -l site1.conf
```

Right now, the file is empty. In the next step, we will add the necessary rules.

*This step is checked by the lab.*

## 4. Define the Server Block

Now we need to write the instructions (the Server Block) inside our file. This tells Nginx: "When someone asks for `site1.test`, serve them the files from `/var/www/site1`."

Open the file with the `nano` editor:

```bash
sudo nano /etc/nginx/conf.d/site1.conf
```

Type precisely the following configuration. Be very careful with punctuation: every directive usually ends with a semicolon `;` and blocks are enclosed in curly braces `{ }`.

```nginx
server {
    listen 80;
    server_name site1.test;

    root /var/www/site1;
    index index.html;

    location / {
        try_files $uri $uri/ =404;
    }
}
```

**Breaking down the configuration:**

- `server { ... }`: Defines a new server block (a distinct website).
- `listen 80;`: Tells Nginx to listen for standard web traffic (HTTP) on port 80.
- `server_name site1.test;`: **Crucial Step**. This is the domain name Nginx listens for. If a request comes in for "site1.test", this block takes charge.

That is what lets one Nginx instance host multiple sites. Different `server_name` values can point to different document roots, application backends, or behaviors.

- `root /var/www/site1;`: Tells Nginx where the files for this site are located on the disk.
- `index index.html;`: Specifies the default file to serve if the user doesn't ask for a specific page.
- `location / { ... }`: This block handles how files are found. The `try_files` line basically says: "Try to find the file; if it's not there, show a 404 Not Found error."

Save the file (`Ctrl+O`, `Enter`) and exit (`Ctrl+X`).

*This step is checked by the lab.*

## 5. Test and Enable the Configuration

We have created the file, but Nginx hasn't loaded it yet. Before we tell Nginx to load it, we must ensure there are no typos. Nginx includes a built-in tester for this purpose.

Run the configuration test:

```bash
sudo nginx -t
```

You should see output ending in: `syntax is ok`
`test is successful`

If you see an error, `nginx -t` will tell you exactly which line is wrong. Go back and fix it with `nano`.

Once the test passes, safely reload Nginx. We use `reload` instead of `restart` because `reload` keeps the server running for other users while it updates the settings.

This is a common production habit. Reloading applies configuration changes with less disruption because the service does not need to go fully down and come back up.

```bash
sudo service nginx reload
```

Now, let's verify that your "Virtual Host" is working. We will use `curl` to visit the domain.

*Note: In the setup for this lab, we tricked the system into thinking `site1.test` points to your local machine (`127.0.0.1`), so this command works locally.*

```bash
curl http://site1.test
```

You should see your HTML success message:

```html
<html>
  <head>
    <title>Welcome to Site 1</title>
  </head>
  <body>
    <h1>Success! Site 1 is working!</h1>
  </body>
</html>
```

This confirms that Nginx received the request for "site1.test", matched it to your new Server Block, and served the correct file.

*This step is checked by the lab.*

## 6. Summary

In this lab, you successfully configured a Virtual Host (Server Block) in Nginx. You learned how to:

1. **Set up a document root**: A dedicated directory for your website's files.
2. **Create a Server Block**: A configuration file in `/etc/nginx/conf.d/` that maps a domain name to that directory.
3. **Validate and Reload**: Checking for syntax errors before applying changes.

This is a fundamental skill for web hosting, allowing you to run multiple websites (like `example.com`, `blog.example.com`, `test.com`) efficiently on a single server.

