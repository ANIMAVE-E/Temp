# Total Size of All Logs

**Topic:** Find and Bulk Operations · **Level 2** (Medium) · **Problem #137** · Full Access

Source: https://algorithmxlr8.io/solve-devops/total-size-of-logs

## Task

How many bytes do all `.log` files under `~/var` take together (their file sizes, not disk blocks)? Write just the number to `~/answer.txt`.

## Checks

Your answer passes when all of these are true:

- [ ] `answer.txt` holds the total size in bytes

## Hints

<details><summary>Hint 1</summary>

`find -printf '%s\n'` prints each file's size in bytes.

</details>

<details><summary>Hint 2</summary>

Add them up with `awk`.

</details>


## Starting files

Home folder on the site: `/tmp/home`

📁 `var` · mode `755`
📁 `var/data` · mode `755`
📄 `var/data/db.dat` · mode `644` · 50000 bytes
📁 `var/log` · mode `755`
📁 `var/log/web` · mode `755`
📄 `var/log/web/access.log` · mode `644` · 800 bytes
📁 `var/log/app` · mode `755`
📄 `var/log/app/error.log` · mode `644` · 3500 bytes
📄 `var/log/app/app.log` · mode `644` · 12000 bytes

## Try it

```bash
./lab.sh start total-size-of-logs
```
