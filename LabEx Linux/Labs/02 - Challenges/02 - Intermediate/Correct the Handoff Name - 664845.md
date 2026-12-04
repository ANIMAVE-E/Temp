# Correct the Handoff Name

| | |
|---|---|
| Type | Challenge |
| Level | Intermediate |
| Time | 5 min |
| Access | Free |
| Content here | Full |
| In courses | none (skill tree only) |
| Skills | File Moving and Renaming, Directory Listing |
| Lab page | [https://labex.io/labs/linux-correct-the-handoff-name-664845](https://labex.io/labs/linux-correct-the-handoff-name-664845) |

> Rename a misnamed handoff file so a simple pickup check can find it without disturbing the other outbox files.

## Steps

1. Introduction
2. Rename the Handoff Summary *(checked)*
3. Summary

---

## 1. Introduction

A handoff outbox is almost ready for pickup, but the automated pickup check looks for one exact file name. The summary file is present, but it still has a draft name that the pickup check will not recognize.

Your task is to correct the summary file name without disturbing the other outbox files. The work is small, but it mirrors a real operational problem: a correct file with the wrong name can still block the next step.

## 2. Rename the Handoff Summary

You are preparing a handoff outbox for pickup. The contents are ready, but one file still has a draft name and the pickup check expects the final name.

### Current Situation

New terminals start in `/home/labex/project`, which is the working area for this challenge.

The outbox files are in `handoff-outbox`.

### Scope

Only these paths are in scope:

- `handoff-outbox`

Do not rename or remove `manifest.txt` or `shipping-note.txt`.

### Your Goal

Make the handoff summary available under the exact file name expected by the pickup check.

When you are finished, the renamed summary must exist at this exact path:

```text
/home/labex/project/handoff-outbox/handoff-summary.txt
```

The old draft name `handoff-outbox/handoff-summary-draft.txt` should no longer exist. The other outbox files must remain in place.

### Acceptance Criteria

- `handoff-outbox/handoff-summary.txt` exists as a regular file.
- `handoff-outbox/handoff-summary-draft.txt` does not exist.
- `handoff-outbox/manifest.txt` still exists as a regular file.
- `handoff-outbox/shipping-note.txt` still exists as a regular file.

### Hints

<details>
<summary>How do I find the expected final name?</summary>

Use the expected pickup name in the acceptance criteria, then inspect the outbox to find the draft file to rename.

</details>

<details>
<summary>What kind of change is needed?</summary>

The file already exists with a draft name. You need to change its name in the same folder, not create a new report.

</details>

*This step is checked by the lab.*

## 3. Summary

You inspected a handoff outbox, identified a draft file name, and renamed it to the exact pickup name while preserving the surrounding handoff files.

