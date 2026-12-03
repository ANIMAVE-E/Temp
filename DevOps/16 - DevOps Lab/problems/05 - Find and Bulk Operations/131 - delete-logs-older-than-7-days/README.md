# Delete Logs Older Than 7 Days

**Topic:** Find and Bulk Operations · **Level 2** (Medium) · **Problem #131** · Full Access

Source: https://algorithmxlr8.io/solve-devops/delete-logs-older-than-7-days

## Task

Disk is filling up. Delete every `.log` file in `~/logs` that was last modified more than 7 days ago. Keep newer logs, and keep every non-`.log` file no matter how old.

## Checks

Your answer passes when all of these are true:

- [ ] The two old logs are deleted
- [ ] The recent logs are kept
- [ ] `logs/notes.txt` is kept

## Hints

<details><summary>Hint 1</summary>

`find -mtime +7` matches files modified more than 7 full days ago.

</details>


## Starting files

Home folder on the site: `/tmp/home`

📁 `logs` · mode `755`
📄 `logs/app-1005.log` · mode `644` · 0 bytes
📄 `logs/notes.txt` · mode `644` · 0 bytes
📄 `logs/app-1007.log` · mode `644` · 0 bytes
📄 `logs/app-0927.log` · mode `644` · 0 bytes
📄 `logs/app-0907.log` · mode `644` · 0 bytes

## Try it

```bash
./lab.sh start delete-logs-older-than-7-days
```
