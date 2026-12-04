# Build the Filtered Batch

| | |
|---|---|
| Type | Challenge |
| Level | Intermediate |
| Time | 5 min |
| Access | Free |
| Content here | Full |
| In courses | none (skill tree only) |
| Skills | Text Pattern Searching, File Copying |
| Lab page | [https://labex.io/labs/linux-build-the-filtered-batch-664826](https://labex.io/labs/linux-build-the-filtered-batch-664826) |

> Identify the production records in a mixed dispatch export and deliver the matching filtered batch.

## Steps

1. Introduction
2. Build the Production Dispatch Batch *(checked)*
3. Summary

---

## 1. Introduction

A dispatch export contains mixed environment records. The next processor should receive only the production records, and the batch desk has already prepared a few candidate batch files.

Your task is to find the production records in the source export, use the record count to choose the matching prepared batch, and copy that batch into the processor intake path. Keep the source export and candidate files intact for traceability.

## 2. Build the Production Dispatch Batch

You are preparing a dispatch batch for the next processor. The source export contains several environments, and only production records should be delivered as the filtered batch.

### Current Situation

New terminals start in `/home/labex/project`, which is the working area for this challenge.

The source export is `dispatch-batch/source/mixed-records.txt`. Prepared candidate batches are in `dispatch-batch/candidate-batches`, and the processor intake folder is `dispatch-batch/processor-intake`.

### Scope

Only these paths are in scope:

- `dispatch-batch/source/mixed-records.txt`
- `dispatch-batch/candidate-batches`
- `dispatch-batch/processor-intake/filtered-batch.txt`

Do not move, rename, or edit the source export or candidate batch files.

### Your Goal

Deliver the production-only dispatch batch to the processor intake folder while preserving the source export and candidate batches.

When you are finished, the filtered batch must exist at this exact path:

```text
/home/labex/project/dispatch-batch/processor-intake/filtered-batch.txt
```

It must contain only the production records from `dispatch-batch/source/mixed-records.txt`. The source export and all candidate batch files must remain in place.

### Acceptance Criteria

- `dispatch-batch/processor-intake/filtered-batch.txt` exists as a regular file.
- `filtered-batch.txt` contains only the production records from the source export.
- `dispatch-batch/source/mixed-records.txt` still exists and remains unchanged.
- The candidate batch files still remain in `dispatch-batch/candidate-batches`.

### Hints

<details>
<summary>How do I identify the target records?</summary>

Search the source export for the `production` environment. The matching lines show the records that belong in the filtered batch.

</details>

<details>
<summary>How do I choose the correct candidate batch?</summary>

Count the matching source records, then count the lines in candidate files. The correct candidate should match both the environment and the count.

</details>

<details>
<summary>How do I complete the processor intake?</summary>

Copy the matching candidate batch to `dispatch-batch/processor-intake/filtered-batch.txt`. This challenge does not require shell redirection.

</details>

*This step is checked by the lab.*

## 3. Summary

You searched a mixed dispatch export with `grep`, used `wc -l` to compare record counts, and delivered the matching production batch without changing the source files.

