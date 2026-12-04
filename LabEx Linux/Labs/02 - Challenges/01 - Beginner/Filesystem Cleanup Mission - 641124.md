# Filesystem Cleanup Mission

| | |
|---|---|
| Type | Challenge |
| Level | Beginner |
| Time | 20 min |
| Access | Free |
| Content here | Full |
| In courses | none (skill tree only) |
| Skills | File Searching, File Removal, Disk Usage Analysis, Directory Creation, File Moving and Renaming, Filesystem Paths |
| Lab page | [https://labex.io/labs/linux-challenge-filesystem-cleanup-mission-641124](https://labex.io/labs/linux-challenge-filesystem-cleanup-mission-641124) |

> In this challenge, you are tasked with cleaning up a cluttered server. You must identify and remove large temporary files consuming disk space and organize scattered log files into a dedicated archive directory.

## Steps

1. Introduction
2. Find and Delete Large Files *(checked)*
3. Organize Log Files *(checked)*
4. Summary

---

## 1. Introduction

Welcome to **Project: System Rescue and Initialization**.

In this project, you step into the role of a Junior Site Reliability Engineer (SRE) who has just joined a fast-paced tech startup. You have been handed the keys to a set of development servers that were managed by a predecessor who left abruptly. The infrastructure is in disarray—files are scattered, permissions are insecure, and random processes are eating up resources.

Your mission is to stabilize this environment across four critical phases:

1. **Cleanup Mission**: Reclaim disk space and organize chaos.
2. **Rogue Process Mitigation**: Identify and stop performance bottlenecks.
3. **Secure Workspace Setup**: Lock down sensitive configurations.
4. **Developer Environment Config**: Standardize the shell for the team.

#### Phase 1: Filesystem Cleanup Mission

You are starting with **Server Alpha**. The monitoring system has triggered a "Disk Space Warning," and developers are complaining they can't find their log files.

**Goals:**

1. **Identify** a massive temporary file clogging the `/tmp` directory.
2. **Delete** the unnecessary file to reclaim space.
3. **Organize** scattered log files into a proper archive.

The monitoring system is tracking your disk usage. Good luck.

## 2. Find and Delete Large Files

Your first objective is to locate the source of the disk space warning on Server Alpha. You need to scan the `/tmp` directory for excessively large files and remove the primary culprit to restore system stability.

### Tasks

Search `/tmp` for files larger than `100MB`, identify the oversized temporary file, and delete it.

### Requirements

- The large file in `/tmp` must no longer exist.

### Examples

After this step, the large temporary file should be gone, and listing `/tmp` should no longer show `garbage_data.tmp`.

### Hints

<details>
<summary>Hint: Finding large files</summary>

Use a search command that targets `/tmp` and filters by file size. After you identify the file, remove that file directly.

</details>

*This step is checked by the lab.*

## 3. Organize Log Files

With space reclaimed, you now need to address the developers' complaints about missing logs. You will create a dedicated archive area and move scattered log files into this organized structure.

### Tasks

Create `/home/labex/log_archive` and move every `.log` file from `/home/labex/downloads` into that archive directory.

### Requirements

- The directory `/home/labex/log_archive` must exist.
- All `.log` files must be inside `/home/labex/log_archive`.
- No `.log` files should remain in `/home/labex/downloads`.

### Examples

After the move, `notes.txt` and `image.png` should still remain in `/home/labex/downloads`, but the `.log` files should be in `/home/labex/log_archive`.

### Hints

<details>
<summary>Hint: Moving files with wildcards</summary>

Create the destination directory first. Then use a wildcard that matches only files ending in `.log` so you do not move `notes.txt` or `image.png`.

</details>

*This step is checked by the lab.*

## 4. Summary

Mission accomplished. You have successfully:

1. Recovered critical disk space by identifying and removing large junk files.
2. Organized the filesystem by archiving scattered log files.

The server `server-alpha` is now cleaner and more efficient thanks to your efforts.

