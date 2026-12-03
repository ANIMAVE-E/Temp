# Add a Line Only If It Is Missing

**Topic:** Config Files · **Level 2** (Medium) · **Problem #227** · Full Access

Source: https://algorithmxlr8.io/solve-devops/add-line-only-if-missing

## Task

Both `~/etc/hosts-a` and `~/etc/hosts-b` must contain the line `10.0.0.5 db.internal` exactly once. One of them already has it. Make both correct without creating duplicates.

## Checks

Your answer passes when all of these are true:

- [ ] `hosts-a` has the line once
- [ ] `hosts-b` has the line once

## Hints

<details><summary>Hint 1</summary>

`grep -qxF LINE FILE || echo LINE >> FILE` only appends when the exact line is missing.

</details>


## Starting files

Home folder on the site: `/tmp/home`

📁 `etc` · mode `755`
📄 `etc/hosts-a` · mode `644` · 41 bytes
📄 `etc/hosts-b` · mode `644` · 20 bytes

## Try it

```bash
./lab.sh start add-line-only-if-missing
```
