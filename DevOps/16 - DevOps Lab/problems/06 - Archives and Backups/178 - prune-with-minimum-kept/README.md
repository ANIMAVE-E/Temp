# Prune Old Backups but Keep at Least 3

**Topic:** Archives and Backups · **Level 3** (Hard) · **Problem #178** · Full Access

Source: https://algorithmxlr8.io/solve-devops/prune-with-minimum-kept

## Task

Retention policy for `~/backups`: delete archives older than 14 days, but always keep the 3 most recent archives even if they are older than 14 days.

## Checks

Your answer passes when all of these are true:

- [ ] The 3 most recent archives are kept
- [ ] The older ones are deleted

## Hints

<details><summary>Hint 1</summary>

Skip the 3 newest with `ls -t | tail -n +4`, then only delete what is also older than 14 days.

</details>


## Starting files

Home folder on the site: `/tmp/home`

📁 `backups` · mode `755`
📄 `backups/b4.tar.gz` · mode `644` · 0 bytes
📄 `backups/b5.tar.gz` · mode `644` · 0 bytes
📄 `backups/b2.tar.gz` · mode `644` · 0 bytes
📄 `backups/b6.tar.gz` · mode `644` · 0 bytes
📄 `backups/b3.tar.gz` · mode `644` · 0 bytes
📄 `backups/b1.tar.gz` · mode `644` · 0 bytes

## Try it

```bash
./lab.sh start prune-with-minimum-kept
```
