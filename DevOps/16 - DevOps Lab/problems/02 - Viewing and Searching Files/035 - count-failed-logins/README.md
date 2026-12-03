# Count Failed Logins in Any Case

**Topic:** Viewing and Searching Files · **Level 1** (Easy) · **Problem #35** · Full Access

Source: https://algorithmxlr8.io/solve-devops/count-failed-logins

## Task

`~/logs/auth.log` mixes `Failed`, `FAILED` and `failed`. Count every line that contains the word `failed` in any letter case and write just the number to `~/answer.txt`.

## Checks

Your answer passes when all of these are true:

- [ ] `answer.txt` holds the right count

## Hints

<details><summary>Hint 1</summary>

`grep -i` ignores letter case.

</details>


## Starting files

Home folder on the site: `/tmp/home`

📁 `logs` · mode `755`
📄 `logs/auth.log` · mode `644` · 607 bytes

## Try it

```bash
./lab.sh start count-failed-logins
```
