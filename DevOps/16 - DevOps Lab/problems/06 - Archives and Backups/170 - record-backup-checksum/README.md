# Record a Checksum for a Backup

**Topic:** Archives and Backups · **Level 2** (Medium) · **Problem #170** · Full Access

Source: https://algorithmxlr8.io/solve-devops/record-backup-checksum

## Task

Create `~/backups/db.tar.gz.sha256` holding the SHA-256 checksum of `~/backups/db.tar.gz` in the standard `sha256sum` format, so that running `sha256sum -c db.tar.gz.sha256` inside `~/backups` succeeds.

## Checks

Your answer passes when all of these are true:

- [ ] `sha256sum -c` passes inside `backups`

## Hints

<details><summary>Hint 1</summary>

Run `sha256sum` from inside `backups` so the file name in the checksum file has no directory part.

</details>


## Starting files

Home folder on the site: `/tmp/home`

📁 `backups` · mode `755`
📄 `backups/db.tar.gz` · mode `644` · 1073 bytes

## Notes on the starting files

- backups/db.tar.gz: rebuilt from verified db/dump.sql

## Try it

```bash
./lab.sh start record-backup-checksum
```
