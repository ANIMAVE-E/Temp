# Remove the Retired Draft

| | |
|---|---|
| Type | Challenge |
| Level | Intermediate |
| Time | 5 min |
| Access | Free |
| Content here | Full |
| In courses | none (skill tree only) |
| Skills | File Removal, Directory Listing |
| Lab page | [https://labex.io/labs/linux-remove-the-retired-draft-664891](https://labex.io/labs/linux-remove-the-retired-draft-664891) |

> Remove one retired draft from a review folder while keeping the current delivery files in place.

## Steps

1. Introduction
2. Clean the Review Folder *(checked)*
3. Summary

---

## 1. Introduction

A delivery review folder contains current files and one retired draft. Before the next reviewer arrives, the retired draft needs to be removed so it is not confused with the current material.

Your task is to remove only the retired draft while keeping the current review files. This is the first deletion task in the route, so the scope is intentionally small and the file name is explicit.

## 2. Clean the Review Folder

You are cleaning a delivery review folder before the next reviewer arrives. One retired draft should be removed, while the current delivery files must stay available.

### Current Situation

New terminals start in `/home/labex/project`, which is the working area for this challenge.

The review folder is `delivery-review`.

### Scope

Only these paths are in scope:

- `delivery-review`

Do not remove the whole review folder. Do not delete current delivery files.

### Your Goal

Leave the delivery review folder with only the current review files.

When you are finished, this retired draft must no longer exist:

```text
/home/labex/project/delivery-review/old-pricing-draft.txt
```

The current files `current-plan.txt` and `customer-summary.txt` must still remain in `delivery-review`.

### Acceptance Criteria

- `delivery-review/old-pricing-draft.txt` does not exist.
- `delivery-review/current-plan.txt` still exists as a regular file.
- `delivery-review/customer-summary.txt` still exists as a regular file.

### Hints

<details>
<summary>How do I know what to remove?</summary>

Use the retired draft name shown in the step, then inspect the review folder before removing only that file.

</details>

<details>
<summary>How should I keep this safe?</summary>

List the review folder before deleting anything, and remove the single named file instead of using a pattern or deleting the folder.

</details>

*This step is checked by the lab.*

## 3. Summary

You safely removed one retired draft while preserving the current delivery files.

