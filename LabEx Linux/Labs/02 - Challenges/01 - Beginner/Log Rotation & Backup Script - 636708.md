# Log Rotation & Backup Script

| | |
|---|---|
| Type | Challenge |
| Level | Beginner |
| Time | 20 min |
| Access | Free |
| Content here | Full |
| In courses | none (skill tree only) |
| Skills | Glob Patterns, Archive Operations, Output Redirection, Directory Navigation, Directory Listing, Data Compression, File Removal |
| Lab page | [https://labex.io/labs/log-rotation-backup-script-636708](https://labex.io/labs/log-rotation-backup-script-636708) |

> In this challenge, you will assume the role of a System Administrator to automate log management by finding, archiving, verifying, and cleaning up old log files.

## Steps

1. Introduction
2. Target Identification *(checked)*
3. Compressed Backup *(checked)*
4. Integrity Check *(checked)*
5. Space Reclamation *(checked)*
6. Summary

---

## 1. Introduction

Welcome to TechCorp. You have just been onboarded as a Junior DevOps Engineer, and you are already facing your first incident.

The monitoring system has triggered a **"DISK FULL"** alert on the main application server. Upon investigation, you discover that the `app_logs` directory is overflowing with old log files. If the disk fills up completely, the web application will crash.

Your manager has assigned you a critical maintenance task: **Log Rotation**.

Your mission is to free up disk space without destroying data. You must execute a safe "Archive and Purge" workflow:

1. **Identify** the relevant log files.
2. **Archive** them into a compressed backup.
3. **Verify** the backup is valid (Safety First!).
4. **Delete** the original files to reclaim space.

This is a standard procedure in system administration. Let's save the server!

## 2. Target Identification

The first phase of the operation is **Scouting**. We need to precisely identify which files are consuming the space. The application directory contains various files, but we are only interested in those with the `.log` extension.

### Tasks

1. **Navigate**: Go to `~/project/app_logs`.
2. **List**: Find all files ending in `.log`.
3. **Save**: Write this list to `log_list.txt`.

### Requirements

- Working directory: `~/project/app_logs`.
- Output file: `log_list.txt`.
- `log_list.txt` must contain only the `.log` filenames from `~/project/app_logs`.
- Do not include non-log files such as `config.xml` or `README.md`.

### Examples

To list text files and save:

```bash
ls *.txt > text_files.txt
```

### Hints

<details>
<summary>Hint: Wildcards</summary>

Use a wildcard that matches only `.log` files, then redirect that list into `log_list.txt`.

</details>

*This step is checked by the lab.*

## 3. Compressed Backup

Now that we have identified the targets, we proceed to **Packing**. To maximize disk space savings, we will bundle all the log files into a single compressed archive.

### Tasks

1. **Archive**: Create a gzip-compressed archive named `logs_archive.tar.gz`.
2. **Content**: Include all `.log` files.

### Requirements

- Output: `logs_archive.tar.gz`.
- Format: Use the correct compression flag for gzip.
- Include all `.log` files from `~/project/app_logs`.
- Do not include non-log files in the archive.

### Examples

Creating a tarball:

```bash
tar -czf backup.tar.gz *.txt
```

### Hints

<details>
<summary>Hint: Flags</summary>

Use `tar` to create a gzip-compressed archive from the `.log` files in the current directory.

</details>

*This step is checked by the lab.*

## 4. Integrity Check

**STOP!** Before we delete anything, we must perform **Verification**. A corrupt backup is worse than no backup at all. We need to confirm that our new archive actually contains the log files we intended to save.

### Tasks

1. **List**: Show contents of `logs_archive.tar.gz` without extracting.
2. **Save**: Redirect the list to `archive_content.txt`.

### Requirements

- Save the archive listing to `archive_content.txt`.
- The saved listing must include the `.log` files stored in `logs_archive.tar.gz`.

### Examples

List tar contents:

```bash
tar -tf archive.tar.gz
```

### Hints

<details>
<summary>Hint: Listing</summary>

`tar -tf archive_name > list_file`.
`t` = List (Table of contents).

</details>

*This step is checked by the lab.*

## 5. Space Reclamation

We have reached the final phase: **Purge**. You have confirmed that the backup `logs_archive.tar.gz` exists and contains the correct data. It is now safe to remove the original clutter.

### Tasks

1. **Delete**: Remove all original `.log` files.
2. **Preserve**: Keep the `.tar.gz` file and other config files.

### Requirements

- Use the command to remove files matching the log pattern.
- Be careful not to delete `*`.

### Examples

Remove text files:

```bash
rm *.txt
```

### Hints

<details>
<summary>Hint: Deletion</summary>

`rm *.log` targets only files ending in .log. Your backup ends in .tar.gz so it is safe.

</details>

*This step is checked by the lab.*

## 6. Summary

**Challenge Complete!**

You have successfully performed a critical system maintenance task. The disk space is reclaimed, and the data is safely archived.

In this challenge, you simulated a real-world System Administrator task:

1. **Analyzed** disk usage to identify targets.
2. **Archived** logs using compressed backups.
3. **Verified** data integrity before deletion.
4. **Reclaimed** space safely.

You learned that meticulous verification ("Trust but Verify") is what separates a professional Admin from one who loses data. Great job!

