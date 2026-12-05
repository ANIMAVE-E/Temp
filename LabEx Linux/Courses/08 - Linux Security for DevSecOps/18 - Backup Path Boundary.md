# Backup Path Boundary

| | |
|---|---|
| Type | Challenge |
| Level | Intermediate |
| Time | 30 min |
| Access | Pro |
| Content here | Intro and step titles only (rest needs LabEx Pro) |
| In courses | Linux Security for DevSecOps |
| Skills | Directory Navigation, Command Execution, Filesystem Paths, File Copying, Input Validation, Path Handling, Conditional Branching |
| Lab page | [https://labex.io/labs/backup-path-boundary-662276](https://labex.io/labs/backup-path-boundary-662276) |

> Restrict a backup helper so path input stays inside its approved data directory.

## Steps

1. Introduction
2. Keep Backups In Bounds *(checked)* *(locked)*
3. Summary *(locked)*

---

## 1. Introduction

You are reviewing a local backup helper used by operators to copy approved project data into a backup directory. The helper accepts a path argument, which is convenient for routine work but risky if the script trusts that path without checking where it resolves.

The security boundary is the project `data/` directory. Your mission is to confirm that the helper currently crosses that boundary, add a path check that keeps backups inside approved data, and verify that legitimate backups still work.

## 2. Keep Backups In Bounds

*Locked on the site. Needs LabEx Pro.*

## 3. Summary

*Locked on the site. Needs LabEx Pro.*

