# Configuring Caching Resolver

| | |
|---|---|
| Type | Guided Lab |
| Level | Beginner |
| Time | 20 min |
| Access | Free |
| Content here | Full |
| In courses | none (skill tree only) |
| Skills | Host Name Resolution, Terminal File Editing, Elevated Privileges, Filesystem Paths, IP Addressing, Service Control, Process Inspection, Connectivity Testing |
| Lab page | [https://labex.io/labs/configuring-caching-resolver-636534](https://labex.io/labs/configuring-caching-resolver-636534) |

> In this lab, you will configure BIND as a caching DNS resolver on Ubuntu. You will learn how to edit the BIND configuration to set up forwarders and verify the performance improvement using the dig command.

## Steps

1. Introduction
2. Edit Global Options *(checked)*
3. Configure Forwarders *(checked)*
4. Restart the Service *(checked)*
5. Verify Caching Performance *(checked)*
6. Summary

---

## 1. Introduction

If every time you visited a website, your computer had to ask a central global server where it was, browsing would be slow and inefficient.

To solve this, DNS servers use **caching**. When a server has already looked up a name recently, it can remember the answer temporarily instead of asking again.

In this lab, you will configure your BIND server as a **Caching Resolver**:

1. **Forwarder**: When your server doesn't know an answer, it will ask a reliable public DNS server (like Google's DNS).
2. **Caching**: Once it receives the answer, it saves it. The next time you ask for the same website, it answers instantly from memory.

A **resolver** is the part of the DNS world that performs lookups on behalf of clients. A caching resolver may not own the domain data itself, but it knows how to find answers and remember them temporarily.

This setup speeds up name resolution and reduces repeated external queries. Caching is one reason DNS can scale across the Internet without every lookup starting from scratch.

## 2. Edit Global Options

To set up caching, you need to modify the global BIND configuration. The file that controls global settings and forwarding behavior is `/etc/bind/named.conf.options`.

Global options matter here because forwarding and caching are server-wide behaviors, not records inside one specific DNS zone.

Open this file using the `nano` text editor:

```bash
sudo nano /etc/bind/named.conf.options
```

Look for a section titled **forwarders**. In the default file, this block is "commented out" (disabled) with `//` slashes.

Keep the file open for the next step.

*This step is checked by the lab.*

## 3. Configure Forwarders

You will now tell BIND to forward unknown queries to Google's Public DNS server (`8.8.8.8`).

That means your server will not perform every recursive lookup from scratch by itself. Instead, it will delegate unresolved questions to an upstream resolver and then cache the replies locally.

In the `nano` editor, locate the commented-out `forwarders` block. You need to uncomment it and set the correct IP address.

1. Remove the `//` from the start of the line `forwarders {`.
2. Remove the `//` from the line with `0.0.0.0;` and change the IP to `8.8.8.8;`.
3. Remove the `//` from the closing bracket `};`.

The section should look exactly like this:

```plaintext
        forwarders {
                8.8.8.8;
        };
```

**Important**: Ensure every line ends with a semicolon `;`. BIND will fail to start if the syntax is incorrect.

Save your changes by pressing `Ctrl + O` then `Enter`. Exit the editor with `Ctrl + X`.

Verify your syntax using the check tool:

```bash
sudo named-checkconf
```

If the command returns no output, your syntax is correct. If it displays an error, reopen the file and check for missing semicolons.

This kind of syntax validation is especially important in DNS because a small punctuation mistake can stop name resolution entirely.

*This step is checked by the lab.*

## 4. Restart the Service

Editing configuration files does not change the running server immediately. You must restart the service for the changes to take effect.

Restart the `named` process:

```bash
sudo pkill named
sudo named -u bind
```

Check the status to ensure the server restarted successfully:

```bash
ps aux | grep named
```

If the process is running, your configuration has been accepted.

*This step is checked by the lab.*

## 5. Verify Caching Performance

Now you will test if the caching works using the `dig` tool. We will compare the time it takes for a "cold" query (first time) versus a "warm" query (cached).

First, query your local server (`@127.0.0.1`) for `google.com`:

```bash
dig @127.0.0.1 google.com
```

Look for the line `;; Query time:` near the bottom of the output. Since this is the first time, your server has to ask Google's server. The time will likely be **greater than 10 msec**.

Now, run the exact same command again immediately:

```bash
dig @127.0.0.1 google.com
```

Check the `;; Query time:` again. It should now be **0 msec** or **1 msec**.

This dramatic drop in time confirms that your BIND server answered from its local cache without needing to contact the internet again.

In real environments, the cache only lasts until the record's TTL expires. DNS caching is temporary by design so that records can still change over time.

*This step is checked by the lab.*

## 6. Summary

In this lab, you successfully configured a caching DNS resolver. You learned how to:

- **Edit the `named.conf.options` file** to configure global settings.
- **Set up Forwarders** to direct unknown queries to a public DNS server.
- **Restart the BIND service** to apply configuration changes.
- **Verify performance** using `dig`, demonstrating the speed benefits of DNS caching.

This configuration allows your server to handle DNS queries efficiently for any client on your network.

