# HAProxy Installation

| | |
|---|---|
| Type | Guided Lab |
| Level | Beginner |
| Time | 20 min |
| Access | Free |
| Content here | Full |
| In courses | none (skill tree only) |
| Skills | Elevated Privileges, Package Lifecycle, Command Execution, Directory Listing, File Viewing, Filesystem Paths, Directory Navigation, File Copying, File Metadata, Service Control |
| Lab page | [https://labex.io/labs/haproxy-installation-636569](https://labex.io/labs/haproxy-installation-636569) |

> In this lab, you will learn the fundamental steps to install and configure the HAProxy load balancer on an Ubuntu system. You will install the package, locate the default configuration files, create a safety backup, and verify that the service is running correctly.

## Steps

1. Introduction
2. Install HAProxy *(checked)*
3. Locate Configuration Files *(checked)*
4. Backup Default Configuration *(checked)*
5. Verify the Service *(checked)*
6. Summary

---

## 1. Introduction

Welcome to the world of Load Balancing!

Imagine a very popular restaurant. If there is only one waiter, customers will have to wait a long time to order and get their food. If the restaurant hires more waiters, they can serve more customers effectively. However, you need someone at the door (a host) to greet customers and direct them to the next available waiter.

In the world of computers, **HAProxy** (**High Availability Proxy**) sits in front of backend servers and distributes incoming traffic efficiently. This helps prevent any single server from becoming overloaded and improves availability.

That positioning is the key architectural idea. Clients connect to HAProxy first, not directly to the application servers. HAProxy becomes the controlled entry point that can spread traffic, hide backend details, and enforce routing policy.

Load balancers are important because scaling a service often means using multiple backend systems. Once you have more than one server, you need a smart entry point that decides where requests should go.

In this lab, you will start your journey by installing HAProxy on a Linux server. We assume you have no prior experience, so we will guide you through every concept:

1. **Installing Software**: How to get the program onto your system.
2. **Configuration Files**: Where the settings live.
3. **Backups**: How to play it safe before changing things.
4. **Services**: How to make sure the program is actually running.

By the end of this lab, you will have a working HAProxy "host" ready to direct traffic.

## 2. Install HAProxy

To begin, we need to install the HAProxy software. In the Linux world, we often use a tool called a "package manager" to install software, similar to how you might use an App Store on your phone. On this system (Ubuntu), the package manager is called `apt-get` (Advanced Package Tool).

We will also use a command called `sudo`. This stands for "SuperUser DO". It gives you administrator privileges for a single command, just like selecting "Run as Administrator" on Windows/Mac. You need these privileges because installing software changes the system for everyone.

Run the following command in your terminal. The `-y` part automatically says "Yes" to any confirmation prompts, making the process smoother.

```bash
sudo apt-get install haproxy -y
```

After the command finishes, text will stop scrolling. To verify that HAProxy is strictly installed, we can ask the program to tell us its version. This is a common way to check if a program is available.

```bash
haproxy -v
```

You should see an output like `HA-Proxy version 2.x.x`. This confirms that the software is installed and recognized by the system.

*This step is checked by the lab.*

## 3. Locate Configuration Files

Now that the software is installed, where does it keep its settings? In Linux, most system-wide settings are stored in text files located in the `/etc` directory (think of "etc" as "et cetera" or "everything else" configuration).

For load balancers, configuration is especially important because behavior is policy-driven. Which ports HAProxy listens on, which backends exist, and how requests are distributed all come from the config file.

For HAProxy, the main configuration file is located at `/etc/haproxy/haproxy.cfg`.

Let's look inside the `/etc/haproxy` directory to see the files there. We use the `ls` (list) command for this. The `-l` flag tells `ls` to use a "long" format, giving us more details like file size and ownership.

```bash
ls -l /etc/haproxy
```

You will see `haproxy.cfg` in the list. The `.cfg` extension stands for "configuration". This text file contains all the rules that tell HAProxy how to route traffic.

To peek at the contents of this file without opening a text editor, use the `cat` (concatenate) command. It simply dumps the text of the file onto your screen.

```bash
cat /etc/haproxy/haproxy.cfg
```

Don't worry about understanding the contents just yet. For now, it is enough to know that this file exists and contains the default settings.

*This step is checked by the lab.*

## 4. Backup Default Configuration

Here is a golden rule for system administrators: **Always backup configuration files before changing them.**

This matters even more for infrastructure entry points like load balancers. A small syntax mistake can affect traffic for every backend behind the service, not just one local process.

Imagine editing a document and accidentally deleting an important paragraph. If you didn't save a separate copy of the original, you might be in trouble. The same applies here. If we confuse HAProxy with bad settings, we want to be able to easily revert to the original state.

We will create a copy of `haproxy.cfg` and name it `haproxy.cfg.original`.

First, let's move into the directory using the `cd` (change directory) command. This serves as our workspace.

```bash
cd /etc/haproxy
```

Now, use the `cp` (copy) command to make the backup. We use `sudo` because this directory belongs to the system administrator (root), so regular users can't write here without permission.

```bash
sudo cp haproxy.cfg haproxy.cfg.original
```

Finally, let's verify that our backup exists.

```bash
ls -l
```

You should see two files now: `haproxy.cfg` (the one we will edit later) and `haproxy.cfg.original` (our safety net).

*This step is checked by the lab.*

## 5. Verify the Service

Installing the software is like buying a car; it's sitting in the driveway (your hard drive). Now we need to start the engine. In Linux, background programs like HAProxy are called "services".

This also highlights the difference between package installation and live service state. A package can be installed perfectly while the daemon is still stopped, misconfigured, or unhealthy.

We want to make sure the HAProxy service is "active" or "running". This means it is loaded in memory and ready to accept connections.

We use the `service` command to manage these background programs. First, let's explicitly tell it to start (even if it might have started automatically).

```bash
sudo service haproxy start
```

Now, let's check its health status.

```bash
sudo service haproxy status
```

Locked at the output lines. You are looking for a green dot or the words **active (running)**. This confirms that HAProxy is up and running.

If you ever need to stop it or apply new changes, you can use:

- `sudo service haproxy stop` (to turn off the engine)
- `sudo service haproxy restart` (to restart the engine, useful after configuration changes)

For now, just ensure it shows as active.

*This step is checked by the lab.*

## 6. Summary

Congratulations! You have successfully completed the first step in building a robust infrastructure.

In this lab, you learned:

- How to install software (`haproxy`) using `apt-get`, the Linux app store.
- How to find configuration files in `/etc/haproxy`.
- The critical habit of backing up files before editing (`cp`).
- How to start and check the status of a background service.

Your "Traffic Officer" is now hired and waiting for instructions. In the next lab, we will teach it how to actually direct traffic to different web servers.

