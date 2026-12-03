# Create a Date-Based Directory Path

**Topic:** Files and Directories · **Level 1** (Easy) · **Problem #6** · Full Access

Source: https://algorithmxlr8.io/solve-devops/create-dated-directory

## Task

Backups are stored by date. Create the directory `~/backups/2026/10/07` with a single command. None of the directories in that path exist yet.

## Checks

Your answer passes when all of these are true:

- [ ] `backups/2026/10/07` is a directory

## Hints

<details><summary>Hint 1</summary>

Plain `mkdir` fails when the parent directory is missing. One flag fixes that.

</details>


## Starting files

Home folder on the site: `/tmp/home`

📄 `README.txt` · mode `644` · 35 bytes

## Try it

```bash
./lab.sh start create-dated-directory
```
