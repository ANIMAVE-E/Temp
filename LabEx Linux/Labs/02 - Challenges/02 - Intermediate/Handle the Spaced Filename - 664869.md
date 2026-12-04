# Handle the Spaced Filename

| | |
|---|---|
| Type | Challenge |
| Level | Intermediate |
| Time | 8 min |
| Access | Free |
| Content here | Full |
| In courses | none (skill tree only) |
| Skills | Filesystem Paths, File Copying |
| Lab page | [https://labex.io/labs/linux-handle-the-spaced-filename-664869](https://labex.io/labs/linux-handle-the-spaced-filename-664869) |

> Update a handoff file whose name contains spaces without renaming it.

## Steps

1. Introduction
2. Update the Spaced Status File *(checked)*
3. Summary

---

## 1. Introduction

A vendor handoff includes a status file whose filename contains spaces. Renaming the file would break the handoff, but unquoted commands can treat the filename as separate words.

Your task is to update the existing spaced filename in place. Success means the original filename is still present and the file contains the approved status values shown in the challenge.

## 2. Update the Spaced Status File

You are preparing a vendor handoff. The file already exists, but its name contains a space, so the path must be handled carefully.

### Current Situation

New terminals start in `/home/labex/project`, which is the working area for this challenge.

The status file is `vendor-intake/client status.txt`.

### Scope

Only these paths are in scope:

- `vendor-intake/client status.txt`
- Required values: `client=northwind`, `status=approved`, `contact=ops-team`

### Your Goal

Leave the existing spaced filename in place with the approved status values.

When you are finished, `vendor-intake/client status.txt` must contain exactly:

```text
client=northwind
status=approved
contact=ops-team
```

Do not rename `client status.txt`.

### Acceptance Criteria

- `vendor-intake/client status.txt` still exists with that spaced filename.
- The file contains the required client, status, and contact values.
- The old pending and unset values are gone.

### Hints

<details>
<summary>Why does this filename need special care?</summary>

The shell splits unquoted spaces into separate words. Put the path in quotes, such as `"vendor-intake/client status.txt"`, when you read or update it.

</details>

<details>
<summary>Should I rename the file to avoid the space?</summary>

No. The workflow expects the original spaced filename. Update that file in place.

</details>

*This step is checked by the lab.*

## 3. Summary

You safely handled filenames with spaces by quoting paths, updated the existing handoff file in place, and avoided renaming the file expected by the workflow.

