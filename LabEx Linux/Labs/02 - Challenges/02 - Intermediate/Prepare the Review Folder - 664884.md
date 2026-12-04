# Prepare the Review Folder

| | |
|---|---|
| Type | Challenge |
| Level | Intermediate |
| Time | 5 min |
| Access | Free |
| Content here | Full |
| In courses | none (skill tree only) |
| Skills | Directory Creation, Directory Navigation |
| Lab page | [https://labex.io/labs/linux-prepare-the-review-folder-664884](https://labex.io/labs/linux-prepare-the-review-folder-664884) |

> Create the clean folder that will receive evidence later without moving the original files.

## Steps

1. Introduction
2. Prepare the Empty Review Folder *(checked)*
3. Summary

---

## 1. Introduction

A support reviewer is about to inspect a small evidence bundle. Before review begins, they need a clean folder prepared in the review area, while the original evidence files must remain untouched in the inbox.

Your task is to create the requested folder in the correct place and leave the original evidence exactly where it is. This is a common Linux handoff pattern: prepare a target location before any later copy or move happens.

## 2. Prepare the Empty Review Folder

You are setting up a review area for a teammate. The evidence already exists, but the reviewer only asked for a clean destination folder today.

### Current Situation

New terminals start in `/home/labex/project`, which is the working area for this challenge.

Original evidence files are in `evidence-inbox`, and the review area is `review-area`.

### Scope

Only these paths are in scope:

- `evidence-inbox`
- `review-area`

Do not move, copy, rename, or delete the evidence files.

### Your Goal

Prepare an empty destination directory for the reviewer without changing the original evidence inbox.

When you are finished, this exact directory must exist and be empty:

```text
/home/labex/project/review-area/incoming-evidence
```

The original evidence files must remain in `evidence-inbox`.

### Acceptance Criteria

- `review-area/incoming-evidence` exists as a directory.
- `review-area/incoming-evidence` is empty.
- `evidence-inbox/login-note.txt` still exists as a regular file.
- `evidence-inbox/error-sample.txt` still exists as a regular file.

### Hints

<details>
<summary>How do I find the folder name?</summary>

Use the folder name and destination shown in the goal. The directory should be created inside the existing review area.

</details>

<details>
<summary>What kind of action is needed?</summary>

You need to create a directory, not a text file. Look for the command commonly used to make a directory.

</details>

*This step is checked by the lab.*

## 3. Summary

You created the required empty directory in the correct review area and preserved the original evidence files for later work.

