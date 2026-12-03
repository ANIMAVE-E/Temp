# Translate ls -l Permissions to Octal

**Topic:** Permissions · **Level 3** (Hard) · **Problem #116** · Full Access

Source: https://algorithmxlr8.io/solve-devops/translate-ls-permissions

## Task

`~/ls-output.txt` holds the output of `ls -l` from another server. For each file, write `<file name> <octal mode>` (for example `backup.sh 755`) to `~/octal.txt`, in the same order.

## Checks

Your answer passes when all of these are true:

- [ ] `octal.txt` has the right octal mode for each file

## Hints

<details><summary>Hint 1</summary>

Each group of three letters is one octal digit: r = 4, w = 2, x = 1.

</details>

<details><summary>Hint 2</summary>

`substr(string, start, length)` in `awk` picks out single characters.

</details>


## Starting files

Home folder on the site: `/tmp/home`

📄 `ls-output.txt` · mode `644` · 330 bytes

## Try it

```bash
./lab.sh start translate-ls-permissions
```
