# Installing and Verifying Nginx

| | |
|---|---|
| Type | Guided Lab |
| Level | Beginner |
| Time | 20 min |
| Access | Free |
| Content here | Full |
| In courses | none (skill tree only) |
| Skills | Elevated Privileges, Package Lifecycle, Command Execution, Service Control, Network Connection Inspection, Command Pipelines, Text Pattern Searching, Connectivity Testing, File Viewing |
| Lab page | [https://labex.io/labs/installing-and-verifying-nginx-636527](https://labex.io/labs/installing-and-verifying-nginx-636527) |

> In this lab, you will learn how to install the Nginx web server on Ubuntu, verify its service status, check listening ports, and access the default landing page.

## Steps

1. Introduction
2. Install the Nginx Package *(checked)*
3. Start and Check the Service *(checked)*
4. Verify Network Ports *(checked)*
5. Test the Web Server *(checked)*
6. Summary

---

## 1. Introduction

**Nginx** (pronounced "engine-x") is one of the most popular web servers in the world. A web server receives HTTP requests from clients and returns web content such as HTML pages, images, or API responses.

A web server is not the website content itself. It is the service that listens for network requests and decides how those requests should be handled and what response should be sent back.

Nginx became especially well known for its event-driven architecture, which lets it handle many simultaneous connections efficiently. That is one reason it became popular for high-traffic websites and reverse proxy setups.

In this lab, you will take your first step into the world of web hosting. You will learn how to:

1. Install the Nginx software on a Linux system.
2. Manage the Nginx background service.
3. Verify that the server is listening for connections.
4. Test the server to see it in action.

We will guide you through every command, making this lab suitable even if you are completely new to Linux.

## 2. Install the Nginx Package

In this step, you will install the Nginx software using the system's package manager.

Ubuntu uses a tool called `apt` (Advanced Package Tool). You can think of `apt` as the "App Store" for the Linux command line—it downloads and installs software for you.

To install Nginx, run the following command in your terminal. We use `sudo` ("SuperUser DO") to run the command with administrator privileges.

As with other infrastructure packages, installing Nginx puts the program and configuration files on disk. The running service is a separate concern handled in the next step.

```bash
sudo apt install nginx -y
```

**What does this command do?**

* `sudo`: Grants administrative rights required for installation.
* `apt install`: Tells the system to install a package.
* `nginx`: The name of the package we want.
* `-y`: Automatically answers "yes" to confirmation prompts, making the process smoother.

Once the installation finishes, verify that Nginx is present by checking its version:

```bash
nginx -v
```

You should see output similar to `nginx version: nginx/1.18.0...`. This confirms the software is installed on your system.

*This step is checked by the lab.*

## 3. Start and Check the Service

In this step, you will start Nginx and confirm that its service is running. Installing the software places the files on your disk, but Nginx is designed to run as a **service** (or daemon). This means it runs silently in the background, waiting for web requests.

This separation between installed software and active service is important. A package can be present on the machine while the server process is stopped and serving nothing.

First, let's check the status of the Nginx service to see if it's running:

```bash
sudo service nginx status
```

In some environments, the service starts automatically after installation. In others, it might be stopped.

If the status is not "running" (or if you just want to be sure), start the service explicitly:

```bash
sudo service nginx start
```

This ensures your "digital waiter" is awake and ready to take orders.

*This step is checked by the lab.*

## 4. Verify Network Ports

In this step, you will confirm that the web server is listening on **Port 80**. You can imagine a port as a specific door in a building. The computer is the building, and Port 80 is the door labeled "Web Requests". Nginx needs to keep this door open to let users in.

Port 80 is the standard default for plain HTTP traffic. When a browser or `curl` makes a simple web request without HTTPS, this is the conventional destination unless told otherwise.

We will use a network tool called `ss` to check which ports are currently open (listening).

Run the following command:

```bash
sudo ss -tuln
```

**Understanding the flags:**

* `-t`: Show **TCP** connections (the protocol used for web).
* `-u`: Show **UDP** connections.
* `-l`: Show **Listening** sockets (open ports).
* `-n`: Show **Numbers** (e.g., "80") instead of service names (e.g., "http").

To make it easier to find Nginx among the results, we can filter the output using `grep`:

```bash
sudo ss -tuln | grep :80
```

You should see a line containing `LISTEN` and `:80`. This confirms that Nginx is successfully listening on Port 80 and ready to accept connections.

*This step is checked by the lab.*

## 5. Test the Web Server

In this step, you will make an HTTP request to verify that Nginx returns its welcome page.

Since we are using a command-line interface without a graphical browser like Chrome or Firefox, we will use a tool called `curl`. `curl` allows you to retrieve data from URLs directly in the terminal.

Run the following command to access your own server (`localhost`):

```bash
curl localhost
```

You should see the raw HTML code of the default Nginx welcome page.

**Example Output:**

```html
<!DOCTYPE html>
<html>
<head>
<title>Welcome to nginx!</title>
...
<h1>Welcome to nginx!</h1>
<p>If you see this page, the nginx web server is successfully installed and
working. Further configuration is required.</p>
...
```

If you see this "Welcome to nginx!" message, congratulations! Your web server is fully operational.

At that point, you have verified the whole chain: package installed, service running, port listening, and HTTP response being served correctly.

*This step is checked by the lab.*

## 6. Summary

In this lab, you successfully installed and verified the Nginx web server. You learned how to:

1. **Install** the Nginx package using `apt`.
2. **Manage** the background service using `service`.
3. **Verify** network listening ports using `ss`.
4. **Test** the server response using `curl`.

These are the fundamental skills for any Linux system administrator. You now have a working web server ready for configuration.

