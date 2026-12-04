# Clean the Duplicate Queue

| | |
|---|---|
| Type | Challenge |
| Level | Intermediate |
| Time | 5 min |
| Access | Free |
| Content here | Full |
| In courses | none (skill tree only) |
| Skills | File Comparison, Text Deduplication |
| Lab page | [https://labex.io/labs/linux-clean-the-duplicate-queue-664836](https://labex.io/labs/linux-clean-the-duplicate-queue-664836) |

> Clean adjacent duplicate hostnames from a grouped review queue while preserving the submitted source.

## Steps

1. Introduction
2. Clean the Duplicate Review Queue *(checked)*
3. Summary

---

## 1. Introduction

A host review queue has already been grouped so repeated submissions for the same host are next to each other. The reviewer only needs one copy of each repeated hostname in the clean queue.

Your task is to inspect the grouped queue and create the clean queue file for the reviewer. Keep the grouped submission file intact because it is still the source record for this intake batch.

## 2. Clean the Duplicate Review Queue

You are preparing a grouped hostname queue for review. The queue contains repeated adjacent hostnames from duplicate submissions, and the reviewer needs a separate clean queue with each repeated hostname kept once.

### Current Situation

New terminals start in `/home/labex/project`, which is the working area for this challenge.

The grouped submissions are in `duplicate-review/grouped-submissions.txt`, and the clean queue should be created in the same folder.

### Scope

Only these paths are in scope:

- `duplicate-review/grouped-submissions.txt`
- `duplicate-review/clean-queue.txt`

Do not move, rename, or edit `grouped-submissions.txt`.

### Your Goal

Provide the reviewer with a clean queue file that keeps one copy of each adjacent duplicate hostname while preserving the grouped source file.

When you are finished, the clean queue must exist at this exact path:

```text
/home/labex/project/duplicate-review/clean-queue.txt
```

It must be created from `grouped-submissions.txt`, and `duplicate-review/grouped-submissions.txt` must remain unchanged.

### Acceptance Criteria

- `duplicate-review/clean-queue.txt` exists as a regular file.
- `clean-queue.txt` keeps one copy of each adjacent duplicate hostname from the grouped queue.
- `duplicate-review/grouped-submissions.txt` still exists and remains unchanged.

### Hints

<details>
<summary>What kind of duplicate should I remove?</summary>

The queue has already been grouped. You only need to remove repeated lines that are next to each other.

</details>

<details>
<summary>How do I create the clean queue without changing the source?</summary>

Look for the command that reports unique adjacent lines. It can take an input file and an output file directly, so you do not need shell redirection.

</details>

*This step is checked by the lab.*

## 3. Summary

You inspected a grouped review queue, removed adjacent duplicate hostnames into a separate clean queue file, and preserved the original submissions for traceability.

