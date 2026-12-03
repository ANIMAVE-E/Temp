# Find TODOs but Skip Vendor Code

**Topic:** Viewing and Searching Files · **Level 3** (Hard) · **Problem #52** · Full Access

Source: https://algorithmxlr8.io/solve-devops/todos-skipping-vendor-dirs

## Task

List every file under `~/webapp` that contains `TODO`, but ignore anything inside `node_modules` and `.git` directories. Write the paths relative to your home directory (for example `webapp/src/app.js`), sorted, to `~/todos.txt`.

## Checks

Your answer passes when all of these are true:

- [ ] `todos.txt` lists the 3 project files, sorted

## Hints

<details><summary>Hint 1</summary>

`grep -r` has an `--exclude-dir` option that you can pass more than once.

</details>


## Starting files

Home folder on the site: `/tmp/home`

📁 `webapp` · mode `755`
📁 `webapp/scripts` · mode `755`
📄 `webapp/scripts/deploy.sh` · mode `644` · 25 bytes
📁 `webapp/node_modules` · mode `755`
📁 `webapp/node_modules/lodash` · mode `755`
📄 `webapp/node_modules/lodash/index.js` · mode `644` · 18 bytes
📁 `webapp/node_modules/express` · mode `755`
📄 `webapp/node_modules/express/router.js` · mode `644` · 22 bytes
📄 `webapp/README.md` · mode `644` · 15 bytes
📁 `webapp/.git` · mode `755`
📁 `webapp/.git/hooks` · mode `755`
📄 `webapp/.git/hooks/pre-commit` · mode `644` · 23 bytes
📁 `webapp/src` · mode `755`
📄 `webapp/src/app.js` · mode `644` · 27 bytes
📁 `webapp/src/routes` · mode `755`
📄 `webapp/src/routes/cart.js` · mode `644` · 27 bytes
📄 `webapp/src/routes/orders.js` · mode `644` · 18 bytes

## Try it

```bash
./lab.sh start todos-skipping-vendor-dirs
```
