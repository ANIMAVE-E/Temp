# Unpack the Support Bundle

| | |
|---|---|
| Type | Challenge |
| Level | Intermediate |
| Time | 30 min |
| Access | Free |
| Content here | Full |
| In courses | none (skill tree only) |
| Skills | Archive Operations, Directory Creation, File Copying |
| Lab page | [https://labex.io/labs/linux-unpack-the-support-bundle-664913](https://labex.io/labs/linux-unpack-the-support-bundle-664913) |

> Extract a support bundle and locate the incident note inside it.

## Steps

1. Introduction
2. Unpack the Support Bundle *(checked)*
3. Summary

---

## 1. Introduction

A teammate sent a support bundle as a tar archive. The incident note is inside the bundle, but the triage handoff needs that note copied to a known path.

Your job is to leave the support bundle extracted and the incident note available at the required handoff path.

## 2. Unpack the Support Bundle

The incoming support bundle is already in the project workspace. Your task is to unpack it cleanly and make the incident note easy for the triage step to consume.

### Current Situation

New terminals start in `/home/labex/project`, which is the working area for this challenge.

The prepared files are in `support-unpack`.

The archive contains more than one file, but the incident note is the file needed for this handoff.

### Scope

- Incoming archive: `support-unpack/incoming/support-bundle.tar`
- Extraction folder: `support-unpack/extracted`
- Required handoff file: `support-unpack/handoff/incident-note.txt`
- Tool: `tar`

### Your Goal

The support-unpack workspace should be ready for triage.

When you are finished, the archive must be extracted under `support-unpack/extracted`, and `support-unpack/handoff/incident-note.txt` must contain the incident note from the extracted bundle.

### Acceptance Criteria

- The archive is extracted under `support-unpack/extracted`.
- The incident note is copied to `support-unpack/handoff/incident-note.txt`.
- The copied note contains the expected incident details.

### Hints

<details>
<summary>How can I inspect the archive before extracting?</summary>

`tar -tf ARCHIVE` lists files inside a tar archive.

</details>

<details>
<summary>How can I extract into a specific folder?</summary>

Use `tar -xf ARCHIVE -C DIRECTORY` after making sure the destination directory exists.

</details>

*This step is checked by the lab.*

## 3. Summary

You inspected and extracted a tar support bundle, located the incident note inside it, and copied that note to the required handoff path.

