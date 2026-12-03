# Make Aliases Work in a Script

**Topic:** Environment and Shell Config · **Level 3** (Hard) · **Problem #267** · Full Access

Source: https://algorithmxlr8.io/solve-devops/aliases-in-scripts

## Task

`~/bin/report` calls the alias `today`, defined in `~/.bash_aliases`, but scripts do not load or expand aliases, so it fails with `today: command not found`. Fix the script so it loads `~/.bash_aliases` and expands aliases, and running `~/bin/report` prints today's date.

## Checks

Your answer passes when all of these are true:

- [ ] `bin/report` prints today's date

## Hints

<details><summary>Hint 1</summary>

Non-interactive shells need `shopt -s expand_aliases` before aliases work.

</details>

<details><summary>Hint 2</summary>

The alias must be defined on an earlier line than the one that uses it.

</details>


## Starting files

Home folder on the site: `/tmp/home`

📄 `.bash_aliases` · mode `644` · 23 bytes
📁 `bin` · mode `755`
📄 `bin/report` · mode `755` · 18 bytes

## Try it

```bash
./lab.sh start aliases-in-scripts
```
