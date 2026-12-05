# Find and Protect a Configuration File

| | |
|---|---|
| Type | Challenge |
| Level | Beginner |
| Time | 15 min |
| Access | Free |
| Content here | Full |
| In courses | Linux for Noobs |
| Skills | File Searching, Permission Modification |
| Lab page | [https://labex.io/labs/linux-find-a-file-17993](https://labex.io/labs/linux-find-a-file-17993) |

> Locate one exact configuration file and make it private to its owner.

## Steps

1. Introduction
2. Protect the Active Configuration *(checked)*
3. Summary

---

## 1. Introduction

A project tree contains one active configuration file and one similarly named backup. The active file is writable by everyone and must be made private without changing its content.

This challenge combines the exact-name search from the preceding file lab with the numeric permission mode introduced earlier.

## 2. Protect the Active Configuration

### Current Situation

Below `/home/labex/project/file-search` is one regular file named exactly `app.conf`. A backup with a longer name must remain unchanged.

### Scope

- Search only below `/home/labex/project/file-search`.
- Target the regular file named exactly `app.conf`.
- Do not move, rename, or edit the file.

### Your Goal

Set the active `app.conf` permission mode to `600`, so only its owner can read and write it.

### Acceptance Criteria

- The exact `app.conf` remains at its original path with its original content.
- Its numeric mode is `600` (`rw-------`).
- `app.conf.backup` remains unchanged.

### Hints

<details>
<summary>How can I avoid matching the backup?</summary>

Use the exact-name form of `find` practiced in the preceding guided lab, together with the regular-file test.

</details>

*This step is checked by the lab.*

## 3. Summary

You found one exact file in a directory tree and protected it with a permission mode already practiced earlier in the course.

