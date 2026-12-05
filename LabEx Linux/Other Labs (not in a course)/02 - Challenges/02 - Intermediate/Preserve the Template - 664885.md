# Preserve the Template

| | |
|---|---|
| Type | Challenge |
| Level | Intermediate |
| Time | 5 min |
| Access | Free |
| Content here | Full |
| In courses | none (skill tree only) |
| Skills | File Copying, File Moving and Renaming |
| Lab page | [https://labex.io/labs/linux-preserve-the-template-664885](https://labex.io/labs/linux-preserve-the-template-664885) |

> Copy a review template into the active review folder while keeping the original template available for later use.

## Steps

1. Introduction
2. Copy the Review Template *(checked)*
3. Summary

---

## 1. Introduction

A review team keeps reusable templates in a template library. For today's review, the team needs a working copy in the active review folder, but the original template must remain in the library for future reviews.

Your task is to create the working copy in the active review folder. The important boundary is simple: prepare the review folder without consuming or changing the source template.

## 2. Copy the Review Template

You are preparing the active review folder. The reviewer needs a working checklist there, but the reusable template must stay in the template library.

### Current Situation

New terminals start in `/home/labex/project`, which is the working area for this challenge.

Templates are in `template-library`, and the active review folder is `review-area/incoming-evidence`.

### Scope

Only these paths are in scope:

- `template-library`
- `review-area/incoming-evidence`

Do not move, rename, edit, or delete files from the template library.

### Your Goal

Prepare a working checklist in the active review folder while preserving the reusable source template.

When you are finished, the working copy must exist at this exact path:

```text
/home/labex/project/review-area/incoming-evidence/review-checklist.txt
```

The source template must still exist at `template-library/review-checklist.txt`, and both files must have the same content.

### Acceptance Criteria

- `review-area/incoming-evidence/review-checklist.txt` exists as a regular file.
- `template-library/review-checklist.txt` still exists as a regular file.
- The working copy has the same content as the original template.

### Hints

<details>
<summary>How do I identify the source and destination?</summary>

Use the source template path and destination folder shown in the step, then inspect both locations before copying.

</details>

<details>
<summary>Should I move or copy the template?</summary>

The original template must remain available in the template library, so use an operation that leaves the source in place.

</details>

*This step is checked by the lab.*

## 3. Summary

You copied a reusable template into the active review folder while preserving the original source template for future work.

