# Read a File's Permissions

**Topic:** Permissions · **Level 1** (Easy) · **Problem #96** · Full Access

Source: https://algorithmxlr8.io/solve-devops/read-file-permissions

## Task

What are the permissions of `~/bin/backup.sh` in octal (for example `644`)? Write just the three digits to `~/answer.txt`.

## Checks

Your answer passes when all of these are true:

- [ ] `answer.txt` holds the octal mode

## Hints

<details><summary>Hint 1</summary>

`stat -c %a FILE` prints the octal permissions.

</details>

<details><summary>Hint 2</summary>

You can also read `ls -l` and convert `rwx` groups yourself.

</details>


## Starting files

Home folder on the site: `/tmp/home`

📁 `bin` · mode `755`
📄 `bin/backup.sh` · mode `750` · 43 bytes

## Try it

```bash
./lab.sh start read-file-permissions
```
