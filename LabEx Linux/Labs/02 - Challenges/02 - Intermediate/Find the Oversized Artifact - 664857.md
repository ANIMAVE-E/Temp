# Find the Oversized Artifact

| | |
|---|---|
| Type | Challenge |
| Level | Intermediate |
| Time | 30 min |
| Access | Free |
| Content here | Full |
| In courses | none (skill tree only) |
| Skills | File Searching, File Metadata, File Moving and Renaming |
| Lab page | [https://labex.io/labs/linux-find-the-oversized-artifact-664857](https://labex.io/labs/linux-find-the-oversized-artifact-664857) |

> Find a release artifact over the size limit and move it into the hold area.

## Steps

1. Introduction
2. Find the Oversized Artifact *(checked)*
3. Summary

---

## 1. Introduction

Release handoffs often have size limits. When one artifact is too large, it should be held for review instead of being shipped with the normal release set.

In this challenge, a release staging area contains several artifacts. Your job is to leave only the oversized artifact in the hold area while normal artifacts remain staged.

## 2. Find the Oversized Artifact

The release staging area is almost ready, but the size policy says any artifact larger than 1M must be held for review. The normal artifacts should stay in staging.

### Current Situation

New terminals start in `/home/labex/project`, which is the working area for this challenge.

The staging directory is `artifact-review/release-staging`.

The hold directory is `artifact-review/oversize-hold`.

One artifact is larger than the policy allows.

### Scope

- Staging directory: `artifact-review/release-staging`
- Hold directory: `artifact-review/oversize-hold`
- Size threshold: larger than `1M`
- Useful commands: `find`, `ls`, `du`, `mv`

### Your Goal

The artifact review should hold only the file that is larger than `1M`.

When you are finished, the oversized artifact must be in `artifact-review/oversize-hold`, it must no longer be under `release-staging`, and all normal-size release artifacts must remain under `release-staging`.

### Acceptance Criteria

- The oversized artifact is in `artifact-review/oversize-hold`.
- The oversized artifact is no longer under `release-staging`.
- Normal release artifacts remain under `release-staging`.
- The hold directory does not contain normal-size artifacts.

### Hints

<details>
<summary>How can I search by file size?</summary>

Use `find STAGING_DIR -type f -size +1M -print` to show files larger than 1M.

</details>

<details>
<summary>Should I delete the oversized artifact?</summary>

No. Move it to the hold directory so someone can review it later.

</details>

*This step is checked by the lab.*

## 3. Summary

You used file size evidence to find the oversized release artifact, moved it into the hold area, and left the normal release artifacts staged for handoff.

