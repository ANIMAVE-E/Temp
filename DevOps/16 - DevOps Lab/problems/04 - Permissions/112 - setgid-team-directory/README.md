# Set Up a Team Directory with setgid

**Topic:** Permissions · **Level 3** (Hard) · **Problem #112** · Full Access

Source: https://algorithmxlr8.io/solve-devops/setgid-team-directory

## Task

Create `~/team/project` so files created inside it automatically get the directory's group. Give it read, write and execute for owner and group, read and execute for others, plus the setgid bit: mode `2775`.

## Checks

Your answer passes when all of these are true:

- [ ] `team/project` has mode `2775`

## Hints

<details><summary>Hint 1</summary>

setgid on a directory is the leading `2` in a four-digit mode, or `g+s`.

</details>


## Starting files

Home folder on the site: `/tmp/home`

📄 `README.txt` · mode `644` · 32 bytes

## Try it

```bash
./lab.sh start setgid-team-directory
```
