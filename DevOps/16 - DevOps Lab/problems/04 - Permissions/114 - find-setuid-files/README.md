# Find Files with the setuid Bit

**Topic:** Permissions · **Level 3** (Hard) · **Problem #114** · Full Access

Source: https://algorithmxlr8.io/solve-devops/find-setuid-files

## Task

setuid programs run with the owner's privileges, so security audits always list them. Write every file under `~/opt` that has the setuid bit, as paths relative to your home, sorted, to `~/suid.txt`.

## Checks

Your answer passes when all of these are true:

- [ ] `suid.txt` lists the 2 setuid files

## Hints

<details><summary>Hint 1</summary>

The setuid bit is octal `4000`. `find -perm -4000` matches files that have it.

</details>


## Starting files

Home folder on the site: `/tmp/home`

📁 `opt` · mode `755`
📁 `opt/bin` · mode `755`
📄 `opt/bin/report` · mode `755` · 2 bytes
📄 `opt/bin/runner` · mode `4755` · 2 bytes
📁 `opt/tools` · mode `755`
📄 `opt/tools/ping-helper` · mode `4755` · 2 bytes
📄 `opt/tools/backup` · mode `755` · 2 bytes

## Try it

```bash
./lab.sh start find-setuid-files
```
