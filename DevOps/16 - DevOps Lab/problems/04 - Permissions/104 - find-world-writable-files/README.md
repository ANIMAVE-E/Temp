# Find World-Writable Files

**Topic:** Permissions · **Level 2** (Medium) · **Problem #104** · Full Access

Source: https://algorithmxlr8.io/solve-devops/find-world-writable-files

## Task

A security review flags files that anyone can write. List every regular file under `~/app` that is writable by others. Write the paths relative to your home (for example `app/config/db.yml`), sorted, to `~/ww.txt`. Do not change any permissions.

## Checks

Your answer passes when all of these are true:

- [ ] `ww.txt` lists the 3 world-writable files, sorted
- [ ] Permissions were not changed

## Hints

<details><summary>Hint 1</summary>

`find -perm -o+w` matches files where the others-write bit is set, whatever the other bits are.

</details>


## Starting files

Home folder on the site: `/tmp/home`

📁 `app` · mode `755`
📁 `app/bin` · mode `755`
📄 `app/bin/run` · mode `777` · 2 bytes
📄 `app/README.md` · mode `646` · 2 bytes
📁 `app/config` · mode `755`
📄 `app/config/db.yml` · mode `666` · 2 bytes
📄 `app/config/cache.yml` · mode `644` · 2 bytes
📁 `app/public` · mode `755`
📄 `app/public/index.html` · mode `664` · 2 bytes

## Try it

```bash
./lab.sh start find-world-writable-files
```
