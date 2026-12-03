# Delete a Setting

**Topic:** Config Files · **Level 1** (Easy) · **Problem #216** · Full Access

Source: https://algorithmxlr8.io/solve-devops/delete-debug-setting

## Task

Remove the line `debug=true` from `~/config/app.conf`. Do not remove `debug_toolbar=false`.

## Checks

Your answer passes when all of these are true:

- [ ] Only `debug=true` was removed

## Hints

<details><summary>Hint 1</summary>

`sed '/pattern/d'` deletes matching lines. Anchor it with `^` and `$`.

</details>


## Starting files

Home folder on the site: `/tmp/home`

📁 `config` · mode `755`
📄 `config/app.conf` · mode `644` · 51 bytes

## Try it

```bash
./lab.sh start delete-debug-setting
```
