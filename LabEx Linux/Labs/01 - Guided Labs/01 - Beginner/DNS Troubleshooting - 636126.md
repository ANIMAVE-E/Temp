# DNS Troubleshooting

| | |
|---|---|
| Type | Guided Lab |
| Level | Beginner |
| Time | 15 min |
| Access | Free |
| Content here | Full |
| In courses | none (skill tree only) |
| Skills | Host Name Resolution, File Viewing |
| Lab page | [https://labex.io/labs/dns-troubleshooting-636126](https://labex.io/labs/dns-troubleshooting-636126) |

> In this lab, you will learn how to troubleshoot DNS issues in Linux. You will verify name resolution using host and dig commands, inspect the DNS configuration file, and perform reverse lookups to ensure your network configuration is correct.

## Steps

1. Introduction
2. DNS Lookup (host) *(checked)*
3. Check DNS Settings (/etc/resolv.conf) *(checked)*
4. Reverse Lookup (dig -x) *(checked)*
5. Summary

---

## 1. Introduction

**DNS (Domain Name System)** is the Internet's Phonebook.

It translates names (`google.com`) to numbers (`142.250.190.46`).

If the phonebook is missing, you can't find websites even if the internet works.

That is why DNS problems can feel deceptive. A machine may have working IP connectivity but still appear "offline" to users because names are no longer resolving.

In this lab, you will:

1. **Look up** an IP (`host`).
2. **Check settings** (`/etc/resolv.conf`).
3. **Reverse lookup** (`dig`).

## 2. DNS Lookup (host)

Ask the phonebook: "What is the IP for `google.com`?"

```bash
host google.com
```

**Output:**

`google.com has address ...`

If it works, your DNS is healthy.

More precisely, it shows that name-to-address lookup is working for that query using your current resolver configuration.

If it hangs or fails, your "phonebook" is broken.

*This step is checked by the lab.*

## 3. Check DNS Settings (/etc/resolv.conf)

Which phonebook are you using?

Check `/etc/resolv.conf`.

```bash
cat /etc/resolv.conf
```

Look for `nameserver`:

- `nameserver 8.8.8.8`: Using Google directly.
- `nameserver 127.0.0.X`: Using a local proxy (Systemd-resolved).

This file tells you which resolver the system will ask for DNS answers, which makes it a central place to inspect when name lookups fail.

*This step is checked by the lab.*

## 4. Reverse Lookup (dig -x)

Who owns IP `8.8.8.8`?

Use `dig -x` (Reverse).

```bash
dig -x 8.8.8.8
```

**Answer Section:**

`8.8.8.8.in-addr.arpa. ... PTR dns.google.`

It belongs to Google.

Reverse lookups are useful because they answer the opposite question: not "What address belongs to this name?" but "What name, if any, is associated with this address?"

*This step is checked by the lab.*

## 5. Summary

In this lab, you learned how to fix the "Phonebook" of the internet.

1. **`host`**: The simple way to ask "What's the IP for X?"
2. **`/etc/resolv.conf`**: The config file that says *which* phonebook to use.
3. **`dig -x`**: The way to find out who an IP belongs to.

If your internet works (you can ping `8.8.8.8`) but you can't load websites, check your DNS first!

