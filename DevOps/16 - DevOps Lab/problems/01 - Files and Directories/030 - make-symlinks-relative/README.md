# Make Absolute Symlinks Relative

**Topic:** Files and Directories · **Level 3** (Hard) · **Problem #30** · Full Access

Source: https://algorithmxlr8.io/solve-devops/make-symlinks-relative

## Task

The links in `~/deploy` point to absolute paths under your home directory, so they break when the home directory moves. Replace each link in `~/deploy` with a relative link to the same file (for example `../shared/app.conf`). Every link must still open the same file.

## Checks

Your answer passes when all of these are true:

- [ ] No link in `deploy` uses an absolute path
- [ ] `deploy/app.conf` still opens `shared/app.conf`
- [ ] `deploy/db.conf` still opens `shared/db.conf`
- [ ] `deploy/cache.conf` still opens `shared/cache.conf`

## Hints

<details><summary>Hint 1</summary>

`readlink LINK` prints where a link points.

</details>

<details><summary>Hint 2</summary>

A relative link is resolved from the directory that contains the link.

</details>


## Starting files

Home folder on the site: `/tmp/home`

📁 `deploy` · mode `755`
🔗 `deploy/db.conf` → `/tmp/home/shared/db.conf` · mode `777`
🔗 `deploy/app.conf` → `/tmp/home/shared/app.conf` · mode `777`
🔗 `deploy/cache.conf` → `/tmp/home/shared/cache.conf` · mode `777`
📁 `shared` · mode `755`
📄 `shared/db.conf` · mode `644` · 8 bytes
📄 `shared/app.conf` · mode `644` · 9 bytes
📄 `shared/cache.conf` · mode `644` · 11 bytes

## Try it

```bash
./lab.sh start make-symlinks-relative
```
