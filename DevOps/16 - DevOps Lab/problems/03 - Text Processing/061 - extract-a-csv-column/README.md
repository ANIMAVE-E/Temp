# Extract a Column from a CSV

**Topic:** Text Processing · **Level 1** (Easy) · **Problem #61** · Full Access

Source: https://algorithmxlr8.io/solve-devops/extract-a-csv-column

## Task

`~/data/employees.csv` has a header line `id,name,team,salary,city` followed by one employee per line.

Save the `name` column, without the header, one name per line, to `~/names.txt`.

## Checks

Your answer passes when all of these are true:

- [ ] `names.txt` has every name, in file order

## Hints

<details><summary>Hint 1</summary>

`cut -d, -f2` prints the second comma-separated field.

</details>

<details><summary>Hint 2</summary>

`tail -n +2` skips the header line.

</details>


## Starting files

Home folder on the site: `/tmp/home`

📁 `data` · mode `755`
📄 `data/employees.csv` · mode `644` · 379 bytes

## Try it

```bash
./lab.sh start extract-a-csv-column
```
