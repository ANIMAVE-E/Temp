# Make a Setup Script Idempotent

**Topic:** Shell Scripting · **Level 3** (Hard) · **Problem #300** · Full Access

Source: https://algorithmxlr8.io/solve-devops/idempotent-setup-script

## Task

Create `~/setup.sh` that prepares a box and is safe to run any number of times:

- creates `~/app/logs` and `~/app/data`,
- adds the line `export APP_HOME=$HOME/app` to `~/.bashrc` only if it is not there yet,
- creates `~/app/config.yml` with the content `env: dev` only if it does not exist (never overwrite it).

## Checks

Your answer passes when all of these are true:

- [ ] `setup.sh` is executable
- [ ] The first run creates everything
- [ ] Running again keeps a customised config and adds the line only once

## Hints

<details><summary>Hint 1</summary>

`mkdir -p` never fails on existing directories.

</details>

<details><summary>Hint 2</summary>

Guard every other change with a test, like `grep -qxF ... || echo ... >>`.

</details>


## Starting files

Home folder on the site: `/tmp/home`

📄 `.bashrc` · mode `644` · 12 bytes

## Try it

```bash
./lab.sh start idempotent-setup-script
```
