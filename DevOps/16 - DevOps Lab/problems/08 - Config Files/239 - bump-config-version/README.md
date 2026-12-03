# Bump the Config Version Number

**Topic:** Config Files · **Level 3** (Hard) · **Problem #239** · Full Access

Source: https://algorithmxlr8.io/solve-devops/bump-config-version

## Task

Every config change must increase `config_version` in `~/config/meta.conf` by one. It is currently `41`. Make it `42` without typing 42 yourself, using arithmetic.

## Checks

Your answer passes when all of these are true:

- [ ] `config_version=42` and nothing else changed

## Hints

<details><summary>Hint 1</summary>

`awk` can do the arithmetic on the value field.

</details>

<details><summary>Hint 2</summary>

Or read the number into a variable and use `$((v + 1))` with `sed`.

</details>


## Starting files

Home folder on the site: `/tmp/home`

📁 `config` · mode `755`
📄 `config/meta.conf` · mode `644` · 47 bytes

## Try it

```bash
./lab.sh start bump-config-version
```
