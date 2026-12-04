# DNS Troubleshooting Tools

| | |
|---|---|
| Type | Guided Lab |
| Level | Beginner |
| Time | 20 min |
| Access | Free |
| Content here | Full |
| In courses | none (skill tree only) |
| Skills | Host Name Resolution, Connectivity Testing, IP Addressing, Log Viewing, Text Pattern Searching, Elevated Privileges |
| Lab page | [https://labex.io/labs/dns-troubleshooting-tools-636536](https://labex.io/labs/dns-troubleshooting-tools-636536) |

> In this lab, you will learn how to troubleshoot DNS resolution issues using standard Linux tools like `dig` and `nslookup`. You will perform specific queries, reverse lookups, trace resolution paths, and inspect logs.

## Steps

1. Introduction
2. Query a Specific Nameserver *(checked)*
3. Perform a Reverse Lookup *(checked)*
4. Trace the Resolution Path *(checked)*
5. Inspect System Logs *(checked)*
6. Summary

---

## 1. Introduction

When websites break or email fails, DNS is often a suspect. There is even a popular joke among system administrators: "It's always DNS."

In this lab, you will learn how to diagnose DNS issues using **`dig`** (**Domain Information Groper**), one of the standard DNS query tools on Linux.

Good DNS troubleshooting starts by asking exactly which server answered, which record type was requested, and where in the resolution chain the failure occurred.

You will learn how to:

1. **Query Specific Servers**: Ask a trusted source (like Google) instead of your local resolver.
2. **Reverse Lookup**: Find the domain name associated with an IP address.
3. **Trace Paths**: Follow a DNS request from the root servers down to the specific domain.
4. **Analyze Logs**: Inspect system logs to understand server-side errors.

## 2. Query a Specific Nameserver

By default, `dig` asks the DNS server configured in your system settings (usually your ISP or local router). Sometimes this local server has old or incorrect information. To troubleshoot, you need to ask a trusted, independent source.

You can force `dig` to query a specific server using the `@` symbol.

This is powerful because it lets you separate "my local resolver is wrong" from "the authoritative data itself is wrong." Querying a specific server removes ambiguity.

Let's ask Google's public DNS server (`8.8.8.8`) for the IP address of `example.com`.

Run the command:

```bash
dig @8.8.8.8 example.com
```

Inspect the output:

- **ANSWER SECTION**: Shows the current IP address.
- **SERVER**: The last line verifies which server answered (`8.8.8.8`).

This confirms that you successfully bypassed your local settings and got an answer directly from Google.

*This step is checked by the lab.*

## 3. Perform a Reverse Lookup

Usually, DNS turns names (`google.com`) into numbers. But sometimes—for example, when analyzing security logs—you have an IP address and want to know who owns it. This is called a **Reverse Lookup**.

Use the `-x` flag with `dig` to perform a reverse lookup. Let's verify who owns the IP `8.8.8.8`.

Reverse lookup is the opposite direction of normal DNS. Instead of name to address, it asks for address to name using special reverse-mapping zones and PTR records.

```bash
dig -x 8.8.8.8
```

Look at the **ANSWER SECTION**. You will see a **PTR** (Pointer) record pointing to `dns.google.`.

This confirms that the IP belongs to Google's DNS service. System administrators use this technique to verify if incoming traffic is from a legitimate source.

*This step is checked by the lab.*

## 4. Trace the Resolution Path

When you type a domain name, your computer doesn't just ask one server. It initiates a chain of queries starting from the Root Servers.

1. **Root Servers**: The highest authority.
2. **TLD Servers**: Managers of extensions like `.com` or `.org`.
3. **Authoritative Servers**: The specific server responsible for the domain.

If a website is unreachable, the `dig +trace` command helps you find exactly where the chain is broken.

This makes `+trace` especially valuable because it shows delegation step by step rather than giving you only the final answer or failure.

Run a trace for `example.com`:

```bash
dig +trace example.com
```

The output shows the entire journey:

1. Communicating with root servers.
2. Communicating with `.com` servers.
3. Finally reaching the `example.com` name server.

If the output stops abruptly at any stage, you know exactly which link in the chain is down.

*This step is checked by the lab.*

## 5. Inspect System Logs

If `dig` queries fail, the problem might be on the server itself. You need to check the server's logs.

On Ubuntu, the BIND service (process name `named`) writes its logs to `/var/log/syslog`.

We have simulated some common errors in the log file. Use `grep` to search for lines related to `named`:

```bash
sudo grep "named" /var/log/syslog
```

You might see messages indicating:

- `network unreachable`: Connectivity issues.
- `query denied`: Permission or ACL problems.
- `file not found`: Missing configuration files.

Logs are often the only place where the server explains *why* it refused or failed a query. Query tools tell you the symptom; logs often tell you the cause.

Reading these logs is often the only way to diagnose internal server configuration errors.

*This step is checked by the lab.*

## 6. Summary

In this lab, you learned to use the essential DNS troubleshooting toolkit:

- **`dig @server`**: To get a second opinion from a specific DNS server.
- **`dig -x`**: To identify the owner of an IP address (Reverse Lookup).
- **`dig +trace`**: To visualize the entire resolution chain and pinpoint failures.
- **`grep named`**: To inspect server logs for internal errors.

These tools allow you to diagnose connectivity issues precisely rather than guessing.

