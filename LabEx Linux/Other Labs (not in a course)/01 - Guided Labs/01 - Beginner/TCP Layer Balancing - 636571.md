# TCP Layer Balancing

| | |
|---|---|
| Type | Guided Lab |
| Level | Beginner |
| Time | 20 min |
| Access | Free |
| Content here | Full |
| In courses | none (skill tree only) |
| Skills | Elevated Privileges, Terminal File Editing, Network Connection Inspection, Service Definitions, Service Control, Detached Command Execution |
| Lab page | [https://labex.io/labs/tcp-layer-balancing-636571](https://labex.io/labs/tcp-layer-balancing-636571) |

> In this lab, you will learn how to configure HAProxy for TCP layer load balancing. You will set up a listener for database traffic and route it to simulated backend servers.

## Steps

1. Introduction
2. Create a Listen Block *(checked)*
3. Configure TCP Mode *(checked)*
4. Define Backend Servers *(checked)*
5. Test the Connection *(checked)*
6. Summary

---

## 1. Introduction

In previous labs, we worked with Web Traffic (HTTP). That is like a receptionist reading your mail and deciding where to send it based on the contents (Layer 7).

Now, we will explore **TCP load balancing** at **Layer 4**. In this mode, the load balancer routes connections based on transport-level information such as IP addresses and ports without understanding HTTP content.

That is the key contrast with HTTP-aware balancing. At Layer 4, HAProxy treats traffic more like a stream of bytes and does not make decisions based on URLs, headers, or other application details.

This is useful for:

- **Databases** (like MySQL or PostgreSQL).
- **Encrypted traffic** where the balancer cannot inspect application details.
- **Fast routing** (less work for the balancer).

In this lab, you will pretend to be building a **Database Cluster**. Since setting up real databases takes too long, we will simulate them, but the technique is exactly the same.

## 2. Create a Listen Block

We want to listen for traffic intended for a MySQL database. The standard port for this is **3306**.

This is a good example of why Layer 4 balancing exists. Many important services are not plain HTTP, and some traffic may be encrypted or otherwise opaque to higher-layer inspection.

We will use a shortcut in HAProxy called a `listen` block. Instead of writing separate `frontend` and `backend` sections (like we did for web traffic), we can combine them into one block. This is very common for simple TCP setups.

Open the configuration file:

```bash
sudo nano /etc/haproxy/haproxy.cfg
```

Scroll to the bottom. Add this new section:

```haproxy
listen mysql-cluster
    bind *:3306
```

**Decoding the config:**

- `listen mysql-cluster`: "Create a combined group named mysql-cluster."
- `bind *:3306`: "Listen for connections on port 3306."

Don't close the file yet!

*This step is checked by the lab.*

## 3. Configure TCP Mode

By default, HAProxy might expect web traffic (HTTP). If we send database traffic to it, it might get confused trying to read "web headers" that don't exist.

We need to explicitly tell it: "This is raw traffic. Do not inspect it. Just forward it." We do this by setting the mode to `tcp`.

Choosing `mode tcp` changes both performance and decision-making. HAProxy has less application knowledge, but it can handle generic connection forwarding for many protocols.

In your open file, add `mode tcp` and `option tcp-check` to the block.

It should look like this:

```haproxy
listen mysql-cluster
    bind *:3306
    mode tcp
    option tcp-check
```

**Key details:**

- `mode tcp`: Switches to Layer 4 (Transport Layer) mode. Faster, simpler transmission.
- `option tcp-check`: Tells HAProxy to check if the server is alive by just trying to connect (TCP Handshake), rather than asking for a webpage.

Save (`Ctrl+O`, `Enter`) and Exit (`Ctrl+X`).

*This step is checked by the lab.*

## 4. Define Backend Servers

Now, where does the traffic go? We need to define our database servers.

In a real company, these would be IP addresses of powerful database machines. Here, we will simulate two database servers on our local machine using ports `3307` and `3308`.

Even in this simple lab, the main idea is realistic: one frontend entry point can hide multiple backend destinations and spread incoming connections across them.

Open the config file again:

```bash
sudo nano /etc/haproxy/haproxy.cfg
```

Update your `mysql-cluster` block to include the balancing method and the server list:

```haproxy
listen mysql-cluster
    bind *:3306
    mode tcp
    option tcp-check
    balance roundrobin
    server db1 127.0.0.1:3307 check
    server db2 127.0.0.1:3308 check
```

**Breakdown:**

- `balance roundrobin`: Just like with web servers, we take turns.
- `server db1 ...`: Defines the first database worker on port 3307.
- `server db2 ...`: Defines the second database worker on port 3308.

Save (`Ctrl+O`, `Enter`) and Exit (`Ctrl+X`).

Check if your config is valid (no typos):

```bash
sudo haproxy -c -f /etc/haproxy/haproxy.cfg
```

If it says "Configuration file is valid", you are good to go!

*This step is checked by the lab.*

## 5. Test the Connection

Let's test if it works.

First, restart HAProxy to apply the new settings:

```bash
sudo service haproxy restart
```

Now, we need to fake the database servers. We will use a tool called `nc` (Netcat), which is like a "Swiss army knife" for networking. We can use it to listen on a port and reply with text.

Start Fake Database 1 (running in the background):

```bash
nohup sh -c 'while true; do echo "Response from DB1" | nc -l -p 3307 -q 1; done' > /dev/null 2>&1 &
```

Start Fake Database 2 (running in the background):

```bash
nohup sh -c 'while true; do echo "Response from DB2" | nc -l -p 3308 -q 1; done' > /dev/null 2>&1 &
```

*Don't worry about the complexity of these commands. They essentially say: "Keep listening on port 3307/3308 and reply to anyone who calls."*

Now, act as a client! Connect to the HAProxy Manager on port **3306**:

```bash
nc localhost 3306
```

You should see "Response from DB1" (or DB2).

Try it again:

```bash
nc localhost 3306
```

It should switch: "Response from DB2".

You have successfully routed traffic to different destinations without HAProxy ever looking inside the data packet!

*This step is checked by the lab.*

## 6. Summary

In this lab, you explored the world of **Layer 4 Load Balancing**.

You learned that:

1. **TCP Mode** is used for non-web traffic like databases.
2. **Listen Blocks** are a convenient shortcut to combine frontend and backend settings.
3. HAProxy can route traffic blindly, acting like a mail carrier who just reads the address on the box.

This is a critical skill for building robust infrastructure that involves more than just web servers.

