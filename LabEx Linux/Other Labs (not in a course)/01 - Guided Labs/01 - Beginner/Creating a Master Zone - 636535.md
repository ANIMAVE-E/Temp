# Creating a Master Zone

| | |
|---|---|
| Type | Guided Lab |
| Level | Beginner |
| Time | 20 min |
| Access | Free |
| Content here | Full |
| In courses | none (skill tree only) |
| Skills | Host Name Resolution, Elevated Privileges, Terminal File Editing, Filesystem Paths, File Copying, File Metadata, IP Addressing, Service Control, Process Inspection, Connectivity Testing |
| Lab page | [https://labex.io/labs/creating-a-master-zone-636535](https://labex.io/labs/creating-a-master-zone-636535) |

> In this lab, you will learn how to configure an authoritative DNS server by defining a master zone for a local domain using BIND9. You will create zone files and define SOA and NS records.

## Steps

1. Introduction
2. Define the Zone *(checked)*
3. Initialize the Zone File *(checked)*
4. Configure SOA and NS Records *(checked)*
5. Validate and Restart *(checked)*
6. Verify Authority *(checked)*
7. Summary

---

## 1. Introduction

In previous labs, your DNS server acted as a client, asking other servers for answers. Now, you will configure it to act as an **authoritative server** for a domain it owns.

Imagine you are setting up a private network for a company. You want internal names like `printer.lab.local` or `files.lab.local` to work on your network, even though these names don't exist on the public internet. To do this, you need to create a **Master Zone**.

A **master zone** is the primary source of DNS data for a domain. It is the database where you define hostnames and their records.

In DNS terms, a **zone** is an administrative section of the namespace. It is not just a random file; it is the authoritative dataset for part of the domain tree.

When a DNS server is authoritative for a zone, it is not guessing or forwarding. It is the official source for that domain's data.

That is the big conceptual difference from the previous lab. A resolver finds answers from elsewhere, while an authoritative server serves answers from data it directly controls.

In this lab, you will:

1. **Define a Zone**: Configure BIND to manage the `lab.local` domain.
2. **Create a Zone File**: Build the database file containing the domain's records.
3. **Configure Records**: Set up the essential Start of Authority (SOA) and Name Server (NS) records.
4. **Test the Server**: Verify that your server provides authoritative answers.

## 2. Define the Zone

First, you must inform BIND that a new domain exists and that this server is responsible for it.

For *local* zones (domains you manage), configurations are typically added to the `/etc/bind/named.conf.local` file.

Open this file with `nano`:

```bash
sudo nano /etc/bind/named.conf.local
```

Add the following block to the end of the file:

```plaintext
zone "lab.local" {
    type master;
    file "/etc/bind/db.lab.local";
};
```

Breakdown of the configuration:

- `zone "lab.local"`: Defines the domain name.
- `type master`: States that this server is the primary authority for this zone.
- `file ...`: Specifies the file path where the records for this domain are stored.

So this configuration does two jobs: it tells BIND that the zone exists, and it tells BIND where the zone's authoritative data lives on disk.

Save the file (`Ctrl+O`, `Enter`) and exit (`Ctrl+X`).

*This step is checked by the lab.*

## 3. Initialize the Zone File

You instructed BIND to look for a file named `/etc/bind/db.lab.local`, but it does not exist yet.

Writing a zone file from scratch can be error-prone. It is easier to copy an existing template. BIND provides a default template at `/etc/bind/db.local`.

Copy the template to create your new zone file:

```bash
sudo cp /etc/bind/db.local /etc/bind/db.lab.local
```

Verify that the file was created:

```bash
ls -l /etc/bind/db.lab.local
```

You now have a base file to work with. In the next step, you will modify it to match your domain.

*This step is checked by the lab.*

## 4. Configure SOA and NS Records

You must now define the administrative details for your domain.

Open the new zone file:

```bash
sudo nano /etc/bind/db.lab.local
```

**Crucial Rule**: In DNS configuration, a trailing dot `.` signifies the end of a domain name (e.g., `lab.local.`). If you omit the dot, BIND will append the domain name again, resulting in `lab.local.lab.local`. **Always double-check your trailing dots.**

Update the file content to match the text below exactly. You can replace the existing content entirely.

```plaintext
;
; BIND data file for local loopback interface
;
$TTL    604800
@       IN      SOA     lab.local. root.lab.local. (
                              2         ; Serial
                         604800         ; Refresh
                          86400         ; Retry
                        2419200         ; Expire
                         604800 )       ; Negative Cache TTL
;
@       IN      NS      ns.lab.local.
@       IN      A       127.0.0.1
ns      IN      A       127.0.0.1
```

Explanation of the records:

- **SOA (Start of Authority)**: The core record that defines the domain (`lab.local.`) and the admin email (`root.lab.local.`). Note that DNS uses a dot instead of `@` for email addresses.
- **Serial**: A version number for the zone file. You must increment this number whenever you make changes.
- **NS (Name Server)**: Specifies which server answers questions for this domain. We are designating `ns.lab.local` as the name server.
- **A (Address)**: Maps the hostname `ns` to an IP address (`127.0.0.1`).

The SOA record is especially important because it marks the zone's identity and version. Secondary servers and validation tools rely on it to understand the zone's authority information.

Save and exit the file.

*This step is checked by the lab.*

## 5. Validate and Restart

DNS configurations are very sensitive to syntax errors. BIND provides tools to check your files before reloading the service.

Check the main configuration files:

```bash
sudo named-checkconf
```

If the output is empty, the syntax is correct.

Check your specific zone file:

```bash
sudo named-checkzone lab.local /etc/bind/db.lab.local
```

You should see a message ending in **OK**. If you see an error, note the line number and fix the issue in the file.

Zone validation is a distinct step from general config validation. `named-checkconf` checks overall BIND syntax, while `named-checkzone` checks whether a specific zone file makes DNS sense for that zone name.

Once verified, restart the BIND service to load the new zone:

```bash
sudo pkill named
sudo named -u bind
```

Check that the service is running:

```bash
ps aux | grep named
```

*This step is checked by the lab.*

## 6. Verify Authority

Now, verify that your server is correctly acting as the master for `lab.local`.

Use the `dig` tool to query your local server (`@127.0.0.1`) for the SOA record of `lab.local`:

```bash
dig @127.0.0.1 lab.local SOA
```

Inspect the output:

1. **ANSWER SECTION**: Should display your SOA record.
2. **flags**: Look for `aa`. This stands for **Authoritative Answer**, confirming that your server is the authoritative source for this domain, not just a relay.

Congratulations! You have successfully configured an authoritative DNS zone.

*This step is checked by the lab.*

## 7. Summary

In this lab, you built an "Authoritative" DNS Zone. You learned how to:

- **Define a Zone**: Configure `named.conf.local` to manage a specific domain.
- **Create Zone Files**: Use templates to create DNS database files.
- **Configure Records**: Set up critical SOA and NS records.
- **Validate Syntax**: Use `named-checkzone` to ensure configuration integrity before restarting.

Currently, your domain is set up, but it doesn't point to any websites or services yet. In the next lab, you will add `A` records and `CNAME` records to make the domain useful.

