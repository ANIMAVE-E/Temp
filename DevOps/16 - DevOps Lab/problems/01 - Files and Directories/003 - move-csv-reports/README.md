# Archive the CSV Reports

**Topic:** Files and Directories · **Level 1** (Easy) · **Problem #3** · Full Access

Source: https://algorithmxlr8.io/solve-devops/move-csv-reports

## Task

`~/reports` holds this quarter's CSV exports and a `summary.txt`. Move every `.csv` file into a new directory `~/reports/archive`. `summary.txt` must stay in `~/reports`.

## Checks

Your answer passes when all of these are true:

- [ ] `reports/archive` is a directory
- [ ] The 3 CSV files are inside `reports/archive`
- [ ] No CSV file is left directly in `reports`
- [ ] `reports/summary.txt` is still in place

## Hints

<details><summary>Hint 1</summary>

The shell expands `reports/*.csv` to every CSV file in that directory.

</details>

<details><summary>Hint 2</summary>

`mv` moves files when the last argument is a directory.

</details>


## Starting files

Home folder on the site: `/tmp/home`

📁 `reports` · mode `755`
📄 `reports/report-feb.csv` · mode `644` · 20 bytes
📄 `reports/report-jan.csv` · mode `644` · 20 bytes
📄 `reports/summary.txt` · mode `644` · 34 bytes
📄 `reports/report-mar.csv` · mode `644` · 20 bytes

## Try it

```bash
./lab.sh start move-csv-reports
```
