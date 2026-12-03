# Turn On a List of Feature Flags

**Topic:** Config Files · **Level 3** (Hard) · **Problem #236** · Full Access

Source: https://algorithmxlr8.io/solve-devops/enable-listed-flags

## Task

`~/config/flags.conf` has `flag=off` lines. Set every flag listed in `~/enable.txt` (one name per line) to `on`. Flags not in the list stay `off`.

## Checks

Your answer passes when all of these are true:

- [ ] Only the listed flags are `on`

## Hints

<details><summary>Hint 1</summary>

Use double quotes around the `sed` expression so the shell fills in the flag name.

</details>


## Starting files

Home folder on the site: `/tmp/home`

📁 `config` · mode `755`
📄 `config/flags.conf` · mode `644` · 79 bytes
📄 `enable.txt` · mode `644` · 38 bytes

## Try it

```bash
./lab.sh start enable-listed-flags
```
