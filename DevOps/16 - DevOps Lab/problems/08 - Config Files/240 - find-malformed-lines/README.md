# Find Malformed Config Lines

**Topic:** Config Files · **Level 3** (Hard) · **Problem #240** · Full Access

Source: https://algorithmxlr8.io/solve-devops/find-malformed-lines

## Task

`~/config/settings.conf` should only have comments (`#...`), blank lines and `key=value` lines where the key starts with a letter or underscore. Write the line numbers of every other line, one per line, to `~/bad-lines.txt`.

## Checks

Your answer passes when all of these are true:

- [ ] `bad-lines.txt` lists the malformed line numbers

## Hints

<details><summary>Hint 1</summary>

`grep -v` with a pattern for the valid lines leaves only the bad ones. Add `-n` for line numbers.

</details>


## Starting files

Home folder on the site: `/tmp/home`

📁 `config` · mode `755`
📄 `config/settings.conf` · mode `644` · 79 bytes

## Try it

```bash
./lab.sh start find-malformed-lines
```
