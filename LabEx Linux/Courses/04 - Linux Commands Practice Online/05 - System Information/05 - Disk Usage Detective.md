# Disk Usage Detective

| | |
|---|---|
| Type | Challenge |
| Level | Beginner |
| Time | 5 min |
| Access | Free |
| Content here | Full |
| In courses | Linux Commands Practice Online |
| Skills | Disk Usage Analysis, Output Redirection, Text Sorting |
| Lab page | [https://labex.io/labs/linux-disk-usage-detective-388099](https://labex.io/labs/linux-disk-usage-detective-388099) |

> In this challenge, you'll step into the shoes of a system administrator tasked with investigating disk usage on a Linux server. Learn to use essential commands like df, du, and sort to analyze disk space, directory sizes, and identify large subdirectories.

## Steps

1. Introduction
2. Disk Space Analysis *(checked)*
3. Summary

---

## 1. Introduction

In this challenge, you'll step into the shoes of a system administrator tasked with investigating disk usage on a Linux server. Your mission is to use the `df` and `du` commands to gather crucial information about the file system and directory sizes. These powerful tools will help you analyze disk space utilization and identify potential storage issues.

## 2. Disk Space Analysis

In this step, you need to analyze disk space usage on a Linux system. You will use the `df` and `du` commands to identify the file system with the highest usage percentage, find the total size of a specific directory, and locate the largest subdirectory within that directory.

### Tasks

1. Use the `df` command to display the disk space usage of all mounted file systems.
2. Identify the file system with the highest usage percentage.
3. Use the `du` command to find the total size of the `/home/labex` directory.
4. Locate the largest subdirectory within `/home/labex`.

### Requirements

- All commands must be executed in the terminal from the `~/project` directory.
- Use the `-h` option with both `df` and `du` commands to display sizes in a human-readable format.
- When using `du` to find the largest subdirectory, use the ░░░░░ option to limit the search to immediate subdirectories.
- Store the output of the `df` command in a file named `disk_usage.txt` in the `~/project` directory.
- Store the size of the `/home/labex` directory in a file named `home_size.txt` in the `~/project` directory.
- Store only the name of the largest immediate subdirectory within `/home/labex` in `~/project/largest_subdir.txt`, without its parent path or size. Include hidden subdirectories when comparing sizes.

### Hints

Compare only immediate subdirectories, and distinguish the parent directory total from its children.

### Example

Here's an example of what your `~/project/disk_usage.txt` file might look like:

```
Filesystem      Size  Used Avail Use% Mounted on
/dev/sda1       ░░G   ░░G  ░░G  ░░% /
/dev/sdb1       ░░░G  ░░G  ░░G  ░░% /data
tmpfs           ░░G    ░G  ░░G   ░% /dev/shm
```

The content of `~/project/home_size.txt` might be:

```
░░░G    /home/labex
```

And `~/project/largest_subdir.txt` might contain:

```
░░░░░░░░░░
```

*This step is checked by the lab.*

## 3. Summary

In this challenge, you've honed your skills in using the `df` and `du` commands to analyze disk usage on a Linux system. You've learned how to display disk space information for all mounted file systems, identify high usage areas, and find the sizes of specific directories and subdirectories. These skills are crucial for system administrators in managing storage resources efficiently and proactively addressing potential disk space issues.

