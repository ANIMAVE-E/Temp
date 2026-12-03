# Keep Only the 3 Newest Backups

**Topic:** Archives and Backups · **Level 3** (Hard) · **Problem #172** · Full Access

Source: https://algorithmxlr8.io/solve-devops/keep-three-newest-backups

## Task

`~/backups` has 6 archives. Delete every archive except the 3 most recently modified ones. Do not rely on the file names, they are not in date order.

## Checks

Your answer passes when all of these are true:

- [ ] The 3 newest backups are kept
- [ ] Only 3 archives are left

## Hints

<details><summary>Hint 1</summary>

`ls -t` sorts by modification time, newest first.

</details>

<details><summary>Hint 2</summary>

`tail -n +4` gives everything from the 4th line on.

</details>


## Starting files

Home folder on the site: `/tmp/home`

📁 `backups` · mode `755`
📄 `backups/gamma.tar.gz` · mode `644` · 0 bytes
📄 `backups/alpha.tar.gz` · mode `644` · 0 bytes
📄 `backups/beta.tar.gz` · mode `644` · 0 bytes
📄 `backups/zeta.tar.gz` · mode `644` · 0 bytes
📄 `backups/omega.tar.gz` · mode `644` · 0 bytes
📄 `backups/mid.tar.gz` · mode `644` · 0 bytes

## Try it

```bash
./lab.sh start keep-three-newest-backups
```
