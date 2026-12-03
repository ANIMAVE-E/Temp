# Find the Line Number of a Setting

**Topic:** Viewing and Searching Files · **Level 1** (Easy) · **Problem #40** · Full Access

Source: https://algorithmxlr8.io/solve-devops/find-setting-line-number

## Task

You need to edit the active `PermitRootLogin` line in `~/etc/sshd_config`. There is also a commented-out example of the same setting. On which line is the active one (the line that starts with `PermitRootLogin`)? Write just the line number to `~/answer.txt`.

## Checks

Your answer passes when all of these are true:

- [ ] `answer.txt` holds the line number

## Hints

<details><summary>Hint 1</summary>

`grep -n` adds line numbers.

</details>

<details><summary>Hint 2</summary>

Anchor the pattern with `^` so the commented line does not match.

</details>


## Starting files

Home folder on the site: `/tmp/home`

📁 `etc` · mode `755`
📄 `etc/sshd_config` · mode `644` · 502 bytes

## Try it

```bash
./lab.sh start find-setting-line-number
```
