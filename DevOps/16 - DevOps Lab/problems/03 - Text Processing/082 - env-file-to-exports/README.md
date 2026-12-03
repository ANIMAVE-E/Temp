# Turn an .env File into Export Lines

**Topic:** Text Processing · **Level 3** (Hard) · **Problem #82** · Full Access

Source: https://algorithmxlr8.io/solve-devops/env-file-to-exports

## Task

`~/config/app.env` has `KEY=value` lines plus comments and blank lines. Write `~/exports.sh` with one line `export KEY="value"` for every setting, in order, skipping comments and blank lines.

## Checks

Your answer passes when all of these are true:

- [ ] `exports.sh` has an export line per setting

## Hints

<details><summary>Hint 1</summary>

Drop comments and blank lines first.

</details>

<details><summary>Hint 2</summary>

In `sed`, `\(...\)` captures a group that you reuse as `\1`.

</details>


## Starting files

Home folder on the site: `/tmp/home`

📁 `config` · mode `755`
📄 `config/app.env` · mode `644` · 86 bytes

## Try it

```bash
./lab.sh start env-file-to-exports
```
