# Passive Target Profiling

| | |
|---|---|
| Type | Challenge |
| Level | Intermediate |
| Time | 25 min |
| Access | Free |
| Content here | Full |
| In courses | none (skill tree only) |
| Skills | Asset Identification, Output Redirection, Attack Surface, Text Field Extraction, Text Pattern Searching, Security Reporting, File Viewing |
| Lab page | [https://labex.io/labs/passive-target-profiling-657538](https://labex.io/labs/passive-target-profiling-657538) |

> In this challenge, you will gather passive intelligence with Whois and DNS tools, identify exposed subdomains, and assemble a concise reconnaissance dossier.

## Steps

1. Introduction
2. Collect Whois Intelligence *(checked)*
3. Enumerate Public DNS Records *(checked)*
4. Discover External Subdomains *(checked)*
5. Build the Recon Dossier *(checked)*
6. Summary

---

## 1. Introduction

You have been assigned to the beginning of a new external security assessment. The client wants the engagement to start quietly, without touching their production systems. That means your first deliverable must come entirely from passive intelligence.

In this challenge, you will query a lab Whois service and a lab DNS server to collect ownership details, identify mail infrastructure, discover exposed subdomains, and assemble a short reconnaissance dossier that the rest of the team can use in later stages.

## 2. Collect Whois Intelligence

Passive reconnaissance starts with ownership and registration data. Whois output can look repetitive, but it quickly gives you useful anchors: the registrar, administrative contact, and authoritative nameserver pattern.

Query the lab Whois service and extract the administrative contact email so it can be reused in the dossier.

### Tasks

- Query the Whois service for `examplecorp.internal`.
- Identify the administrative contact email.
- Save it to `admin_contact.txt`.

### Requirements

- Work in the `~/project` directory.
- Use the `whois` command against the lab Whois service on `127.0.0.1:4343`.
- Query the domain `examplecorp.internal`.
- Save the result to `~/project/admin_contact.txt`.
- The file must contain only the email address.

### Examples

The extracted value should look like:

```plaintext
admin@examplecorp.internal
```

### Hints

<details>
<summary>Hint: Query the local lab Whois service</summary>

Use `whois -h 127.0.0.1 -p 4343 examplecorp.internal` to query the lab service instead of a public Whois server.

</details>

<details>
<summary>Hint: Keep the output clean</summary>

Save only the email address so it can be reused directly in later reporting.

</details>

*This step is checked by the lab.*

## 3. Enumerate Public DNS Records

Whois tells you who owns the target. DNS tells you what is exposed. The next step is to query the lab DNS server and identify the mail infrastructure because email services often matter in both phishing risk and later access mapping.

Extract the mail host referenced by the MX record and save it for later use.

### Tasks

- Query the lab DNS server for the `MX` record of `examplecorp.internal`.
- Identify the MX host.
- Save it to `mail_host.txt`.

### Requirements

- Work in the `~/project` directory.
- Use `dig` against the lab DNS service on `127.0.0.1:5300`.
- Query the `MX` record for `examplecorp.internal`.
- Save the result to `~/project/mail_host.txt`.
- The file must contain only the mail hostname.
- Confirm the raw `dig` query returns an MX answer before saving the hostname.

### Examples

The correct output should look like:

```plaintext
mail.examplecorp.internal.
```

### Hints

<details>
<summary>Hint: Query the MX record directly</summary>

Use `dig @127.0.0.1 -p 5300 examplecorp.internal MX +short` to ask only for the mail exchanger record.

</details>

<details>
<summary>Hint: Save the target host, not the priority number</summary>

The number before the mail host is the MX priority, not the answer you need.

</details>

<details>
<summary>Hint: Watch for connection errors</summary>

If `dig` prints `communications error` or `no servers could be reached`, the lab DNS service is not responding yet. Run the raw `dig` command first and only save the hostname after you see a normal MX answer line.

</details>

*This step is checked by the lab.*

## 4. Discover External Subdomains

After collecting core DNS records, you should identify which subdomains are exposed and interesting from an attacker perspective. In this challenge, you will use a zone transfer against the lab DNS server to recover the hostnames beneath the root domain and save them into a dedicated list.

This prepares a clean inventory for later active scanning without mixing hostnames and other record types together.

### Tasks

- Perform a zone transfer against the lab DNS server.
- Identify the exposed subdomains other than the root domain.
- Save the subdomain names to `subdomains.txt`, one per line.

### Requirements

- Work in the `~/project` directory.
- Use `dig` against the lab DNS service on `127.0.0.1:5300`.
- Query the `examplecorp.internal` zone with `AXFR`.
- Save the result to `~/project/subdomains.txt`.
- Save only exposed subdomain hostnames, one hostname per line.
- Include `mail.examplecorp.internal.`, `dev.examplecorp.internal.`, and `vpn.examplecorp.internal.`.

### Examples

A valid file will include lines like:

```plaintext
mail.examplecorp.internal.
dev.examplecorp.internal.
vpn.examplecorp.internal.
```

### Hints

<details>
<summary>Hint: Use a zone transfer</summary>

`dig AXFR` can dump the full zone when transfer is allowed. Once you have that output, isolate only the subdomain names you need.

</details>

<details>
<summary>Hint: Keep one hostname per line</summary>

This will make the file easier to reuse during later scanning stages.

</details>

*This step is checked by the lab.*

## 5. Build the Recon Dossier

Your final task is to turn the extracted intelligence into a short recon dossier. This file should highlight the administrative contact, the mail host, and the exposed subdomains so the assessment team can move into active work without repeating the passive collection.

### Tasks

- Create `recon_dossier.txt`.
- Include the administrative contact email.
- Include the MX host.
- Include the exposed subdomains.

### Requirements

- Work in the `~/project` directory.
- Build the summary from `admin_contact.txt`, `mail_host.txt`, and `subdomains.txt`.
- Save the file as `~/project/recon_dossier.txt`.
- The file must include `admin@examplecorp.internal`.
- The file must include `mail.examplecorp.internal.`.
- The file must include `dev.examplecorp.internal.`.

### Examples

A valid summary could look like:

```plaintext
Admin Contact: admin@examplecorp.internal
Mail Host: mail.examplecorp.internal.
Subdomains:
mail.examplecorp.internal.
dev.examplecorp.internal.
vpn.examplecorp.internal.
```

### Hints

<details>
<summary>Hint: Reuse your extracted files</summary>

You already created separate outputs for the contact, mail host, and subdomains. Build the dossier from those artifacts.

</details>

<details>
<summary>Hint: Keep the format readable</summary>

Another team member should be able to scan this file quickly and understand the external footprint.

</details>

*This step is checked by the lab.*

## 6. Summary

In this challenge, you collected passive intelligence without interacting with a production target directly. You queried a lab Whois service for administrative contact data, used `dig` against a lab DNS server to identify the MX host, performed a zone transfer to recover exposed subdomains, and assembled the results into a short reconnaissance dossier.

This mirrors the early stage of a real external assessment: gather ownership and infrastructure clues quietly first, then hand clean contact, mail, and hostname data to the rest of the team for deeper analysis.

