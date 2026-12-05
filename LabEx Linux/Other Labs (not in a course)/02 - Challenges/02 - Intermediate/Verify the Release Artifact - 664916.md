# Verify the Release Artifact

| | |
|---|---|
| Type | Challenge |
| Level | Intermediate |
| Time | 30 min |
| Access | Free |
| Content here | Full |
| In courses | none (skill tree only) |
| Skills | File Comparison, File Copying |
| Lab page | [https://labex.io/labs/linux-verify-the-release-artifact-664916](https://labex.io/labs/linux-verify-the-release-artifact-664916) |

> Verify a downloaded release artifact against its published SHA256 checksum before approval.

## Steps

1. Introduction
2. Verify the Release Artifact *(checked)*
3. Summary

---

## 1. Introduction

A release artifact has already been downloaded, but it should not be approved until its checksum matches the published SHA256 file. This protects the next step from using a corrupted or wrong artifact.

Your job is to leave the approved handoff folder with an artifact that matches the published checksum.

## 2. Verify the Release Artifact

The artifact file is present, but the release gate only accepts it after checksum verification. Treat the checksum as the source of truth before placing anything into the approved folder.

### Current Situation

New terminals start in `/home/labex/project`, which is the working area for this challenge.

The downloaded artifact and its `.sha256` file are in `release-download/`.

The approved handoff folder already exists.

### Scope

- Artifact: `release-download/release-package.txt`
- Checksum file: `release-download/release-package.sha256`
- Approved artifact path: `release-approved/release-package.txt`
- Tool: `sha256sum`

### Your Goal

The approved handoff folder should contain the verified release artifact.

When you are finished, `release-approved/release-package.txt` must exist, match the downloaded artifact, and have the SHA256 hash published in `release-download/release-package.sha256`.

### Acceptance Criteria

- The approved artifact file exists at the requested path.
- The approved artifact content matches the downloaded artifact.
- The approved artifact's SHA256 hash matches the published checksum.

### Hints

<details>
<summary>How does sha256sum check a file?</summary>

Run `sha256sum -c CHECKSUM_FILE` from the directory that contains the file named inside the checksum file.

</details>

<details>
<summary>What should be approved?</summary>

Approve the artifact file itself after the checksum passes. Do not create a written report as the final deliverable.

</details>

*This step is checked by the lab.*

## 3. Summary

You verified a downloaded release artifact with `sha256sum` and moved the verified file into an approved handoff folder. This is a basic release-safety habit before any later step trusts a downloaded artifact.

