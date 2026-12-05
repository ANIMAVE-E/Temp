# System Audit Report

| | |
|---|---|
| Type | Challenge |
| Level | Beginner |
| Time | 30 min |
| Access | Free |
| Content here | Full |
| In courses | none (skill tree only) |
| Skills | Output Redirection, Resource Monitoring, File Creation, Directory Navigation, System Identification, Kernel Information, Disk Usage Analysis |
| Lab page | [https://labex.io/labs/linux-system-audit-report-636409](https://labex.io/labs/linux-system-audit-report-636409) |

> In this challenge, you will assume the role of a Junior System Administrator tasked with creating a comprehensive system health check report. You will learn how to extract vital system information and redirect it into a single summary file.

## Steps

1. Introduction
2. Create Report File *(checked)*
3. Report Identity & Kernel *(checked)*
4. Report Uptime & Load *(checked)*
5. Report Memory Usage *(checked)*
6. Report Disk Usage *(checked)*
7. Summary

---

## 1. Introduction

You are a **Junior SysAdmin**. A server is "sluggish".

**Mission**: Perform a manual pulse check and compile a single report `health_check.txt` containing:

1. Hostname.
2. Kernel Version.
3. Uptime.
4. Memory Usage.
5. Disk Usage.

## 2. Create Report File

Prepare the collection file.

### Tasks

1. **Navigate**: Go to `~/project`.
2. **Create**: Create an empty file `health_check.txt`.

### Requirements

- Work in `~/project`.
- Create the file `~/project/health_check.txt`.
- The file must exist before you continue to the next step.

### Examples

```bash
touch file.txt
```

### Hints

<details>
<summary>Hint: Create an empty file</summary>

Use a command that creates an empty file in the current directory without opening a text editor.

</details>

*This step is checked by the lab.*

## 3. Report Identity & Kernel

Append system details to `health_check.txt`.

### Tasks

1. **Append Hostname**: Add the current hostname to `health_check.txt`.
2. **Append Kernel Version**: Add the output of `uname -r` to the same file.

### Requirements

- Append both commands to `~/project/health_check.txt` with `>>`.
- The file must contain both the current hostname and the current kernel release.

### Examples

```bash
date >> log.txt
```

### Hints

<details>
<summary>Hint: Append output to a file</summary>

Use the append redirection operator so each command adds output to the end of the report instead of overwriting the existing contents.

</details>

*This step is checked by the lab.*

## 4. Report Uptime & Load

How long has it been running?

### Tasks

1. **Append Uptime**: Add the output of `uptime` to `~/project/health_check.txt`.

### Requirements

- Append the command output to `~/project/health_check.txt`, not to the terminal only.
- The report must contain the uptime information after this step.

### Examples

```bash
uptime
```

### Hints

<details>
<summary>Hint: Add command output to the report</summary>

Run the uptime command and redirect its output into `~/project/health_check.txt` with append mode.

</details>

*This step is checked by the lab.*

## 5. Report Memory Usage

Check RAM status.

### Tasks

1. **Append Memory Report**: Add the output of `free -h` to `~/project/health_check.txt`.

### Requirements

- Append the command output to `~/project/health_check.txt`.
- The report must contain readable memory usage information from `free -h`.

### Examples

```bash
free -h
```

### Hints

<details>
<summary>Hint: Human-readable memory output</summary>

Use the `-h` option so the memory report is easier to read, then append that output to the report file.

</details>

*This step is checked by the lab.*

## 6. Report Disk Usage

Check main storage.

### Tasks

1. **Disk**: Append `df -h /` output to the report.

### Requirements

- Append the output of `df -h /` to `~/project/health_check.txt`.
- The report must include the disk usage information for the root filesystem `/`.

### Examples

```bash
df -h
```

### Hints

<details>
<summary>Hint: Target the root filesystem</summary>

Use the disk-usage command with the `-h` option and point it at `/`, then append the result to the report file.

</details>

*This step is checked by the lab.*

## 7. Summary

Report collected!

You have recorded:

1. **Identity** (hostname, uname).
2. **Stability** (uptime).
3. **Resources** (free, df).

You used redirection (`>>`) to compile a single audit trail.

