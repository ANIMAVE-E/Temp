# Lock Down a Private Directory

**Topic:** Permissions · **Level 1** (Easy) · **Problem #93** · Full Access

Source: https://algorithmxlr8.io/solve-devops/lock-private-directory

## Task

`~/private` holds personal notes. Make the directory accessible only to you: you can list, enter and change it, and nobody else can do anything (mode `700`).

## Checks

Your answer passes when all of these are true:

- [ ] `private` has mode `700`

## Hints

<details><summary>Hint 1</summary>

For a directory, execute means permission to enter it.

</details>


## Starting files

Home folder on the site: `/tmp/home`

📁 `private` · mode `755`
📄 `private/notes.txt` · mode `644` · 25 bytes

## Try it

```bash
./lab.sh start lock-private-directory
```
