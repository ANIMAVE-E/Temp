# Top 3 Highest Paid Employees

**Topic:** Text Processing · **Level 3** (Hard) · **Problem #81** · Full Access

Source: https://algorithmxlr8.io/solve-devops/top-three-earners

## Task

`~/data/employees.csv` has a header line `id,name,team,salary,city` followed by one employee per line.

Write the names of the 3 highest paid employees to `~/top3.txt`, highest salary first, one per line.

## Checks

Your answer passes when all of these are true:

- [ ] `top3.txt` has the 3 highest paid names in order

## Hints

<details><summary>Hint 1</summary>

`sort -t, -k4,4nr` sorts by the 4th comma-separated field, numerically, in reverse.

</details>


## Starting files

Home folder on the site: `/tmp/home`

📁 `data` · mode `755`
📄 `data/employees.csv` · mode `644` · 379 bytes

## Try it

```bash
./lab.sh start top-three-earners
```
