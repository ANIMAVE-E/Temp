# Disk Space Recovery

| | |
|---|---|
| Type | Challenge |
| Level | Beginner |
| Time | 30 min |
| Access | Free |
| Content here | Full |
| In courses | none (skill tree only) |
| Skills | File Metadata, Disk Usage Analysis, Output Redirection, Text Sorting, Elevated Privileges |
| Lab page | [https://labex.io/labs/linux-disk-space-recovery-636415](https://labex.io/labs/linux-disk-space-recovery-636415) |

> In this challenge, you will assume the role of a Junior System Administrator dealing with a disk space alert. You will learn to identify large files, verify their contents, and reclaim space safely.

## Steps

1. Introduction
2. Space Investigation *(checked)*
3. Type Guard *(checked)*
4. Safe Cleanup (Truncation) *(checked)*
5. Final Verification *(checked)*
6. Summary

---

## 1. Introduction

You are a **sysadmin**. Monitoring alert: "Disk /var critical".

Mission: **Find** and **Empty** the culprit log file without deleting it.

In this challenge, you will:

1. **Locate** the largest file.
2. **Verify** it is a log file.
3. **Truncate** (empty) it.

## 2. Space Investigation

Find the largest file in `/var`.

### Tasks

1. **Scan `/var`**: Look for the largest file under `/var`.
2. **Identify the Culprit**: Find the large log file created for this challenge.
3. **Record the Path**: Save the full path of that file into `~/project/largest_file.txt`.

### Requirements

- Search inside `/var`.
- Identify `/var/log/app-debug.log` as the large file.
- Save the exact full path `/var/log/app-debug.log` to `~/project/largest_file.txt`.

### Examples

```bash
sudo du -ah /home | sort -rh | head
```

### Hints

<details>
<summary>Hint: Find the biggest file first</summary>

Use a command that measures file sizes under `/var`, sort the results from largest to smallest, and then record the full path of the top match.

</details>

*This step is checked by the lab.*

## 3. Type Guard

Before touching it, check the file type.

### Tasks

1. **Inspect File Type**: Run `file` on `/var/log/app-debug.log`.
2. **Save the Result**: Write the output into `~/project/file_type.txt`.

### Requirements

- Run `file` against `/var/log/app-debug.log`.
- Save the command output to `~/project/file_type.txt`.
- The saved output must describe the file type of the target log file.

### Examples

```bash
file data.log
```

### Hints

<details>
<summary>Hint: Inspect the file without opening it</summary>

Run the file-type detection command directly against `/var/log/app-debug.log`, then redirect that single line of output into `~/project/file_type.txt`.

</details>

*This step is checked by the lab.*

## 4. Safe Cleanup (Truncation)

**Do not delete (rm) the file!** The app needs it.

Instead, truncate it to 0 bytes.

### Tasks

1. **Empty the File**: Truncate `/var/log/app-debug.log` so its contents are removed.
2. **Keep the File**: Leave the file itself in place.

### Requirements

- Do not delete `/var/log/app-debug.log`.
- After the command, the file must still exist.
- After the command, the file size must be 0 bytes.

### Examples

```bash
sudo truncate -s 0 filename
```

### Hints

<details>
<summary>Hint: Empty the file without removing it</summary>

Use the command that changes a file's size to zero bytes while keeping the file itself and its path in place.

</details>

*This step is checked by the lab.*

## 5. Final Verification

Confirm success.

### Tasks

1. **Confirm the Result**: Run a command that shows the size of `/var/log/app-debug.log`.

### Requirements

- Check the size of `/var/log/app-debug.log` after truncating it.
- Confirm from the command output that the file is still present and empty.

### Examples

```bash
ls -lh /var/log/app-debug.log
```

### Hints

<details>
<summary>Hint: Show size and existence together</summary>

Use a command that lists the target file with human-readable size information so you can confirm it still exists and is now empty.

</details>

*This step is checked by the lab.*

## 6. Summary

Challenge Complete!

You recovered space without crashing the app:

1. Found file (`du`).
2. Checked type (`file`).
3. Emptied file (`truncate`).

