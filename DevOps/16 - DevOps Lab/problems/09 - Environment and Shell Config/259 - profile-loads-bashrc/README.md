# Load .bashrc from .profile

**Topic:** Environment and Shell Config · **Level 2** (Medium) · **Problem #259** · Full Access

Source: https://algorithmxlr8.io/solve-devops/profile-loads-bashrc

## Task

Login shells read `~/.profile` but not `~/.bashrc`, so your settings are missing over SSH. Add a line to `~/.profile` that loads `~/.bashrc` when it exists.

## Checks

Your answer passes when all of these are true:

- [ ] Loading `.profile` also loads `.bashrc`

## Hints

<details><summary>Hint 1</summary>

`. FILE` (or `source FILE`) runs a file in the current shell.

</details>


## Starting files

Home folder on the site: `/tmp/home`

📄 `.profile` · mode `644` · 48 bytes
📄 `.bashrc` · mode `644` · 23 bytes

## Try it

```bash
./lab.sh start profile-loads-bashrc
```
