# Close the First Handoff

| | |
|---|---|
| Type | Challenge |
| Level | Intermediate |
| Time | 5 min |
| Access | Free |
| Content here | Full |
| In courses | none (skill tree only) |
| Skills | File Creation, Directory Listing |
| Lab page | [https://labex.io/labs/linux-close-the-first-handoff-664840](https://labex.io/labs/linux-close-the-first-handoff-664840) |

> Inspect a small handoff bundle and create the pickup marker only in the expected closeout folder.

## Steps

1. Introduction
2. Mark the Handoff Complete *(checked)*
3. Summary

---

## 1. Introduction

The first handoff bundle is ready for a teammate to pick up. Before pickup, the closeout folder needs a small marker file that tells the next step the bundle has been checked.

Your task is to create the pickup marker in the correct folder while leaving the prepared bundle untouched. This challenge closes the first stage: use simple inspection and one careful file operation to leave a clear handoff state.

## 2. Mark the Handoff Complete

You are closing the first handoff. The bundle files are already prepared, but the next teammate will not pick them up until the pickup marker appears in the right folder.

### Current Situation

New terminals start in `/home/labex/project`, which is the working area for this challenge.

The bundle is in `first-handoff/bundle`, and the pickup folder is `first-handoff/pickup`.

### Scope

Only these paths are in scope:

- `first-handoff/bundle`
- `first-handoff/pickup`

Do not move, rename, or delete the bundle files.

### Your Goal

Leave the first handoff ready for pickup.

When you are finished, the pickup marker must exist at this exact path:

```text
/home/labex/project/first-handoff/pickup/handoff-complete.txt
```

The prepared bundle files must still remain in `first-handoff/bundle`.

### Acceptance Criteria

- `first-handoff/pickup/handoff-complete.txt` exists as a regular file.
- `first-handoff/bundle/customer-note.txt` still exists as a regular file.
- `first-handoff/bundle/review-checklist.txt` still exists as a regular file.
- `first-handoff/bundle/first-clue.log` still exists as a regular file.

### Hints

<details>
<summary>What should I inspect first?</summary>

Start by listing the bundle and pickup folders so you know what is already there before creating the marker.

</details>

<details>
<summary>What kind of final action is needed?</summary>

The final action only needs a visible marker file to exist in the pickup folder. You do not need to write a report or edit the bundle files.

</details>

*This step is checked by the lab.*

## 3. Summary

You inspected a small handoff bundle and created the final pickup marker without disturbing the bundle files.

