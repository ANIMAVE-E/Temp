# Disaster Recovery Simulation

| | |
|---|---|
| Type | Challenge |
| Level | Beginner |
| Time | 20 min |
| Access | Free |
| Content here | Full |
| In courses | none (skill tree only) |
| Skills | Archive Operations, Data Compression, File Metadata, File Searching, File Removal, File Viewing |
| Lab page | [https://labex.io/labs/disaster-recovery-simulation-641150](https://labex.io/labs/disaster-recovery-simulation-641150) |

> In this challenge, you will implement a manual backup and recovery strategy. You will archive critical web data and simulate a recovery process after a catastrophic accidental deletion.

## Steps

1. Introduction
2. Create a Compressed Backup *(checked)*
3. Simulate Loss and Restore *(checked)*
4. Summary

---

## 1. Introduction

In the final stage, **Phase 4: Disaster Recovery Simulation**, you prepare for the worst. Systems fail, and human errors (like `rm -rf /`) happen.

A professional SRE always has a verified backup. Your task is to back up the web server's data and logs, simulate a catastrophic loss, and then restore the service to full functionality.

**Goals:**

1. **Archive** the web content and logs.
2. **Verify** the backup file.
3. **Simulate** a data loss event.
4. **Restore** the data from the archive.

## 2. Create a Compressed Backup

You need to protect the system's most valuable assets. You will bundle the web content and system logs into a single, efficient archive file that can be easily stored and retrieved in an emergency.

### Tasks

Create a compressed archive named `/home/labex/backup.tar.gz` that includes both `/var/www/html` and `/var/log/nginx`, then verify that the archive exists and contains the expected paths.

### Requirements

- `/home/labex/backup.tar.gz` must exist.
- The archive must contain the directories `/var/www/html` and `/var/log/nginx`.

### Examples

Listing the archive contents should show entries under both `var/www/html` and `var/log/nginx`.

### Hints

<details>
<summary>Hint: tar command</summary>

Use `tar` with options that create a gzip-compressed archive file and include both source directories in the same archive.

</details>

*This step is checked by the lab.*

## 3. Simulate Loss and Restore

To ensure your recovery plan is foolproof, you will test it against a real failure. You will simulate a catastrophic deletion of the web files and then use your archive to restore the documentation site to full service.

### Tasks

Delete `/var/www/html` to simulate data loss, then restore the backup by extracting `/home/labex/backup.tar.gz` to `/`.

### Requirements

- `/var/www/html/index.html` must exist and contain "Critical Web Content".

### Examples

After restoration, `/var/www/html/index.html` should exist again and contain the original text `Critical Web Content`.

### Hints

<details>
<summary>Hint: Restore with tar</summary>

This step has two parts: remove the web content directory, then extract the archive at the filesystem root so the original absolute paths are recreated.

</details>

*This step is checked by the lab.*

## 4. Summary

Phase 4 complete! You have:

1. Mastered data bundling and compression with `tar` and `gzip`.
2. Verified archive integrity.
3. Successfully performed a recovery operation, minimizing potential downtime.

Congratulations! You have completed **Project 2**. You have demonstrated the ability to deploy, secure, analyze, and protect a Linux-based service environment.

