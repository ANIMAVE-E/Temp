# Find the Backup That Fails Its Checksum

**Topic:** Archives and Backups · **Level 3** (Hard) · **Problem #174** · Full Access

Source: https://algorithmxlr8.io/solve-devops/failed-checksum-backup

## Task

`~/backups/SHA256SUMS` lists checksums for every archive in `~/backups`. One archive was changed after the checksums were recorded. Write the file name of the archive that fails verification to `~/answer.txt`.

## Checks

Your answer passes when all of these are true:

- [ ] `answer.txt` names the archive that fails

## Hints

<details><summary>Hint 1</summary>

`sha256sum -c` prints `OK` or `FAILED` for every file in the list.

</details>


## Starting files

Home folder on the site: `/tmp/home`

📁 `backups` · mode `755`
📄 `backups/wed.tar.gz` · mode `644` · 29 bytes
📄 `backups/SHA256SUMS` · mode `644` · 308 bytes
📄 `backups/tue.tar.gz` · mode `644` · 33 bytes
📄 `backups/mon.tar.gz` · mode `644` · 33 bytes
📄 `backups/thu.tar.gz` · mode `644` · 33 bytes

## Try it

```bash
./lab.sh start failed-checksum-backup
```
