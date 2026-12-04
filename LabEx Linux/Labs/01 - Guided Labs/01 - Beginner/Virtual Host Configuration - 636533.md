# Virtual Host Configuration

| | |
|---|---|
| Type | Guided Lab |
| Level | Beginner |
| Time | 20 min |
| Access | Free |
| Content here | Full |
| In courses | none (skill tree only) |
| Skills | Elevated Privileges, Directory Listing, Directory Navigation, File Copying, Directory Creation, Output Duplication, Terminal File Editing, Filesystem Paths, Filesystem Links, Service Control, Connectivity Testing |
| Lab page | [https://labex.io/labs/virtual-host-configuration-636533](https://labex.io/labs/virtual-host-configuration-636533) |

> In this lab, you will learn how to configure Apache Virtual Hosts on Ubuntu. You will create a custom site configuration, modify server settings, and enable the new site to serve content from a specific directory.

## Steps

1. Introduction
2. Create a New Site Configuration *(checked)*
3. Configure the Virtual Host *(checked)*
4. Enable the Virtual Host *(checked)*
5. Apply Changes and Verify *(checked)*
6. Summary

---

## 1. Introduction

In this lab, you will learn about **Virtual Hosts**.

Recall the "Librarian" analogy from the previous lab. By default, the librarian (Apache) retrieves books from one main shelf (`/var/www/html`). But what if you want to host two different websites—like `google.com` and `facebook.com`—on the same server? You wouldn't want to mix their files in the same directory.

**Virtual hosts** allow you to run multiple websites on a single server. Apache selects the correct configuration based on the requested hostname and then serves content from the matching document root.

This is the same high-level hosting concept you saw with Nginx server blocks, but Apache expresses it with its own configuration style and helper tools.

This concept is foundational for shared hosting and multi-site server administration. One machine, one IP address, and one web server can still serve many separate websites cleanly.

In this lab, you will:

1. **Create a New Configuration**: Set up a separate configuration file for a custom site.
2. **Set Up Content**: Create a unique directory and landing page for the new site.
3. **Enable the Site**: Activate the new configuration using Apache tools.
4. **Test the Configuration**: Verify that Apache serves the correct content based on the requested domain.

## 2. Create a New Site Configuration

Apache on Ubuntu stores site configurations in the `/etc/apache2/sites-available/` directory. The best way to create a new configuration is to copy the default one.

Navigate to the directory containing the site configurations:

```bash
cd /etc/apache2/sites-available/
```

List the files to see the default configuration:

```bash
ls
```

You should see `000-default.conf`.

Copy this default configuration to a new file named `site-custom.conf`:

Starting from a working template reduces mistakes because Apache site files contain several small but important structural details such as the `VirtualHost` block and log directives.

```bash
sudo cp 000-default.conf site-custom.conf
```

Verify that the new file has been created:

```bash
ls -l site-custom.conf
```

You now have a template to work with, ensuring you don't start from a blank file.

*This step is checked by the lab.*

## 3. Configure the Virtual Host

You need to tell Apache two things about your new site:

1. **DocumentRoot**: Where the files are stored.
2. **ServerName**: The domain name of the website.

Those two ideas form the core of name-based virtual hosting: which hostname should match this site, and which content directory should be served when it matches.

First, create a directory for your custom site's content:

```bash
sudo mkdir -p /var/www/html/site-custom
```

Create a sample HTML file in that directory so you can identify the site:

```bash
echo "<h1>Welcome to the Custom Site</h1>" | sudo tee /var/www/html/site-custom/index.html
```

Now, edit your configuration file:

```bash
sudo nano /etc/apache2/sites-available/site-custom.conf
```

Make the following changes:

Find the line `DocumentRoot /var/www/html`. Change it to:

```apache
DocumentRoot /var/www/html/site-custom
```

Find the line `#ServerName www.example.com`. Remove the `#` and change it to:

```apache
ServerName site-custom.localhost
```

The file should look like this (ignoring the comments):

```apache
<VirtualHost *:80>
    ServerName site-custom.localhost
    ServerAdmin webmaster@localhost
    DocumentRoot /var/www/html/site-custom

    ErrorLog ${APACHE_LOG_DIR}/error.log
    CustomLog ${APACHE_LOG_DIR}/access.log combined
</VirtualHost>
```

Press `Ctrl+X`, then `Y`, and `Enter` to save and exit `nano`.

*This step is checked by the lab.*

## 4. Enable the Virtual Host

In Apache on Ubuntu, creating a configuration file in `sites-available` does not automatically make it active. You must "enable" it, which creates a link in the `sites-enabled` directory.

This split between available and enabled configurations is another Ubuntu Apache convention. It lets administrators keep reusable site definitions on disk without activating all of them at once.

Use the `a2ensite` (Apache 2 Enable Site) command:

```bash
sudo a2ensite site-custom.conf
```

You should see a message suggesting you reload the service.

Verify that the site is enabled by listing the contents of the `sites-enabled` directory:

```bash
ls -l /etc/apache2/sites-enabled/
```

You will see `site-custom.conf` listed as a link.

*This step is checked by the lab.*

## 5. Apply Changes and Verify

Whenever you modify configuration files, you must reload Apache for the changes to take effect.

Reload the Apache service:

```bash
sudo service apache2 reload
```

**Note**: We use `reload` instead of `restart` because `reload` allows the server to keep running while it reads the new configuration. `restart` would briefly stop the server, disconnecting active users.

That distinction is operationally important on busy servers. Configuration management is not only about correctness, but also about minimizing disruption while applying changes.

Now, verify your setup. Since we don't have a real DNS record for `site-custom.localhost`, we will use `curl` to simulate a request with that hostname.

Run the following command:

```bash
curl -H "Host: site-custom.localhost" http://localhost
```

You should see: `<h1>Welcome to the Custom Site</h1>`

If you run `curl localhost` (without the specific host header), you will see the default "It works!" page or the "Hello LabEx" page from the previous lab, proving that Apache is serving different content based on the hostname.

*This step is checked by the lab.*

## 6. Summary

In this lab, you learned how to configure Apache Virtual Hosts. You successfully:

- Created a new site configuration by copying the default template.
- Configured a custom `DocumentRoot` and `ServerName`.
- Enabled the site using `a2ensite`.
- Reloaded Apache to apply the changes and verified the result using `curl`.

Virtual Hosts are a powerful feature that allows a single server to host unlimited independent websites, making efficient use of resources.

