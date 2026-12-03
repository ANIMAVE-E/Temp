# Find Config Keys Set Twice

**Topic:** Viewing and Searching Files · **Level 3** (Hard) · **Problem #60** · Full Access

Source: https://algorithmxlr8.io/solve-devops/duplicate-config-keys

## Task

Somebody appended settings to `~/etc/app.conf` during an incident, and now some keys are set more than once (the last one wins). Ignoring comments and blank lines, write every key that is set more than once, sorted, one per line, to `~/dupkeys.txt`.

## Checks

Your answer passes when all of these are true:

- [ ] `dupkeys.txt` lists the duplicated keys, sorted

## Hints

<details><summary>Hint 1</summary>

`cut -d= -f1` keeps the key.

</details>

<details><summary>Hint 2</summary>

`uniq -d` prints only the lines that appear more than once (after sorting).

</details>


## Starting files

Home folder on the site: `/tmp/home`

📁 `etc` · mode `755`
📄 `etc/app.conf` · mode `644` · 157 bytes

## Try it

```bash
./lab.sh start duplicate-config-keys
```
