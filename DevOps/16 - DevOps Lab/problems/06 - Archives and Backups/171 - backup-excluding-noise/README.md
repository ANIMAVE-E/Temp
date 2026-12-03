# Back Up Without Logs and Dependencies

**Topic:** Archives and Backups · **Level 3** (Hard) · **Problem #171** · Full Access

Source: https://algorithmxlr8.io/solve-devops/backup-excluding-noise

## Task

Create `~/backup.tar.gz` of `~/project`, but leave out the `project/logs` directory and every `node_modules` directory at any depth.

## Checks

Your answer passes when all of these are true:

- [ ] `backup.tar.gz` contains the source files
- [ ] It contains no `node_modules`
- [ ] It contains no `project/logs`

## Hints

<details><summary>Hint 1</summary>

`tar --exclude=PATTERN` skips matching paths. You can pass it more than once.

</details>


## Starting files

Home folder on the site: `/tmp/home`

📁 `project` · mode `755`
📄 `project/package.json` · mode `644` · 2 bytes
📁 `project/node_modules` · mode `755`
📁 `project/node_modules/lodash` · mode `755`
📄 `project/node_modules/lodash/index.js` · mode `644` · 2 bytes
📁 `project/src` · mode `755`
📄 `project/src/index.js` · mode `644` · 2 bytes
📁 `project/logs` · mode `755`
📄 `project/logs/app.log` · mode `644` · 2 bytes
📁 `project/packages` · mode `755`
📁 `project/packages/ui` · mode `755`
📁 `project/packages/ui/node_modules` · mode `755`
📁 `project/packages/ui/node_modules/react` · mode `755`
📄 `project/packages/ui/node_modules/react/index.js` · mode `644` · 2 bytes
📁 `project/packages/ui/src` · mode `755`
📄 `project/packages/ui/src/button.js` · mode `644` · 2 bytes

## Try it

```bash
./lab.sh start backup-excluding-noise
```
