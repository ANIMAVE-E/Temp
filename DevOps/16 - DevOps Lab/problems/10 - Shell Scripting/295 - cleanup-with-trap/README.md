# Clean Up with a trap

**Topic:** Shell Scripting · **Level 3** (Hard) · **Problem #295** · Full Access

Source: https://algorithmxlr8.io/solve-devops/cleanup-with-trap

## Task

`~/work.sh` creates a temporary directory, records its path in `~/last-tmp.txt`, then exits with code 3, leaving the directory behind every run. Add a `trap` so the temporary directory is always deleted when the script exits. The exit code must stay 3.

## Checks

Your answer passes when all of these are true:

- [ ] The script still exits with code 3
- [ ] The temporary directory is removed

## Hints

<details><summary>Hint 1</summary>

`trap 'command' EXIT` runs the command whenever the script exits.

</details>

<details><summary>Hint 2</summary>

Set the trap right after the directory is created.

</details>


## Starting files

Home folder on the site: `/tmp/home`

📄 `work.sh` · mode `755` · 94 bytes

## Try it

```bash
./lab.sh start cleanup-with-trap
```
