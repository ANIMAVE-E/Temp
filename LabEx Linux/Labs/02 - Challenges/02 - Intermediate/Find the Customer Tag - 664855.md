# Find the Customer Tag

| | |
|---|---|
| Type | Challenge |
| Level | Intermediate |
| Time | 5 min |
| Access | Free |
| Content here | Full |
| In courses | none (skill tree only) |
| Skills | Text Pattern Searching, File Moving and Renaming |
| Lab page | [https://labex.io/labs/linux-find-the-customer-tag-664855](https://labex.io/labs/linux-find-the-customer-tag-664855) |

> Search a short note set for the requested customer tag and move the matching note into the support queue.

## Steps

1. Introduction
2. Route the Tagged Note *(checked)*
3. Summary

---

## 1. Introduction

A support queue needs the note for one specific customer tag. The notes are short, but there are several of them, so opening every file by hand is slow and easy to mix up.

Your task is to route the note that contains the requested customer tag into the support queue. This starts the next stage of the route: using text evidence to decide the next file operation.

## 2. Route the Tagged Note

You are helping the support team route a customer note. The requested customer tag is `Customer: acme-north`, but you need to find which note contains that tag.

### Current Situation

New terminals start in `/home/labex/project`, which is the working area for this challenge.

Customer notes are in `customer-notes`, and the support queue is `support-queue`.

### Scope

Only these paths are in scope:

- `customer-notes`
- `support-queue`

Do not move every note. Only route the note that contains the requested customer tag.

### Your Goal

Place the note that contains `Customer: acme-north` into the support queue.

When you are finished, the matching note must exist in `support-queue`, no copy of that same note should remain in `customer-notes`, and the non-matching notes should still remain in `customer-notes`.

### Acceptance Criteria

- `support-queue/note-102.txt` exists as a regular file and contains `Customer: acme-north`.
- `customer-notes/note-102.txt` does not exist.
- `customer-notes/note-101.txt` still exists as a regular file.
- `customer-notes/note-103.txt` still exists as a regular file.

### Hints

<details>
<summary>How do I search the note files?</summary>

Look for a command that searches text inside files. Use `Customer: acme-north` as the search text.

</details>

<details>
<summary>Should I copy or move the matching note?</summary>

The matching note should be moved into `support-queue`, so it should no longer stay in `customer-notes`.

</details>

*This step is checked by the lab.*

## 3. Summary

You used focused text search to find the note with a requested customer tag, then moved only that matching note into the support queue.

