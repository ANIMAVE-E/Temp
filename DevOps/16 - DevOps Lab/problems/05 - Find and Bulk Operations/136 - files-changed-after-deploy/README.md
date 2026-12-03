# Find Files Changed After a Deploy

**Topic:** Find and Bulk Operations · **Level 2** (Medium) · **Problem #136** · Full Access

Source: https://algorithmxlr8.io/solve-devops/files-changed-after-deploy

## Task

The deploy left a marker file `~/app/.deployed`. Someone hot-fixed files on the server afterwards. List every regular file under `~/app` that is newer than the marker (not the marker itself), as paths relative to your home, sorted, in `~/changed.txt`.

## Checks

Your answer passes when all of these are true:

- [ ] `changed.txt` lists the 2 hot-fixed files

## Hints

<details><summary>Hint 1</summary>

`find -newer FILE` matches files modified after FILE.

</details>


## Starting files

Home folder on the site: `/tmp/home`

📁 `app` · mode `755`
📄 `app/.deployed` · mode `644` · 0 bytes
📁 `app/src` · mode `755`
📄 `app/src/util.py` · mode `644` · 0 bytes
📄 `app/src/main.py` · mode `644` · 0 bytes
📁 `app/conf` · mode `755`
📄 `app/conf/app.yml` · mode `644` · 0 bytes

## Try it

```bash
./lab.sh start files-changed-after-deploy
```
