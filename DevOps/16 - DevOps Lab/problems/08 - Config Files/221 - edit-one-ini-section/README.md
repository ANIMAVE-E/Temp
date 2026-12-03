# Change a Value in One INI Section

**Topic:** Config Files · **Level 2** (Medium) · **Problem #221** · Full Access

Source: https://algorithmxlr8.io/solve-devops/edit-one-ini-section

## Task

In `~/config/app.ini`, change `host=localhost` to `host=db.internal` only in the `[database]` section. The `[cache]` section also has `host=localhost` and must not change.

## Checks

Your answer passes when all of these are true:

- [ ] Only the database host changed

## Hints

<details><summary>Hint 1</summary>

`sed '/START/,/END/ s/a/b/'` only substitutes inside a range of lines.

</details>


## Starting files

Home folder on the site: `/tmp/home`

📁 `config` · mode `755`
📄 `config/app.ini` · mode `644` · 103 bytes

## Try it

```bash
./lab.sh start edit-one-ini-section
```
