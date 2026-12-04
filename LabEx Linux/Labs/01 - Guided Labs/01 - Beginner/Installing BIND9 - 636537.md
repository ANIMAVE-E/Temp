# Installing BIND9

| | |
|---|---|
| Type | Guided Lab |
| Level | Beginner |
| Time | 20 min |
| Access | Free |
| Content here | Full |
| In courses | none (skill tree only) |
| Skills | Elevated Privileges, Package Updates, Package Lifecycle, Directory Creation, File Ownership, Detached Command Execution, Process Inspection, Network Connection Inspection, Command Pipelines, Text Pattern Searching, Directory Navigation, Directory Listing, File Viewing, Filesystem Paths |
| Lab page | [https://labex.io/labs/installing-bind9-636537](https://labex.io/labs/installing-bind9-636537) |

> In this lab, you will learn how to install and verify the BIND9 DNS server software on Ubuntu. You will explore the service status, check listening ports, and locate configuration files.

## Steps

1. Introduction
2. Install BIND9 *(checked)*
3. Start the BIND9 Service *(checked)*
4. Check Listening Ports *(checked)*
5. Explore Configuration Files *(checked)*
6. Summary

---

## 1. Introduction

The **DNS** (**Domain Name System**) is one of the Internet's core naming systems. It translates human-friendly names such as `google.com` into IP addresses that computers use for routing traffic.

When you type `google.com` into your browser, the network still needs an IP address to find the server. DNS provides that translation layer.

This matters because humans are good at remembering names, while computers route traffic by numeric addresses. DNS connects those two worlds.

It also helps to know that DNS is not one single global server. It is a distributed system of many servers, each responsible for different parts of the naming hierarchy.

**BIND9** (**Berkeley Internet Name Domain**) is one of the most well-known DNS server implementations on Linux and Unix systems. It has a long history and appears frequently in server administration and networking education.

In this lab, you will:

1. **Install BIND9**: Get the DNS server software running on your system.
2. **Start the Service**: Launch the background process that handles requests.
3. **Verify Listening Ports**: Ensure the server is ready to accept connections.
4. **Explore Configuration**: Locate the files that control how BIND behaves.

## 2. Install BIND9

The first step is to install the software. On Ubuntu, the package is called `bind9`.

At this stage you are installing a DNS server implementation, not yet deciding whether it will behave as a resolver, a caching server, or an authoritative server for your own zones.

Before installing any new software, it is good practice to update your package list. This ensures you install the latest version with all security updates.

Update your package list:

```bash
sudo apt update
```

Now, install BIND9 along with its utilities (`bind9utils`) and documentation (`bind9-doc`). The `-y` flag automatically answers "yes" to the installation prompt.

```bash
sudo apt install bind9 bind9utils bind9-doc -y
```

Wait for the installation to complete. You can verify that the package is installed by checking its policy status:

```bash
apt-cache policy bind9
```

You should see an "Installed" version number, confirming the software is on your system.

*This step is checked by the lab.*

## 3. Start the BIND9 Service

In this lab environment, the BIND9 service does not start automatically after installation. You need to start the `named` (Name Daemon) process manually.

The process name `named` is worth noticing because many DNS administration documents refer to BIND by that daemon name rather than by the package name.

First, create the runtime directory required by the process and set the correct permissions so the `bind` user can access it:

```bash
sudo mkdir -p /run/named
sudo chown bind:bind /run/named
```

Now, start the BIND9 service as the `bind` user:

```bash
sudo named -u bind
```

Verify that the service is running by checking the list of active processes:

```bash
ps aux | grep named
```

You should see the `named` process in the output. This confirms the DNS server is running in the background.

*This step is checked by the lab.*

## 4. Check Listening Ports

Just running the service isn't enough; it must be listening for incoming requests. DNS uses **Port 53**.

- **UDP Port 53**: Used for standard, small queries (e.g., "What is the IP for example.com?").
- **TCP Port 53**: Used for larger data transfers (e.g., Zone Transfers).

This is a useful DNS protocol detail. Many people think "DNS is UDP," but real DNS uses both transport types depending on the situation.

Use the `ss` command (Socket Statistics) to check if port 53 is open.

Check for listening UDP ports:

```bash
sudo ss -lunp | grep 53
```

- `-l`: Show listening sockets.
- `-u`: Show UDP.
- `-n`: Show numeric ports (53 instead of 'domain').
- `-p`: Show the process name (`named`).

You should see a line with `UNCONN` and port `53`.

Now, check for listening TCP ports:

```bash
sudo ss -ltnp | grep 53
```

- `-t`: Show TCP.

You should see a line with `LISTEN` and port `53`. This confirms your server is ready to receive DNS queries.

*This step is checked by the lab.*

## 5. Explore Configuration Files

Before customizing your DNS server, you need to know where the settings are stored. On Ubuntu, BIND9 configuration files are located in `/etc/bind`.

Navigate to the configuration directory:

```bash
cd /etc/bind
ls -l
```

Here are the key files you will work with in future labs:

- **`named.conf`**: The main configuration file. It acts as a master switchboard.
- **`named.conf.options`**: Contains global server options (e.g., forwarding, access control).
- **`named.conf.local`**: Where you define your local DNS zones.

View the content of the main configuration file:

```bash
cat named.conf
```

You will notice it primarily consists of `include` statements. This modular structure keeps the configuration organized by separating global options from specific zone definitions.

That modularity is important because DNS configuration quickly becomes hard to manage in one file. BIND separates concerns so you can reason about global behavior and zone-specific data more cleanly.

*This step is checked by the lab.*

## 6. Summary

In this lab, you successfully set up the foundation for a DNS server. You learned how to:

- **Install BIND9** and its utilities.
- **Start the `named` service** manually.
- **Verify network ports** to ensure the server is listening on port 53.
- **Locate configuration files** in `/etc/bind`.

Your server is now running with default settings. In the next steps, you will learn how to configure it to resolve specific domain names.

