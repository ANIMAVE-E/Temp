# Load an .env File in Every Shell

**Topic:** Environment and Shell Config · **Level 2** (Medium) · **Problem #252** · Full Access

Source: https://algorithmxlr8.io/solve-devops/load-dotenv-in-bashrc

## Task

`~/app/.env` holds `KEY=value` lines. Add a line to `~/.bashrc` so every variable from that file is **exported** when a shell starts. Your checks run in a fresh shell that loads `~/.bashrc`, so changing variables only in your current terminal is not enough.

## Checks

Your answer passes when all of these are true:

- [ ] `DB_HOST` and `DB_PORT` reach child processes

## Hints

<details><summary>Hint 1</summary>

`set -a` exports every variable assigned after it, until `set +a`.

</details>


## Starting files

Home folder on the site: `/tmp/home`

📁 `app` · mode `755`
📄 `app/.env` · mode `644` · 48 bytes
📄 `.bashrc` · mode `644` · 32 bytes

## Try it

```bash
./lab.sh start load-dotenv-in-bashrc
```
