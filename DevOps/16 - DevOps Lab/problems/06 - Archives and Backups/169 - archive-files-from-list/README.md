# Archive Only the Files in a List

**Topic:** Archives and Backups · **Level 2** (Medium) · **Problem #169** · Full Access

Source: https://algorithmxlr8.io/solve-devops/archive-files-from-list

## Task

`~/files.txt` lists the paths to back up, one per line. Create `~/selected.tar.gz` containing exactly those files and nothing else.

## Checks

Your answer passes when all of these are true:

- [ ] `selected.tar.gz` holds exactly the 3 listed files

## Hints

<details><summary>Hint 1</summary>

`tar -T FILE` reads the names to archive from FILE.

</details>


## Starting files

Home folder on the site: `/tmp/home`

📁 `app` · mode `755`
📄 `app/main.py` · mode `644` · 2 bytes
📁 `app/logs` · mode `755`
📄 `app/logs/app.log` · mode `644` · 2 bytes
📁 `app/conf` · mode `755`
📄 `app/conf/app.yml` · mode `644` · 2 bytes
📄 `app/conf/db.yml` · mode `644` · 2 bytes
📄 `files.txt` · mode `644` · 45 bytes

## Try it

```bash
./lab.sh start archive-files-from-list
```
