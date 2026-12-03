# Remove Execute from a Data File

**Topic:** Permissions · **Level 1** (Easy) · **Problem #95** · Full Access

Source: https://algorithmxlr8.io/solve-devops/remove-execute-from-data

## Task

A CSV export was created with mode `755`, which makes no sense for data. Set `~/data/report.csv` back to the normal mode for a data file: `644`.

## Checks

Your answer passes when all of these are true:

- [ ] `data/report.csv` has mode `644`

## Hints

<details><summary>Hint 1</summary>

`644` means read and write for you, read only for everyone else.

</details>


## Starting files

Home folder on the site: `/tmp/home`

📁 `data` · mode `755`
📄 `data/report.csv` · mode `755` · 14 bytes

## Try it

```bash
./lab.sh start remove-execute-from-data
```
