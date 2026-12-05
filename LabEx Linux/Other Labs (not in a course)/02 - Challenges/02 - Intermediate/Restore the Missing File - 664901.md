# Restore the Missing File

| | |
|---|---|
| Type | Challenge |
| Level | Intermediate |
| Time | 30 min |
| Access | Free |
| Content here | Full |
| In courses | none (skill tree only) |
| Skills | Archive Operations, File Copying |
| Lab page | [https://labex.io/labs/linux-restore-the-missing-file-664901](https://labex.io/labs/linux-restore-the-missing-file-664901) |

> Recover one missing config file from a support archive without overwriting current files.

## Steps

1. Introduction
2. Restore the Missing File *(checked)*
3. Summary

---

## 1. Introduction

Restoring from an archive does not always mean unpacking everything. In a live workspace, the safer move is often to recover only the missing file while leaving current files untouched.

In this challenge, one config file is missing from a service directory. A support archive contains the file you need, and your job is to leave that file restored without overwriting the files that are already current.

## 2. Restore the Missing File

The live service config is missing one file. The support archive contains a full config directory, but the existing live files should remain as they are.

### Current Situation

New terminals start in `/home/labex/project`, which is the working area for this challenge.

The live config directory is `file-restore/service-config`.

The support archive is `file-restore/support-archive.tar.gz`.

`limits.conf` is missing from the live config directory.

### Scope

- Live config directory: `file-restore/service-config`
- Support archive: `file-restore/support-archive.tar.gz`
- Missing file: `file-restore/service-config/limits.conf`
- Useful commands: `tar`, `ls`, `cat`, `mkdir`, `cp`

### Your Goal

The live config directory should have the missing limits file restored while preserving the current files.

When you are finished, `file-restore/service-config/limits.conf` must contain the limits settings from the archive, the live `app.conf` must still contain `current_generation=2`, and `routes.conf` must remain present.

### Acceptance Criteria

- `file-restore/service-config/limits.conf` exists.
- The restored file contains the limits settings from the archive.
- The live `app.conf` still contains its current generation value.
- The live `routes.conf` remains present.

### Hints

<details>
<summary>How can I inspect what is inside the archive?</summary>

Use `tar -tzf support-archive.tar.gz` to list the compressed archive before extracting anything.

</details>

<details>
<summary>How can I avoid overwriting the live config directory?</summary>

Extract the archive into a temporary restore directory first, then copy only the missing file into the live config directory.

</details>

*This step is checked by the lab.*

## 3. Summary

You restored a single missing config file from a support archive while preserving the current live files already in the workspace.

