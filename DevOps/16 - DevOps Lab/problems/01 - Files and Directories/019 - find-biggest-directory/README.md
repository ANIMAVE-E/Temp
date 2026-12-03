# Find the Biggest Directory

**Topic:** Files and Directories · **Level 2** (Medium) · **Problem #19** · Full Access

Source: https://algorithmxlr8.io/solve-devops/find-biggest-directory

## Task

Disk usage alerts fired on this box. `~/var` has three subdirectories: `log`, `cache` and `lib`. Find which one uses the most disk space and write only its name (for example `log`) to `~/answer.txt`.

## Checks

Your answer passes when all of these are true:

- [ ] `answer.txt` names the biggest directory

## Hints

<details><summary>Hint 1</summary>

`du -s DIR` prints the total size of a directory.

</details>

<details><summary>Hint 2</summary>

Sort the sizes numerically and take the last line.

</details>


## Starting files

Home folder on the site: `/tmp/home`

📁 `var` · mode `755`
📁 `var/lib` · mode `755`
📄 `var/lib/db.dat` · mode `644` · 210000 bytes
📁 `var/log` · mode `755`
📄 `var/log/old.log` · mode `644` · 150000 bytes
📄 `var/log/app.log` · mode `644` · 150000 bytes
📁 `var/cache` · mode `755`
📄 `var/cache/blob.bin` · mode `644` · 520000 bytes

## Try it

```bash
./lab.sh start find-biggest-directory
```
