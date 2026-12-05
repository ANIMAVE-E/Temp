# Restore Directory Access

| | |
|---|---|
| Type | Challenge |
| Level | Intermediate |
| Time | 8 min |
| Access | Free |
| Content here | Full |
| In courses | none (skill tree only) |
| Skills | Permission Modification, Permission Modes |
| Lab page | [https://labex.io/labs/linux-restore-directory-access-664897](https://labex.io/labs/linux-restore-directory-access-664897) |

> Restore directory traversal so approved files can be reached without broad write access.

## Steps

1. Introduction
2. Restore Access to the Approved Folder *(checked)*
3. Summary

---

## 1. Introduction

A review folder contains an approved file, but the folder mode blocks access to the file inside. The file itself is already set correctly; the directory needs traversal access restored.

Your task is to inspect the directory mode and fix only the directory permission. Success means the approved file can be reached while the folder still does not grant broad write access.

## 2. Restore Access to the Approved Folder

You are helping a review team reach an approved file. The file is already protected correctly, but the folder mode prevents normal access to the file inside.

### Current Situation

New terminals start in `/home/labex/project`, which is the working area for this challenge.

The folder is `approved-docs`. The approved file is `approved-docs/release-window.txt`.

### Scope

Only these paths are in scope:

- `approved-docs`
- `approved-docs/release-window.txt`

### Your Goal

Leave the approved folder reachable by the owner and group without opening it to everyone else.

When you are finished, `approved-docs` must have mode `750`. The approved file `approved-docs/release-window.txt` must still exist, keep mode `640`, and keep its original content.

### Acceptance Criteria

- `approved-docs` has mode `750`.
- `approved-docs/release-window.txt` still exists as a regular file.
- The approved file mode remains `640`.
- The approved file content is unchanged.

### Hints

<details>
<summary>Why does a directory need execute permission?</summary>

For a directory, execute permission means you can enter or traverse the directory. Without it, a file inside may be hard to reach even when the file itself is readable.

</details>

<details>
<summary>What mode matches the request?</summary>

Mode `750` means owner read/write/execute, group read/execute, and no access for everyone else.

</details>

*This step is checked by the lab.*

## 3. Summary

You restored directory traversal with mode `750`, preserved the approved file, and avoided granting broad write access.

