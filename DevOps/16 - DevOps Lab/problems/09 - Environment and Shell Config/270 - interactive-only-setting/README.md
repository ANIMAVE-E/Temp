# Set a Variable Only in Interactive Shells

**Topic:** Environment and Shell Config · **Level 3** (Hard) · **Problem #270** · Full Access

Source: https://algorithmxlr8.io/solve-devops/interactive-only-setting

## Task

Scripts must not get the fancy prompt settings. Add code to `~/.bashrc` that exports `PROMPT_STYLE=fancy` only when the shell is interactive. When a script loads `~/.bashrc`, `PROMPT_STYLE` must stay unset.

## Checks

Your answer passes when all of these are true:

- [ ] A non-interactive shell does not get `PROMPT_STYLE`
- [ ] An interactive shell gets `PROMPT_STYLE=fancy`

## Hints

<details><summary>Hint 1</summary>

`$-` holds the shell's option letters. It contains `i` in an interactive shell.

</details>


## Starting files

Home folder on the site: `/tmp/home`

📄 `.bashrc` · mode `644` · 32 bytes

## Try it

```bash
./lab.sh start interactive-only-setting
```
