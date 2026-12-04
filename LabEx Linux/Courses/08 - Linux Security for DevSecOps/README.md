# Linux Security for DevSecOps

*Linux · DevSecOps · Cybersecurity*

A hands-on Linux security course for DevSecOps learners focused on service exposure, web hardening, file permissions, sudo, secrets, root-run automation, service identity, runtime configuration, logs, scripts, and access policy cleanup. You will investigate real host state, apply targeted fixes, and verify that systems stay usable after hardening.

**20 labs** · 7 free · 13 Pro

Course page: [https://labex.io/courses/linux-security-for-devsecops](https://labex.io/courses/linux-security-for-devsecops)

## About this course

Linux hardening is strongest when it begins with observed host state and ends with both an allowed-path and denied-path test. This challenge-only course applies that method across 20 focused scenarios involving network exposure, local permissions, service identity, privileged automation, secrets, scripts, and application policy.

You will inspect sockets, processes, `/proc`, ownership, modes, sudoers, Cron definitions, HTTP responses, and helper scripts before making narrowly scoped changes. Every remediation must preserve the intended site, health check, service write path, approved command, or backup workflow while closing the unsafe path.

#### What You Will Learn

- Classify live TCP bindings, restrict an admin listener to loopback, and remove an unnecessary legacy port
- Disable directory indexes, relocate a public backup archive, close diagnostics, and remove debug or incident-only responses
- Tighten secret files, environment files, upload directories, and application logs while preserving intended user or group access
- Replace broad sudo authority with one command-specific rule and harden a root-run Cron execution directory against untrusted writes
- Move hardcoded and process-environment credentials into protected files and verify secrets disappear from scripts or `/proc` exposure
- Run a local service as its dedicated non-root account and retain its health and log-append behavior
- Restore token-gated application policy by removing temporary allow-all or bypass settings and test both denied and authorized requests
- Pin script command resolution to trusted system paths and reject normalized backup inputs that escape the approved data directory

#### Who This Course Is For

This course is for DevSecOps practitioners, Linux administrators, and platform learners who want to harden existing host services through evidence-driven challenges.

**Prerequisites:** Confident Linux terminal use, `ss`, process inspection, users and groups, ownership and permission modes, sudoers and `visudo`, Cron, shell scripts, environment files, HTTP testing, and basic path normalization; this is not a beginner walkthrough.

**Learning environment:** A browser-accessible Linux host with sudo, prepared local users, services, scripts, files, and loopback HTTP endpoints; each challenge strictly limits the paths, ports, identities, and behavior you may change.

#### Frequently Asked Questions

**Is this a guided Linux fundamentals course?**

No. Each challenge supplies a current situation, strict scope, acceptance criteria, and hints, but you must inspect live evidence, choose the smallest safe fix, restart through the provided path, and test the result.

**Do the secret challenges use Vault or another production secret manager?**

No. They focus on removing literals and process-environment exposure by using prepared files with modes such as `600` or `640`. Rotation, encryption, central secret stores, and credential issuance are outside scope.

**Does the course configure a host firewall, SELinux, or AppArmor?**

No. Network exercises change application listeners and routes, while access exercises use Unix permissions, service users, sudoers, configuration, and script validation. Kernel MAC policy and firewall administration are not covered.

**How does the course prove a fix did not break operations?**

Acceptance criteria pair the new denial with preserved behavior—for example, an admin route rejects missing tokens but accepts the approved token, an unrelated user cannot read a log while the service can append, or an outside backup path fails while an in-bounds backup succeeds.

## 

| # | Lab | Type | Level | Time | Access |
|---|---|---|---|---|---|
| 1 | [Audit Listening Services](<../../Labs/02 - Challenges/01 - Beginner/Audit Listening Services - 662167.md>) | Challenge | Beginner | 30m | Free |
| 2 | [Restrict Admin Interface to Localhost](<../../Labs/02 - Challenges/01 - Beginner/Restrict Admin Interface to Localhost - 662317.md>) | Challenge | Beginner | 30m | Free |
| 3 | [Remove Unnecessary Public Port](<../../Labs/02 - Challenges/01 - Beginner/Remove Unnecessary Public Port - 662316.md>) | Challenge | Beginner | 30m | Free |
| 4 | [Disable Web Directory Listing](<../../Labs/02 - Challenges/01 - Beginner/Disable Web Directory Listing - 662309.md>) | Challenge | Beginner | 30m | Free |
| 5 | [Remove Exposed Backup Archive](<../../Labs/02 - Challenges/01 - Beginner/Remove Exposed Backup Archive - 662313.md>) | Challenge | Beginner | 30m | Free |
| 6 | [Fix Unsafe Secret File Permissions](<../../Labs/02 - Challenges/01 - Beginner/Fix Unsafe Secret File Permissions - 662310.md>) | Challenge | Beginner | 30m | Free |
| 7 | [Fix World-Writable Web Directory](<../../Labs/02 - Challenges/01 - Beginner/Fix World-Writable Web Directory - 662311.md>) | Challenge | Beginner | 30m | Free |
| 8 | [Remove Over-Permissive Sudo Rule](<../../Labs/02 - Challenges/02 - Intermediate/Remove Over-Permissive Sudo Rule - 662315.md>) | Challenge | Intermediate | 30m | Pro |
| 9 | [Remove Hardcoded Credentials](<../../Labs/02 - Challenges/02 - Intermediate/Remove Hardcoded Credentials - 662314.md>) | Challenge | Intermediate | 30m | Pro |
| 10 | [Harden Root-Run Cron Job](<../../Labs/02 - Challenges/02 - Intermediate/Harden Root-Run Cron Job - 662312.md>) | Challenge | Intermediate | 30m | Pro |
| 11 | [Process Env Secret](<../../Labs/02 - Challenges/02 - Intermediate/Process Env Secret - 662282.md>) | Challenge | Intermediate | 30m | Pro |
| 12 | [Dedicated Service User](<../../Labs/02 - Challenges/02 - Intermediate/Dedicated Service User - 662278.md>) | Challenge | Intermediate | 30m | Pro |
| 13 | [Log Write Boundary](<../../Labs/02 - Challenges/02 - Intermediate/Log Write Boundary - 662281.md>) | Challenge | Intermediate | 30m | Pro |
| 14 | [Debug Mode Cleanup](<../../Labs/02 - Challenges/02 - Intermediate/Debug Mode Cleanup - 662277.md>) | Challenge | Intermediate | 30m | Pro |
| 15 | [App Policy Lockdown](<../../Labs/02 - Challenges/02 - Intermediate/App Policy Lockdown - 662275.md>) | Challenge | Intermediate | 30m | Pro |
| 16 | [Service Env File](<../../Labs/02 - Challenges/02 - Intermediate/Service Env File - 662284.md>) | Challenge | Intermediate | 30m | Pro |
| 17 | [Safe Script PATH](<../../Labs/02 - Challenges/02 - Intermediate/Safe Script PATH - 662283.md>) | Challenge | Intermediate | 30m | Pro |
| 18 | [Backup Path Boundary](<../../Labs/02 - Challenges/02 - Intermediate/Backup Path Boundary - 662276.md>) | Challenge | Intermediate | 30m | Pro |
| 19 | [Diagnostic Endpoint](<../../Labs/02 - Challenges/02 - Intermediate/Diagnostic Endpoint - 662279.md>) | Challenge | Intermediate | 30m | Pro |
| 20 | [Incident Bypass Cleanup](<../../Labs/02 - Challenges/03 - Advanced/Incident Bypass Cleanup - 662280.md>) | Challenge | Advanced | 30m | Pro |
