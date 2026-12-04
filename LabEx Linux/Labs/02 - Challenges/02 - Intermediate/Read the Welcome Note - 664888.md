# Read the Welcome Note

| | |
|---|---|
| Type | Challenge |
| Level | Intermediate |
| Time | 5 min |
| Access | Free |
| Content here | Full |
| In courses | none (skill tree only) |
| Skills | File Viewing, File Moving and Renaming |
| Lab page | [https://labex.io/labs/linux-read-the-welcome-note-664888](https://labex.io/labs/linux-read-the-welcome-note-664888) |

> Read a short workspace note and move the requested file into the active queue.

## Steps

1. Introduction
2. Activate the Requested File *(checked)*
3. Summary

---

## 1. Introduction

A teammate left a welcome note for a new project workspace. The note names the file that should be activated first, but the files are still sitting in the inbox.

Your task is to read the note, identify the requested file, and move that file into the active queue. This is a small but realistic Linux action: inspect the instruction, choose the right file, and change the workspace state.

## 2. Activate the Requested File

You are taking over a new workspace. The welcome note names the file that should be activated first, and the inbox contains several candidate files.

### Current Situation

New terminals start in `/home/labex/project`, which is the working area for this challenge.

The welcome note is `welcome-note.txt`. It names one inbox file that should become active first.

Candidate files are in `inbox`, and the active queue is `active-queue`.

### Scope

Only these paths are in scope:

- `welcome-note.txt`
- `inbox`
- `active-queue`

Do not move every inbox file. Only activate the file requested by the welcome note.

### Your Goal

Activate the single inbox file named by `welcome-note.txt`.

When you are finished, that requested file must be in `active-queue`, no copy of that same file should remain in `inbox`, and the unrequested inbox files should still be left alone.

### Acceptance Criteria

- The file named by `welcome-note.txt` exists in `active-queue`.
- That same requested file no longer exists in `inbox`.
- Unrequested inbox files remain in the inbox.

### Hints

<details>
<summary>How can I read the note?</summary>

Look for the command that prints a small text file to the terminal.

</details>

<details>
<summary>Should I copy or move the requested file?</summary>

The requested file should become active, so it should end up in `active-queue` rather than staying in `inbox`.

</details>

*This step is checked by the lab.*

## 3. Summary

You read a workspace note, identified the requested file, and moved only that file from the inbox into the active queue.

