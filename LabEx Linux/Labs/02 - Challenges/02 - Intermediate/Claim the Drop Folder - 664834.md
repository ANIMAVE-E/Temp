# Claim the Drop Folder

| | |
|---|---|
| Type | Challenge |
| Level | Intermediate |
| Time | 5 min |
| Access | Free |
| Content here | Full |
| In courses | none (skill tree only) |
| Skills | Directory Navigation, File Creation |
| Lab page | [https://labex.io/labs/linux-claim-the-drop-folder-664834](https://labex.io/labs/linux-claim-the-drop-folder-664834) |

> Confirm the active Linux drop folder and create the expected visible ready file for the next handoff.

## Steps

1. Introduction
2. Claim the Drop Folder *(checked)*
3. Summary

---

## 1. Introduction

You are taking over a small Linux drop folder that another teammate prepared. Before the next bundle is uploaded, the handoff system expects a visible ready file inside the active drop folder.

Your task is to confirm where you are working and create the expected ready file in the correct place. This first challenge is intentionally small: focus on the project directory, the visible folder layout, and the required final file.

## 2. Claim the Drop Folder

You are at the start of a handoff. A teammate has prepared a drop folder under the project workspace, and the next upload tool will only continue after it sees the expected visible ready file.

### Current Situation

New terminals start in `/home/labex/project`. That is the project workspace for this challenge. The `labex` user's home directory is `/home/labex`, but you do not need to leave the project workspace for this task.

A prepared drop folder already exists at:

```text
/home/labex/project/drop-folder/incoming
```

The next upload tool is waiting for one marker file in that existing folder. The file is not there yet.

### Scope

Work only with the prepared drop folder:

- `drop-folder/incoming`

Do not rename this folder, delete it, or create a different drop folder somewhere else.

### Your Goal

Make the prepared incoming drop folder ready for the next handoff by adding the required ready marker.

When you are finished, the existing folder `drop-folder/incoming` must contain a regular file named `ready.flag` at this exact path:

```text
/home/labex/project/drop-folder/incoming/ready.flag
```

The `ready.flag` file does not need any text inside it. It only needs to exist in the correct folder.

### Acceptance Criteria

- `drop-folder/incoming` still exists as a directory.
- `drop-folder/incoming/ready.flag` exists as a regular file.
- A `ready.flag` created in `/home/labex/project`, `/home/labex`, or another folder does not complete this challenge.

### Hints

<details>
<summary>How can I confirm where I am?</summary>

Use `pwd` to print the current working directory.

</details>

<details>
<summary>What kind of final action is needed?</summary>

Use a command such as `touch` when you need to create an empty file. This challenge is about the final file location, not about writing a report.

</details>

*This step is checked by the lab.*

## 3. Summary

You confirmed the active project workspace, inspected a prepared drop folder, and created the visible ready file required by the handoff workflow.

