# Count the Directories in a PATH

**Topic:** Environment and Shell Config · **Level 1** (Easy) · **Problem #246** · Full Access

Source: https://algorithmxlr8.io/solve-devops/count-path-entries

## Task

`~/path.txt` holds a `PATH` value copied from a server, with directories separated by `:`. How many directories does it list? Write just the number to `~/answer.txt`.

## Checks

Your answer passes when all of these are true:

- [ ] `answer.txt` holds the number of entries

## Hints

<details><summary>Hint 1</summary>

Turn every `:` into a newline, then count lines.

</details>


## Starting files

Home folder on the site: `/tmp/home`

📄 `path.txt` · mode `644` · 76 bytes

## Try it

```bash
./lab.sh start count-path-entries
```
