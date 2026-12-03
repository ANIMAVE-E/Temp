# Find What Changed Between Two Configs

**Topic:** Viewing and Searching Files · **Level 3** (Hard) · **Problem #57** · Full Access

Source: https://algorithmxlr8.io/solve-devops/diff-two-configs

## Task

`~/etc/old.conf` and `~/etc/new.conf` are two versions of the same config. Write the lines that are only in `new.conf` to `~/added.txt` and the lines that are only in `old.conf` to `~/removed.txt`. Sort both files alphabetically.

## Checks

Your answer passes when all of these are true:

- [ ] `added.txt` has the new lines, sorted
- [ ] `removed.txt` has the removed lines, sorted

## Hints

<details><summary>Hint 1</summary>

`comm` compares two sorted files and prints three columns: only in the first, only in the second, in both.

</details>

<details><summary>Hint 2</summary>

`comm -13` keeps only the second column.

</details>


## Starting files

Home folder on the site: `/tmp/home`

📁 `etc` · mode `755`
📄 `etc/new.conf` · mode `644` · 82 bytes
📄 `etc/old.conf` · mode `644` · 71 bytes

## Try it

```bash
./lab.sh start diff-two-configs
```
