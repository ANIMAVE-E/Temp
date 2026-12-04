# Find the Unsafe Permission

| | |
|---|---|
| Type | Challenge |
| Level | Intermediate |
| Time | 8 min |
| Access | Free |
| Content here | Full |
| In courses | none (skill tree only) |
| Skills | Permission Modes, Text Pattern Searching, File Copying |
| Lab page | [https://labex.io/labs/linux-find-the-unsafe-permission-664862](https://labex.io/labs/linux-find-the-unsafe-permission-664862) |

> Inspect file modes and isolate the file that is not safe to share.

## Steps

1. Introduction
2. Isolate the Unsafe Shared File *(checked)*
3. Summary

---

## 1. Introduction

An access review is checking which prepared file is not safe to share. The files are already staged, but one file grants write access too broadly.

Your task is to inspect the file modes, identify the unsafe file, and copy that file into the unsafe review folder. Do not repair permissions yet; this first access challenge is about reading the evidence and isolating the risky file.

## 2. Isolate the Unsafe Shared File

You are helping with a small access review. The unsafe condition is a file that grants write access to everyone, and the candidate files are ready to inspect.

### Current Situation

New terminals start in `/home/labex/project`, which is the working area for this challenge.

The candidate files are in `share-candidates`.

The unsafe review folder is `access-review/unsafe`.

### Scope

Only these paths are in scope:

- `share-candidates`
- `access-review/unsafe`

### Your Goal

Leave the unsafe review folder containing only the candidate file that grants write access to everyone.

When you are finished, `access-review/unsafe/payroll-export.csv` must exist as a copy of the unsafe source file.

The safe candidate files must not be copied into `access-review/unsafe`, and all original candidate files must remain in `share-candidates`.

### Acceptance Criteria

- `access-review/unsafe/payroll-export.csv` exists and matches the original source file.
- Safe candidate files are not copied into the unsafe review folder.
- The original candidate files remain available.

### Hints

<details>
<summary>How do I inspect file modes?</summary>

Use `ls -l` on the candidate directory. The mode appears at the start of each line.

</details>

<details>
<summary>What does everyone can write mean?</summary>

In a mode such as `-rw-rw-rw-`, the last three permission characters describe access for everyone else. The `w` there means everyone else can write to the file.

</details>

*This step is checked by the lab.*

## 3. Summary

You inspected Linux file modes with `ls -l`, identified a file that everyone could write to, and isolated that unsafe file for review without changing permissions yet.

