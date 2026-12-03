# Move Old Reports into an Archive

**Topic:** Find and Bulk Operations · **Level 3** (Hard) · **Problem #144** · Full Access

Source: https://algorithmxlr8.io/solve-devops/archive-old-reports

## Task

Move every file in `~/reports` (not in subdirectories) that was modified more than 30 days ago into `~/reports/archive/` (create it). Newer files stay where they are.

## Checks

Your answer passes when all of these are true:

- [ ] The 3 old reports are in `reports/archive`
- [ ] Recent reports stay in `reports`
- [ ] No old report is left in `reports`

## Hints

<details><summary>Hint 1</summary>

Use `-maxdepth 1` so files already in the archive are not picked up again.

</details>


## Starting files

Home folder on the site: `/tmp/home`

📁 `reports` · mode `755`
📄 `reports/2026-07.csv` · mode `644` · 0 bytes
📄 `reports/2026-08.csv` · mode `644` · 0 bytes
📄 `reports/2026-10.csv` · mode `644` · 0 bytes
📄 `reports/2026-09-01.csv` · mode `644` · 0 bytes
📄 `reports/latest.csv` · mode `644` · 0 bytes

## Try it

```bash
./lab.sh start archive-old-reports
```
