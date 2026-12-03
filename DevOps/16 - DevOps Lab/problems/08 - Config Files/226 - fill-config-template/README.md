# Fill In a Config Template

**Topic:** Config Files · **Level 2** (Medium) · **Problem #226** · Full Access

Source: https://algorithmxlr8.io/solve-devops/fill-config-template

## Task

`~/config/app.ini.tpl` uses placeholders like `${DB_HOST}`. The values are in `~/values.env` (`KEY=value` lines). Write `~/config/app.ini` with every placeholder replaced by its value. Leave the template untouched.

## Checks

Your answer passes when all of these are true:

- [ ] `config/app.ini` has every placeholder filled in
- [ ] The template still has its placeholders

## Hints

<details><summary>Hint 1</summary>

Loop over `values.env` with `while IFS== read key value`.

</details>

<details><summary>Hint 2</summary>

Use `|` as the `sed` delimiter so slashes in values are safe.

</details>


## Starting files

Home folder on the site: `/tmp/home`

📄 `values.env` · mode `644` · 52 bytes
📁 `config` · mode `755`
📄 `config/app.ini.tpl` · mode `644` · 101 bytes

## Try it

```bash
./lab.sh start fill-config-template
```
