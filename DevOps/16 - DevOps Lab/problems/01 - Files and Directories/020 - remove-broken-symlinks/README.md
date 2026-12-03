# Remove Broken Symlinks

**Topic:** Files and Directories · **Level 2** (Medium) · **Problem #20** · Full Access

Source: https://algorithmxlr8.io/solve-devops/remove-broken-symlinks

## Task

`~/links` contains symbolic links. Some of them point to files that were deleted. Remove every broken link in `~/links` and keep the links that still work.

## Checks

Your answer passes when all of these are true:

- [ ] The broken links `gone.conf` and `old.conf` are removed
- [ ] The working links `a.conf` and `b.conf` are still there
- [ ] The target files were not touched

## Hints

<details><summary>Hint 1</summary>

A broken link is a link whose target does not exist. `[ -e link ]` is false for it while `[ -L link ]` is true.

</details>

<details><summary>Hint 2</summary>

GNU `find` can select broken links with `-xtype l`.

</details>


## Starting files

Home folder on the site: `/tmp/home`

📁 `links` · mode `755`
🔗 `links/old.conf` → `../targets/old.conf` · mode `777`
🔗 `links/a.conf` → `../targets/a.conf` · mode `777`
🔗 `links/b.conf` → `../targets/b.conf` · mode `777`
🔗 `links/gone.conf` → `../targets/gone.conf` · mode `777`
📁 `targets` · mode `755`
📄 `targets/a.conf` · mode `644` · 2 bytes
📄 `targets/b.conf` · mode `644` · 2 bytes

## Try it

```bash
./lab.sh start remove-broken-symlinks
```
