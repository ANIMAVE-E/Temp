# Count Distinct Values

**Topic:** Text Processing · **Level 1** (Easy) · **Problem #68** · Full Access

Source: https://algorithmxlr8.io/solve-devops/count-distinct-teams

## Task

`~/data/employees.csv` has a header line `id,name,team,salary,city` followed by one employee per line.

How many different teams are there? Write just the number to `~/answer.txt`.

## Checks

Your answer passes when all of these are true:

- [ ] `answer.txt` holds the number of teams

## Hints

<details><summary>Hint 1</summary>

Pull out the team column, keep each value once, then count the lines.

</details>


## Starting files

Home folder on the site: `/tmp/home`

📁 `data` · mode `755`
📄 `data/employees.csv` · mode `644` · 379 bytes

## Try it

```bash
./lab.sh start count-distinct-teams
```
