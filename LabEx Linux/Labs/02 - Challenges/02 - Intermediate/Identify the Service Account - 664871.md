# Identify the Service Account

| | |
|---|---|
| Type | Challenge |
| Level | Intermediate |
| Time | 8 min |
| Access | Free |
| Content here | Full |
| In courses | none (skill tree only) |
| Skills | File Ownership, Text Pattern Searching, File Copying |
| Lab page | [https://labex.io/labs/linux-identify-the-service-account-664871](https://labex.io/labs/linux-identify-the-service-account-664871) |

> Use ownership evidence to identify which local account owns a mock worker state.

## Steps

1. Introduction
2. Identify the Worker Service Account *(checked)*
3. Summary

---

## 1. Introduction

An access review needs to know which local service account owns a mock worker state directory. The worker is represented by state files, so you can identify the account from ownership evidence without inspecting running processes.

Your task is to inspect the prepared account cards and the worker state ownership, then submit the matching account card to the review intake. Do not change users, groups, permissions, or file ownership.

## 2. Identify the Worker Service Account

You are helping with a service account review. The worker state is already prepared, and account cards are available for the possible local service accounts.

### Current Situation

New terminals start in `/home/labex/project`, which is the working area for this challenge.

The worker state directory is `worker-state/image-sync`.

The account cards are in `account-cards`. The review intake is `access-review/service-account`.

### Scope

Only these paths are in scope:

- `worker-state/image-sync`
- `account-cards`
- `access-review/service-account`

### Your Goal

Leave the service account review intake containing only the account card that matches the owner of the worker state directory.

When you are finished, `access-review/service-account` must contain the matching account card, non-matching cards must not be copied there, and the worker state plus original account cards must remain available.

### Acceptance Criteria

- `access-review/service-account` contains the matching account card.
- Non-matching account cards are not copied into the review intake.
- The worker state directory and state file remain available.
- The account cards remain available.

### Hints

<details>
<summary>How do I inspect the owner of a directory?</summary>

Use `ls -ld` on the directory itself. The owner appears after the link count in the long listing.

</details>

<details>
<summary>What should I submit?</summary>

Copy the account card whose filename and `account=` value match the owner of the worker state directory.

</details>

*This step is checked by the lab.*

## 3. Summary

You used ownership evidence to identify a local service account and submitted the matching account card without changing users, groups, permissions, or ownership.

