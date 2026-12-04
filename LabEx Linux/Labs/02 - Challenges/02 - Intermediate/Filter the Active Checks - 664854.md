# Filter the Active Checks

| | |
|---|---|
| Type | Challenge |
| Level | Intermediate |
| Time | 5 min |
| Access | Free |
| Content here | Full |
| In courses | none (skill tree only) |
| Skills | Text Pattern Searching, File Copying |
| Lab page | [https://labex.io/labs/linux-filter-the-active-checks-664854](https://labex.io/labs/linux-filter-the-active-checks-664854) |

> Find active monitoring check cards and copy them into a focused review folder.

## Steps

1. Introduction
2. Filter the Active Monitoring Checks *(checked)*
3. Summary

---

## 1. Introduction

A monitoring handoff contains several small check cards. Only the active checks should be copied into the focused review folder for the on-call teammate.

Your task is to copy only the cards marked active into the review folder. Keep the original check cards intact because they remain the complete handoff record.

## 2. Filter the Active Monitoring Checks

You are helping the on-call teammate prepare a focused monitoring review. The complete handoff has several check cards, but only cards marked active should be copied into the active review folder.

### Current Situation

New terminals start in `/home/labex/project`, which is the working area for this challenge.

The source check cards are in `monitoring-review/check-cards`, and the focused review folder is `monitoring-review/active-checks`.

### Scope

Only these paths are in scope:

- `monitoring-review/check-cards`
- `monitoring-review/active-checks`

Do not move, rename, or edit the files in `check-cards`.

### Your Goal

Prepare the focused active-check review folder while preserving the complete source card folder.

When you are finished, `monitoring-review/active-checks` must contain copies of the cards whose status line is `status: active`.

Cards with `status: paused` or `status: disabled` must not be copied into `active-checks`, and the original files must remain in `monitoring-review/check-cards`.

### Acceptance Criteria

- `monitoring-review/active-checks/api-latency.txt` exists as a regular file.
- `monitoring-review/active-checks/disk-space.txt` exists as a regular file.
- `monitoring-review/active-checks/ssl-expiry.txt` exists as a regular file.
- `monitoring-review/active-checks/cache-warmup.txt` does not exist.
- `monitoring-review/active-checks/training-demo.txt` does not exist.
- The copied active cards match their original source files.

### Hints

<details>
<summary>How do I find the active cards?</summary>

Search the check card directory for `status: active`. The search output can show you which files contain that status.

</details>

<details>
<summary>How do I complete the handoff?</summary>

After you identify the matching card names, copy those card files into the active review folder. You do not need to create a new text file for this challenge.

</details>

*This step is checked by the lab.*

## 3. Summary

You searched a folder of monitoring check cards with `grep`, identified the active checks, and copied only those cards into a focused review folder while preserving the original handoff.

