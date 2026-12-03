# Find Settings That Drifted from Production

**Topic:** Config Files · **Level 3** (Hard) · **Problem #232** · Full Access

Source: https://algorithmxlr8.io/solve-devops/config-drift

## Task

`~/config/local.conf` and `~/config/prod.conf` use `key=value` lines. Write every key that exists in both files but has a different value, sorted, to `~/drift.txt`.

## Checks

Your answer passes when all of these are true:

- [ ] `drift.txt` lists the drifted keys

## Hints

<details><summary>Hint 1</summary>

Load one file into an `awk` array with the `NR == FNR` trick, then compare while reading the other.

</details>


## Starting files

Home folder on the site: `/tmp/home`

📁 `config` · mode `755`
📄 `config/local.conf` · mode `644` · 55 bytes
📄 `config/prod.conf` · mode `644` · 50 bytes

## Try it

```bash
./lab.sh start config-drift
```
