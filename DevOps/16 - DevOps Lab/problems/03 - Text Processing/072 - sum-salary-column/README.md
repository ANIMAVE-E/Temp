# Total the Salary Column

**Topic:** Text Processing · **Level 2** (Medium) · **Problem #72** · Full Access

Source: https://algorithmxlr8.io/solve-devops/sum-salary-column

## Task

`~/data/employees.csv` has a header line `id,name,team,salary,city` followed by one employee per line.

What is the total of the `salary` column? Write just the number to `~/answer.txt`.

## Checks

Your answer passes when all of these are true:

- [ ] `answer.txt` holds the total

## Hints

<details><summary>Hint 1</summary>

`awk -F,` splits on commas. Add `$4` up in a variable and print it in the `END` block.

</details>

<details><summary>Hint 2</summary>

Skip the header with `NR > 1`.

</details>


## Starting files

Home folder on the site: `/tmp/home`

📁 `data` · mode `755`
📄 `data/employees.csv` · mode `644` · 379 bytes

## Try it

```bash
./lab.sh start sum-salary-column
```
