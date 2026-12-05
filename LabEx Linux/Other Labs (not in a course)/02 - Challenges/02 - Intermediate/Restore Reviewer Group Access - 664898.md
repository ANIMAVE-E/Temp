# Restore Reviewer Group Access

| | |
|---|---|
| Type | Challenge |
| Level | Intermediate |
| Time | 10 min |
| Access | Free |
| Content here | Full |
| In courses | none (skill tree only) |
| Skills | File Ownership, Permission Modification, Group Membership |
| Lab page | [https://labex.io/labs/linux-restore-reviewer-group-access-664898](https://labex.io/labs/linux-restore-reviewer-group-access-664898) |

> Fix group permissions so a prepared reviewer account can read a shared review folder without opening it to everyone.

## Steps

1. Introduction
2. Restore Read-Only Reviewer Access *(checked)*
3. Summary

---

## 1. Introduction

A reviewer account has already been added to the correct local group for a shared review folder, but the folder permissions no longer let that group read the review brief. This blocks review work even though the ownership information is already correct.

Your task is to inspect the prepared account and folder, then restore read-only group access for the reviewer. Keep the access narrow: the prepared visitor account should not gain access, and the reviewer should not be able to edit the brief.

## 2. Restore Read-Only Reviewer Access

You are taking over a small access issue. The ownership is already prepared, but the current permissions block the reviewer account from reading the shared review brief.

### Current Situation

New terminals start in `/home/labex/project`, which is the working area for this challenge.

The shared review folder is `shared-review`, and the brief is inside `shared-review/inbox/brief.txt`.

The prepared reviewer account is `reviewer`. The prepared visitor account is `visitor`.

### Scope

Only these items are in scope:

- `shared-review`
- the local account `reviewer`
- the local account `visitor`
- the local group `reviewers`

### Your Goal

Leave the shared review area readable by the prepared reviewer account through the `reviewers` group, while keeping access narrow.

When you are finished, `reviewer` must be able to read `shared-review/inbox/brief.txt`, must not be able to edit it, and `visitor` must still be blocked from the shared review area. The shared review directory tree must remain assigned to group `reviewers`, and the brief content must remain unchanged.

### Acceptance Criteria

- The `reviewer` account can read `shared-review/inbox/brief.txt`.
- The `reviewer` account cannot edit the brief.
- The `visitor` account cannot access the shared review area.
- The shared review folder and brief remain assigned to the `reviewers` group.
- The brief content remains unchanged.

### Hints

<details>
<summary>How can I inspect the reviewer's group?</summary>

Use `id reviewer` to see the account's primary and supplementary groups.

</details>

<details>
<summary>Which permissions matter on directories?</summary>

A group needs execute permission on each directory in the path before it can reach a file inside that path.

</details>

<details>
<summary>How can I test as the reviewer account?</summary>

You can run a single command as another local account with `sudo -u reviewer command`.

</details>

*This step is checked by the lab.*

## 3. Summary

You restored a shared folder's group permissions so a prepared reviewer account could read a brief without granting edit access or opening the folder to unrelated accounts.

