# Sort the Review Queue

| | |
|---|---|
| Type | Challenge |
| Level | Intermediate |
| Time | 5 min |
| Access | Free |
| Content here | Full |
| In courses | none (skill tree only) |
| Skills | Text Sorting, Output Redirection |
| Lab page | [https://labex.io/labs/linux-sort-the-review-queue-664906](https://labex.io/labs/linux-sort-the-review-queue-664906) |

> Sort a submitted hostname queue into a stable review file while keeping the original queue intact.

## Steps

1. Introduction
2. Sort the Host Review Queue *(checked)*
3. Summary

---

## 1. Introduction

A host review queue was submitted in the order people typed entries. The next duplicate review works better when the hostnames are in a stable sorted order.

Your task is to inspect the submitted hostname list and create a sorted review file. Keep the submitted queue intact because it is still the source record for the handoff.

## 2. Sort the Host Review Queue

You are preparing a hostname queue for duplicate review. The submitted list should remain as the source record, and the sorted list should be created as a separate review artifact.

### Current Situation

New terminals start in `/home/labex/project`, which is the working area for this challenge.

The submitted hostnames are in `host-review/submitted-hostnames.txt`, and the sorted review artifact should be created as `host-review/sorted-hostnames.txt`.

### Scope

Only these paths are in scope:

- `host-review/submitted-hostnames.txt`
- `host-review/sorted-hostnames.txt`

Do not move, rename, or edit `submitted-hostnames.txt`.

### Your Goal

Provide the duplicate review workflow with a sorted hostname artifact while preserving the submitted source queue.

When you are finished, the sorted artifact must exist at this exact path:

```text
/home/labex/project/host-review/sorted-hostnames.txt
```

It must contain the hostnames from `submitted-hostnames.txt` in sorted order. The submitted source file must remain unchanged.

### Acceptance Criteria

- `host-review/sorted-hostnames.txt` exists as a regular file.
- `sorted-hostnames.txt` contains the submitted hostnames in sorted order.
- `host-review/submitted-hostnames.txt` still exists and remains unchanged.

### Hints

<details>
<summary>How do I sort the hostnames?</summary>

Look for the command that sorts lines of text. The input file contains one hostname per line.

</details>

<details>
<summary>How do I create a separate sorted file?</summary>

The `sort` command can write to an output file with its output option. Use that instead of changing the submitted source file.

</details>

*This step is checked by the lab.*

## 3. Summary

You inspected a submitted hostname queue, sorted it into a separate review artifact, and preserved the original submitted file for traceability.

