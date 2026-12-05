# Verify the Restored Files

| | |
|---|---|
| Type | Challenge |
| Level | Intermediate |
| Time | 30 min |
| Access | Free |
| Content here | Full |
| In courses | none (skill tree only) |
| Skills | File Comparison, File Copying |
| Lab page | [https://labex.io/labs/linux-verify-the-restored-files-664917](https://labex.io/labs/linux-verify-the-restored-files-664917) |

> Use a checksum manifest to find and replace one corrupted restored file.

## Steps

1. Introduction
2. Verify the Restored Files *(checked)*
3. Summary

---

## 1. Introduction

After a restore, files can exist but still be wrong. A checksum manifest helps prove that restored files match the expected content.

In this challenge, a restored config set has one corrupted file. Your job is to leave the restored set matching the checksum manifest again.

## 2. Verify the Restored Files

The restored config directory looks complete, but one file does not match the expected checksum. The manifest should be used as evidence before replacing anything.

### Current Situation

New terminals start in `/home/labex/project`, which is the working area for this challenge.

The restored directory is `restore-verify/restored`.

The checksum manifest is `restore-verify/checksums.sha256`.

Known-good replacement files are in `restore-verify/known-good`.

### Scope

- Restored directory: `restore-verify/restored`
- Known-good directory: `restore-verify/known-good`
- Manifest: `restore-verify/checksums.sha256`
- Useful commands: `sha256sum`, `cat`, `cp`, `diff`

### Your Goal

The restored directory should verify cleanly against the checksum manifest.

When you are finished, the files under `restore-verify/restored` must pass `checksums.sha256`, the corrected file must match its known-good copy, and the restored files that already matched must still be present.

### Acceptance Criteria

- The restored directory passes checksum verification against `checksums.sha256`.
- The corrected restored file matches the known-good copy.
- Restored files that already matched were not removed.

### Hints

<details>
<summary>How can I run the checksum manifest against the restored directory?</summary>

Run `sha256sum -c` from the directory whose relative paths match the manifest.

</details>

<details>
<summary>What should I copy?</summary>

Copy only the restored file that fails checksum verification from the matching path under `known-good`.

</details>

*This step is checked by the lab.*

## 3. Summary

You used a checksum manifest to identify a corrupted restored file, replaced only that file from the known-good copy, and confirmed the restored config set verifies cleanly.

