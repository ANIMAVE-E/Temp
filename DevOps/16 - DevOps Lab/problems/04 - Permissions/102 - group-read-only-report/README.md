# Give the Group Read-Only Access

**Topic:** Permissions · **Level 2** (Medium) · **Problem #102** · Full Access

Source: https://algorithmxlr8.io/solve-devops/group-read-only-report

## Task

Finance needs to read `~/reports/q3.csv`, which is currently `600`. Give the group read access only, keep yours, and give others nothing.

## Checks

Your answer passes when all of these are true:

- [ ] `reports/q3.csv` has mode `640`

## Hints

<details><summary>Hint 1</summary>

Owner read and write is 6, group read is 4, others nothing is 0.

</details>


## Starting files

Home folder on the site: `/tmp/home`

📁 `reports` · mode `755`
📄 `reports/q3.csv` · mode `600` · 27 bytes

## Try it

```bash
./lab.sh start group-read-only-report
```
