# Extract the Access List

| | |
|---|---|
| Type | Challenge |
| Level | Intermediate |
| Time | 5 min |
| Access | Free |
| Content here | Full |
| In courses | none (skill tree only) |
| Skills | Text Field Extraction, File Creation |
| Lab page | [https://labex.io/labs/linux-extract-the-access-list-664851](https://labex.io/labs/linux-extract-the-access-list-664851) |

> Use a colon-separated access export to identify and deliver the reviewer username list.

## Steps

1. Introduction
2. Extract the Reviewer Access List *(checked)*
3. Summary

---

## 1. Introduction

An access review export arrived as colon-separated text. Each line stores several facts about one account, and the reviewer only needs the usernames from the first field.

Your task is to inspect the export, use field extraction to identify the username list, and place the matching prepared list where the reviewer expects it. Keep the original export intact because it remains the audit source.

## 2. Extract the Reviewer Access List

You are preparing a small access review handoff. The raw export contains multiple fields per account, and the reviewer needs a separate file containing only the usernames.

### Current Situation

New terminals start in `/home/labex/project`, which is the working area for this challenge.

The raw access export is `access-review/access-export.txt`. Candidate username list files are available in `access-review/candidate-lists`.

### Scope

Only these paths are in scope:

- `access-review/access-export.txt`
- `access-review/candidate-lists`
- `access-review/reviewer-usernames.txt`

Do not move, rename, or edit `access-export.txt`.

### Your Goal

Provide the reviewer with a username-only handoff file while preserving the original colon-separated export.

When you are finished, the reviewer handoff file must exist at this exact path:

```text
/home/labex/project/access-review/reviewer-usernames.txt
```

It must contain only the first field from each line of `access-export.txt`, one username per line. The original export must remain unchanged.

### Acceptance Criteria

- `access-review/reviewer-usernames.txt` exists as a regular file.
- `reviewer-usernames.txt` contains only the usernames from the first field of the export.
- `access-review/access-export.txt` still exists and remains unchanged.

### Hints

<details>
<summary>How do I read one field from colon-separated text?</summary>

Look for the command that cuts selected fields from each line. The delimiter is the character between fields, and the username is field 1.

</details>

<details>
<summary>How do I complete the handoff without shell redirection?</summary>

Use field extraction to find which candidate list matches the username field. Then copy that candidate list to the reviewer handoff path.

</details>

*This step is checked by the lab.*

## 3. Summary

You inspected colon-separated account data, extracted the first field with `cut`, and delivered the matching username list without changing the original access export.

