# Handoff the Owned File

| | |
|---|---|
| Type | Challenge |
| Level | Intermediate |
| Time | 8 min |
| Access | Free |
| Content here | Full |
| In courses | none (skill tree only) |
| Skills | File Ownership, Elevated Privileges, File Metadata |
| Lab page | [https://labex.io/labs/linux-handoff-the-owned-file-664870](https://labex.io/labs/linux-handoff-the-owned-file-664870) |

> Transfer a prepared file to the expected local owner for the next task.

## Steps

1. Introduction
2. Transfer the Release Plan Owner *(checked)*
3. Summary

---

## 1. Introduction

A prepared handoff file must be owned by the local account that will process it next. The file content and permission mode are already correct, but the owner is not.

Your task is to transfer ownership of one file to the expected local account. Ownership changes require administrator privileges, so this challenge uses `sudo` with `chown`.

## 2. Transfer the Release Plan Owner

You are preparing a file for the next local processing account. The expected owner is the local account `releasebot`.

### Current Situation

New terminals start in `/home/labex/project`, which is the working area for this challenge.

The file is `ownership-handoff/release-plan.txt`.

The expected local owner account already exists.

### Scope

Only these paths and accounts are in scope:

- `ownership-handoff/release-plan.txt`
- local account `releasebot`

### Your Goal

Leave the release plan owned by the local account that will process it next.

When you are finished, `ownership-handoff/release-plan.txt` must still exist, must be owned by `releasebot`, must keep mode `640`, and must keep its original content.

### Acceptance Criteria

- `ownership-handoff/release-plan.txt` still exists as a regular file.
- The file owner is `releasebot`.
- The file mode remains `640`.
- The release plan content is unchanged.

### Hints

<details>
<summary>How do I inspect the current owner?</summary>

Use `ls -l` on the file. The owner appears after the link count in the long listing.

</details>

<details>
<summary>How do I transfer ownership?</summary>

Use `chown` with the target owner and the file path. Because changing ownership needs administrator privileges, run it with `sudo`.

</details>

*This step is checked by the lab.*

## 3. Summary

You inspected file ownership, used `sudo chown` to transfer a handoff file to the expected local owner, and preserved the file mode and content.

