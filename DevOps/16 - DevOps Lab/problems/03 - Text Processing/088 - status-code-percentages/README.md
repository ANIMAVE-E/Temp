# Status Code Percentages

**Topic:** Text Processing · **Level 3** (Hard) · **Problem #88** · Full Access

Source: https://algorithmxlr8.io/solve-devops/status-code-percentages

## Task

`~/data/status.txt` has one HTTP status code per line. Write one line per code to `~/percentages.txt` as `<code> <percent>%`, with exactly one decimal place (for example `404 17.5%`), sorted by code.

## Checks

Your answer passes when all of these are true:

- [ ] `percentages.txt` has each code's share with one decimal

## Hints

<details><summary>Hint 1</summary>

Count each code with `sort | uniq -c`.

</details>

<details><summary>Hint 2</summary>

Pass the total into `awk` with `-v`, and use `printf "%.1f%%"` for one decimal and a literal percent sign.

</details>


## Starting files

Home folder on the site: `/tmp/home`

📁 `data` · mode `755`
📄 `data/status.txt` · mode `644` · 160 bytes

## Try it

```bash
./lab.sh start status-code-percentages
```
