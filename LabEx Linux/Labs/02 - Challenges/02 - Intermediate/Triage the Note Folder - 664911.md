# Triage the Note Folder

| | |
|---|---|
| Type | Challenge |
| Level | Intermediate |
| Time | 5 min |
| Access | Free |
| Content here | Full |
| In courses | none (skill tree only) |
| Skills | Text Pattern Searching, File Creation |
| Lab page | [https://labex.io/labs/linux-triage-the-note-folder-664911](https://labex.io/labs/linux-triage-the-note-folder-664911) |

> Search a note folder for the production note and create the review flag expected by the triage workflow.

## Steps

1. Introduction
2. Mark the Production Note *(checked)*
3. Summary

---

## 1. Introduction

A support lead asked for the note that mentions the production environment to be marked for review. The notes should stay in place because another teammate will continue reading the full folder later.

Your task is to search the note folder for the production mention and create the matching review flag. The useful result is not a written answer; it is a small marker file that lets the next workflow pick up the right note.

## 2. Mark the Production Note

You are triaging a small note folder. One note mentions the production environment, and the review workflow expects a flag file for that note.

### Current Situation

New terminals start in `/home/labex/project`, which is the working area for this challenge.

Notes are in `triage-notes`, and review flags belong in `review-flags`.

### Scope

Only these paths are in scope:

- `triage-notes`
- `review-flags`

Do not move, rename, or edit the notes.

### Your Goal

Mark the note that mentions the production environment without moving or editing any notes.

When you are finished, the production note must have a flag file at this exact path:

```text
/home/labex/project/review-flags/note-202.txt.flag
```

All notes must still remain in `triage-notes`, and non-production notes should not have flag files.

### Acceptance Criteria

- `review-flags/note-202.txt.flag` exists as a regular file.
- `triage-notes/note-201.txt` still exists as a regular file.
- `triage-notes/note-202.txt` still exists as a regular file.
- `triage-notes/note-203.txt` still exists as a regular file.
- `review-flags/note-201.txt.flag` does not exist.
- `review-flags/note-203.txt.flag` does not exist.

### Hints

<details>
<summary>How do I find the production note?</summary>

Search the note files for the word `production`. The matching file name becomes part of the flag file name.

</details>

<details>
<summary>What should I create?</summary>

Create a file in `review-flags` using the matching note name plus `.flag`; do not move the note itself.

</details>

*This step is checked by the lab.*

## 3. Summary

You searched a folder of short notes for a production environment mention, identified the matching note, and created the review flag expected by the triage workflow.

