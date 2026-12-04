# Passive Reconnaissance Mission

| | |
|---|---|
| Type | Challenge |
| Level | Intermediate |
| Time | 15 min |
| Access | Free |
| Content here | Full |
| In courses | none (skill tree only) |
| Skills | Output Redirection, Attack Surface, DNS Resolution, Asset Identification, Text Stream Editing, Text Field Extraction, Security Reporting |
| Lab page | [https://labex.io/labs/linux-passive-reconnaissance-mission-656130](https://labex.io/labs/linux-passive-reconnaissance-mission-656130) |

> In this challenge, you will perform the critical first step of any professional penetration test - passive external footprinting. You must map a target domain's infrastructure, discover hidden subdomains, and generate an employee email roster.

## Steps

1. Introduction
2. Map the Domain Infrastructure *(checked)*
3. Uncover Hidden Subdomains *(checked)*
4. Generate Employee Email Roster *(checked)*
5. Summary

---

## 1. Introduction

You have just been onboarded as a Junior Red Team Analyst for an elite cybersecurity consultancy. Your first assignment is a black-box engagement against a highly secure target organization. Before any active scanning or exploitation can begin, you must gather intelligence silently.

In the world of penetration testing, this phase is known as "Passive Reconnaissance" or "Footprinting." Your objective is to map out the target's external attack surface without sending a single suspicious packet to their internal firewalls. You will act as a ghost in the wires, using publicly available Open Source Intelligence (OSINT) and Domain Name System (DNS) records to uncover their infrastructure.

Your mission is divided into three critical phases: identifying the target's core DNS infrastructure, attempting to uncover hidden developer subdomains through misconfigurations, and preparing a target list for a simulated phishing campaign. The target domain for this authorized simulation is `zonetransfer.me` (a domain specifically designed for security training).

Are you ready to begin your footprinting mission?

## 2. Map the Domain Infrastructure

Your first objective is to understand the target's public-facing infrastructure. Every domain on the internet must register its authoritative nameservers and point its domain name to an IP address. By querying these public records, you can identify where the target hosts its services and who manages its DNS.

You need to extract the authoritative nameservers and the primary IPv4 address for the target domain `zonetransfer.me`.

### Tasks

- Query the authoritative nameservers (NS records) for `zonetransfer.me` and save the command output to `~/project/nameservers.txt`.
- Query the primary IPv4 address (A record) for `zonetransfer.me` and save the command output to `~/project/domain_ip.txt`.

### Requirements

- All operations must be performed in the `~/project` directory.
- Save the full nameserver query results to `nameservers.txt`.
- Save the full A-record query results to `domain_ip.txt`.

### Examples

If you successfully query the A record, your `domain_ip.txt` should contain information similar to this:

```plaintext
...
;; ANSWER SECTION:
zonetransfer.me.        10      IN      A       5.196.105.14

;; Query time: 0 msec
...
```

### Hints

<details>
<summary>Hint: Querying DNS Records</summary>

Think about the standard Linux command-line tool used for interrogating DNS name servers. It usually starts with the letter 'd'. You can specify the type of record you want to find (like `NS` for nameservers or `A` for IP addresses) right after the domain name.
</details>

<details>
<summary>Hint: Saving Output</summary>

Remember that you can use the `>` operator in Linux to redirect the output of a command into a text file.
</details>

*This step is checked by the lab.*

## 3. Uncover Hidden Subdomains

Now that you know the target's authoritative nameservers, it is time to look for misconfigurations. Sometimes, administrators accidentally leave their DNS servers open to "Zone Transfers." A zone transfer is meant to synchronize DNS records between backup and primary servers, but if left open to the public, it allows an attacker to download the entire DNS zone file. This file often reveals hidden subdomains, internal portals, and development servers.

Your objective is to attempt a DNS zone transfer against the target domain using one of the nameservers you discovered in the previous step (for example, `nsztm1.digi.ninja`).

### Tasks

- Perform a DNS zone transfer for `zonetransfer.me` against the nameserver `nsztm1.digi.ninja`.
- Save the complete AXFR command output to `~/project/subdomains.txt`.

### Requirements

- Execute your commands within the `~/project` directory.
- Save the complete zone-transfer results to `subdomains.txt`.
- `subdomains.txt` must contain the DNS records returned by the server, not a manually typed shortlist.

### Examples

A successful zone transfer will dump a large list of records. Your `subdomains.txt` should look something like this:

```plaintext
...
zonetransfer.me.        7200    IN      SOA     nsztm1.digi.ninja. ...
149.234.39.10.in-addr.arpa.zonetransfer.me. 7200 IN PTR www.zonetransfer.me.
asfdbauthdns.zonetransfer.me. 7900 IN   A       127.0.0.1
...
```

### Hints

<details>
<summary>Hint: Zone Transfer Command</summary>

The same DNS querying tool you used in Step 1 can perform zone transfers. You need to specify the query type as `axfr` and explicitly tell the tool which nameserver to ask by using the `@` symbol followed by the nameserver's address.
</details>

*This step is checked by the lab.*

## 4. Generate Employee Email Roster

During your OSINT gathering, you managed to scrape a list of employee names from the target's public social media profiles. This raw list has been saved in your workspace as `employees.txt`.

To prepare for a future authorized phishing simulation, you need to convert these raw names into valid corporate email addresses. Based on metadata found in the zone transfer, you have deduced that the target organization uses the email format `firstname.lastname@zonetransfer.me`, and all email addresses are strictly lowercase.

### Tasks

- Read the provided `employees.txt` file.
- Format each name into the target's email structure (lowercase, space replaced by a dot, appended with the domain).
- Save the generated email roster to `~/project/emails.txt`.

### Requirements

- Work within the `~/project` directory.
- The final output must be saved to a file named `emails.txt`.
- All characters in the generated emails must be lowercase.
- Write one generated email address per line.

### Examples

If `employees.txt` contains `John Doe`, the resulting line in `emails.txt` must be:

```plaintext
john.doe@zonetransfer.me
```

### Hints

<details>
<summary>Hint: Text Processing</summary>

Linux has powerful text processing tools. You can use a `while read` loop in bash, or tools like `awk` and `tr`.

For example, `tr '[:upper:]' '[:lower:]'` converts text to lowercase, and `tr ' ' '.'` replaces spaces with dots.
</details>

<details>
<summary>Hint: Using AWK</summary>

If you prefer `awk`, you can convert the entire line to lowercase using `tolower($0)`, replace spaces with dots, and append the domain string all in one command.
</details>

*This step is checked by the lab.*

## 5. Summary

Congratulations, Analyst! You have successfully completed the passive reconnaissance phase of the engagement.

By leveraging standard Linux command-line tools, you mapped the target's authoritative DNS infrastructure, exploited a misconfigured nameserver to uncover hidden subdomains via a zone transfer, and utilized text manipulation utilities to generate a highly targeted employee email roster.

These footprinting techniques are the foundational skills of any successful penetration tester. You gathered critical intelligence that will shape the rest of the red team engagement, all without triggering a single security alert on the target's internal network. Excellent work!

