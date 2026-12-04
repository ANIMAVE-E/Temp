# Lock the Private Note

| | |
|---|---|
| Type | Challenge |
| Level | Intermediate |
| Time | 8 min |
| Access | Free |
| Content here | Full |
| In courses | none (skill tree only) |
| Skills | Permission Modification, Permission Modes |
| Lab page | [https://labex.io/labs/linux-lock-the-private-note-664878](https://labex.io/labs/linux-lock-the-private-note-664878) |

> Restrict a private note so only its owner can read and write it.

## Steps

1. Introduction
2. Restrict the Private Note *(checked)*
3. Summary

---

## 1. Introduction

A private manager note was placed in the project workspace with permissions that are too open. The content is already correct, but the access boundary is not.

Your task is to inspect the current mode and restrict the note so only its owner can read and write it. Do not rewrite the note content; this challenge is about fixing the file permission safely.

## 2. Restrict the Private Note

You are handling a private manager note. The note content is already correct, but the file mode still allows broader read access than this private handoff should allow.

### Current Situation

New terminals start in `/home/labex/project`, which is the working area for this challenge.

The private note is `manager-notes/private-note.txt`.

### Scope

Only these paths are in scope:

- `manager-notes/private-note.txt`

### Your Goal

Leave the private note readable and writable only by its owner, with its content preserved.

When you are finished, `manager-notes/private-note.txt` must still exist, must have mode `600`, and must still contain:

```text
handoff=manager-only
status=private
```

### Acceptance Criteria

- `manager-notes/private-note.txt` still exists as a regular file.
- The private note mode is `600`.
- The private note content is unchanged.

### Hints

<details>
<summary>What does mode 600 mean?</summary>

Mode `600` means the owner can read and write the file, while group and everyone else have no access.

</details>

<details>
<summary>Which command changes file permissions?</summary>

Use `chmod` with the numeric mode and the file path.

</details>

*This step is checked by the lab.*

## 3. Summary

You inspected a private file mode, used `chmod 600` to restrict access to the owner, and preserved the existing note content.

