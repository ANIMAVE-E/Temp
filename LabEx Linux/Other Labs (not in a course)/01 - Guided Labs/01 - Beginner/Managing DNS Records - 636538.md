# Managing DNS Records

| | |
|---|---|
| Type | Guided Lab |
| Level | Beginner |
| Time | 20 min |
| Access | Free |
| Content here | Full |
| In courses | none (skill tree only) |
| Skills | Host Name Resolution, Elevated Privileges, Terminal File Editing, IP Addressing, Service Control, Connectivity Testing |
| Lab page | [https://labex.io/labs/managing-dns-records-636538](https://labex.io/labs/managing-dns-records-636538) |

> In this lab, you will learn how to manage DNS records using BIND9. You will practice adding A and CNAME records, updating the SOA serial number, and reloading the zone configuration.

## Steps

1. Introduction
2. Add an A Record *(checked)*
3. Add a CNAME Record *(checked)*
4. Update the Serial Number *(checked)*
5. Reload and Verify *(checked)*
6. Summary

---

## 1. Introduction

In previous labs, you built the DNS server infrastructure. Now, you will act as a **DNS Administrator** managing the data.

A DNS zone becomes useful only when it contains records.

- **A record**: Maps a hostname directly to an IPv4 address.
- **CNAME record**: Maps an alias to another hostname.

These record types illustrate an important DNS idea: sometimes a name points directly to an address, and sometimes a name points to another name.

That distinction matters because aliases and canonical names behave differently. A CNAME does not end the lookup by itself; it points the resolver to another hostname that must then be resolved.

In this lab, you will work with a pre-configured domain called `project.local`. You will:

1. **Add a Host**: Create an A record for a new server.
2. **Create an Alias**: Create a CNAME record for a web address.
3. **Update the Zone**: Increment the version number (Serial) so the server detects the change.
4. **Reload**: Apply the changes without restarting the entire server.

## 2. Add an A Record

The most fundamental task in DNS is mapping a name to an IP address using an **A Record**.

For this lab, a zone for `project.local` has already been created for you at `/etc/bind/db.project.local`. You need to add a record for `server1` pointing to the IP `192.168.1.10`.

Open the zone file:

```bash
sudo nano /etc/bind/db.project.local
```

Scroll to the bottom of the file and add the following line:

```plaintext
server1 IN      A       192.168.1.10
```

This line tells BIND that within the `project.local` domain, the name `server1` corresponds to the IP address `192.168.1.10`.

An A record is the simplest kind of forward DNS data: name to IPv4 address. It is the basic building block most other human-facing service names rely on.

Save the file (`Ctrl+O`, `Enter`) and exit (`Ctrl+X`).

*This step is checked by the lab.*

## 3. Add a CNAME Record

Often, you want multiple names to point to the same server. For instance, users might type `www.project.local`, but the web server is actually hosted on `server1`.

Instead of creating a second A record (which requires updating two places if the IP changes), you use a **CNAME** record to create an alias.

Open the zone file again:

```bash
sudo nano /etc/bind/db.project.local
```

Add the following line at the bottom:

```plaintext
www     IN      CNAME   server1
```

This tells BIND: "If anyone asks for `www`, redirect them to `server1`."

**Note**: A CNAME points to another *name*, not an IP address.

This is one of the most common beginner mistakes in DNS editing. If the target is an IP address, you need an A record instead of a CNAME.

Save and exit the file.

*This step is checked by the lab.*

## 4. Update the Serial Number

This is a critical step that beginners often miss. **DNS servers rely on the Serial Number to detect changes.** If you edit the file but do not change the serial number, the server (and other servers on the internet) might assume the file hasn't changed and ignore your updates.

That serial value is the zone's version counter. In multi-server DNS setups, it is how secondaries know whether they should fetch updated zone data from the master.

You must increment the Serial number in the SOA record.

Open the file:

```bash
sudo nano /etc/bind/db.project.local
```

Locate the SOA section at the top:

```plaintext
@       IN      SOA     ns.project.local. root.project.local. (
                              1         ; Serial
```

Change the `1` to `2`:

```plaintext
                              2         ; Serial
```

This signals to BIND that this is version 2 of the zone file.

Save and exit.

*This step is checked by the lab.*

## 5. Reload and Verify

The configuration files are updated, but the running process is still using the old data from memory. We need to reload the zone.

Instead of restarting the entire service (which causes downtime), use `rndc`, the BIND control utility.

This reflects an operational best practice: reload only what changed when possible, rather than bouncing the whole service unnecessarily.

Reload the configuration:

```bash
sudo rndc reload
```

You should see: `server reload successful`.

Now, verify your work using `dig`. Query for the alias `www.project.local`:

```bash
dig @127.0.0.1 www.project.local
```

Check the **ANSWER SECTION** of the output. You should see two steps:

1. `www.project.local` points to `server1.project.local` (CNAME).
2. `server1.project.local` points to `192.168.1.10` (A).

This confirms your DNS server correctly resolves the alias to the canonical name and then to the IP address.

*This step is checked by the lab.*

## 6. Summary

In this lab, you successfully managed the records of a live DNS zone. You learned how to:

- **Create A Records**: Map hostnames to IP addresses.
- **Create CNAME Records**: create aliases for existing hostnames.
- **Manage Zone Versions**: Increment the SOA Serial number to ensure updates are propagated.
- **Reload Configuration**: Use `rndc reload` to apply changes without service interruption.

These operations—adding hosts and aliases—comprise the majority of daily DNS administration tasks.

