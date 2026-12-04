# Open the Team README

| | |
|---|---|
| Type | Challenge |
| Level | Intermediate |
| Time | 8 min |
| Access | Free |
| Content here | Full |
| In courses | none (skill tree only) |
| Skills | Permission Modification, Permission Modes, File Viewing |
| Lab page | [https://labex.io/labs/linux-open-the-team-readme-664881](https://labex.io/labs/linux-open-the-team-readme-664881) |

> Adjust a README so team members can read it but cannot edit it.

## Steps

1. Introduction
2. Open the README for Team Reading *(checked)*
3. Summary

---

## 1. Introduction

A team README is ready to share, but its permissions are too restrictive. Teammates should be able to read it, while editing should stay limited to the owner.

Your task is to inspect the current mode and adjust the README so the owner can read and write, the group can read, and everyone else has no access. The file content is already correct.

## 2. Open the README for Team Reading

You are preparing a README for team review. The file is currently locked down too tightly, so teammates cannot read it.

### Current Situation

New terminals start in `/home/labex/project`, which is the working area for this challenge.

The README is `team-docs/team-readme.txt`. The file already has the correct owner and group. Only the permission mode needs to change.

### Scope

Only these paths are in scope:

- `team-docs/team-readme.txt`

### Your Goal

Leave the README readable by the owner and group, writable only by the owner, and inaccessible to everyone else.

When you are finished, `team-docs/team-readme.txt` must still exist, must have mode `640`, and must keep its original content unchanged.

### Acceptance Criteria

- `team-docs/team-readme.txt` still exists as a regular file.
- The README mode is `640`.
- The README content is unchanged.

### Hints

<details>
<summary>What does mode 640 mean?</summary>

Mode `640` means owner read/write, group read-only, and no access for everyone else.

</details>

<details>
<summary>Should I change the owner or group?</summary>

No. The file already has the correct owner and group. Change only the permission mode.

</details>

*This step is checked by the lab.*

## 3. Summary

You adjusted a README to mode `640`, allowing team read access without giving group write access or changing the file content.

