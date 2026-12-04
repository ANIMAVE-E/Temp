# Close the Access Review

| | |
|---|---|
| Type | Challenge |
| Level | Intermediate |
| Time | 10 min |
| Access | Free |
| Content here | Full |
| In courses | none (skill tree only) |
| Skills | Permission Modification, Permission Modes |
| Lab page | [https://labex.io/labs/linux-close-the-access-review-664837](https://labex.io/labs/linux-close-the-access-review-664837) |

> Remove one unsafe write permission while preserving the approved shared review access.

## Steps

1. Introduction
2. Close the Permission Review *(checked)*
3. Summary

---

## 1. Introduction

An access review is almost ready to close. One closeout note still has an unsafe permission that lets unrelated local accounts write to it, while the shared review summary is already in its approved read-only state for reviewers.

Your task is to remove the unsafe write access from the closeout note and leave the approved shared summary access intact. This is a small closeout fix, not a broad permission reset.

## 2. Close the Permission Review

You are closing a permission review. The review package has one unsafe item to fix, and one shared summary that is already approved.

### Current Situation

The working area is `/home/labex/project`.

The review package is `access-review-close`.

The unsafe item is `access-review-close/inbox/final-note.txt`. The approved shared summary is `access-review-close/shared/summary.txt`.

The prepared reviewer account is `reviewer`. The prepared visitor account is `visitor`.

### Scope

Only these items are in scope:

- `access-review-close`
- the local account `reviewer`
- the local account `visitor`
- the local group `reviewers`

### Your Goal

The access review package should be ready to close:

- `access-review-close/inbox/final-note.txt` is no longer writable by unrelated local accounts.
- `access-review-close/shared/summary.txt` keeps its approved reviewer-readable, reviewer-not-writable state.
- The file contents, users, and group ownership stay unchanged.

### Acceptance Criteria

- `access-review-close/inbox/final-note.txt` is no longer writable by unrelated accounts.
- The `reviewer` account can still read `access-review-close/shared/summary.txt`.
- The `reviewer` account cannot write to the shared summary.
- The `visitor` account cannot read the shared summary.
- The review package files remain assigned to the `reviewers` group.

### Hints

<details>
<summary>Which permission is unsafe here?</summary>

Look at the final permission group in `ls -l` output. That final group applies to unrelated users, often called "others".

</details>

<details>
<summary>How can I remove only that write permission?</summary>

`chmod` can remove write access from only "others" without changing owner or group permissions.

</details>

*This step is checked by the lab.*

## 3. Summary

You closed an access review by removing one unsafe write permission while preserving the approved reviewer read-only access on a shared summary.

