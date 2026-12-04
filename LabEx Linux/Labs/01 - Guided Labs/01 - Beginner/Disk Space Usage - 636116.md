# Disk Space Usage

| | |
|---|---|
| Type | Guided Lab |
| Level | Beginner |
| Time | 20 min |
| Access | Free |
| Content here | Full |
| In courses | none (skill tree only) |
| Skills | Disk Usage Analysis, Filesystem Paths, Elevated Privileges, Directory Navigation |
| Lab page | [https://labex.io/labs/disk-space-usage-636116](https://labex.io/labs/disk-space-usage-636116) |

> In this lab, you will learn how to monitor disk space usage on a Linux system. You will master essential commands like df and du to check filesystem capacity and identify large directories or files, helping you prevent "disk full" outages.

## Steps

1. Introduction
2. Check Disk Space (df) *(checked)*
3. Check Root Partition *(checked)*
4. Check Directory Size (du -sh) *(checked)*
5. Analyze Directory Contents (du -ah) *(checked)*
6. Summary

---

## 1. Introduction

Imagine managing a **Warehouse** (Hard Drive).

- **df (Disk Free)**: The Map. "Warehouse A is 80% full."
- **du (Disk Usage)**: The Scale. "This box weighs 50kg."

In this lab, you will check the map and weigh the boxes.

This distinction is important because "How full is the filesystem?" and "Which directory is taking space?" are related but different questions.

## 2. Check Disk Space (df)

Check the big map with `df` (Disk Free). Use `-h` for readable numbers.

```bash
df -h
```

Output:

```plaintext
Filesystem      Size  Used Avail Use% Mounted on
overlay         100G   10G   90G  10% /
...
```

**Key Columns**:

- **Size**: Total capacity.
- **Used/Avail**: Used vs Empty.
- **Use%**: Danger meter. Near 100% is bad.

Filesystems running near full capacity can cause strange behavior, failed writes, logging problems, and service outages. Disk monitoring is therefore one of the most practical system health checks.

*This step is checked by the lab.*

## 3. Check Root Partition

Is the main disk full? Check `/` (Root).

```bash
df -h /
```

Output:

```plaintext
Filesystem      Size  Used Avail Use% Mounted on
overlay         100G   10G   90G  10% /
```

This filters out virtual drives (`tmpfs`) and focuses on where your data lives.

Filtering output like this is useful because Linux systems often expose many mounted filesystems, some of which are temporary or less relevant to the problem you are diagnosing.

*This step is checked by the lab.*

## 4. Check Directory Size (du -sh)

The map says full? Find heavy boxes.

Use `du` (Disk Usage).

Weigh `/var/log` (requires `sudo`):

- `-s`: Summary (Total only).
- `-h`: Readable.

```bash
sudo du -sh /var/log
```

Output:

```plaintext
2.6M    /var/log
```

It tells you the total size instantly.

`df` and `du` complement each other: `df` reports usage from the filesystem's perspective, while `du` measures the size of directories and files inside it.

*This step is checked by the lab.*

## 5. Analyze Directory Contents (du -ah)

We found a heavy box. Open it to find the culprit.

Go to our dummy logs:

```bash
cd ~/project/logs
```

Weigh everything with `-a` (All files):

```bash
du -ah
```

Output:

```plaintext
15M     ./access.log
8.0M    ./error.log
25M     ./debug.log
48M     .
```

- **debug.log (25M)**: The culprit!
- **. (48M)**: Total directory size.

This is the basic workflow for storage troubleshooting: identify the full filesystem, narrow down the large directory, then inspect the large files inside it.

*This step is checked by the lab.*

## 6. Summary

In this lab, you learned how to manage your storage warehouse. You learned:

- **df -h**: Check the map (Total disk free space).
- **df -h /**: Check the main disk.
- **du -sh <folder>**: Weigh a specific box (Summary size of a folder).
- **du -ah**: Weigh individual items (List all file sizes).

Keeping your warehouse clean prevents the business (your server) from shutting down!

