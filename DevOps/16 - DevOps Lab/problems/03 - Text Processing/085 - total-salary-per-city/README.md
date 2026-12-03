# Total Salary per City

**Topic:** Text Processing · **Level 3** (Hard) · **Problem #85** · Full Access

Source: https://algorithmxlr8.io/solve-devops/total-salary-per-city

## Task

`~/data/employees.csv` has a header line `id,name,team,salary,city` followed by one employee per line.

Write one line per city to `~/city-totals.txt` as `<city> <total salary>`, biggest total first.

## Checks

Your answer passes when all of these are true:

- [ ] `city-totals.txt` has each city's total, biggest first

## Hints

<details><summary>Hint 1</summary>

Group with an `awk` array keyed by city, then sort on the second column numerically in reverse.

</details>


## Starting files

Home folder on the site: `/tmp/home`

📁 `data` · mode `755`
📄 `data/employees.csv` · mode `644` · 379 bytes

## Try it

```bash
./lab.sh start total-salary-per-city
```
