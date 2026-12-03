# Files Changed in a Date Range

**Topic:** Find and Bulk Operations · **Level 3** (Hard) · **Problem #150** · Full Access

Source: https://algorithmxlr8.io/solve-devops/files-changed-in-september

## Task

An audit asks which files under `~/audit` were last modified during September 2026 (from 2026-09-01 00:00 up to, but not including, 2026-10-01 00:00). Write their paths relative to your home, sorted, to `~/between.txt`.

## Checks

Your answer passes when all of these are true:

- [ ] `between.txt` lists the 3 September files

## Hints

<details><summary>Hint 1</summary>

GNU `find -newermt DATE` matches files modified after a date. Negate the second one with `!`.

</details>


## Starting files

Home folder on the site: `/tmp/home`

📁 `audit` · mode `755`
📄 `audit/sep-mid.log` · mode `644` · 0 bytes
📄 `audit/sep-first.log` · mode `644` · 0 bytes
📄 `audit/aug.log` · mode `644` · 0 bytes
📄 `audit/sep-last.log` · mode `644` · 0 bytes
📄 `audit/oct.log` · mode `644` · 0 bytes

## Try it

```bash
./lab.sh start files-changed-in-september
```
