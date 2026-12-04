# Cyber Security Expert

*role roadmap* · about 640 hours · Cyber Security

> Step by step guide to becoming a cyber security expert in 2026

Source: https://roadmap.algorithmxlr8.io/cyber-security

A cyber security professional protects systems, networks and data from attacks. Most of the work is defensive: finding weak spots before others do, watching for suspicious activity, responding when something goes wrong and helping teams build safer software.
This roadmap focuses on defence and responsible practice. You will learn how computers and networks work, how attacks happen so you can stop them, and how to monitor, investigate and recover. Practice only on systems you own or have written permission to test.

## 1. IT Fundamentals

### Overview

Security sits on top of ordinary IT knowledge. If you do not know how a normal system behaves you cannot tell when it is misbehaving.

- *article*: [Information technology](https://en.wikipedia.org/wiki/Information_technology)

### Troubleshooting skills

A calm, methodical approach to finding root causes is the most reusable skill in security work.

### Documentation habits

Write down what you did and why. Good notes become reports, runbooks and evidence.

### Computer hardware

CPU, memory, storage and how a machine boots. Knowing the parts helps you understand where data lives and how it can be recovered.

### Operating systems

Processes, services, users, permissions and the file system on Windows, Linux and macOS.

Lesson: https://algorithmxlr8.io/software-engineer/cs-core/operating-system/what-is-an-operating-system

### Virtualization

Virtual machines let you build safe isolated labs and snapshot them before experiments.

Lesson: https://algorithmxlr8.io/devops/engineering/home/topic/docker-virtual-machine-vs-container

- *article*: [Virtualization](https://en.wikipedia.org/wiki/Virtualization)

### Common IT services

Directory services, email, file sharing and web servers are what attackers target and defenders protect.

## 2. Networking

### Overview *(rec)*

Almost every attack travels over a network. Learn how traffic flows so you can read it, filter it and spot oddities.

Lesson: https://algorithmxlr8.io/software-engineer/cs-core/computer-networking/what-is-a-computer-network

- *article*: [Computer network](https://en.wikipedia.org/wiki/Computer_network)
- *tool*: [Wireshark](https://www.wireshark.org/)

### OSI and TCP/IP models

Layers describe how data is packaged and sent. They give you a shared vocabulary for where a problem or control sits.

Lesson: https://algorithmxlr8.io/software-engineer/cs-core/computer-networking/osi-model

- *article*: [OSI model](https://en.wikipedia.org/wiki/OSI_model)

### IP addressing and subnets

IPv4, IPv6, CIDR notation, NAT and private ranges. You will read these in every firewall rule and log.

Lesson: https://algorithmxlr8.io/software-engineer/cs-core/computer-networking/subnetting-basics

### Common protocols

DNS, HTTP, TLS, SSH, SMTP and DHCP. Know what normal traffic looks like for each of them.

Lesson: https://algorithmxlr8.io/software-engineer/cs-core/computer-networking/http-basics

### Routers and switches

How packets are forwarded, how VLANs separate traffic and why network segmentation limits damage.

Lesson: https://algorithmxlr8.io/software-engineer/cs-core/computer-networking/routing-fundamentals

### Firewalls and proxies

Filter traffic by rules, inspect it or relay it. Learn stateful filtering and what a web proxy can see.

Lesson: https://algorithmxlr8.io/devops/engineering/home/topic/security-devsecops-firewalls

- *article*: [Firewall](https://en.wikipedia.org/wiki/Firewall_(computing))

### Packet analysis

Capture traffic and read it in Wireshark to see handshakes, DNS lookups and unusual connections.

## 3. Linux and Windows

### Overview *(rec)*

Defenders must be comfortable in both worlds, because most organisations run a mix.

Lesson: https://algorithmxlr8.io/software-engineer/cs-core/linux/what-is-linux

- *official*: [Linux Documentation Project](https://tldp.org/)

### Linux command line

Navigate, search, filter and edit files from a shell. This is the daily toolbox of every analyst.

Lesson: https://algorithmxlr8.io/software-engineer/cs-core/operating-system/common-linux-commands

### Linux permissions

Users, groups, file modes, sudo and why least privilege matters on a server.

Lesson: https://algorithmxlr8.io/software-engineer/cs-core/linux/read-write-and-execute

### Windows administration

Services, registry, event logs, PowerShell and Group Policy.

- *official*: [PowerShell documentation](https://learn.microsoft.com/en-us/powershell/)

### Active Directory basics

Domains, users, groups and authentication in Windows environments, and why they are a favourite target.

### System hardening

Remove what you do not need, patch, restrict accounts and apply recommended baselines.

Lesson: https://algorithmxlr8.io/software-engineer/cs-core/linux/firewall-hardening

- *official*: [CIS Benchmarks](https://www.cisecurity.org/cis-benchmarks)

### More

#### checkpoint

Checkpoint: Solid foundations. You can build a small lab of Linux and Windows machines, explain how they talk on the network and capture and read traffic.

## 4. Scripting

### Overview *(rec)*

Automation turns hours of manual log reading into seconds and is expected in most security jobs.

Lesson: https://algorithmxlr8.io/devops/engineering/home/topic/scripting-what-is-shell-scripting

- *official*: [Python documentation](https://docs.python.org/3/)

### Python *(rec)*

Parse logs, call APIs, write small tools and handle files and regular expressions.

Lesson: https://algorithmxlr8.io/languages/python/module-1-introduction-to-python/python-what-is-python

### Bash

Glue commands together to process text and automate system checks on Linux.

Lesson: https://algorithmxlr8.io/software-engineer/cs-core/bash/what-is-bash

### PowerShell scripting

Query systems, event logs and Active Directory on Windows at scale.

### Regular expressions

Pattern matching for logs and indicators. Practice until reading one feels natural.

Lesson: https://algorithmxlr8.io/languages/python/module-12-strings-deep-dive/python-introduction-to-regular-expressions

- *article*: [Regular expression](https://en.wikipedia.org/wiki/Regular_expression)

### SQL basics *(opt)*

Many log platforms and databases are queried with SQL like languages.

Lesson: https://algorithmxlr8.io/software-engineer/cs-core/dbms-sql/sql-select

## 5. Security Principles

### Overview *(rec)*

The core ideas behind every control. Everything later builds on these.

Lesson: https://algorithmxlr8.io/devops/engineering/home/topic/security-devsecops-what-is-devsecops

- *article*: [Information security](https://en.wikipedia.org/wiki/Information_security)

### CIA triad

Confidentiality, integrity and availability. Every control protects at least one of the three.

Lesson: https://algorithmxlr8.io/devops/engineering/home/topic/security-devsecops-cia-triad

### Least privilege

Give people and programs only the access they need and nothing more.

Lesson: https://algorithmxlr8.io/devops/engineering/home/topic/security-devsecops-principle-of-least-privilege

### Defence in depth

Layer several controls so that one failure does not mean total compromise.

Lesson: https://algorithmxlr8.io/devops/engineering/home/topic/security-devsecops-defense-in-depth

- *article*: [Defense in depth](https://en.wikipedia.org/wiki/Defense_in_depth_(computing))

### Authentication and authorization

Prove who you are, then decide what you may do. Learn the difference and how MFA helps.

Lesson: https://algorithmxlr8.io/hld/topic/authentication-vs-authorization

### Risk and threat modeling

Identify assets, threats and likely impact to decide what to protect first.

- *article*: [Threat model](https://en.wikipedia.org/wiki/Threat_model)

### Security frameworks

NIST CSF, ISO 27001 and CIS Controls give structure to a security programme.

Lesson: https://algorithmxlr8.io/devops/engineering/home/topic/security-devsecops-cis-benchmarks-concept

- *official*: [NIST Cybersecurity Framework](https://www.nist.gov/cyberframework)

## 6. Cryptography

### Overview *(rec)*

Cryptography protects data in transit and at rest. You need to use it correctly, not invent it.

Lesson: https://algorithmxlr8.io/crypto/topic/crypto-fundamentals-what-is-cryptography

- *article*: [Cryptography](https://en.wikipedia.org/wiki/Cryptography)

### Symmetric encryption

One shared key encrypts and decrypts. AES is the standard choice.

Lesson: https://algorithmxlr8.io/crypto/topic/crypto-fundamentals-symmetric-vs-asymmetric-cryptography

### Asymmetric encryption

Public and private key pairs enable key exchange and signatures.

Lesson: https://algorithmxlr8.io/crypto/topic/crypto-fundamentals-symmetric-vs-asymmetric-cryptography

- *article*: [Public key cryptography](https://en.wikipedia.org/wiki/Public-key_cryptography)

### Hashing

One way fingerprints of data used for integrity checks and password storage. Learn why salting and slow hashes matter.

Lesson: https://algorithmxlr8.io/blockchain/topic/blockchain-cryptography-hash-functions

### TLS and certificates

How HTTPS establishes trust through certificate authorities and what expired or invalid certificates mean.

Lesson: https://algorithmxlr8.io/hld/topic/ssl-tls-deep-dive

- *article*: [Transport Layer Security](https://en.wikipedia.org/wiki/Transport_Layer_Security)

### Digital signatures

Prove who produced data and that it was not altered.

Lesson: https://algorithmxlr8.io/blockchain/topic/blockchain-cryptography-digital-signatures

### Key management

Generating, storing, rotating and revoking keys is where most real world failures happen.

Lesson: https://algorithmxlr8.io/hld/topic/secrets-management

### Post quantum basics *(opt)*

New algorithms are being standardised to resist future quantum computers.

## 7. Identity and Access

### Overview *(rec)*

Stolen credentials are behind many breaches, so identity is now the main perimeter.

Lesson: https://algorithmxlr8.io/devops/engineering/home/topic/security-devsecops-iam

### Passwords and managers

Long unique passphrases, password managers and breach monitoring.

Lesson: https://algorithmxlr8.io/software-engineer/cs-core/linux/password-policies

### Multi factor authentication

Something you know, have and are. Prefer phishing resistant methods such as passkeys.

Lesson: https://algorithmxlr8.io/devops/engineering/home/topic/security-devsecops-multi-factor-authentication-mfa

- *article*: [Multi-factor authentication](https://en.wikipedia.org/wiki/Multi-factor_authentication)

### Single sign on

SAML and OpenID Connect let one trusted identity provider serve many apps.

Lesson: https://algorithmxlr8.io/hld/topic/single-sign-on

### RBAC and access reviews

Roles, groups and regular reviews keep permissions from growing unchecked.

Lesson: https://algorithmxlr8.io/devops/engineering/home/topic/security-devsecops-rbac

### Privileged access management

Vault admin credentials, record sessions and grant access just in time.

Lesson: https://algorithmxlr8.io/devops/engineering/home/topic/security-devsecops-credential-management

### Zero trust

Never trust a request because of where it comes from. Verify identity, device and context every time.

Lesson: https://algorithmxlr8.io/hld/topic/zero-trust-architecture

- *article*: [Zero trust security model](https://en.wikipedia.org/wiki/Zero_trust_security_model)

## 8. Threats and Attacks

### Overview *(rec)*

Understand how attackers think so that you can build realistic defences. This is study of methods, not a guide to harming others.

Lesson: https://algorithmxlr8.io/devops/engineering/home/topic/security-devsecops-threat-detection

- *official*: [MITRE ATT&CK](https://attack.mitre.org/)

### Malware types

Viruses, worms, trojans, ransomware, spyware and how each spreads and persists.

- *article*: [Malware](https://en.wikipedia.org/wiki/Malware)

### Phishing and social engineering

Tricking people is often easier than breaking systems. Learn the patterns and how to train users.

- *article*: [Phishing](https://en.wikipedia.org/wiki/Phishing)

### Denial of service

How floods and resource exhaustion take services offline and how providers mitigate them.

### Attack lifecycle

The cyber kill chain and ATT&CK describe stages from reconnaissance to impact so you can break the chain early.

- *article*: [Cyber kill chain](https://en.wikipedia.org/wiki/Cyber_kill_chain)

### Insider threats

Mistakes and misuse by trusted people need monitoring and clear policy.

### Supply chain attacks

Compromised vendors, libraries and build tools can bypass your own defences.

Lesson: https://algorithmxlr8.io/devops/engineering/home/topic/security-devsecops-supply-chain-security

### Threat actors *(opt)*

Criminals, state groups and hacktivists differ in goals, skill and persistence.

## 9. Network Security

### Overview *(rec)*

Controls that limit what traffic can reach what.

Lesson: https://algorithmxlr8.io/devops/engineering/home/topic/security-devsecops-network-segmentation

### Segmentation

Separate user, server and sensitive zones so an intruder cannot roam freely.

Lesson: https://algorithmxlr8.io/devops/engineering/home/topic/security-devsecops-network-segmentation

### IDS and IPS

Detect or block suspicious traffic using signatures and anomaly rules.

- *tool*: [Suricata](https://suricata.io/)

### VPN and secure remote access

Encrypted tunnels and modern access gateways for remote staff.

Lesson: https://algorithmxlr8.io/devops/engineering/home/topic/aws-vpn

### Secure DNS and email controls

DNSSEC, SPF, DKIM and DMARC reduce spoofing and hijacking.

- *article*: [DMARC](https://en.wikipedia.org/wiki/DMARC)

### Wireless security

WPA3, rogue access points and why open Wi-Fi needs care.

### Network monitoring

Flow data, NetFlow and baselines reveal strange behaviour.

### More

#### checkpoint

Checkpoint: Defender mindset. You can describe common attacks, map them to ATT&CK and propose layered controls for a small network.

## 10. Endpoint Security

### Overview *(rec)*

Laptops, servers and phones are where users and attackers meet.

### Antivirus and EDR

Modern endpoint detection watches behaviour and lets responders isolate machines remotely.

### Patch management

Fast, tested patching closes the vulnerabilities attackers use most.

Lesson: https://algorithmxlr8.io/devops/engineering/home/topic/security-devsecops-patch-management

### Disk encryption

BitLocker, FileVault and LUKS protect data on lost devices.

Lesson: https://algorithmxlr8.io/devops/engineering/home/topic/security-devsecops-encryption-at-rest

### Application allow listing

Only approved software may run, which blocks most commodity malware.

### Mobile device management

Enforce policies on phones and tablets that touch company data.

### Backups and recovery *(opt)*

Offline, tested backups are the best answer to ransomware.

Lesson: https://algorithmxlr8.io/devops/engineering/home/topic/aws-backup-strategies

## 11. Vulnerability Management

### Overview *(rec)*

Find, rank and fix weaknesses on a schedule rather than by luck.

Lesson: https://algorithmxlr8.io/devops/engineering/home/topic/security-devsecops-vulnerability-management

- *official*: [NIST National Vulnerability Database](https://nvd.nist.gov/)

### Asset inventory

You cannot protect what you do not know you have.

### Vulnerability scanning

Authenticated scans with tools such as Nessus or OpenVAS reveal missing patches and misconfigurations.

Lesson: https://algorithmxlr8.io/devops/engineering/home/topic/security-devsecops-dependency-scanning

- *tool*: [OpenVAS](https://www.openvas.org/)

### CVE and CVSS

Common IDs and a severity score give everyone the same language for flaws.

Lesson: https://algorithmxlr8.io/devops/engineering/home/topic/security-devsecops-cve-basics

- *official*: [CVE Program](https://www.cve.org/)

### Prioritisation

Combine severity, exposure and exploit likelihood such as the CISA KEV list to decide what to fix first.

- *official*: [CISA Known Exploited Vulnerabilities](https://www.cisa.gov/known-exploited-vulnerabilities-catalog)

### Remediation tracking

Assign owners and deadlines and report on time to fix.

## 12. Application Security

### Overview *(rec)*

Most breaches now start in web apps and APIs, so learn the most common flaws and how to prevent them.

Lesson: https://algorithmxlr8.io/devops/engineering/home/topic/security-devsecops-owasp-top-10-overview

- *official*: [OWASP](https://owasp.org/)
- *course*: [PortSwigger Web Security Academy](https://portswigger.net/web-security)

### OWASP Top 10

A ranked list of the most critical web risks such as broken access control and injection.

Lesson: https://algorithmxlr8.io/devops/engineering/home/topic/security-devsecops-owasp-top-10-overview

- *official*: [OWASP Top 10](https://owasp.org/www-project-top-ten/)

### Input validation and encoding

Treat all input as untrusted and encode output to stop injection and cross site scripting.

Lesson: https://algorithmxlr8.io/ai/engineering/home/security/application-security/input-validation

### Secure authentication flows

Session handling, token storage and password reset safety.

Lesson: https://algorithmxlr8.io/ai/engineering/home/security/authentication-authorization/authentication

### API security

Authorization at every endpoint, rate limits and schema validation.

Lesson: https://algorithmxlr8.io/ai/engineering/home/security/api-security/api-authorization

- *official*: [OWASP API Security Project](https://owasp.org/API-Security/)

### Secure code review

Read code looking for unsafe patterns and missing checks.

### SAST and DAST

Static and dynamic scanners catch common bugs early in the pipeline.

Lesson: https://algorithmxlr8.io/devops/engineering/home/topic/security-devsecops-sast

### Secure SDLC *(opt)*

Add threat modeling, reviews and testing to every stage of development.

Lesson: https://algorithmxlr8.io/devops/engineering/home/topic/security-devsecops-secure-sdlc

## 13. Cloud Security

### Overview *(rec)*

Cloud shifts responsibility, so learn what the provider secures and what you must.

Lesson: https://algorithmxlr8.io/devops/engineering/home/topic/aws-security-best-practices

### Shared responsibility

The provider secures the platform while you secure configuration, identities and data.

Lesson: https://algorithmxlr8.io/devops/engineering/home/topic/aws-shared-responsibility-model

- *article*: [Cloud computing security](https://en.wikipedia.org/wiki/Cloud_computing_security)

### IAM in the cloud

Roles, policies and short lived credentials are the heart of cloud defence.

Lesson: https://algorithmxlr8.io/devops/engineering/home/topic/aws-iam-roles

### Misconfiguration checks

Public storage buckets and open security groups cause many incidents. Use posture tools to find them.

Lesson: https://algorithmxlr8.io/devops/engineering/home/topic/aws-aws-config

### Container and Kubernetes security

Minimal images, no root, network policies and admission controls.

Lesson: https://algorithmxlr8.io/devops/engineering/home/topic/security-devsecops-docker-image-security

### Secrets management

Keep keys out of code and rotate them from a vault.

Lesson: https://algorithmxlr8.io/hld/topic/secrets-management

### Cloud logging

Enable audit trails such as CloudTrail so you can investigate later.

Lesson: https://algorithmxlr8.io/devops/engineering/home/topic/aws-cloudtrail

### Infrastructure as code scanning *(opt)*

Check Terraform and templates before they are deployed.

Lesson: https://algorithmxlr8.io/devops/engineering/home/topic/security-devsecops-infrastructure-as-code-security

## 14. Monitoring and SOC

### Overview *(rec)*

Security operations centres watch for attacks around the clock. This is where many careers start.

Lesson: https://algorithmxlr8.io/devops/engineering/home/topic/security-devsecops-security-logging

### Logs and telemetry

Learn which events matter on endpoints, servers, firewalls and cloud services.

Lesson: https://algorithmxlr8.io/devops/engineering/home/topic/security-devsecops-audit-logs

### SIEM

Collect, correlate and alert on logs. Splunk, Elastic and Microsoft Sentinel are common choices.

Lesson: https://algorithmxlr8.io/devops/engineering/home/topic/security-devsecops-siem-concept

- *article*: [Security information and event management](https://en.wikipedia.org/wiki/Security_information_and_event_management)

### Detection rules

Write rules in formats such as Sigma and tune them to cut false positives.

Lesson: https://algorithmxlr8.io/devops/engineering/home/topic/security-devsecops-threat-detection

- *opensource*: [Sigma rules](https://github.com/SigmaHQ/sigma)

### Alert triage

Decide quickly whether an alert is noise, a real threat or needs escalation.

Lesson: https://algorithmxlr8.io/devops/engineering/home/topic/security-devsecops-security-alerts

### Threat intelligence

Indicators, reports and sharing communities help you recognise known attackers.

### Threat hunting

Proactively look for hidden activity using hypotheses based on ATT&CK.

### SOAR automation *(alt)*

Automate repeatable response steps such as blocking an address or disabling an account.

## 15. Incident Response

### Overview *(rec)*

How you act in the first hours decides how bad an incident becomes.

Lesson: https://algorithmxlr8.io/devops/engineering/home/topic/security-devsecops-incident-response

- *official*: [NIST incident handling guide SP 800-61](https://csrc.nist.gov/pubs/sp/800/61/r2/final)

### Response lifecycle

Preparation, detection, containment, eradication, recovery and lessons learned.

Lesson: https://algorithmxlr8.io/devops/engineering/home/topic/security-devsecops-incident-response

### Containment and eradication

Isolate affected systems, remove the cause and close the entry point.

### Communication

Clear updates to leaders, legal teams and customers reduce confusion.

### Digital forensics

Preserve evidence, build timelines and keep a chain of custody.

Lesson: https://algorithmxlr8.io/devops/engineering/home/topic/security-devsecops-forensics-basics

- *article*: [Digital forensics](https://en.wikipedia.org/wiki/Digital_forensics)

### Memory and disk analysis

Investigate what was running and what changed using tools such as Volatility and Autopsy.

### Post incident review

Blameless reports turn each incident into better defences.

Lesson: https://algorithmxlr8.io/devops/engineering/home/topic/sre-postmortem

### Tabletop exercises *(opt)*

Practice the plan with a scripted scenario before a real crisis.

### More

#### checkpoint

Checkpoint: Blue team ready. You can triage an alert, investigate with logs and write a short incident report.

## 16. Ethical Testing

### Overview *(rec)*

Authorized testing shows defenders their real weak points. Always work inside a written scope.

- *official*: [OWASP Web Security Testing Guide](https://owasp.org/www-project-web-security-testing-guide/)

### Rules of engagement

Scope, permission, timing and reporting rules protect both you and the client.

### Reconnaissance

Learn what information about your own organisation is public so you can reduce it.

- *tool*: [Nmap](https://nmap.org/)

### Penetration test phases

Planning, discovery, validation, reporting and retesting.

- *article*: [Penetration test](https://en.wikipedia.org/wiki/Penetration_test)

### Practice labs

Use intentionally vulnerable apps and training platforms such as DVWA and OWASP Juice Shop in your own sandbox.

- *opensource*: [OWASP Juice Shop](https://github.com/juice-shop/juice-shop)

### Writing findings

A clear report with impact and fix advice is worth more than a clever exploit.

### Purple teaming *(opt)*

Red and blue teams work together to improve detection.

## 17. Governance and Compliance

### Overview *(rec)*

Security also means policy, evidence and accountability.

Lesson: https://algorithmxlr8.io/ai/engineering/home/security/monitoring-governance/compliance-basics

### Policies and standards

Written rules for passwords, access, data handling and acceptable use.

Lesson: https://algorithmxlr8.io/devops/engineering/home/topic/security-devsecops-security-policies

### Compliance frameworks

ISO 27001, SOC 2, PCI DSS and GDPR set requirements many companies must meet.

Lesson: https://algorithmxlr8.io/devops/engineering/home/topic/security-devsecops-cis-benchmarks-concept

- *article*: [ISO/IEC 27001](https://en.wikipedia.org/wiki/ISO/IEC_27001)

### Risk registers

Track risks, owners and treatments so leaders can decide.

### Security awareness training

Teach staff to spot phishing and report problems early.

### Business continuity

Plans that keep critical services running through disruption.

Lesson: https://algorithmxlr8.io/devops/engineering/home/topic/aws-disaster-recovery-strategies

## 18. Career and Practice

### Overview *(rec)*

Turn knowledge into a visible path.

### Certifications

CompTIA Security+, then role specific options such as GIAC, CySA+ or cloud security certificates.

- *official*: [CompTIA Security+](https://www.comptia.org/certifications/security)

### Home lab

A small virtual lab with a SIEM, a few endpoints and a firewall teaches more than reading.

### Capture the flag games

Beginner friendly puzzles build skills in a legal playground.

### Blogging and notes

Write up what you learn. It proves skill and helps you remember.

### Community

Local meetups, conferences and online groups lead to mentors and jobs.

### Specialisations

Choose a track such as cloud security, application security, forensics, GRC or detection engineering.

### More

#### checkpoint

Checkpoint: Job ready. You have a lab, a portfolio of write ups and a clear target role to apply for.

## FAQ

**Do I need to be a programmer to work in security?**

Not to start, but scripting helps a lot. Python and shell scripting let you automate log analysis and repetitive checks. Some roles such as application security need much deeper coding skills.

**Which certifications are worth getting?**

Entry level certificates such as Security+ help with resumes, and cloud or role specific ones help later. Certificates open doors but hands on labs and a written portfolio of what you learned matter just as much.

**Is it legal to practice hacking techniques at home?**

Only on your own lab machines, intentionally vulnerable training apps or platforms that give you explicit permission. Testing any other system without written authorization is illegal in most countries.

**Where do beginners usually start working?**

Most people begin in a SOC analyst, IT support, junior security analyst or vulnerability management role. From there you can move toward incident response, cloud security, application security or engineering.

## Related roadmaps

- [linux](linux.md)
- [devops](devops.md)
- [api-security](api-security.md)

