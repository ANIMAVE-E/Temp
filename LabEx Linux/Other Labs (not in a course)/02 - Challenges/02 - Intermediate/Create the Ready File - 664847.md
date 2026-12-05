# Create the Ready File

| | |
|---|---|
| Type | Challenge |
| Level | Intermediate |
| Time | 5 min |
| Access | Free |
| Content here | Full |
| In courses | none (skill tree only) |
| Skills | Directory Navigation, File Creation |
| Lab page | [https://labex.io/labs/linux-create-the-ready-file-664847](https://labex.io/labs/linux-create-the-ready-file-664847) |

> Create the visible ready file in the active upload slot a teammate prepared.

## Steps

1. Introduction
2. Reserve the Upload Slot *(checked)*
3. Summary

---

## 1. Introduction

A teammate prepared an upload slot for the next small bundle. The upload tool is not running yet because it first looks for a visible ready file in the active slot.

Your task is to create the ready file in the active upload slot without changing the surrounding slot layout. The goal is small, but it matters: a file in the wrong folder will not unlock the next upload.

## 2. Reserve the Upload Slot

You are preparing a handoff for a teammate's uploader. There are several upload slots, but only one slot is active for the next bundle.

### Current Situation

New terminals start in `/home/labex/project`, which is the working area for this challenge.

The upload slots are under `upload-slots`. The active slot for this handoff is `afternoon`.

### Scope

Only these paths are in scope:

- `upload-slots`

Do not rename the slot folders.

### Your Goal

Make the active upload slot ready for the next bundle.

When you are finished, the existing active slot must contain a regular file at this exact path:

```text
/home/labex/project/upload-slots/afternoon/ready.txt
```

Do not create `ready.txt` in the inactive `morning` or `evening` slot folders.

### Acceptance Criteria

- `upload-slots/afternoon/ready.txt` exists as a regular file.
- `upload-slots/morning/ready.txt` does not exist.
- `upload-slots/evening/ready.txt` does not exist.

### Hints

<details>
<summary>How do I know which slot is active?</summary>

The active slot is `afternoon`; inspect that slot before creating the ready file.

</details>

<details>
<summary>What should I create?</summary>

The upload tool only needs a visible file named `ready.txt`. You do not need to write content into it.

</details>

*This step is checked by the lab.*

## 3. Summary

You identified the active upload slot and created a visible ready file at the correct Linux path without disturbing the surrounding folder layout.

