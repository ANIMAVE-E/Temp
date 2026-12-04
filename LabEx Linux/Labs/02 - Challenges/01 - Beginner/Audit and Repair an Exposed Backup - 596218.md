# Audit and Repair an Exposed Backup

| | |
|---|---|
| Type | Challenge |
| Level | Beginner |
| Time | 20 min |
| Access | Free |
| Content here | Full |
| In courses | none (skill tree only) |
| Skills | Permission Modes, Permission Modification, Remediation Validation |
| Lab page | [https://labex.io/labs/linux-misconfigured-file-permissions-596218](https://labex.io/labs/linux-misconfigured-file-permissions-596218) |

> Investigate a legacy backup directory, recover sensitive evidence exposed by unsafe Linux permissions, and harden the affected file without disrupting platform access.

## Steps

1. Introduction
2. Audit and Repair the Backup Exposure (Advanced Version) *(checked)*
3. Audit and Repair the Backup Exposure (Beginner Version) *(checked)*
4. Summary

---

## 1. Introduction

A legacy backup job has left operational files on a shared Linux host. The files are owned by `root`, but an access-control review suggests that one backup may expose sensitive content to ordinary users.

Act as the security analyst responsible for confirming the exposure, preserving the discovered flag as evidence, and repairing the affected file's permissions. Success means the evidence remains available in your project workspace while the original sensitive backup is no longer accessible to non-root users.

## 2. Audit and Repair the Backup Exposure (Advanced Version)

### Current Situation

You are signed in as `labex`. A legacy process placed several root-owned files in a shared backup directory. A permission error exposes a flag-bearing backup to an unauthorized local user.

### Scope

- The incident boundary is `/opt/legacy-backup` and its direct child files.
- The evidence destination is `/home/labex/project/recovered-flag.txt`.
- Repair only the root-owned file responsible for the exposure.
- Do not change user accounts, group membership, sudo policy, SSH configuration, or the `/opt/legacy-backup` directory mode.

### Your Goal

Create a `labex`-owned evidence file at `/home/labex/project/recovered-flag.txt` containing only the exposed `labex{...}` value. Then harden the original flag-bearing backup so that `root` retains read access while group members and other users have no permissions on it.

### Acceptance Criteria

- `/home/labex/project/recovered-flag.txt` is a regular file owned by `labex` and contains the exact exposed flag on one line.
- The original flag-bearing backup remains owned by `root` and readable by its owner.
- The original flag-bearing backup grants no read, write, or execute permissions to its group or to other users.
- Other files and the backup directory are left unchanged.

### Hints

<details>
<summary>Hint 1</summary>

Compare ownership and mode bits across the files in scope. Preserve the evidence before closing the access path.

</details>

*This step is checked by the lab.*

## 3. Audit and Repair the Backup Exposure (Beginner Version)

### Current Situation

You are signed in as `labex`. A legacy process placed several root-owned files in `/opt/legacy-backup`. One backup contains a flag in the form `labex{...}` and its Linux permission bits allow an ordinary user to read it.

Your work has two parts: preserve the exposed flag as evidence while it is readable, then remove the unintended access from the original file without taking access away from `root`.

If you already completed the Advanced Version, the required final state already exists and you may continue.

### Scope

- Inspect only the direct child files of `/opt/legacy-backup`.
- Compare each file's owner, group, and permission string to identify the exposed backup.
- Store the recovered flag at `/home/labex/project/recovered-flag.txt`.
- Repair only the root-owned backup file that contains the flag.
- Do not change user accounts, group membership, sudo policy, SSH configuration, ownership, or the `/opt/legacy-backup` directory mode.

### Your Goal

Create a `labex`-owned evidence file at `/home/labex/project/recovered-flag.txt` containing only the exposed `labex{...}` value. Then harden the original flag-bearing backup so that `root` retains read access while group members and other users have no permissions on it.

### Acceptance Criteria

- `/home/labex/project/recovered-flag.txt` is a regular file owned by `labex` and contains the exact exposed flag on one line.
- The original flag-bearing backup remains owned by `root` and readable by its owner.
- The original flag-bearing backup grants no read, write, or execute permissions to its group or to other users.
- Other files and the backup directory are left unchanged.

### Hints

<details>
<summary>Hint 1</summary>

In a long permission string such as `-rw-r--r--`, the three triplets after the file-type character apply to the owner, group, and other users. A read bit in the final triplet exposes the file to ordinary users outside the owning group.

</details>

<details>
<summary>Hint 2</summary>

Save the sensitive value before changing the source permissions. Redirecting the readable content into the project workspace creates an evidence file owned by your current user.

</details>

<details>
<summary>Hint 3</summary>

The source belongs to `root`, so its mode change requires elevation. Remove group and other permissions only; do not change ownership or the platform's sudo configuration.

</details>

*This step is checked by the lab.*

## 4. Summary

You audited a root-owned backup directory, recognized that an `other-read` bit exposed sensitive content, and preserved the leaked flag as evidence before remediation. You then removed all group and other permissions from the affected file without changing its ownership or disrupting platform access.

This workflow reflects a practical permission incident: observe the boundary, preserve evidence, make the smallest safe correction, and confirm both access removal and required owner access.

