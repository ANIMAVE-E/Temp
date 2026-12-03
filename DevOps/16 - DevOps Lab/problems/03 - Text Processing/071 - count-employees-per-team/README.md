# Count Employees per Team

**Topic:** Text Processing · **Level 2** (Medium) · **Problem #71** · Full Access

Source: https://algorithmxlr8.io/solve-devops/count-employees-per-team

## Task

`~/data/employees.csv` has a header line `id,name,team,salary,city` followed by one employee per line.

Write one line per team to `~/team-counts.txt` in the form `<team> <count>`, sorted by team name.

## Checks

Your answer passes when all of these are true:

- [ ] `team-counts.txt` has `team count` lines sorted by team

## Hints

<details><summary>Hint 1</summary>

`sort | uniq -c` counts each value but prints the count first.

</details>

<details><summary>Hint 2</summary>

Swap the columns with `awk '{print $2, $1}'`.

</details>


## Starting files

Home folder on the site: `/tmp/home`

📁 `data` · mode `755`
📄 `data/employees.csv` · mode `644` · 379 bytes

## Try it

```bash
./lab.sh start count-employees-per-team
```
