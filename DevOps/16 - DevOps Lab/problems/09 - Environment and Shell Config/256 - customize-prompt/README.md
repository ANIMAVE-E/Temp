# Customize the Prompt

**Topic:** Environment and Shell Config · **Level 2** (Medium) · **Problem #256** · Full Access

Source: https://algorithmxlr8.io/solve-devops/customize-prompt

## Task

Set the prompt in `~/.bashrc` to show the user, host and current directory: `PS1` must be exactly `\u@\h:\w\$ ` (note the trailing space). Your checks run in a fresh shell that loads `~/.bashrc`, so changing variables only in your current terminal is not enough.

## Checks

Your answer passes when all of these are true:

- [ ] `PS1` is `\u@\h:\w\$ `

## Hints

<details><summary>Hint 1</summary>

Single quotes keep the backslashes so bash can expand them when it draws the prompt.

</details>


## Starting files

Home folder on the site: `/tmp/home`

📄 `.bashrc` · mode `644` · 32 bytes

## Try it

```bash
./lab.sh start customize-prompt
```
