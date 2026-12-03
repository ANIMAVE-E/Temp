# Return the Right Exit Code

**Topic:** Shell Scripting · **Level 1** (Easy) · **Problem #273** · Full Access

Source: https://algorithmxlr8.io/solve-devops/exit-code-for-file

## Task

Create `~/is-file.sh PATH` that exits with code `0` when PATH is an existing regular file and with code `1` otherwise. It prints nothing.

## Checks

Your answer passes when all of these are true:

- [ ] `is-file.sh` is executable
- [ ] Exits 0 for a regular file
- [ ] Exits 1 for a directory
- [ ] Exits 1 for a missing path

## Hints

<details><summary>Hint 1</summary>

`[ -f PATH ]` is true for regular files.

</details>

<details><summary>Hint 2</summary>

A script exits with the status of its last command.

</details>


## Starting files

Home folder on the site: `/tmp/home`

📁 `somedir` · mode `755`
📄 `README.txt` · mode `644` · 19 bytes

## Try it

```bash
./lab.sh start exit-code-for-file
```
