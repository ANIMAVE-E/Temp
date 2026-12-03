# Copy a Tree and Keep Its Permissions

**Topic:** Permissions · **Level 3** (Hard) · **Problem #120** · Full Access

Source: https://algorithmxlr8.io/solve-devops/copy-tree-keeping-modes

## Task

Copy `~/deploy` to `~/deploy-copy` so that every file and directory in the copy has exactly the same permissions as the original.

## Checks

Your answer passes when all of these are true:

- [ ] `deploy-copy` exists
- [ ] Every entry has the same mode as in `deploy`
- [ ] The secret file was copied

## Hints

<details><summary>Hint 1</summary>

A plain `cp -r` applies your umask to the copies. `cp -a` or `cp -rp` keeps the original modes.

</details>


## Starting files

Home folder on the site: `/tmp/home`

📁 `deploy` · mode `755`
📁 `deploy/bin` · mode `750`
📄 `deploy/bin/stop` · mode `700` · 2 bytes
📄 `deploy/bin/start` · mode `700` · 2 bytes
📁 `deploy/conf` · mode `755`
📄 `deploy/conf/app.yml` · mode `640` · 2 bytes
📄 `deploy/conf/secret.env` · mode `600` · 2 bytes

## Try it

```bash
./lab.sh start copy-tree-keeping-modes
```
