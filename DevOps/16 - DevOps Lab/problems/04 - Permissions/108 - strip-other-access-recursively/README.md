# Remove All Access for Others

**Topic:** Permissions · **Level 2** (Medium) · **Problem #108** · Full Access

Source: https://algorithmxlr8.io/solve-devops/strip-other-access-recursively

## Task

`~/private-data` and everything inside it must not be accessible to other users at all. Remove every permission for others, recursively. Keep owner and group permissions.

## Checks

Your answer passes when all of these are true:

- [ ] Nothing under `private-data` has any permission for others
- [ ] Directories are `750`
- [ ] Files are `640`

## Hints

<details><summary>Hint 1</summary>

`chmod -R o-rwx DIR` removes read, write and execute for others on everything under DIR.

</details>


## Starting files

Home folder on the site: `/tmp/home`

📁 `private-data` · mode `755`
📁 `private-data/keys` · mode `755`
📄 `private-data/keys/k1` · mode `644` · 2 bytes
📄 `private-data/summary.txt` · mode `644` · 2 bytes
📁 `private-data/exports` · mode `755`
📁 `private-data/exports/2026` · mode `755`
📄 `private-data/exports/2026/a.csv` · mode `644` · 2 bytes

## Try it

```bash
./lab.sh start strip-other-access-recursively
```
