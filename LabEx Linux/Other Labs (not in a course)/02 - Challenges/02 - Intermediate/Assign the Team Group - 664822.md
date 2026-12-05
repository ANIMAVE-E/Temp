# Assign the Team Group

| | |
|---|---|
| Type | Challenge |
| Level | Intermediate |
| Time | 8 min |
| Access | Free |
| Content here | Full |
| In courses | none (skill tree only) |
| Skills | File Ownership, Elevated Privileges, File Metadata |
| Lab page | [https://labex.io/labs/linux-assign-the-team-group-664822](https://labex.io/labs/linux-assign-the-team-group-664822) |

> Assign a prepared file to the group that owns the review workflow.

## Steps

1. Introduction
2. Assign the Review Workflow Group *(checked)*
3. Summary

---

## 1. Introduction

A review workflow expects one handoff file to belong to the workflow group. The file owner, content, and permission mode are already correct, but the group is not.

Your task is to assign the file to the expected group. Group ownership changes require administrator privileges, so this challenge uses `sudo` with `chgrp`.

## 2. Assign the Review Workflow Group

You are preparing a file for a review workflow. The expected group for that workflow is `reviewops`.

### Current Situation

New terminals start in `/home/labex/project`, which is the working area for this challenge.

The file is `group-handoff/review-summary.txt`.

The expected local group already exists.

### Scope

Only these paths and groups are in scope:

- `group-handoff/review-summary.txt`
- local group `reviewops`
- Preserve the file owner, content, and mode while changing only the group.

### Your Goal

Leave the review summary assigned to the workflow group while preserving its owner, mode, and content.

When you are finished, `group-handoff/review-summary.txt` must still exist, must belong to group `reviewops`, must still be owned by `labex`, must keep mode `640`, and must keep its original content.

### Acceptance Criteria

- `group-handoff/review-summary.txt` still exists as a regular file.
- The file group is `reviewops`.
- The file owner remains unchanged.
- The file mode remains `640`.
- The review summary content is unchanged.

### Hints

<details>
<summary>How do I inspect the current group?</summary>

Use `ls -l` on the file. In the long listing, the owner and group appear next to each other after the link count.

</details>

<details>
<summary>How do I assign a file group?</summary>

Use `chgrp` with the target group and the file path. Because changing group ownership may require administrator privileges, run it with `sudo`.

</details>

*This step is checked by the lab.*

## 3. Summary

You inspected file group ownership, used `sudo chgrp` to assign a handoff file to the expected workflow group, and preserved the owner, mode, and content.

