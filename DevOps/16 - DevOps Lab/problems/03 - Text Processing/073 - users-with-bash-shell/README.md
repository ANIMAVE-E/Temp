# Find Users with a Login Shell

**Topic:** Text Processing · **Level 2** (Medium) · **Problem #73** · Full Access

Source: https://algorithmxlr8.io/solve-devops/users-with-bash-shell

## Task

`~/etc/passwd` is a copy of a server's user list. Fields are separated by `:` and the last field is the user's shell. Write the user names (first field) of every user whose shell is exactly `/bin/bash`, in file order, to `~/bash-users.txt`.

## Checks

Your answer passes when all of these are true:

- [ ] `bash-users.txt` lists the bash users in order

## Hints

<details><summary>Hint 1</summary>

`awk -F:` splits on colons, so `$7` is the shell and `$1` is the user name.

</details>


## Starting files

Home folder on the site: `/tmp/home`

📁 `etc` · mode `755`
📄 `etc/passwd` · mode `644` · 334 bytes

## Try it

```bash
./lab.sh start users-with-bash-shell
```
