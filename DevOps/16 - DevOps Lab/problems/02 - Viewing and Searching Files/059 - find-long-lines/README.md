# Find Lines Longer Than 80 Characters

**Topic:** Viewing and Searching Files · **Level 3** (Hard) · **Problem #59** · Full Access

Source: https://algorithmxlr8.io/solve-devops/find-long-lines

## Task

The style checker rejects lines longer than 80 characters. Write the line number of every line in `~/src/server.py` that is longer than 80 characters, one number per line, to `~/long.txt`.

## Checks

Your answer passes when all of these are true:

- [ ] `long.txt` lists the long line numbers

## Hints

<details><summary>Hint 1</summary>

In `awk`, `length` is the length of the current line and `NR` is its line number.

</details>


## Starting files

Home folder on the site: `/tmp/home`

📁 `src` · mode `755`
📄 `src/server.py` · mode `644` · 711 bytes

## Try it

```bash
./lab.sh start find-long-lines
```
