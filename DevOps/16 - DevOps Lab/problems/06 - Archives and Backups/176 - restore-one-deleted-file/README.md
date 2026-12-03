# Restore One Deleted File

**Topic:** Archives and Backups · **Level 3** (Hard) · **Problem #176** · Full Access

Source: https://algorithmxlr8.io/solve-devops/restore-one-deleted-file

## Task

`~/config/app.yml` was deleted by mistake. Restore it from yesterday's backup `~/backups/config-2026-10-06.tar.gz` (entries look like `config/app.yml`). `~/config/db.yml` was changed today and must keep today's content, so do not extract the whole archive over it.

## Checks

Your answer passes when all of these are true:

- [ ] `config/app.yml` is back with its content
- [ ] `config/db.yml` keeps today's content

## Hints

<details><summary>Hint 1</summary>

Extract only the member you need by naming it.

</details>


## Starting files

Home folder on the site: `/tmp/home`

📁 `config` · mode `755`
📄 `config/db.yml` · mode `644` · 13 bytes
📁 `backups` · mode `755`
📄 `backups/config-2026-10-06.tar.gz` · mode `644` · 194 bytes

## Notes on the starting files

- backups/config-2026-10-06.tar.gz: archive (the site rebuilds it each run, so only its gzip timestamp differs)

## Try it

```bash
./lab.sh start restore-one-deleted-file
```
