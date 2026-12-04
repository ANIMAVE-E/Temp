# Clean Only Safe Temp Files

| | |
|---|---|
| Type | Challenge |
| Level | Intermediate |
| Time | 30 min |
| Access | Free |
| Content here | Full |
| In courses | none (skill tree only) |
| Skills | File Searching, File Removal |
| Lab page | [https://labex.io/labs/linux-clean-only-safe-temp-files-664835](https://labex.io/labs/linux-clean-only-safe-temp-files-664835) |

> Remove only temporary files inside a safe cleanup boundary while preserving protected files.

## Steps

1. Introduction
2. Clean Only Safe Temp Files *(checked)*
3. Summary

---

## 1. Introduction

Cleanup work is safest when the delete rule has a clear boundary. A file name alone is not enough; the path and pattern both matter.

In this challenge, a workspace has temporary files that are safe to remove and other files with similar names that must stay. Your job is to leave only the approved temporary files removed while preserving everything outside the cleanup boundary.

## 2. Clean Only Safe Temp Files

The cleanup request gives a narrow rule: remove temporary files only inside the approved cleanup boundary. Some protected files outside that boundary also end in `.tmp`, so broad deletion would be unsafe.

### Current Situation

New terminals start in `/home/labex/project`, which is the working area for this challenge.

The approved cleanup boundary is `safe-cleanup/scratch/tmp`.

Some matching files are nested below that boundary.

Some `.tmp` files outside that boundary must remain.

### Scope

- Cleanup boundary: `safe-cleanup/scratch/tmp`
- Protected sibling areas: `safe-cleanup/scratch/active` and `safe-cleanup/scratch/archive`
- Useful commands: `find`, `ls`, `cat`, `rm`

### Your Goal

The safe-cleanup workspace should reflect only the approved cleanup rule.

When you are finished, no `.tmp` files should remain under `safe-cleanup/scratch/tmp`, protected `.tmp` files outside that boundary must still exist, and non-`.tmp` files inside the boundary must still exist.

### Acceptance Criteria

- No `.tmp` files remain under `safe-cleanup/scratch/tmp`.
- Protected `.tmp` files outside the cleanup boundary still exist.
- Non-`.tmp` files inside the cleanup boundary still exist.

### Hints

<details>
<summary>How can I preview the cleanup set?</summary>

Use `find CLEANUP_BOUNDARY -type f -name '*.tmp' -print` before deleting anything.

</details>

<details>
<summary>How can I delete only the matching files?</summary>

After the preview looks right, `find` can run a delete action on the same scoped search.

</details>

*This step is checked by the lab.*

## 3. Summary

You applied a safe cleanup rule with both a path boundary and a filename pattern. The approved temporary files were removed, while protected files with similar names were preserved.

