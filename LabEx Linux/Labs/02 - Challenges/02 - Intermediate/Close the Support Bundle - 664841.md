# Close the Support Bundle

| | |
|---|---|
| Type | Challenge |
| Level | Intermediate |
| Time | 30 min |
| Access | Free |
| Content here | Full |
| In courses | none (skill tree only) |
| Skills | Archive Operations, Data Compression |
| Lab page | [https://labex.io/labs/linux-close-the-support-bundle-664841](https://labex.io/labs/linux-close-the-support-bundle-664841) |

> Prepare a compressed evidence bundle and checksum for a support handoff.

## Steps

1. Introduction
2. Close the Support Bundle *(checked)*
3. Summary

---

## 1. Introduction

The support evidence is ready, but the handoff should be a compressed bundle with a checksum. This lets the receiver move one file and verify that it did not change.

Your job is to leave the compressed evidence bundle and its SHA256 checksum ready for handoff.

## 2. Close the Support Bundle

The support handoff needs one compressed evidence bundle plus a checksum file. The evidence directory is already prepared; your task is to package and verify it.

### Current Situation

New terminals start in `/home/labex/project`, which is the working area for this challenge.

The prepared files are in `support-close`.

The required evidence files are under `support-close/evidence`.

The final archive should be compressed with gzip.

### Scope

- Evidence directory: `support-close/evidence`
- Required archive: `support-close/output/support-evidence.tar.gz`
- Required checksum: `support-close/output/support-evidence.tar.gz.sha256`
- Tools: `tar`, `gzip`, `sha256sum`

### Your Goal

The support-close output folder should contain a compressed evidence bundle and a matching checksum.

When you are finished, `support-close/output/support-evidence.tar.gz` must be a readable gzip-compressed tar archive containing the required evidence files, and `support-close/output/support-evidence.tar.gz.sha256` must contain a SHA256 hash that matches that compressed archive.

### Acceptance Criteria

- `support-evidence.tar.gz` exists and is readable as a gzip-compressed tar archive.
- The archive contains the three evidence files listed in the scope.
- `support-evidence.tar.gz.sha256` exists and verifies the compressed archive.

### Hints

<details>
<summary>How can I create a gzip-compressed tar archive?</summary>

`tar -czf ARCHIVE.tar.gz ...` creates a gzip-compressed tar archive.

</details>

<details>
<summary>How can I verify the checksum file?</summary>

Run `sha256sum -c CHECKSUM_FILE` from the directory that contains the file named inside the checksum file.

</details>

*This step is checked by the lab.*

## 3. Summary

You prepared a compressed evidence bundle, inspected its contents, generated a SHA256 checksum file, and verified the checksum. This closes the support-bundle handoff with practical files the receiver can use.

