# Audit Open Write Access

| | |
|---|---|
| Type | Challenge |
| Level | Intermediate |
| Time | 10 min |
| Access | Free |
| Content here | Full |
| In courses | none (skill tree only) |
| Skills | File Searching, Permission Modes, File Copying |
| Lab page | [https://labex.io/labs/linux-audit-open-write-access-664823](https://labex.io/labs/linux-audit-open-write-access-664823) |

> Locate files that are writable by everyone and hand off copies of the risky files for review.

## Steps

1. Introduction
2. Hand Off the Open-Write Files *(checked)*
3. Summary

---

## 1. Introduction

A small project tree is being reviewed before it is handed to another team. Files that are writable by everyone are risky because any local account could change them.

Your task is to locate the files in the project tree that have open write access, then copy only those risky files into the prepared review folder. This is an audit handoff, not a remediation task, so leave the original project tree unchanged.

## 2. Hand Off the Open-Write Files

You are helping with a permission audit. The project tree contains a mix of normal files and files that any local account can write to.

### Current Situation

New terminals start in `/home/labex/project`, which is the working area for this challenge.

The project tree to inspect is `app-tree`.

The review handoff folder is `access-review/open-write`.

### Scope

Only these paths are in scope:

- `app-tree`
- `access-review/open-write`
- Risk condition: regular files under `app-tree` that are writable by everyone.
- The handoff folder should contain only files that match that risk condition.
- Do not change the original project tree.

### Your Goal

Leave the review handoff folder containing copies of only the regular files under `app-tree` that are writable by everyone.

When you are finished, `access-review/open-write` must contain the risky files, must not contain safe files, and the original project tree must remain unchanged for this audit challenge.

### Acceptance Criteria

- `access-review/open-write` contains copies of the files that are writable by everyone.
- Files that are not writable by everyone are not copied into the handoff folder.
- The original risky files remain in the project tree.
- The original risky files keep their open write access for this audit challenge.
- File contents remain unchanged.

### Hints

<details>
<summary>What does "writable by everyone" mean?</summary>

In a long listing, the final permission group is for "others". A file is writable by everyone when that final group includes `w`.

</details>

<details>
<summary>How can I search for this permission?</summary>

`find` can search regular files by permission bits. On this system, `-perm -002` matches files with the "others write" bit set.

</details>

*This step is checked by the lab.*

## 3. Summary

You used file permission evidence to find files that were writable by everyone and handed off copies of only those risky files for review.

