# Convert an INI File to Environment Variables

**Topic:** Config Files · **Level 3** (Hard) · **Problem #235** · Full Access

Source: https://algorithmxlr8.io/solve-devops/ini-to-env-vars

## Task

Turn `~/config/app.ini` into environment variables in `~/env.txt`: each `key=value` inside a `[section]` becomes `SECTION_KEY=value` in uppercase (only the name is uppercased, not the value), for example `DATABASE_HOST=db.internal`. Keep the file order and skip blank lines.

## Checks

Your answer passes when all of these are true:

- [ ] `env.txt` has `SECTION_KEY=value` lines

## Hints

<details><summary>Hint 1</summary>

Remember the current section name when you see a `[section]` line.

</details>

<details><summary>Hint 2</summary>

`toupper()` uppercases text in `awk`.

</details>


## Starting files

Home folder on the site: `/tmp/home`

📁 `config` · mode `755`
📄 `config/app.ini` · mode `644` · 78 bytes

## Try it

```bash
./lab.sh start ini-to-env-vars
```
