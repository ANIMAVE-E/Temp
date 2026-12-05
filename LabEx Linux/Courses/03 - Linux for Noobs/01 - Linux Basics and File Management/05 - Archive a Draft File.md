# Archive a Draft File

| | |
|---|---|
| Type | Challenge |
| Level | Beginner |
| Time | 10 min |
| Access | Free |
| Content here | Full |
| In courses | Linux for Noobs |
| Skills | File Moving and Renaming |
| Lab page | [https://labex.io/labs/linux-delete-and-move-files-7777](https://labex.io/labs/linux-delete-and-move-files-7777) |

> Move and rename one draft file without changing its content.

## Steps

1. Introduction
2. Archive the Draft *(checked)*
3. Summary

---

## 1. Introduction

A draft note has finished review and now belongs in the archive. Moving it to the archive and giving it its final name is one operation: the content stays the same while its path changes.

This challenge focuses only on the `mv` behavior practiced in the preceding file-operations lab.

## 2. Archive the Draft

### Current Situation

The file `incoming/draft-notes.txt` is ready to be archived. The empty `archive` directory already exists beside `incoming`.

### Scope

- Workspace: `/home/labex/project/file-organization`
- Source: `incoming/draft-notes.txt`
- Destination: `archive/final-notes.txt`
- Keep the file content unchanged.

### Your Goal

Move the draft to `archive/final-notes.txt`.

### Acceptance Criteria

- `archive/final-notes.txt` exists with the original draft content.
- `incoming/draft-notes.txt` no longer exists.

### Hints

<details>
<summary>Can one command move and rename the file?</summary>

Yes. The guided lab showed that `mv` can use a destination path ending in a new filename.

</details>

*This step is checked by the lab.*

## 3. Summary

You applied one focused file operation: `mv` changed a file's location and name while preserving its content.

