# Unblock the Deploy Script

| | |
|---|---|
| Type | Challenge |
| Level | Intermediate |
| Time | 30 min |
| Access | Free |
| Content here | Full |
| In courses | none (skill tree only) |
| Skills | File Ownership, Permission Modification, Elevated Privileges |
| Lab page | [https://labex.io/labs/linux-unblock-the-deploy-script-664912](https://labex.io/labs/linux-unblock-the-deploy-script-664912) |

> Repair a copied deploy script so the project user can run it and produce the deployment status.

## Steps

1. Introduction
2. Unblock the Deploy Script *(checked)*
3. Summary

---

## 1. Introduction

Small deployment scripts often move between machines through archives, copy jobs, or emergency handoffs. The script content may be correct, but the deployment still fails when ownership or executable permissions no longer match the user expected to run it.

In this challenge, a deploy script should be owned and runnable by the project user. The expected result is a usable preview deploy script and the deployment status file it creates.

## 2. Unblock the Deploy Script

The release handoff is in place, but the preview deploy script cannot be used by the `labex` project user yet. This is a file metadata problem, not a script logic rewrite.

### Current Situation

New terminals start in `/home/labex/project`, which is the working area for this challenge.

The deploy script is `deploy-kit/bin/deploy-preview.sh`. It should be owned by `labex:labex` and executable by its owner, but its current metadata blocks the preview deploy.

A successful deploy creates `deploy-kit/out/deploy-status.txt`.

### Scope

- Script path: `deploy-kit/bin/deploy-preview.sh`
- Expected owner and group: `labex:labex`
- Expected result file: `deploy-kit/out/deploy-status.txt`
- Useful commands: `ls -l`, `stat`, `chmod`, `chown`, `sudo`

### Your Goal

The preview deploy should be unblocked for the `labex` project user.

When you are finished, `deploy-kit/bin/deploy-preview.sh` must be owned by `labex:labex`, executable by the owner, and able to create `deploy-kit/out/deploy-status.txt` with `deploy=ready` and `channel=preview`.

### Acceptance Criteria

- The deploy script is owned by `labex:labex`.
- The deploy script is executable by the `labex` owner.
- `deploy-kit/out/deploy-status.txt` exists.
- The status file contains `deploy=ready` and `channel=preview`.

### Hints

<details>
<summary>How can I inspect file metadata?</summary>

Use `ls -l` for a quick view, or `stat` when you want exact owner, group, and permission details.

</details>

<details>
<summary>What if changing ownership fails?</summary>

Changing ownership in `/home/labex/project` may still require `sudo` when a file is currently owned by another user.

</details>

*This step is checked by the lab.*

## 3. Summary

You inspected a blocked deploy script, repaired its ownership and executable permission, ran it as the project user, and confirmed the preview deployment status.

