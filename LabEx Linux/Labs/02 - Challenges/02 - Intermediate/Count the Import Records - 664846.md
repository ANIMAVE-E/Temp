# Count the Import Records

| | |
|---|---|
| Type | Challenge |
| Level | Intermediate |
| Time | 5 min |
| Access | Free |
| Content here | Full |
| In courses | none (skill tree only) |
| Skills | Text Counting, File Creation |
| Lab page | [https://labex.io/labs/linux-count-the-import-records-664846](https://labex.io/labs/linux-count-the-import-records-664846) |

> Count the records in a small import file and create the batch-size artifact expected by a checker.

## Steps

1. Introduction
2. Prepare the Batch Size *(checked)*
3. Summary

---

## 1. Introduction

A small import batch is waiting for a downstream checker. Before the checker runs, it needs a `batch-size.txt` artifact that contains the number of import records in the batch.

Your task is to create the checker artifact that contains the record count for the import file. The result is an operational file used by another step, not a written answer for its own sake.

## 2. Prepare the Batch Size

You are preparing a small import batch for a checker. The checker needs a separate file containing the number of records in the import file.

### Current Situation

New terminals start in `/home/labex/project`, which is the working area for this challenge.

The import records are in `import-batch/pending-records.txt`. This file has no header line, so every line is one record.

Prepared size tokens are in `size-tokens`, and the checker input folder is `checker-input`.

### Scope

Only these paths are in scope:

- `import-batch/pending-records.txt`
- `size-tokens`
- `checker-input`

Do not move or edit `pending-records.txt` or the size token files.

### Your Goal

Provide the downstream checker with a `batch-size.txt` artifact that contains the exact record count for `pending-records.txt`.

When you are finished, the checker input file must exist at this exact path:

```text
/home/labex/project/checker-input/batch-size.txt
```

That file should contain only the correct record count. The source import file must remain in `import-batch`.

### Acceptance Criteria

- `checker-input/batch-size.txt` exists as a regular file.
- `batch-size.txt` contains only the correct record count.
- `import-batch/pending-records.txt` still exists as a regular file.

### Hints

<details>
<summary>How do I count records?</summary>

Look for the command that counts lines in a file. This import file has no header line, so every line is a record.

</details>

<details>
<summary>What should the output file contain?</summary>

The checker expects only the number, not the file name or a sentence. Use the matching prepared size token as the source.

</details>

*This step is checked by the lab.*

## 3. Summary

You counted the records in a small import file and created the batch-size artifact expected by a downstream checker while preserving the source file.

