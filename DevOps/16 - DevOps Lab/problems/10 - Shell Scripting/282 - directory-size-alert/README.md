# Alert When a Directory Is Too Big

**Topic:** Shell Scripting · **Level 2** (Medium) · **Problem #282** · Full Access

Source: https://algorithmxlr8.io/solve-devops/directory-size-alert

## Task

Create `~/size-alert.sh DIR LIMIT_KB`. If DIR uses more than LIMIT_KB kilobytes (as reported by `du -sk`), print `ALERT` and exit with code 2. Otherwise print `OK` and exit with code 0.

## Checks

Your answer passes when all of these are true:

- [ ] `size-alert.sh` is executable
- [ ] `./size-alert.sh big 100` prints `ALERT` and exits 2
- [ ] `./size-alert.sh small 100` prints `OK` and exits 0

## Hints

<details><summary>Hint 1</summary>

`du -sk DIR | cut -f1` gives the size in KB.

</details>

<details><summary>Hint 2</summary>

Compare numbers with `-gt` inside `[ ]`.

</details>


## Starting files

Home folder on the site: `/tmp/home`

📁 `small` · mode `755`
📄 `small/a` · mode `644` · 2 bytes
📁 `big` · mode `755`
📄 `big/blob` · mode `644` · 300000 bytes

## Try it

```bash
./lab.sh start directory-size-alert
```
