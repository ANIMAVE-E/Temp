# Reset Permissions but Keep Scripts Executable

**Topic:** Permissions · **Level 3** (Hard) · **Problem #115** · Full Access

Source: https://algorithmxlr8.io/solve-devops/permissions-keep-scripts-executable

## Task

Reset `~/release` to sane permissions: every directory `755`, every `.sh` file `755`, and every other file `644`.

## Checks

Your answer passes when all of these are true:

- [ ] Directories are `755`
- [ ] `.sh` files are `755`
- [ ] Other files are `644`

## Hints

<details><summary>Hint 1</summary>

Do the general rule first, then the exception for `.sh` files.

</details>


## Starting files

Home folder on the site: `/tmp/home`

📁 `release` · mode `777`
📁 `release/bin` · mode `777`
📄 `release/bin/start.sh` · mode `777` · 2 bytes
📄 `release/bin/stop.sh` · mode `777` · 2 bytes
📁 `release/docs` · mode `777`
📄 `release/docs/README.md` · mode `777` · 2 bytes
📁 `release/conf` · mode `777`
📄 `release/conf/app.yml` · mode `777` · 2 bytes
📄 `release/install.sh` · mode `777` · 2 bytes

## Try it

```bash
./lab.sh start permissions-keep-scripts-executable
```
