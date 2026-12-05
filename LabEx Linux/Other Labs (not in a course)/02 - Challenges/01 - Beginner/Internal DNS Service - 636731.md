# Internal DNS Service

| | |
|---|---|
| Type | Challenge |
| Level | Beginner |
| Time | 25 min |
| Access | Free |
| Content here | Full |
| In courses | none (skill tree only) |
| Skills | Host Name Resolution, Terminal File Editing, IP Addressing, Filesystem Paths, File Copying, Service Control, Connectivity Testing, Elevated Privileges |
| Lab page | [https://labex.io/labs/internal-dns-service-636731](https://labex.io/labs/internal-dns-service-636731) |

> In this challenge, you will set up a complete internal DNS server for a small office network, managing local domain names while maintaining internet connectivity.

## Steps

1. Introduction
2. Define the Zone *(checked)*
3. Configure Zone Records *(checked)*
4. Configure Internet Forwarding *(checked)*
5. Verify and Test *(checked)*
6. Summary

---

## 1. Introduction

You have just been hired as the System Administrator for a fast-growing startup. The current network setup is chaotic: employees rely on memorizing IP addresses for shared devices, and connectivity issues are frequent.

Your mission is to bring order to this chaos by implementing a proper internal DNS service. You need to establish a "Phonebook" for the office network so devices can be accessed via friendly names like `printer.office.lan`.

Additionally, you must ensure that your DNS server handles local queries while forwarding internet requests (like `google.com`) to a public DNS server.

This challenge combines skills from creating master zones and configuring caching resolvers.

## 2. Define the Zone

Your first task is to configure BIND9 to manage a new domain named `office.lan`.

### Tasks

1. Edit `/etc/bind/named.conf.local`.
2. Add a new zone block for `office.lan`.
3. Set the zone type to `master`.
4. Point the file location to `/etc/bind/db.office.lan`.

### Requirements

- The configuration must be present in `/etc/bind/named.conf.local`.
- The zone name must be exactly `office.lan`.
- The type must be `master`.
- The zone file path must be `/etc/bind/db.office.lan`.

### Examples

After this step, `/etc/bind/named.conf.local` should contain a zone declaration for `office.lan` that points BIND to `/etc/bind/db.office.lan`.

### Hints

<details>
<summary>Zone Definition Syntax</summary>

```plaintext
zone "office.lan" {
    type master;
    file "/etc/bind/db.office.lan";
};
```

</details>

*This step is checked by the lab.*

## 3. Configure Zone Records

Now you need to create the zone file containing the records for your office devices.

### Tasks

1. Copy the template `/etc/bind/db.local` to `/etc/bind/db.office.lan`.
2. Edit the new file to configure the SOA and NS records for `office.lan.`.
    - Replace `localhost.` with `office.lan.` where appropriate.
    - Update the admin email to `root.office.lan.`.
3. Ensure an `NS` record exists pointing to `ns.office.lan.` (mapped to `127.0.0.1`).
4. Add the following `A` records:
    - `router` -> `192.168.1.1`
    - `printer` -> `192.168.1.100`
    - `file-server` -> `192.168.1.200`

### Requirements

- The file `/etc/bind/db.office.lan` must exist.
- The SOA record must be valid for `office.lan.`.
- Specific `A` records for `router`, `printer`, and `file-server` must be present.
- The zone must include an `NS` record for `ns.office.lan.` and an `A` record mapping `ns` to `127.0.0.1`.

### Examples

The zone file should define `office.lan.` as the zone origin and include host records so names such as `printer.office.lan` and `file-server.office.lan` resolve to their assigned IP addresses.

### Hints

<details>
<summary>Zone File Example</summary>

```plaintext
; ... SOA block ...
@       IN      NS      ns.office.lan.
@       IN      A       127.0.0.1
ns      IN      A       127.0.0.1

router      IN      A       192.168.1.1
printer     IN      A       192.168.1.100
file-server IN      A       192.168.1.200
```

</details>

*This step is checked by the lab.*

## 4. Configure Internet Forwarding

To allow users to access the internet, configure your server to forward unknown requests to Google's Public DNS.

### Tasks

1. Edit `/etc/bind/named.conf.options`.
2. Uncomment the `forwarders` block.
3. Add `8.8.8.8;` as the forwarder IP.

### Requirements

- The `forwarders` block must be active in `/etc/bind/named.conf.options`.
- It must point to `8.8.8.8`.
- The server should use the forwarder only for names outside `office.lan`.

### Examples

After the edit, the `forwarders` block should be active code rather than a commented example, and it should contain `8.8.8.8;`.

### Hints

<details>
<summary>Forwarders Block</summary>

```plaintext
forwarders {
    8.8.8.8;
};
```

</details>

*This step is checked by the lab.*

## 5. Verify and Test

Finally, apply your changes and test the setup.

### Tasks

1. Restart the BIND service.
2. Use `dig` to verify `printer.office.lan` resolves to `192.168.1.100` (Local Resolution).
3. Use `dig` to verify `google.com` resolves to an IP address (Internet Forwarding).

### Requirements

- The service must be running.
- Both local and external queries must succeed when querying localhost (`@127.0.0.1`).
- `printer.office.lan` must resolve to `192.168.1.100`.

### Examples

When you query `@127.0.0.1`, the local name `printer.office.lan` should return `192.168.1.100`, while an external name such as `google.com` should return one or more public IP addresses.

### Hints

<details>
<summary>Restart Command</summary>

```bash
sudo pkill named
sudo named -u bind
```

</details>

*This step is checked by the lab.*

## 6. Summary

Congratulations! You have successfully deployed a functional internal DNS service.

In this challenge, you:

- **Defined a Master Zone**: Configured BIND as the authority for `office.lan`.
- **Created Zone Records**: Mapped office devices to internal IP addresses.
- **Configured Forwarding**: Enabled internet access for queries outside your local domain.
- **Verified Operations**: Used `dig` to confirm the server works as expected.

You now possess the foundational skills to manage DNS for a small organization.

