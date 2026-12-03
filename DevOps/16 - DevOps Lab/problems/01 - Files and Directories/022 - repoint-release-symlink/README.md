# Switch a Release Symlink

**Topic:** Files and Directories · **Level 3** (Hard) · **Problem #22** · Full Access

Source: https://algorithmxlr8.io/solve-devops/repoint-release-symlink

## Task

`~/current` is a symbolic link to `releases/v2`. Version 3 is unpacked in `~/releases/v3`. Repoint `~/current` to `releases/v3`.

Be careful: running `ln -s releases/v3 current` while `current` points to a directory creates a new link inside `releases/v2` instead of replacing `current`. Afterwards `current` must still be a symlink, and nothing new may appear inside `releases/v2`.

## Checks

Your answer passes when all of these are true:

- [ ] `current` is still a symlink
- [ ] `current` leads to `releases/v3`
- [ ] Nothing extra was created inside `releases/v2`

## Hints

<details><summary>Hint 1</summary>

`ln -f` replaces an existing link.

</details>

<details><summary>Hint 2</summary>

`ln -n` treats a link to a directory as a normal file, so it gets replaced instead of followed.

</details>


## Starting files

Home folder on the site: `/tmp/home`

🔗 `current` → `releases/v2` · mode `777`
📁 `releases` · mode `755`
📁 `releases/v2` · mode `755`
📄 `releases/v2/VERSION` · mode `644` · 3 bytes
📁 `releases/v3` · mode `755`
📄 `releases/v3/VERSION` · mode `644` · 3 bytes

## Try it

```bash
./lab.sh start repoint-release-symlink
```
