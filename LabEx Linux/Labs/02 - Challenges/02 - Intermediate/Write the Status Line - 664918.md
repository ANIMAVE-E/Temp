# Write the Status Line

| | |
|---|---|
| Type | Challenge |
| Level | Intermediate |
| Time | 5 min |
| Access | Free |
| Content here | Full |
| In courses | none (skill tree only) |
| Skills | File Creation, Output Redirection |
| Lab page | [https://labex.io/labs/linux-write-the-status-line-664918](https://labex.io/labs/linux-write-the-status-line-664918) |

> Write a required release status line into the handoff status file using output redirection.

## Steps

1. Introduction
2. Write the Release Status Line *(checked)*
3. Summary

---

## 1. Introduction

A release handoff needs a tiny status file before an automated pickup job can continue. The challenge gives the exact status line the job expects.

Your task is to write the required line into the status file. This is the first challenge that asks you to send command output into a file with `>`.

## 2. Write the Release Status Line

You are preparing a release handoff for an automated pickup job. The current status file has stale content, and the job needs one exact current status line.

### Current Situation

New terminals start in `/home/labex/project`, which is the working area for this challenge.

The status file the job reads is `release-handoff/status.txt`.

### Scope

Only these paths are in scope:

- `release-handoff/status.txt`

### Your Goal

Leave the release handoff status file with only the current pickup status.

When you are finished, `release-handoff/status.txt` must contain exactly this one line:

```text
READY_FOR_PICKUP
```

The stale value `STALE_STATUS` must no longer be present.

### Acceptance Criteria

- `release-handoff/status.txt` exists as a regular file.
- `release-handoff/status.txt` contains exactly `READY_FOR_PICKUP`.
- The stale status value is no longer present.

### Hints

<details>
<summary>How do I write command output into a file?</summary>

The `>` operator sends the output of a command into a file. For this challenge, it should replace the old file content with the current status line.

</details>

<details>
<summary>How do I check the file afterward?</summary>

Use a file display command to inspect `release-handoff/status.txt` after writing it.

</details>

*This step is checked by the lab.*

## 3. Summary

You used `>` redirection to replace a stale status file with the current one-line release status.

